require 'socket'
require 'etc'
require_relative 'activity_logger'

class NetworkActivity
  def initialize
    @activity_logger = ActivityLogger.new
  end

  def send_tcp(host, port, payload)
    socket = nil
    bytes_sent = 0
    
    begin
      socket = TCPSocket.new(host, port)
      local_address = socket.local_address
      remote_address = socket.remote_address
      
      bytes_sent = socket.write(payload)
      socket.flush
      
      log_network_event(
        source_address: local_address.ip_address,
        source_port: local_address.ip_port,
        destination_address: remote_address.ip_address,
        destination_port: remote_address.ip_port,
        bytes_sent: bytes_sent,
        protocol: 'TCP',
        payload_preview: payload[0..50]
      )
      
      {
        bytes_sent: bytes_sent,
        source_address: local_address.ip_address,
        source_port: local_address.ip_port,
        destination_address: remote_address.ip_address,
        destination_port: remote_address.ip_port
      }
    rescue Errno::ECONNREFUSED => e
      raise "Connection refused: Unable to connect to #{host}:#{port}"
    rescue Errno::EHOSTUNREACH => e
      raise "Host unreachable: #{host}"
    rescue SocketError => e
      raise "Socket error: #{e.message}"
    ensure
      socket&.close
    end
  end

  private

  def log_network_event(details)
    @activity_logger.log_event(
      type: 'network_event',
      details: {
        source_address: details[:source_address],
        source_port: details[:source_port],
        destination_address: details[:destination_address],
        destination_port: details[:destination_port],
        bytes_sent: details[:bytes_sent],
        protocol: details[:protocol],
        username: Etc.getlogin,
        process_name: File.basename($PROGRAM_NAME),
        process_id: Process.pid,
        command_line: "#{$PROGRAM_NAME} #{ARGV.join(' ')}",
        timestamp: Time.now.utc.strftime('%Y-%m-%dT%H:%M:%SZ'),
        payload_preview: details[:payload_preview]
      }
    )
  end
end
