# frozen_string_literal: true

class GenerateAllThumbnailsJob < ApplicationJob
  queue_as :default

  def perform
    MediaObject.alive.includes(file_attachment: :blob).find_each do |mo|
      next unless mo.file.attached?
      GenerateThumbnailsJob.perform_later(mo.id)
    end
  end
end
