#!/usr/bin/env ruby

require_relative 'lib/process_activity'

def show_usage
  puts "EDR Activity Generator - Process Launcher"
  puts "======================================"
  puts "Usage: #{$PROGRAM_NAME} <executable> [arguments...]"
  puts "\nExamples:"
  puts "  #{$PROGRAM_NAME} /bin/echo 'Hello, World!'"
  puts "  #{$PROGRAM_NAME} /bin/ls -la /tmp"
  puts "\nOptions:"
  puts "  --help    Show this help message"
  exit(1)
end

def main
  if ARGV.empty? || ARGV.include?('--help')
    show_usage
  end

  executable = ARGV[0]
  arguments = ARGV[1..-1] || []

  begin
    puts "[+] Starting process: #{[executable, *arguments].join(' ')}"
    process = ProcessActivity.new(executable, *arguments)
    process_info = process.run
    
    puts "\n[✓] Process started successfully"
    puts "    PID: #{process_info[:pid]}"
    puts "    Command: #{process_info[:command_line]}"
    puts "    Log file: logs/activity_log.json"
  rescue => e
    puts "\n[!] Error: #{e.message}"
    puts "\n#{e.backtrace.join("\n")}" if ENV['DEBUG']
    exit(1)
  end
end

if __FILE__ == $PROGRAM_NAME
  main
end
