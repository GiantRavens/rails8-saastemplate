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

  # Renders a placeholder + lazy image/preview with fade-in using the thumb Stimulus controller.
  # Falls back to only the icon if the blob is not image/previewable.
  # Wrapper expects parent to control sizing (e.g., aspect-square).
  def progressive_media_tag(media, size: 600, classes: "absolute inset-0 w-full h-full object-cover")
    return content_tag(:div, class: "absolute inset-0 flex items-center justify-center text-gray-400") do
      icon(file_type_icon_for(media), library: "fontawesome", type: "custom", variant: "solid", class: "h-10 w-10")
    end unless media&.file&.attached?

    blob = media.file.blob
    thumb_url = if blob.image?
      url_for(media.file.variant(resize_to_limit: [size, size]))
    elsif blob.previewable?
      url_for(media.file.preview(resize_to_limit: [size, size]))
    else
      nil
    end

    if thumb_url.present?
      content_tag(:div, data: { controller: "thumb" }, class: "relative w-full h-full") do
        safe_join([
          content_tag(:div, data: { thumb_target: "placeholder" }, class: "absolute inset-0 flex items-center justify-center text-gray-400 transition-opacity duration-200") do
            icon(file_type_icon_for(media), library: "fontawesome", type: "custom", variant: "solid", class: "h-10 w-10")
          end,
          image_tag(thumb_url, alt: (media.title.presence || media.filename), loading: "lazy", decoding: "async", fetchpriority: "low", data: { thumb_target: "img" }, class: "#{classes} transition-opacity duration-200 opacity-0")
        ])
      end
    else
      content_tag(:div, class: "absolute inset-0 flex items-center justify-center text-gray-400") do
        icon(file_type_icon_for(media), library: "fontawesome", type: "custom", variant: "solid", class: "h-10 w-10")
      end
    end
  end
end
