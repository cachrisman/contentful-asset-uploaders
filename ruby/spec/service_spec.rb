# frozen_string_literal: true

require 'spec_helper'
require 'fileutils'

RSpec.describe Contentful::Uploader::Service do
  let(:config) do
    described_class::Config.new(
      space: 'space',
      env: 'env',
      token: 'token',
      dir: dir,
      files: [],
      concurrency: 1,
      dry_run: true,
      verbose: false,
      json: false,
      retries: 1
    )
  end

  let(:dir) { Dir.mktmpdir }

  after do
    FileUtils.remove_entry(dir) if Dir.exist?(dir)
  end

  it 'performs dry run without uploading' do
    File.write(File.join(dir, 'file.txt'), 'data')
    FileUtils.mkdir_p(File.join(dir, '.hidden'))
    File.write(File.join(dir, '.hidden', 'secret.txt'), 'secret')
    service = described_class.new(config)
    summary = service.run
    expect(summary.total).to eq(1)
    expect(summary.failed).to eq(0)
  end

  it 'raises when no files provided' do
    allow(Dir).to receive(:glob).and_return([])
    service = described_class.new(config)
    expect { service.run }.to raise_error(described_class::ConfigurationError)
  end
end
