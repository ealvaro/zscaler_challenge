require 'spec_helper'
require 'fileutils'
require 'json'

RSpec.describe EDRActivityGenerator::Generator do
  let(:log_file) { File.join(Dir.pwd, 'logs', 'activity_log.json') }
  let(:generator) { described_class.new }

  before do
    # Clean up any existing log file
    FileUtils.rm_f(log_file)
  end

  describe '#log_event' do
    it 'creates the log file if it does not exist' do
      expect(File.exist?(log_file)).to be false
      generator.log_event(type: 'process_start', details: { message: 'test' })
      expect(File.exist?(log_file)).to be true
    end

    it 'logs an event with all required fields' do
      generator.log_event(type: 'process_start', details: { message: 'test' })
      log_content = JSON.parse(File.read(log_file), symbolize_names: true)
      entry = log_content.first

      expect(entry).to include(
        :type, :timestamp, :username, :hostname, :process_name, :process_id, :details
      )
      expect(entry[:type]).to eq('process_start')
      expect(entry[:details]).to include(message: 'test')
    end

    it 'raises an error for invalid event types' do
      expect {
        generator.log_event(type: 'invalid_type', details: {})
      }.to raise_error(ArgumentError)
    end
  end

  describe '#run' do
    it 'generates multiple log entries' do
      expect { generator.run }.to change {
        File.exist?(log_file) ? JSON.parse(File.read(log_file)).count : 0
      }.by(3)
    end
  end

  describe '#summary' do
    before do
      generator.run
    end

    it 'returns a summary of logged events' do
      summary = generator.summary
      expect(summary).to include(:total_events, :event_types, :last_event)
      expect(summary[:total_events]).to be_positive
      expect(summary[:event_types]).to be_a(Hash)
      expect(summary[:last_event]).to be_a(Hash)
    end
  end
end
