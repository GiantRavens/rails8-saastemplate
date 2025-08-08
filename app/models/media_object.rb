class MediaObject < ApplicationRecord
  belongs_to :user

  # Attachment
  has_one_attached :file

  # Soft delete
  default_scope { where(deleted_at: nil) }
  scope :alive, -> { where(deleted_at: nil) }

  # Basic validations
  validates :user, presence: true

  # Extract metadata after attach/create or when file changes
  after_commit :extract_and_store_metadata, on: %i[create update]
  after_commit :enqueue_thumbnail_generation, on: %i[create]

  def image?
    file.content_type.to_s.start_with?("image/")
  end

  private

  def extract_and_store_metadata
    return unless file.attached?

    # Populate basic blob-derived metadata
    attrs = {
      filename: file.filename.to_s,
      filesize: file.blob.byte_size,
      filetype: file.blob.content_type
    }

    begin
      file.blob.open do |tempfile|
        # Image dimensions via MiniMagick
        if file.blob.content_type.to_s.start_with?("image/")
          begin
            image = MiniMagick::Image.open(tempfile.path)
            attrs[:width] = image.width
            attrs[:height] = image.height
          rescue => e
            Rails.logger.warn("MiniMagick extract failed: #{e.class}: #{e.message}")
          end
        end

        # EXIF metadata via MiniExiftool (best-effort)
        begin
          exif = MiniExiftool.new(tempfile.path)
          attrs[:creation_date] ||= exif.createdate || exif.datetimeoriginal || exif.date_time_original
          attrs[:title] = self.title.presence || exif.title
          attrs[:description] = self.description.presence || exif.description
        rescue => e
          Rails.logger.info("MiniExiftool not available or no EXIF: #{e.class}: #{e.message}")
        end
      end
    rescue => e
      Rails.logger.warn("Blob open failed: #{e.class}: #{e.message}")
    end

    # Save without triggering recursive callbacks
    update_columns(attrs.compact) if attrs.compact.present?
  end

  def enqueue_thumbnail_generation
    return unless file.attached?
    GenerateThumbnailsJob.perform_later(id)
  end
end
