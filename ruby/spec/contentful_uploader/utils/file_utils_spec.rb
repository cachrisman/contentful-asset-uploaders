# frozen_string_literal: true

require "spec_helper"
require "tmpdir"

RSpec.describe ContentfulUploader::Utils::FileUtils do
  describe ".discover_files" do
    let(:temp_dir) { Dir.mktmpdir }

    after do
      FileUtils.rm_rf(temp_dir)
    end

    it "discovers files in directory" do
      # Create test files
      File.write(File.join(temp_dir, "file1.jpg"), "fake image data")
      File.write(File.join(temp_dir, "file2.png"), "fake image data")
      Dir.mkdir(File.join(temp_dir, "subdir"))
      File.write(File.join(temp_dir, "subdir", "file3.txt"), "fake text data")

      files = described_class.discover_files(temp_dir)

      expect(files.length).to eq(3)
      file_names = files.map(&:name)
      expect(file_names).to include("file1.jpg", "file2.png", "file3.txt")
    end

    it "filters files by patterns" do
      # Create test files
      File.write(File.join(temp_dir, "file1.jpg"), "fake image data")
      File.write(File.join(temp_dir, "file2.png"), "fake image data")
      File.write(File.join(temp_dir, "file3.txt"), "fake text data")

      files = described_class.discover_files(temp_dir, ["*.jpg", "*.png"])

      expect(files.length).to eq(2)
      file_names = files.map(&:name)
      expect(file_names).to include("file1.jpg", "file2.png")
      expect(file_names).not_to include("file3.txt")
    end
  end

  describe ".validate_file" do
    let(:temp_file) { Tempfile.new("test") }

    after do
      temp_file.close
      temp_file.unlink
    end

    it "returns true for valid file" do
      temp_file.write("test content")
      temp_file.flush

      expect(described_class.validate_file(temp_file.path)).to be true
    end

    it "returns false for non-existent file" do
      expect(described_class.validate_file("/nonexistent/file.txt")).to be false
    end
  end

  describe ".get_file_extension" do
    it "returns lowercase extension" do
      expect(described_class.get_file_extension("test.jpg")).to eq(".jpg")
      expect(described_class.get_file_extension("test.PNG")).to eq(".png")
      expect(described_class.get_file_extension("test")).to eq("")
      expect(described_class.get_file_extension("test.tar.gz")).to eq(".gz")
    end
  end

  describe ".image_file?" do
    it "identifies image files" do
      expect(described_class.image_file?("test.jpg")).to be true
      expect(described_class.image_file?("test.jpeg")).to be true
      expect(described_class.image_file?("test.png")).to be true
      expect(described_class.image_file?("test.gif")).to be true
      expect(described_class.image_file?("test.webp")).to be true
      expect(described_class.image_file?("test.svg")).to be true
      expect(described_class.image_file?("test.txt")).to be false
      expect(described_class.image_file?("test.mp4")).to be false
    end
  end

  describe ".video_file?" do
    it "identifies video files" do
      expect(described_class.video_file?("test.mp4")).to be true
      expect(described_class.video_file?("test.avi")).to be true
      expect(described_class.video_file?("test.mov")).to be true
      expect(described_class.video_file?("test.wmv")).to be true
      expect(described_class.video_file?("test.flv")).to be true
      expect(described_class.video_file?("test.webm")).to be true
      expect(described_class.video_file?("test.mkv")).to be true
      expect(described_class.video_file?("test.txt")).to be false
      expect(described_class.video_file?("test.jpg")).to be false
    end
  end

  describe ".audio_file?" do
    it "identifies audio files" do
      expect(described_class.audio_file?("test.mp3")).to be true
      expect(described_class.audio_file?("test.wav")).to be true
      expect(described_class.audio_file?("test.flac")).to be true
      expect(described_class.audio_file?("test.aac")).to be true
      expect(described_class.audio_file?("test.ogg")).to be true
      expect(described_class.audio_file?("test.m4a")).to be true
      expect(described_class.audio_file?("test.txt")).to be false
      expect(described_class.audio_file?("test.jpg")).to be false
    end
  end
end