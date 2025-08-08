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

    require "shellwords"

    Dir.mktmpdir("office_preview") do |dir|
      # Download the original to a temp file
      original_path = File.join(dir, media.file.filename.to_s)
      File.open(original_path, "wb") { |f| f.write(media.file.download) }

      # Convert to PDF via LibreOffice (soffice)
      pdf_dir = dir
      soffice = ENV["SOFFICE_BIN"].presence || "soffice"
      convert_cmd = [
        soffice,
        "--headless",
        "--nologo",
        "--nolockcheck",
        "--nofirststartwizard",
        "--convert-to", "pdf",
        "--outdir", pdf_dir,
        original_path
      ]

      system(*convert_cmd)

      # Locate produced PDF (LibreOffice names it with same basename)
      basename = File.basename(original_path, File.extname(original_path))
      pdf_path = File.join(pdf_dir, "#{basename}.pdf")
      return unless File.exist?(pdf_path)

      # Rasterize first page to PNG using ImageMagick
      png_path = File.join(dir, "#{basename}.png")
      # The "[0]" selects the first page
      convert_bin = ENV["CONVERT_BIN"].presence || "convert"
      density = (ENV["OFFICE_PREVIEW_DENSITY"] || 150).to_i
      quality = (ENV["OFFICE_PREVIEW_QUALITY"] || 90).to_i
      raster_cmd = [
        convert_bin,
        "-density", density.to_s,
        "#{pdf_path}[0]",
        "-quality", quality.to_s,
        "-background", "white",
        "-alpha", "remove",
        png_path
      ]
      system(*raster_cmd)

      return unless File.exist?(png_path)

      # Attach to ActiveStorage
      File.open(png_path) do |io|
        media.preview_image.attach(
          io: io,
          filename: "#{basename}.png",
          content_type: "image/png"
        )
      end
    end
  rescue => e
    Rails.logger.error("GenerateOfficePreviewJob failed for MediaObject ##{media_id}: #{e.class}: #{e.message}")
  end
end
