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

    # Prefer generated preview image if present
    if media.respond_to?(:preview_image) && media.preview_image.attached?
      url_for(media.preview_image.variant(resize_to_fill: [ size_pixels, size_pixels ]))
    else
      blob = media.file.blob
      if blob.image?
        url_for(media.file.variant(resize_to_fill: [ size_pixels, size_pixels ]))
      elsif blob.previewable?
        url_for(media.file.preview(resize_to_fill: [ size_pixels, size_pixels ]))
      else
        nil
      end
    end
  end

  # Renders a placeholder + lazy image/preview with fade-in using the thumb Stimulus controller.
  # Falls back to only the icon if the blob is not image/previewable.
  # Wrapper expects parent to control sizing (e.g., aspect-square).
  def progressive_media_tag(media, size: 600, classes: "absolute inset-0 w-full h-full object-cover")
    return content_tag(:div, class: "absolute inset-0 flex items-center justify-center text-gray-400") do
      icon(file_type_icon_for(media), library: "fontawesome", type: "custom", variant: "solid", class: "h-10 w-10")
    end unless media&.file&.attached?

    thumb_url = nil
    if media.respond_to?(:preview_image) && media.preview_image.attached?
      thumb_url = url_for(media.preview_image.variant(resize_to_limit: [ size, size ]))
    else
      blob = media.file.blob
      thumb_url = if blob.image?
        url_for(media.file.variant(resize_to_limit: [ size, size ]))
      elsif blob.previewable?
        url_for(media.file.preview(resize_to_limit: [ size, size ]))
      else
        nil
      end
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

  # Returns true when the blob should be shown as a text/code preview on show page
  def text_like?(media)
    return false unless media&.file&.attached?
    ct = media.file.content_type.to_s
    return true if ct.start_with?("text/")

    ext = File.extname(media.filename.to_s).downcase
    %w[
      .md .markdown .rb .py .js .ts .jsx .tsx .json .yml .yaml .xml .html .htm .css .scss .sass .txt .csv .sql .sh .zsh .toml .ini .cfg .conf .log .erb .haml
    ].include?(ext)
  end

  # Reads up to max_bytes of text content from the blob for preview
  def text_preview_for(media, max_bytes: 100_000)
    return nil unless text_like?(media)
    blob = media.file.blob
    content = nil
    begin
      blob.open do |io|
        # Read raw bytes and convert to UTF-8 safely
        raw = io.read(max_bytes)
        content = if raw
          begin
            raw.encode("UTF-8", "binary", invalid: :replace, undef: :replace, replace: "\uFFFD")
          rescue StandardError
            raw.force_encoding("UTF-8").scrub
          end
        end
      end
    rescue => _e
      content = nil
    end
    content&.to_s&.force_encoding("UTF-8")&.scrub
  end

  # Returns HTML highlighted code using Rouge, falling back to plaintext
  def rouge_highlight(text, filename: "")
    return "" if text.blank?
    begin
      require "rouge"
      lexer = Rouge::Lexer.guess({ filename: filename, source: text }) rescue Rouge::Lexers::PlainText
      lexer = lexer.new if lexer.is_a?(Class)
      formatter = Rouge::Formatters::HTMLInline.new(Rouge::Themes::Monokai.new)
      formatter.format(lexer.lex(text))
    rescue LoadError, StandardError
      ERB::Util.html_escape(text)
    end
  end
end
