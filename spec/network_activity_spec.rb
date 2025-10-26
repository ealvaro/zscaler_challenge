require 'spec_helper'
require 'network_activity'
require 'socket'
require 'json'

RSpec.describe NetworkActivity do
  let(:network_activity) { described_class.new }
  let(:log_file) { File.join(Dir.pwd, 'logs', 'activity_log.json') }
  let(:test_payload) { 'Hello from NetworkActivity!' }
  
  before do
    # Clean up log file before each test
    FileUtils.rm_f(log_file)
  end

  describe '#send_tcp' do
    let(:server_port) { 9999 }
    let(:server_host) { 'localhost' }
    
    context 'with successful connection' do
      let!(:server_thread) do
        Thread.new do
          server = TCPServer.new(server_host, server_port)
          Thread.current[:server] = server
          client = server.accept
          received_data = client.read
          Thread.current[:received_data] = received_data
          client.close
          server.close
        end
      end

      after do
        server_thread[:server]&.close rescue nil
        server_thread.kill
        server_thread.join
      end

    it 'sends data over TCP socket' do
      sleep 0.1 # Give server time to start
      
      result = network_activity.send_tcp(server_host, server_port, test_payload)
      
      server_thread.join(2)
      expect(server_thread[:received_data]).to eq(test_payload)
      expect(result[:bytes_sent]).to eq(test_payload.bytesize)
    end

    it 'returns connection details' do
      sleep 0.1
      
      result = network_activity.send_tcp(server_host, server_port, test_payload)
      
      expect(result).to include(
        :bytes_sent,
        :source_address,
        :source_port,
        :destination_address,
        :destination_port
      )
      expect(result[:destination_address]).to match(/127\.0\.0\.1|::1/)
      expect(result[:destination_port]).to eq(server_port)
    end

    it 'logs the network event with all required fields' do
      sleep 0.1
      
      network_activity.send_tcp(server_host, server_port, test_payload)
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      network_event = logs.last

      expect(network_event[:type]).to eq('network_event')
      expect(network_event[:details]).to include(
        :source_address,
        :source_port,
        :destination_address,
        :destination_port,
        :bytes_sent,
        :protocol,
        :username,
        :process_name,
        :process_id,
        :command_line,
        :timestamp
      )
      expect(network_event[:details][:protocol]).to eq('TCP')
      expect(network_event[:details][:bytes_sent]).to eq(test_payload.bytesize)
      expect(network_event[:details][:username]).to eq(Etc.getlogin)
      expect(network_event[:details][:process_id]).to eq(Process.pid)
    end

    it 'includes payload preview in log' do
      sleep 0.1
      
      network_activity.send_tcp(server_host, server_port, test_payload)
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      network_event = logs.last

      expect(network_event[:details][:payload_preview]).to eq(test_payload)
    end

    it 'truncates long payloads in preview' do
      sleep 0.1
      long_payload = 'A' * 100
      
      network_activity.send_tcp(server_host, server_port, long_payload)
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      network_event = logs.last

      expect(network_event[:details][:payload_preview].length).to eq(51)
    end
    end

    context 'when connection fails' do
      it 'raises an error for connection refused' do
        expect {
          network_activity.send_tcp('localhost', 19999, test_payload)
        }.to raise_error(/Connection refused/)
      end

      it 'raises an error for invalid host' do
        expect {
          network_activity.send_tcp('invalid.host.that.does.not.exist', 80, test_payload)
        }.to raise_error(/Socket error/)
      end
    end
  end

  describe 'log structure' do
    let(:server_port) { 9998 }
    let(:server_host) { 'localhost' }
    let!(:server_thread) do
      Thread.new do
        server = TCPServer.new(server_host, server_port)
        Thread.current[:server] = server
        client = server.accept
        client.read
        client.close
        server.close
      end
    end

    after do
      server_thread[:server]&.close rescue nil
      server_thread.kill
      server_thread.join
    end

    it 'includes all required fields in the log entry' do
      sleep 0.1
      
      network_activity.send_tcp(server_host, server_port, test_payload)
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      network_event = logs.last

      expect(network_event).to include(:type, :timestamp, :username, :hostname, :process_name, :process_id, :details)
      expect(network_event[:details]).to include(
        :source_address, :source_port, :destination_address, :destination_port,
        :bytes_sent, :protocol, :username, :process_name, :process_id, :command_line, :timestamp
      )
    end
  end
end
