require 'spec_helper'

RSpec.describe YourGemName do
  describe '.hello_world' do
    it 'returns the hello world message' do
      expect(YourGemName.hello_world).to eq('Hello, World!')
    end
  end
end
