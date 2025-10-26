require 'json'
require 'fileutils'
require 'etc'
require 'socket'

class ActivityLogger
  LOG_TYPES = %w[process_start file_event network_event].freeze
  LOG_FILE = File.join(Dir.pwd, 'logs', 'activity_log.json').freeze

  def initialize
    FileUtils.mkdir_p(File.dirname(LOG_FILE))
    initialize_log_file unless File.exist?(LOG_FILE)
  end

  def log_event(type:, details: {})
    raise ArgumentError, "Invalid log type. Must be one of: #{LOG_TYPES.join(', ')}" unless LOG_TYPES.include?(type)

    log_entry = {
      type: type,
      timestamp: Time.now.utc.strftime('%Y-%m-%dT%H:%M:%SZ'),
      username: Etc.getlogin,
      hostname: Socket.gethostname,
      process_name: $PROGRAM_NAME,
      process_id: Process.pid,
      details: details
    }

    append_to_log(log_entry)
    log_entry
  end

  private

  def initialize_log_file
    File.write(LOG_FILE, [].to_json)
  end

  def append_to_log(entry)
    logs = load_logs
    logs << entry
    
    File.open(LOG_FILE, 'w') do |f|
      f.write(JSON.pretty_generate(logs))
      f.flush
    end
  end

  def load_logs
    return [] unless File.exist?(LOG_FILE)
    
    file_content = File.read(LOG_FILE)
    file_content.strip.empty? ? [] : JSON.parse(file_content, symbolize_names: true)
  rescue JSON::ParserError
    []
  end
end
