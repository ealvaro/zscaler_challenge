require 'fileutils'
require 'etc'
require_relative 'activity_logger'

class FileActivity
  def initialize
    @activity_logger = ActivityLogger.new
  end

  def create_file(path, content = "")
    File.write(path, content)
    log_file_event('create', path, { content_size: content.bytesize })
    path
  rescue StandardError => e
    raise "Failed to create file: #{e.message}"
  end

  def modify_file(path, new_content)
    raise "File does not exist: #{path}" unless File.exist?(path)
    
    old_size = File.size(path)
    File.write(path, new_content)
    log_file_event('modify', path, { 
      old_size: old_size, 
      new_size: new_content.bytesize 
    })
    path
  rescue StandardError => e
    raise "Failed to modify file: #{e.message}"
  end

  def delete_file(path)
    raise "File does not exist: #{path}" unless File.exist?(path)
    
    file_size = File.size(path)
    FileUtils.rm(path)
    log_file_event('delete', path, { file_size: file_size })
    path
  rescue StandardError => e
    raise "Failed to delete file: #{e.message}"
  end

  private

  def log_file_event(activity, path, additional_details = {})
    @activity_logger.log_event(
      type: 'file_event',
      details: {
        activity: activity,
        full_path: File.expand_path(path),
        username: Etc.getlogin,
        process_name: File.basename($PROGRAM_NAME),
        process_id: Process.pid,
        command_line: "#{$PROGRAM_NAME} #{ARGV.join(' ')}",
        timestamp: Time.now.utc.strftime('%Y-%m-%dT%H:%M:%SZ')
      }.merge(additional_details)
    )
  end
end
