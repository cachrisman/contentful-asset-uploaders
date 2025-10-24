# frozen_string_literal: true

require "spec_helper"
require "pathname"

RSpec.describe ContentfulUploader::Uploader do
  let(:options) do
    ContentfulUploader::UploadOptions.new(
      space_id: "test-space",
      environment_id: "master",
      access_token: "test-token",
      directory: "/test/dir",
      concurrency: 2,
      dry_run: false,
      verbose: false,
      json_output: false,
      publish: true
    )
  end

  let(:uploader) { described_class.new(options) }

  let(:mock_files) do
    [
      ContentfulUploader::FileInfo.new(
        path: "/test/dir/file1.jpg",
        name: "file1.jpg",
        size: 1024,
        mime_type: "image/jpeg",
        relative_path: "file1.jpg"
      ),
      ContentfulUploader::FileInfo.new(
        path: "/test/dir/file2.png",
        name: "file2.png",
        size: 2048,
        mime_type: "image/png",
        relative_path: "file2.png"
      )
    ]
  end

  describe "#upload" do
    context "when files are found" do
      before do
        allow(uploader).to receive(:discover_files).and_return(mock_files)
        allow(uploader).to receive(:upload_file).and_return(
          ContentfulUploader::UploadResult.new(
            success: true,
            asset_id: "asset-123",
            file: "/test/dir/file1.jpg",
            size: 1024,
            status: :success
          )
        )
      end

      it "uploads files successfully" do
        stats = uploader.upload

        expect(stats.total).to eq(2)
        expect(stats.successful).to eq(2)
        expect(stats.failed).to eq(0)
        expect(stats.duration).to be > 0
      end
    end

    context "when in dry run mode" do
      let(:dry_run_options) { options.dup.tap { |o| o.dry_run = true } }
      let(:dry_run_uploader) { described_class.new(dry_run_options) }

      before do
        allow(dry_run_uploader).to receive(:discover_files).and_return(mock_files)
      end

      it "skips actual upload" do
        stats = dry_run_uploader.upload

        expect(stats.total).to eq(2)
        expect(stats.successful).to eq(0)
        expect(stats.failed).to eq(0)
        expect(stats.skipped).to eq(2)
      end
    end

    context "when no files are found" do
      before do
        allow(uploader).to receive(:discover_files).and_return([])
      end

      it "returns empty stats" do
        stats = uploader.upload

        expect(stats.total).to eq(0)
        expect(stats.successful).to eq(0)
        expect(stats.failed).to eq(0)
        expect(stats.skipped).to eq(0)
      end
    end
  end

  describe "#discover_files" do
    context "when directory is specified" do
      it "discovers files from directory" do
        allow(ContentfulUploader::Utils::FileUtils).to receive(:discover_files)
          .with("/test/dir")
          .and_return(mock_files)

        files = uploader.send(:discover_files)

        expect(files).to eq(mock_files)
      end
    end

    context "when files are specified" do
      let(:file_options) do
        ContentfulUploader::UploadOptions.new(
          space_id: "test-space",
          access_token: "test-token",
          files: ["/test/file1.jpg", "/test/file2.png"]
        )
      end
      let(:file_uploader) { described_class.new(file_options) }

      before do
        allow(ContentfulUploader::Utils::FileUtils).to receive(:validate_file).and_return(true)
        allow(Pathname).to receive(:new).and_return(double(basename: double(to_s: "file1.jpg"), size: 1024))
        allow(MIME::Types).to receive(:type_for).and_return([double(content_type: "image/jpeg")])
      end

      it "discovers files from file list" do
        files = file_uploader.send(:discover_files)

        expect(files.length).to eq(2)
        expect(files.first.name).to eq("file1.jpg")
      end
    end
  end

  describe "#calculate_stats" do
    let(:results) do
      [
        ContentfulUploader::UploadResult.new(success: true, file: "file1.jpg", size: 1024, status: :success),
        ContentfulUploader::UploadResult.new(success: true, file: "file2.jpg", size: 2048, status: :success),
        ContentfulUploader::UploadResult.new(success: false, file: "file3.jpg", size: 512, status: :failed)
      ]
    end

    it "calculates correct statistics" do
      stats = uploader.send(:calculate_stats, results, 1.5)

      expect(stats.total).to eq(3)
      expect(stats.successful).to eq(2)
      expect(stats.failed).to eq(1)
      expect(stats.skipped).to eq(0)
      expect(stats.duration).to eq(1.5)
    end
  end
end