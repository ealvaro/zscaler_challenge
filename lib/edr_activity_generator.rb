require 'logger'
require 'json'
require 'socket'
require_relative 'activity_logger'
require_relative 'process_activity'
require_relative 'file_activity'
require_relative 'network_activity'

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
      if args.include?('--interactive') || args.include?('-i')
        interactive_menu
      elsif args.empty?
        show_usage
      else
        handle_command(args)
      end
    rescue StandardError => e
      puts "Error: #{e.message}"
      exit 1
    end

    private

    def show_usage
      puts "EDR Activity Generator"
      puts "=" * 50
      puts "Usage: edr_activity_generator [command] [options]"
      puts "\nCommands:"
      puts "  --interactive, -i          Run interactive menu"
      puts "  --demo-process             Start a demo process"
      puts "  --create-file <path>       Create a test file"
      puts "  --modify-file <path>       Modify a test file"
      puts "  --delete-file <path>       Delete a test file"
      puts "  --network <host> <port>    Establish TCP connection"
      puts "  --summary                  Show activity summary"
      puts "  --help, -h                 Show this help message"
      puts "\nExamples:"
      puts "  edr_activity_generator --interactive"
      puts "  edr_activity_generator --demo-process"
      puts "  edr_activity_generator --create-file /tmp/test.txt"
      puts "  edr_activity_generator --network 127.0.0.1 8080"
      exit 0
    end

    def handle_command(args)
      case args.first
      when '--demo-process'
        demo_process
      when '--create-file'
        create_file(args[1] || '/tmp/edr_test.txt')
      when '--modify-file'
        modify_file(args[1] || '/tmp/edr_test.txt')
      when '--delete-file'
        delete_file(args[1] || '/tmp/edr_test.txt')
      when '--network'
        host = args[1] || '127.0.0.1'
        port = (args[2] || '8080').to_i
        network_connection(host, port)
      when '--summary'
        show_summary
      when '--help', '-h'
        show_usage
      else
        puts "Unknown command: #{args.first}"
        show_usage
      end
    end

    def interactive_menu
      loop do
        puts "\n" + "=" * 50
        puts "EDR Activity Generator - Interactive Menu"
        puts "=" * 50
        puts "1. Start a demo process"
        puts "2. Create a test file"
        puts "3. Modify a test file"
        puts "4. Delete a test file"
        puts "5. Establish a local TCP connection"
        puts "6. Show activity summary"
        puts "7. Exit"
        print "\nSelect an option (1-7): "
        
        choice = gets.chomp
        
        case choice
        when '1'
          demo_process
        when '2'
          print "Enter file path [/tmp/edr_test.txt]: "
          path = gets.chomp
          path = '/tmp/edr_test.txt' if path.empty?
          create_file(path)
        when '3'
          print "Enter file path [/tmp/edr_test.txt]: "
          path = gets.chomp
          path = '/tmp/edr_test.txt' if path.empty?
          modify_file(path)
        when '4'
          print "Enter file path [/tmp/edr_test.txt]: "
          path = gets.chomp
          path = '/tmp/edr_test.txt' if path.empty?
          delete_file(path)
        when '5'
          print "Enter host [127.0.0.1]: "
          host = gets.chomp
          host = '127.0.0.1' if host.empty?
          print "Enter port [8080]: "
          port = gets.chomp
          port = port.empty? ? 8080 : port.to_i
          network_connection(host, port)
        when '6'
          show_summary
        when '7'
          puts "Exiting..."
          exit 0
        else
          puts "Invalid option. Please select 1-7."
        end
      end
    end

    def demo_process
      puts "\n[+] Starting demo process..."
      process = ProcessActivity.new('/bin/echo', 'Hello from EDR Activity Generator!')
      result = process.run
      puts "[✓] Process started with PID: #{result[:pid]}"
      puts "    Command: #{result[:command_line]}"
      puts "    Logged to: #{ActivityLogger::LOG_FILE}"
    end

    def create_file(path)
      puts "\n[+] Creating file: #{path}"
      file_activity = FileActivity.new
      file_activity.create_file(path, "EDR test file created at #{Time.now}\n")
      puts "[✓] File created successfully"
      puts "    Path: #{File.expand_path(path)}"
      puts "    Logged to: #{ActivityLogger::LOG_FILE}"
    end

    def modify_file(path)
      puts "\n[+] Modifying file: #{path}"
      file_activity = FileActivity.new
      file_activity.modify_file(path, "EDR test file modified at #{Time.now}\n")
      puts "[✓] File modified successfully"
      puts "    Path: #{File.expand_path(path)}"
      puts "    Logged to: #{ActivityLogger::LOG_FILE}"
    end

    def delete_file(path)
      puts "\n[+] Deleting file: #{path}"
      file_activity = FileActivity.new
      file_activity.delete_file(path)
      puts "[✓] File deleted successfully"
      puts "    Path: #{File.expand_path(path)}"
      puts "    Logged to: #{ActivityLogger::LOG_FILE}"
    end

    def network_connection(host, port)
      puts "\n[+] Establishing TCP connection to #{host}:#{port}"
      
      # Start a temporary server if connecting to localhost
      server = nil
      server_thread = nil
      
      if host == '127.0.0.1' || host == 'localhost'
        begin
          server = TCPServer.new('127.0.0.1', port)
          server_thread = Thread.new do
            client = server.accept
            client.read
            client.close
            server.close
          end
          sleep 0.1
          puts "    Started local server on port #{port}"
        rescue Errno::EADDRINUSE
          puts "    Port #{port} already in use, attempting connection..."
        end
      end
      
      network_activity = NetworkActivity.new
      result = network_activity.send_tcp(host, port, "EDR test payload at #{Time.now}")
      puts "[✓] TCP connection established"
      puts "    Bytes sent: #{result[:bytes_sent]}"
      puts "    Source: #{result[:source_address]}:#{result[:source_port]}"
      puts "    Destination: #{result[:destination_address]}:#{result[:destination_port]}"
      puts "    Logged to: #{ActivityLogger::LOG_FILE}"
      
      server_thread&.join(2)
      server&.close rescue nil
    end

    def show_summary
      puts "\n[+] Activity Summary"
      puts "=" * 50
      generator = Generator.new
      summary = generator.summary
      puts JSON.pretty_generate(summary)
      puts "\nLog file: #{ActivityLogger::LOG_FILE}"
    end
  end
end
