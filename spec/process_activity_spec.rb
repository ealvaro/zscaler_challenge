require 'spec_helper'
require 'process_activity'

RSpec.describe ProcessActivity do
  let(:executable) { '/bin/echo' }
  let(:args) { ['Hello, World!'] }
  let(:process_activity) { described_class.new(executable, *args) }
  let(:logger) { instance_double(Logger) }
  let(:activity_logger) { instance_double(ActivityLogger) }
  let(:mock_pid) { 12345 }

  before do
    allow(Logger).to receive(:new).and_return(logger)
    allow(logger).to receive(:error)
    allow(logger).to receive(:level=)
    allow(Process).to receive(:spawn).and_return(mock_pid)
    allow(ActivityLogger).to receive(:new).and_return(activity_logger)
    allow(activity_logger).to receive(:log_event)
  end

  describe '#run' do
    it 'spawns the process with the correct command' do
      expect(Process).to receive(:spawn)
        .with("/bin/echo Hello, World!", { out: :close, err: :close })
        .and_return(mock_pid)
      
      process_activity.run
    end

    it 'logs the process start event with correct details' do
      expect(activity_logger).to receive(:log_event).with(
        type: 'process_start',
        details: {
          executable: executable,
          arguments: args,
          process_info: {
            pid: mock_pid,
            process_name: 'echo',
            command_line: "/bin/echo Hello, World!"
          }
        }
      )

      process_activity.run
    end

    it 'returns process info hash' do
      result = process_activity.run
      expect(result).to include(
        pid: mock_pid,
        process_name: 'echo',
        command_line: "/bin/echo Hello, World!"
      )
    end

    context 'when executable does not exist' do
      before do
        allow(Process).to receive(:spawn).and_raise(Errno::ENOENT)
      end

      it 'logs an error and re-raises the exception' do
        expect(logger).to receive(:error).with(/Executable not found/)
        expect { process_activity.run }.to raise_error(Errno::ENOENT)
      end
    end
  end

  describe 'command_line' do
    it 'joins executable and arguments with spaces' do
      activity = described_class.new('/bin/echo', 'arg1', 'arg2 with spaces')
      expect(activity.send(:command_line)).to eq('/bin/echo arg1 arg2 with spaces')
    end
  end
end
