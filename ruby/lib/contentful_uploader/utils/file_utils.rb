# frozen_string_literal: true

require "mime/types"
require "pathname"

module ContentfulUploader
  module Utils
    # File utility functions
    class FileUtils
      def self.discover_files(directory, patterns = nil)
        files = []
        directory_path = Pathname.new(directory)

        return files unless directory_path.exist? && directory_path.directory?

        directory_path.find do |file_path|
          next unless file_path.file?

          relative_path = file_path.relative_path_from(directory_path)

          # Apply pattern filtering if provided
          if patterns && !patterns.any? { |pattern| relative_path.to_s.include?(pattern) || file_path.basename.to_s.include?(pattern) }
            next
          end

          mime_type = MIME::Types.type_for(file_path.to_s).first&.content_type || "application/octet-stream"

          files << FileInfo.new(
            path: file_path.to_s,
            name: file_path.basename.to_s,
            size: file_path.size,
            mime_type: mime_type,
            relative_path: relative_path.to_s
          )
        end

        files
      end

      def self.validate_file(file_path)
        path = Pathname.new(file_path)
        path.exist? && path.file? && path.size > 0
      rescue StandardError
        false
      end

      def self.get_file_extension(file_path)
        Pathname.new(file_path).extname.downcase
      end

      def self.image_file?(file_path)
        image_extensions = %w[.jpg .jpeg .png .gif .webp .svg .bmp .tiff]
        image_extensions.include?(get_file_extension(file_path))
      end

      def self.video_file?(file_path)
        video_extensions = %w[.mp4 .avi .mov .wmv .flv .webm .mkv]
        video_extensions.include?(get_file_extension(file_path))
      end

      def self.audio_file?(file_path)
        audio_extensions = %w[.mp3 .wav .flac .aac .ogg .m4a]
        audio_extensions.include?(get_file_extension(file_path))
      end
    end
  end
end