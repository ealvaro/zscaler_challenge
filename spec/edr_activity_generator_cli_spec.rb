require 'spec_helper'
require 'stringio'

RSpec.describe EDRActivityGenerator::CLI do
  let(:cli) { described_class.new }
  let(:log_file) { File.join(Dir.pwd, 'logs', 'activity_log.json') }

  before do
    FileUtils.rm_f(log_file)
    allow($stdout).to receive(:write)
  end

  describe '#run' do
    context 'with --demo-process flag' do
      it 'triggers ProcessActivity' do
        process_activity = instance_double(ProcessActivity)
        allow(ProcessActivity).to receive(:new).and_return(process_activity)
        allow(process_activity).to receive(:run).and_return({
          pid: 12345,
          process_name: 'echo',
          command_line: '/bin/echo Hello from EDR Activity Generator!'
        })

        expect(ProcessActivity).to receive(:new).with('/bin/echo', 'Hello from EDR Activity Generator!')
        expect(process_activity).to receive(:run)

        cli.run(['--demo-process'])
      end
    end

    context 'with --create-file flag' do
      it 'triggers FileActivity.create_file' do
        file_activity = instance_double(FileActivity)
        allow(FileActivity).to receive(:new).and_return(file_activity)
        allow(file_activity).to receive(:create_file)

        expect(FileActivity).to receive(:new)
        expect(file_activity).to receive(:create_file).with('/tmp/test.txt', anything)

        cli.run(['--create-file', '/tmp/test.txt'])
      end

      it 'uses default path when no path provided' do
        file_activity = instance_double(FileActivity)
        allow(FileActivity).to receive(:new).and_return(file_activity)
        allow(file_activity).to receive(:create_file)

        expect(file_activity).to receive(:create_file).with('/tmp/edr_test.txt', anything)

        cli.run(['--create-file'])
      end
    end

    context 'with --modify-file flag' do
      it 'triggers FileActivity.modify_file' do
        file_activity = instance_double(FileActivity)
        allow(FileActivity).to receive(:new).and_return(file_activity)
        allow(file_activity).to receive(:modify_file)

        expect(FileActivity).to receive(:new)
        expect(file_activity).to receive(:modify_file).with('/tmp/test.txt', anything)

        cli.run(['--modify-file', '/tmp/test.txt'])
      end
    end

    context 'with --delete-file flag' do
      it 'triggers FileActivity.delete_file' do
        file_activity = instance_double(FileActivity)
        allow(FileActivity).to receive(:new).and_return(file_activity)
        allow(file_activity).to receive(:delete_file)

        expect(FileActivity).to receive(:new)
        expect(file_activity).to receive(:delete_file).with('/tmp/test.txt')

        cli.run(['--delete-file', '/tmp/test.txt'])
      end
    end

    context 'with --network flag' do
      it 'triggers NetworkActivity.send_tcp' do
        network_activity = instance_double(NetworkActivity)
        allow(NetworkActivity).to receive(:new).and_return(network_activity)
        allow(network_activity).to receive(:send_tcp).and_return({
          bytes_sent: 50,
          source_address: '127.0.0.1',
          source_port: 54321,
          destination_address: '127.0.0.1',
          destination_port: 8080
        })
        allow(TCPServer).to receive(:new).and_raise(Errno::EADDRINUSE)

        expect(NetworkActivity).to receive(:new)
        expect(network_activity).to receive(:send_tcp).with('127.0.0.1', 8080, anything)

        cli.run(['--network', '127.0.0.1', '8080'])
      end

      it 'uses default host and port when not provided' do
        network_activity = instance_double(NetworkActivity)
        allow(NetworkActivity).to receive(:new).and_return(network_activity)
        allow(network_activity).to receive(:send_tcp).and_return({
          bytes_sent: 50,
          source_address: '127.0.0.1',
          source_port: 54321,
          destination_address: '127.0.0.1',
          destination_port: 8080
        })
        allow(TCPServer).to receive(:new).and_raise(Errno::EADDRINUSE)

        expect(network_activity).to receive(:send_tcp).with('127.0.0.1', 8080, anything)

        cli.run(['--network'])
      end
    end

    context 'with --summary flag' do
      it 'displays activity summary' do
        generator = instance_double(EDRActivityGenerator::Generator)
        allow(EDRActivityGenerator::Generator).to receive(:new).and_return(generator)
        allow(generator).to receive(:summary).and_return({
          total_events: 5,
          event_types: { process_start: 2, file_event: 2, network_event: 1 },
          last_event: { type: 'network_event' }
        })

        expect(EDRActivityGenerator::Generator).to receive(:new)
        expect(generator).to receive(:summary)

        cli.run(['--summary'])
      end
    end

    context 'with --help flag' do
      it 'displays usage information and exits' do
        expect { cli.run(['--help']) }.to raise_error(SystemExit)
      end
    end

    context 'with -h flag' do
      it 'displays usage information and exits' do
        expect { cli.run(['-h']) }.to raise_error(SystemExit)
      end
    end

    context 'with no arguments' do
      it 'displays usage information and exits' do
        expect { cli.run([]) }.to raise_error(SystemExit)
      end
    end

    context 'with unknown command' do
      it 'displays error and usage information' do
        expect { cli.run(['--unknown']) }.to raise_error(SystemExit)
      end
    end
  end

  describe 'integration with ActivityLogger' do
    it 'logs events to activity_log.json' do
      # Create a file to test logging
      cli.run(['--create-file', '/tmp/edr_cli_test.txt'])
      
      expect(File.exist?(log_file)).to be true
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      expect(logs).not_to be_empty
      expect(logs.last[:type]).to eq('file_event')
      
      # Clean up
      FileUtils.rm_f('/tmp/edr_cli_test.txt')
    end
  end
end
