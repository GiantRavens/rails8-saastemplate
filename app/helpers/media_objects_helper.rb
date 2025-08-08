# frozen_string_literal: true

module MediaObjectsHelper
  # Returns a FontAwesome icon name for a given blob content type
  def file_type_icon_for(media)
    ct = media&.file&.content_type.to_s
    return "file-image" if ct.start_with?("image/")
    return "file-video" if ct.start_with?("video/")
    return "file-audio" if ct.start_with?("audio/")
    return "file-pdf" if ct == "application/pdf"

    "file"
  end

  # Returns a square thumbnail variant or preview URL for the grid
  # size_pixels: integer side length
  def media_grid_thumb_url(media, size_pixels: 300)
    return nil unless media&.file&.attached?

    blob = media.file.blob
    if blob.image?
      url_for(media.file.variant(resize_to_fill: [size_pixels, size_pixels]))
    elsif blob.previewable?
      url_for(media.file.preview(resize_to_fill: [size_pixels, size_pixels]))
    else
      nil
    end
  end
end
