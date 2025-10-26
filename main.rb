#!/usr/bin/env ruby

require_relative 'lib/process_activity'
require_relative 'lib/file_activity'
require_relative 'lib/network_activity'

def show_usage
  puts "EDR Activity Generator - CLI"
  puts "============================"
  puts "Usage: #{$PROGRAM_NAME} <command> [options]"
  puts "\nCommands:"
  puts "  process <executable> [args...]     - Launch a process and log activity"
  puts "  file <action> <path> [content]     - Perform file operations and log activity"
  puts "  network <host> <port> <payload>    - Send TCP data and log activity"
  puts "  demo                               - Run demonstration of all features"
  puts "\nProcess Examples:"
  puts "  #{$PROGRAM_NAME} process /bin/echo 'Hello, World!'"
  puts "  #{$PROGRAM_NAME} process /bin/ls -la /tmp"
  puts "\nFile Examples:"
  puts "  #{$PROGRAM_NAME} file create /tmp/test.txt 'Hello, World!'"
  puts "  #{$PROGRAM_NAME} file modify /tmp/test.txt 'Updated content'"
  puts "  #{$PROGRAM_NAME} file delete /tmp/test.txt"
  puts "\nNetwork Examples:"
  puts "  #{$PROGRAM_NAME} network localhost 8080 'GET / HTTP/1.1'"
  puts "  #{$PROGRAM_NAME} network example.com 80 'Hello, Server!'"
  puts "\nOptions:"
  puts "  --help    Show this help message"
  exit(1)
end

def run_process_activity(args)
  executable = args[0]
  arguments = args[1..-1] || []

  puts "[+] Starting process: #{[executable, *arguments].join(' ')}"
  process = ProcessActivity.new(executable, *arguments)
  process_info = process.run
  
  puts "\n[✓] Process started successfully"
  puts "    PID: #{process_info[:pid]}"
  puts "    Command: #{process_info[:command_line]}"
  puts "    Log file: logs/activity_log.json"
end

def run_file_activity(args)
  action = args[0]
  path = args[1]
  content = args[2]

  file_activity = FileActivity.new

  case action
  when 'create'
    puts "[+] Creating file: #{path}"
    file_activity.create_file(path, content || '')
    puts "\n[✓] File created successfully"
    puts "    Path: #{File.expand_path(path)}"
    puts "    Size: #{File.size(path)} bytes"
  when 'modify'
    puts "[+] Modifying file: #{path}"
    file_activity.modify_file(path, content || '')
    puts "\n[✓] File modified successfully"
    puts "    Path: #{File.expand_path(path)}"
    puts "    New size: #{File.size(path)} bytes"
  when 'delete'
    puts "[+] Deleting file: #{path}"
    file_activity.delete_file(path)
    puts "\n[✓] File deleted successfully"
    puts "    Path: #{File.expand_path(path)}"
  else
    puts "[!] Unknown file action: #{action}"
    puts "    Valid actions: create, modify, delete"
    exit(1)
  end

  puts "    Log file: logs/activity_log.json"
end

def run_network_activity(args)
  host = args[0]
  port = args[1]&.to_i
  payload = args[2] || ''

  if port.nil? || port == 0
    puts "[!] Error: Invalid port number"
    exit(1)
  end

  network_activity = NetworkActivity.new

  puts "[+] Sending TCP data to #{host}:#{port}"
  puts "    Payload: #{payload[0..50]}#{payload.length > 50 ? '...' : ''}"
  
  result = network_activity.send_tcp(host, port, payload)
  
  puts "\n[✓] Data sent successfully"
  puts "    Bytes sent: #{result[:bytes_sent]}"
  puts "    Source: #{result[:source_address]}:#{result[:source_port]}"
  puts "    Destination: #{result[:destination_address]}:#{result[:destination_port]}"
  puts "    Log file: logs/activity_log.json"
end

def run_demo
  puts "EDR Activity Generator - Demo"
  puts "============================="
  puts "\n[1/7] Creating a test file..."
  file_activity = FileActivity.new
  test_file = '/tmp/edr_demo_test.txt'
  file_activity.create_file(test_file, "Initial content\n")
  puts "      Created: #{test_file}"

  puts "\n[2/7] Modifying the test file..."
  file_activity.modify_file(test_file, "Modified content\n")
  puts "      Modified: #{test_file}"

  puts "\n[3/7] Running a process (echo)..."
  process = ProcessActivity.new('/bin/echo', 'Hello from EDR!')
  process_info = process.run
  puts "      Process PID: #{process_info[:pid]}"

  puts "\n[4/7] Running another process (date)..."
  process2 = ProcessActivity.new('/bin/date')
  process_info2 = process2.run
  puts "      Process PID: #{process_info2[:pid]}"

  puts "\n[5/7] Starting a TCP server for demo..."
  server = TCPServer.new('127.0.0.1', 9876)
  server_thread = Thread.new do
    client = server.accept
    client.read
    client.close
    server.close
  end
  sleep 0.1
  puts "      Server listening on port 9876"

  puts "\n[6/7] Sending network data..."
  network_activity = NetworkActivity.new
  result = network_activity.send_tcp('127.0.0.1', 9876, 'Demo payload from EDR!')
  puts "      Sent #{result[:bytes_sent]} bytes"
  server_thread.join(2)

  puts "\n[7/7] Deleting the test file..."
  file_activity.delete_file(test_file)
  puts "      Deleted: #{test_file}"

  puts "\n[✓] Demo completed successfully!"
  puts "    Check logs/activity_log.json for all logged events"
end

def main
  if ARGV.empty? || ARGV.include?('--help')
    show_usage
  end

  command = ARGV[0]
  args = ARGV[1..-1]

  begin
    case command
    when 'process'
      if args.empty?
        puts "[!] Error: No executable specified"
        show_usage
      end
      run_process_activity(args)
    when 'file'
      if args.length < 2
        puts "[!] Error: File action requires at least 2 arguments (action and path)"
        show_usage
      end
      run_file_activity(args)
    when 'network'
      if args.length < 3
        puts "[!] Error: Network command requires 3 arguments (host, port, payload)"
        show_usage
      end
      run_network_activity(args)
    when 'demo'
      run_demo
    else
      puts "[!] Unknown command: #{command}"
      show_usage
    end
  rescue => e
    puts "\n[!] Error: #{e.message}"
    puts "\n#{e.backtrace.join("\n")}" if ENV['DEBUG']
    exit(1)
  end
end

if __FILE__ == $PROGRAM_NAME
  main
end
