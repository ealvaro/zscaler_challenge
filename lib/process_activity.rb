require 'etc'
require 'logger'
require_relative 'activity_logger'

class ProcessActivity
  def initialize(executable_path, *args)
    @executable_path = executable_path
    @args = args
    @logger = Logger.new($stdout)
    @logger.level = Logger::INFO
  end

  def run
    pid = spawn_process
    return unless pid

    process_info = {
      pid: pid,
      process_name: File.basename(@executable_path),
      command_line: command_line
    }

    log_process_start(process_info)
    process_info
  rescue StandardError => e
    @logger.error("Failed to execute process: #{e.message}")
    raise
  end

  private

  def spawn_process
    Process.spawn(command_line, out: :close, err: :close)
  rescue Errno::ENOENT => e
    @logger.error("Executable not found: #{@executable_path}")
    raise
  end

  def command_line
    [@executable_path, *@args].join(' ')
  end

  def log_process_start(process_info)
    activity_logger = ActivityLogger.new
    activity_logger.log_event(
      type: 'process_start',
      details: {
        executable: @executable_path,
        arguments: @args,
        process_info: process_info
      }
    )
  end
end
