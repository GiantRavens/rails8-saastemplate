# frozen_string_literal: true

namespace :thumbnails do
  desc "Rebuild thumbnails for all MediaObjects"
  task rebuild_all: :environment do
    count = 0
    MediaObject.alive.includes(file_attachment: :blob).find_each do |mo|
      next unless mo.file.attached?
      GenerateThumbnailsJob.perform_later(mo.id)
      count += 1
    end
    puts "Enqueued thumbnail generation for #{count} media object(s)"
  end
end
