require 'logger'
require 'json'
require_relative 'activity_logger'

module EDRActivityGenerator
  class Error < StandardError; end
  class InvalidLogTypeError < Error; end

  class Generator
    def initialize
      @logger = ActivityLogger.new
      @log = Logger.new($stdout)
      @log.level = Logger::INFO
    end

    def run
      log_event(type: 'process_start', details: { message: 'EDR Activity Generator started' })
      log_event(type: 'file_event', details: { action: 'read', path: '/tmp/test.txt' })
      log_event(type: 'network_event', details: { action: 'connect', host: 'example.com', port: 80 })
    rescue StandardError => e
      @log.error("Error: #{e.message}")
      raise
    end

    def log_event(type:, details: {})
      @logger.log_event(type: type, details: details)
      @log.info("Logged event: #{type}")
    rescue StandardError => e
      @log.error("Failed to log event: #{e.message}")
      raise
    end

    def summary
      logs = JSON.parse(File.read(ActivityLogger::LOG_FILE), symbolize_names: true)
      {
        total_events: logs.size,
        event_types: logs.group_by { |log| log[:type] }.transform_values(&:count),
        last_event: logs.last
      }
    rescue StandardError => e
      @log.error("Failed to generate summary: #{e.message}")
      raise
    end
  end

  class CLI
    def self.start(args)
      new.run(args)
    end

    def run(args)
      generator = Generator.new
      
      case args.first
      when 'run'
        generator.run
        puts "Activity generation completed. Check #{ActivityLogger::LOG_FILE} for logs."
      when 'summary'
        puts JSON.pretty_generate(generator.summary)
      else
        puts "Usage: edr_activity_generator [run|summary]"
        exit 1
      end
    rescue StandardError => e
      puts "Error: #{e.message}"
      exit 1
    end
  end
end
