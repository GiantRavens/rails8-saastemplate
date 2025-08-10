# frozen_string_literal: true

class GenerateOfficePreviewJob < ApplicationJob
  queue_as :default

  # Generates a first-page PNG preview for an Office document using LibreOffice and ImageMagick
  # Attaches the result to media.preview_image
  def perform(media_id)
    media = MediaObject.find_by(id: media_id)
    return unless media&.file&.attached?
    return unless media.office_document?
    return if media.preview_image.attached?

    require "open3"

    Dir.mktmpdir("office_preview") do |dir|
      # Download the original to a temp file
      original_path = File.join(dir, media.file.filename.to_s)
      File.open(original_path, "wb") { |f| f.write(media.file.download) }

      # Convert to PDF via LibreOffice (soffice)
      pdf_dir = dir
      soffice = resolve_soffice
      unless soffice
        Rails.logger.error("GenerateOfficePreviewJob: 'soffice' not found. Install LibreOffice or set SOFFICE_BIN")
        return
      end

      convert_cmd = [ soffice, "--headless", "--nologo", "--nolockcheck", "--nofirststartwizard",
                     "--convert-to", "pdf", "--outdir", pdf_dir, original_path ]
      stdout, stderr, status = Open3.capture3(*convert_cmd)
      Rails.logger.info("GenerateOfficePreviewJob soffice stdout: #{stdout}") if stdout.present?
      Rails.logger.warn("GenerateOfficePreviewJob soffice stderr: #{stderr}") if stderr.present?
      unless status.success?
        Rails.logger.error("GenerateOfficePreviewJob: soffice failed with status #{status.exitstatus}")
        return
      end

      # Locate produced PDF (LibreOffice names it with same basename)
      basename = File.basename(original_path, File.extname(original_path))
      pdf_path = File.join(pdf_dir, "#{basename}.pdf")
      unless File.exist?(pdf_path)
        # Fallback: pick the first PDF produced in the outdir
        candidate = Dir[File.join(pdf_dir, "*.pdf")].first
        if candidate
          pdf_path = candidate
        else
          Rails.logger.error("GenerateOfficePreviewJob: PDF not produced by soffice")
          return
        end
      end

      # Attach the produced PDF for show-page inline preview
      begin
        unless media.preview_pdf.attached?
          File.open(pdf_path) do |pdf_io|
            media.preview_pdf.attach(
              io: pdf_io,
              filename: File.basename(pdf_path),
              content_type: "application/pdf"
            )
          end
        end
      rescue => e
        Rails.logger.warn("GenerateOfficePreviewJob: attaching preview_pdf failed: #{e.class}: #{e.message}")
      end

      # Rasterize first page to PNG using ImageMagick
      png_path = File.join(dir, "#{basename}.png")
      # The "[0]" selects the first page
      convert_cmd_parts = resolve_convert
      unless convert_cmd_parts
        Rails.logger.error("GenerateOfficePreviewJob: ImageMagick 'convert' (or 'magick') not found. Install ImageMagick")
        return
      end
      density = (ENV["OFFICE_PREVIEW_DENSITY"] || 150).to_i
      quality = (ENV["OFFICE_PREVIEW_QUALITY"] || 90).to_i
      raster_cmd = [ *convert_cmd_parts, "-density", density.to_s, "#{pdf_path}[0]", "-quality", quality.to_s,
                    "-background", "white", "-alpha", "remove", png_path ]
      stdout, stderr, status = Open3.capture3(*raster_cmd)
      Rails.logger.info("GenerateOfficePreviewJob convert stdout: #{stdout}") if stdout.present?
      Rails.logger.warn("GenerateOfficePreviewJob convert stderr: #{stderr}") if stderr.present?
      unless status.success? && File.exist?(png_path)
        Rails.logger.error("GenerateOfficePreviewJob: convert failed with status #{status.exitstatus}")
        return
      end

      # Attach to ActiveStorage
      File.open(png_path) do |io|
        media.preview_image.attach(
          io: io,
          filename: "#{basename}.png",
          content_type: "image/png"
        )
      end

      # Broadcast UI updates so the grid card and show preview refresh live
      begin
        card_target = ActionView::RecordIdentifier.dom_id(media)
        preview_target = ActionView::RecordIdentifier.dom_id(media, :preview)
        Turbo::StreamsChannel.broadcast_replace_to(
          "media_objects",
          target: card_target,
          partial: "media_objects/card",
          locals: { media: media }
        )
        Turbo::StreamsChannel.broadcast_replace_to(
          "media_objects",
          target: preview_target,
          partial: "media_objects/preview_block",
          locals: { media_object: media, prev_media: nil, next_media: nil }
        )
      rescue => e
        Rails.logger.warn("GenerateOfficePreviewJob: turbo broadcast failed: #{e.class}: #{e.message}")
      end
    end
  rescue => e
    Rails.logger.error("GenerateOfficePreviewJob failed for MediaObject ##{media_id}: #{e.class}: #{e.message}")
  end

  private

  def resolve_soffice
    return ENV["SOFFICE_BIN"].presence if ENV["SOFFICE_BIN"].present?
    # Prefer PATH
    path_bin = `which soffice`.to_s.strip
    return path_bin if path_bin.present? && File.executable?(path_bin)
    # macOS default cask path
    mac_bin = "/Applications/LibreOffice.app/Contents/MacOS/soffice"
    return mac_bin if File.executable?(mac_bin)
    nil
  end

  def resolve_convert
    if ENV["CONVERT_BIN"].present?
      bin = ENV["CONVERT_BIN"].to_s
      return [ bin ]
    end
    convert_bin = `which convert`.to_s.strip
    return [ convert_bin ] if convert_bin.present? && File.executable?(convert_bin)
    # ImageMagick 7 often exposes the 'magick' wrapper
    magick_bin = `which magick`.to_s.strip
    return [ magick_bin, "convert" ] if magick_bin.present? && File.executable?(magick_bin)
    nil
  end
end
