# Configure Bullet to detect N+1 queries and unused eager loading in development and test
if Rails.env.development? || Rails.env.test?
  begin
    require "bullet"
  rescue RuntimeError, LoadError => e
    Rails.logger.warn("Bullet disabled: #{e.class}: #{e.message}") if defined?(Rails)
  end
end

if defined?(Bullet) && (Rails.env.development? || Rails.env.test?) && Bullet.respond_to?(:enable=)
  begin
    Bullet.enable        = true
    Bullet.alert         = true        # browser popups
    Bullet.bullet_logger = true        # log/bullet.log
    Bullet.rails_logger  = true        # log to Rails.logger
    Bullet.add_footer    = true

    # Optional: raise for N+1 in CI or strict sessions
    Bullet.raise = false

    # Ignore some notifications if needed
    # False positive: when loading image thumbnails with ActiveStorage variants, we eager load
    # attachment+blob to avoid N+1. Bullet sometimes flags Attachment=>[:blob] as unused even
    # though variant processing touches the blob. Safelist this association.
    if Bullet.respond_to?(:add_safelist)
      Bullet.add_safelist type: :unused_eager_loading, class_name: 'ActiveStorage::Attachment', association: :blob
      # False positives: when rendering grids with mixed content, some blobs won't need
      # variant/previews. Rails may eager load these associations for efficiency, which
      # Bullet can flag as unused on a subset of records.
      Bullet.add_safelist type: :unused_eager_loading, class_name: 'ActiveStorage::Blob', association: :variant_records
      Bullet.add_safelist type: :unused_eager_loading, class_name: 'ActiveStorage::Blob', association: :preview_image_attachment
      Bullet.add_safelist type: :unused_eager_loading, class_name: 'ActiveStorage::VariantRecord', association: :image_attachment
      Bullet.add_safelist type: :unused_eager_loading, class_name: 'MediaObject', association: :preview_image_attachment
    else
      Bullet.add_whitelist type: :unused_eager_loading, class_name: 'ActiveStorage::Attachment', association: :blob
      Bullet.add_whitelist type: :unused_eager_loading, class_name: 'ActiveStorage::Blob', association: :variant_records
      Bullet.add_whitelist type: :unused_eager_loading, class_name: 'ActiveStorage::Blob', association: :preview_image_attachment
      Bullet.add_whitelist type: :unused_eager_loading, class_name: 'ActiveStorage::VariantRecord', association: :image_attachment
      Bullet.add_whitelist type: :unused_eager_loading, class_name: 'MediaObject', association: :preview_image_attachment
    end
  rescue => e
    Rails.logger.warn("Bullet disabled: #{e.class}: #{e.message}") if defined?(Rails)
  end
end
