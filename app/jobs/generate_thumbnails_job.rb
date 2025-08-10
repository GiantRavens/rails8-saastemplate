# frozen_string_literal: true

class GenerateThumbnailsJob < ApplicationJob
  queue_as :default

  # Accepts a MediaObject ID to avoid serializing the whole record
  def perform(media_object_id)
    media = MediaObject.find_by(id: media_object_id)
    return unless media&.file&.attached?

    blob = media.file.blob

    # Images: pre-generate common variants
    if blob.image?
      begin
        # Square micro avatar
        media.file.variant(resize_to_fill: [ 48, 48 ]).processed
        # Grid/card thumbnail
        media.file.variant(resize_to_fill: [ 300, 300 ]).processed
        # Larger preview size (optional)
        media.file.variant(resize_to_limit: [ 800, 800 ]).processed
      rescue => e
        Rails.logger.warn("Thumbnail generation (image) failed for MediaObject ##{media.id}: #{e.class}: #{e.message}")
      end
    end

    # Previewable docs/videos (if previewers are available)
    if blob.previewable?
      begin
        media.file.preview(resize_to_limit: [ 300, 300 ]).processed
      rescue => e
        Rails.logger.info("Preview generation skipped/failed for MediaObject ##{media.id}: #{e.class}: #{e.message}")
      end
    end
  end
end
