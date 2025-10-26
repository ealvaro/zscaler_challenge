require 'spec_helper'
require 'file_activity'
require 'tmpdir'
require 'json'

RSpec.describe FileActivity do
  let(:file_activity) { described_class.new }
  let(:log_file) { File.join(Dir.pwd, 'logs', 'activity_log.json') }
  
  around do |example|
    Dir.mktmpdir do |tmpdir|
      @tmpdir = tmpdir
      example.run
    end
  end

  before do
    # Clean up log file before each test
    FileUtils.rm_f(log_file)
  end

  describe '#create_file' do
    let(:file_path) { File.join(@tmpdir, 'test_file.txt') }
    let(:content) { 'Hello, World!' }

    it 'creates a file with the specified content' do
      expect(File.exist?(file_path)).to be false
      file_activity.create_file(file_path, content)
      expect(File.exist?(file_path)).to be true
      expect(File.read(file_path)).to eq(content)
    end

    it 'creates an empty file when no content is provided' do
      file_activity.create_file(file_path)
      expect(File.exist?(file_path)).to be true
      expect(File.read(file_path)).to eq('')
    end

    it 'logs the file creation event' do
      file_activity.create_file(file_path, content)
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      file_event = logs.last

      expect(file_event[:type]).to eq('file_event')
      expect(file_event[:details][:activity]).to eq('create')
      expect(file_event[:details][:full_path]).to eq(File.expand_path(file_path))
      expect(file_event[:details][:username]).to eq(Etc.getlogin)
      expect(file_event[:details][:process_id]).to eq(Process.pid)
      expect(file_event[:details][:content_size]).to eq(content.bytesize)
    end

    it 'returns the file path' do
      result = file_activity.create_file(file_path, content)
      expect(result).to eq(file_path)
    end

    it 'raises an error if file creation fails' do
      invalid_path = '/invalid/path/file.txt'
      expect {
        file_activity.create_file(invalid_path, content)
      }.to raise_error(/Failed to create file/)
    end
  end

  describe '#modify_file' do
    let(:file_path) { File.join(@tmpdir, 'test_file.txt') }
    let(:original_content) { 'Original content' }
    let(:new_content) { 'Modified content' }

    before do
      File.write(file_path, original_content)
    end

    it 'modifies the file with new content' do
      expect(File.read(file_path)).to eq(original_content)
      file_activity.modify_file(file_path, new_content)
      expect(File.read(file_path)).to eq(new_content)
    end

    it 'logs the file modification event' do
      file_activity.modify_file(file_path, new_content)
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      file_event = logs.last

      expect(file_event[:type]).to eq('file_event')
      expect(file_event[:details][:activity]).to eq('modify')
      expect(file_event[:details][:full_path]).to eq(File.expand_path(file_path))
      expect(file_event[:details][:username]).to eq(Etc.getlogin)
      expect(file_event[:details][:process_id]).to eq(Process.pid)
      expect(file_event[:details][:old_size]).to eq(original_content.bytesize)
      expect(file_event[:details][:new_size]).to eq(new_content.bytesize)
    end

    it 'returns the file path' do
      result = file_activity.modify_file(file_path, new_content)
      expect(result).to eq(file_path)
    end

    it 'raises an error if file does not exist' do
      non_existent_path = File.join(@tmpdir, 'non_existent.txt')
      expect {
        file_activity.modify_file(non_existent_path, new_content)
      }.to raise_error(/File does not exist/)
    end
  end

  describe '#delete_file' do
    let(:file_path) { File.join(@tmpdir, 'test_file.txt') }
    let(:content) { 'Content to delete' }

    before do
      File.write(file_path, content)
    end

    it 'deletes the file' do
      expect(File.exist?(file_path)).to be true
      file_activity.delete_file(file_path)
      expect(File.exist?(file_path)).to be false
    end

    it 'logs the file deletion event' do
      file_activity.delete_file(file_path)
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      file_event = logs.last

      expect(file_event[:type]).to eq('file_event')
      expect(file_event[:details][:activity]).to eq('delete')
      expect(file_event[:details][:full_path]).to eq(File.expand_path(file_path))
      expect(file_event[:details][:username]).to eq(Etc.getlogin)
      expect(file_event[:details][:process_id]).to eq(Process.pid)
      expect(file_event[:details][:file_size]).to eq(content.bytesize)
    end

    it 'returns the file path' do
      result = file_activity.delete_file(file_path)
      expect(result).to eq(file_path)
    end

    it 'raises an error if file does not exist' do
      non_existent_path = File.join(@tmpdir, 'non_existent.txt')
      expect {
        file_activity.delete_file(non_existent_path)
      }.to raise_error(/File does not exist/)
    end
  end

  describe 'log structure' do
    let(:file_path) { File.join(@tmpdir, 'test_file.txt') }

    it 'includes all required fields in the log entry' do
      file_activity.create_file(file_path, 'test')
      
      logs = JSON.parse(File.read(log_file), symbolize_names: true)
      file_event = logs.last

      expect(file_event).to include(:type, :timestamp, :username, :hostname, :process_name, :process_id, :details)
      expect(file_event[:details]).to include(
        :activity, :full_path, :username, :process_name, :process_id, :command_line, :timestamp
      )
    end
  end
end
