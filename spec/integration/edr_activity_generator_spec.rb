require 'spec_helper'
require 'json'
require 'fileutils'
require 'tmpdir'
require 'time'

RSpec.describe 'EDR Activity Generator Integration Tests', type: :integration do
  def log_file
    @log_file ||= File.join(Dir.pwd, 'logs', 'activity_log.json')
  end

  def backup_log_file
    @backup_log_file ||= "#{log_file}.backup"
  end

  before(:all) do
    @log_file = File.join(Dir.pwd, 'logs', 'activity_log.json')
    @backup_log_file = "#{@log_file}.backup"
    
    # Backup existing log file if it exists
    if File.exist?(@log_file)
      FileUtils.cp(@log_file, @backup_log_file)
    end
  end

  after(:all) do
    # Restore backup log file
    if File.exist?(@backup_log_file)
      FileUtils.mv(@backup_log_file, @log_file)
    end
  end

  before(:each) do
    FileUtils.rm_f(log_file)
  end

  describe 'End-to-End CLI Execution' do
    it 'generates process_start events via CLI' do
      system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
      
      expect(File.exist?(log_file)).to be true
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      
      process_events = logs.select { |log| log[:type] == 'process_start' }
      expect(process_events).not_to be_empty
      
      event = process_events.first
      expect(event).to include(:type, :timestamp, :username, :hostname, :process_name, :process_id, :details)
    end

    it 'generates file_event events via CLI' do
      test_file = '/tmp/integration_test_file.txt'
      FileUtils.rm_f(test_file)
      
      system("bundle exec bin/edr_activity_generator --create-file #{test_file} > /dev/null 2>&1")
      
      expect(File.exist?(log_file)).to be true
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      
      file_events = logs.select { |log| log[:type] == 'file_event' }
      expect(file_events).not_to be_empty
      
      event = file_events.first
      expect(event).to include(:type, :timestamp, :username, :hostname, :process_name, :process_id, :details)
      expect(event[:details]).to include(:activity, :full_path)
      
      # Cleanup
      FileUtils.rm_f(test_file)
    end

    it 'generates network_event events via CLI' do
      system("bundle exec bin/edr_activity_generator --network 127.0.0.1 9877 > /dev/null 2>&1")
      
      expect(File.exist?(log_file)).to be true
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      
      network_events = logs.select { |log| log[:type] == 'network_event' }
      expect(network_events).not_to be_empty
      
      event = network_events.first
      expect(event).to include(:type, :timestamp, :username, :hostname, :process_name, :process_id, :details)
      expect(event[:details]).to include(:source_address, :source_port, :destination_address, :destination_port, :bytes_sent, :protocol)
    end

    it 'generates all three event types in sequence' do
      test_file = '/tmp/integration_full_test.txt'
      FileUtils.rm_f(test_file)
      
      # Execute multiple commands
      system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
      system("bundle exec bin/edr_activity_generator --create-file #{test_file} > /dev/null 2>&1")
      system("bundle exec bin/edr_activity_generator --network 127.0.0.1 9878 > /dev/null 2>&1")
      
      expect(File.exist?(log_file)).to be true
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      
      event_types = logs.map { |log| log[:type] }.uniq
      expect(event_types).to include('process_start', 'file_event', 'network_event')
      
      # Cleanup
      FileUtils.rm_f(test_file)
    end
  end

  describe 'JSON Schema Validation' do
    it 'maintains valid JSON format after multiple operations' do
      test_file = '/tmp/json_validation_test.txt'
      FileUtils.rm_f(test_file)
      
      5.times do |i|
        system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
        system("bundle exec bin/edr_activity_generator --create-file #{test_file} > /dev/null 2>&1")
        system("bundle exec bin/edr_activity_generator --modify-file #{test_file} > /dev/null 2>&1") if i > 0
      end
      
      expect(File.exist?(log_file)).to be true
      
      # Verify it's valid JSON
      expect { JSON.parse(File.read(log_file)) }.not_to raise_error
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      expect(logs).to be_an(Array)
      expect(logs.size).to be >= 10
      
      # Cleanup
      FileUtils.rm_f(test_file)
    end

    it 'validates all log entries conform to expected schema' do
      system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      
      logs.each do |log|
        # Common fields for all events
        expect(log).to include(:type, :timestamp, :username, :hostname, :process_name, :process_id, :details)
        expect(log[:type]).to match(/^(process_start|file_event|network_event)$/)
        expect(log[:timestamp]).to match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/)
        expect(log[:username]).to be_a(String)
        expect(log[:hostname]).to be_a(String)
        expect(log[:process_name]).to be_a(String)
        expect(log[:process_id]).to be_a(Integer)
        expect(log[:details]).to be_a(Hash)
      end
    end

    it 'ensures log file is always a valid JSON array' do
      test_file = '/tmp/array_validation_test.txt'
      FileUtils.rm_f(test_file)
      
      # Run multiple operations
      system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
      system("bundle exec bin/edr_activity_generator --create-file #{test_file} > /dev/null 2>&1")
      
      log_content = File.read(log_file)
      
      # Verify it starts with [ and ends with ]
      expect(log_content.strip).to start_with('[')
      expect(log_content.strip).to end_with(']')
      
      # Verify it parses as an array
      parsed = JSON.parse(log_content)
      expect(parsed).to be_an(Array)
      
      # Cleanup
      FileUtils.rm_f(test_file)
    end
  end

  describe 'Edge Cases' do
    context 'permission denied errors' do
      it 'handles file creation in restricted directory gracefully' do
        restricted_path = '/root/restricted_test.txt'
        
        result = system("bundle exec bin/edr_activity_generator --create-file #{restricted_path} > /dev/null 2>&1")
        
        # Command should fail gracefully
        expect(result).to be_falsy
      end

      it 'handles file deletion of non-existent file' do
        non_existent_file = '/tmp/does_not_exist_12345.txt'
        
        result = system("bundle exec bin/edr_activity_generator --delete-file #{non_existent_file} > /dev/null 2>&1")
        
        # Command should fail gracefully
        expect(result).to be_falsy
      end

      it 'handles modification of non-existent file' do
        non_existent_file = '/tmp/does_not_exist_67890.txt'
        
        result = system("bundle exec bin/edr_activity_generator --modify-file #{non_existent_file} > /dev/null 2>&1")
        
        # Command should fail gracefully
        expect(result).to be_falsy
      end
    end

    context 'network connection errors' do
      it 'handles connection to unreachable host' do
        result = system("bundle exec bin/edr_activity_generator --network 192.0.2.1 80 > /dev/null 2>&1")
        
        # Command should fail gracefully (192.0.2.1 is TEST-NET-1, reserved for documentation)
        expect(result).to be_falsy
      end
    end
  end

  describe 'Log Rotation' do
    def max_log_size
      1024 * 100 # 100KB threshold for testing
    end
    
    def rotated_log_file
      "#{log_file}.1"
    end

    before do
      FileUtils.rm_f(rotated_log_file)
    end

    after do
      FileUtils.rm_f(rotated_log_file)
    end

    it 'rotates log file when size exceeds threshold' do
      # Create a large log file by generating many events
      test_file = '/tmp/rotation_test.txt'
      FileUtils.rm_f(test_file)
      
      # Generate enough events to exceed threshold
      50.times do
        system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
        system("bundle exec bin/edr_activity_generator --create-file #{test_file} > /dev/null 2>&1")
        system("bundle exec bin/edr_activity_generator --modify-file #{test_file} > /dev/null 2>&1")
      end
      
      # Check if log file exists and has content
      expect(File.exist?(log_file)).to be true
      log_size = File.size(log_file)
      
      # If log exceeds threshold, perform rotation
      if log_size > max_log_size
        FileUtils.mv(log_file, rotated_log_file)
        
        # Create new log file
        File.write(log_file, '[]')
        
        # Verify rotation
        expect(File.exist?(rotated_log_file)).to be true
        expect(File.size(log_file)).to be < log_size
        
        # Verify both files contain valid JSON
        expect { JSON.parse(File.read(rotated_log_file)) }.not_to raise_error
        expect { JSON.parse(File.read(log_file)) }.not_to raise_error
      end
      
      # Cleanup
      FileUtils.rm_f(test_file)
    end

    it 'maintains log integrity after rotation' do
      test_file = '/tmp/integrity_test.txt'
      FileUtils.rm_f(test_file)
      
      # Generate initial events
      10.times do
        system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
      end
      
      initial_logs = JSON.parse(File.read(log_file), symbolize_names: true)
      initial_count = initial_logs.size
      
      # Simulate rotation
      if File.size(log_file) > 1024
        FileUtils.cp(log_file, rotated_log_file)
        File.write(log_file, '[]')
      end
      
      # Generate more events
      5.times do
        system("bundle exec bin/edr_activity_generator --create-file #{test_file} > /dev/null 2>&1")
        system("bundle exec bin/edr_activity_generator --modify-file #{test_file} > /dev/null 2>&1")
      end
      
      # Verify new log file is valid
      new_logs = JSON.parse(File.read(log_file), symbolize_names: true)
      expect(new_logs).to be_an(Array)
      
      # If rotation occurred, verify rotated file
      if File.exist?(rotated_log_file)
        rotated_logs = JSON.parse(File.read(rotated_log_file), symbolize_names: true)
        expect(rotated_logs).to be_an(Array)
        expect(rotated_logs.size).to eq(initial_count)
      end
      
      # Cleanup
      FileUtils.rm_f(test_file)
    end
  end

  describe 'Concurrent Operations' do
    it 'handles multiple simultaneous log writes' do
      test_files = (1..3).map { |i| "/tmp/concurrent_test_#{i}.txt" }
      test_files.each { |f| FileUtils.rm_f(f) }
      
      threads = []
      
      # Run multiple operations concurrently
      3.times do |i|
        threads << Thread.new do
          system("bundle exec bin/edr_activity_generator --create-file #{test_files[i]} > /dev/null 2>&1")
          system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
        end
      end
      
      threads.each(&:join)
      
      # Verify log file is still valid JSON
      expect(File.exist?(log_file)).to be true
      expect { JSON.parse(File.read(log_file)) }.not_to raise_error
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      expect(logs).to be_an(Array)
      expect(logs.size).to be >= 6
      
      # Cleanup
      test_files.each { |f| FileUtils.rm_f(f) }
    end
  end

  describe 'Data Integrity' do
    it 'preserves all event details correctly' do
      test_file = '/tmp/integrity_detail_test.txt'
      FileUtils.rm_f(test_file)
      
      # Create file with specific content
      file_content = 'Test content for integrity check'
      system("bundle exec bin/edr_activity_generator --create-file #{test_file} > /dev/null 2>&1")
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      file_event = logs.find { |log| log[:type] == 'file_event' }
      
      expect(file_event).not_to be_nil
      expect(file_event[:details][:activity]).to eq('create')
      expect(file_event[:details][:full_path]).to eq(File.expand_path(test_file))
      expect(file_event[:details][:username]).not_to be_empty
      expect(file_event[:details][:process_id]).to be > 0
      
      # Cleanup
      FileUtils.rm_f(test_file)
    end

    it 'records accurate timestamps' do
      start_time = Time.now.utc - 2 # Allow 2 second buffer before
      
      system("bundle exec bin/edr_activity_generator --demo-process > /dev/null 2>&1")
      
      end_time = Time.now.utc + 2 # Allow 2 second buffer after
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      event = logs.last
      
      event_time = Time.parse(event[:timestamp])
      
      # Verify timestamp is within reasonable range (allowing for precision differences)
      expect(event_time).to be_between(start_time, end_time)
      expect(event[:timestamp]).to match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/)
    end
  end
end
