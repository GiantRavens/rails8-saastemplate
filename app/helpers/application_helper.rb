module ApplicationHelper
  def app_name
    "Rails 8 SaaS Template"
  end

  # Avatar preview tag for profile pages, reusing user_avatar pipeline
  def avatar_preview(user, size: 64, html_options: {})
    user_avatar(user, size: size, html_options: html_options)
  end

  # Cached, versioned thumbnail for a MediaObject's file, suitable for avatar selection
  def media_object_avatar_thumbnail(media, size: 48, html_options: {})
    return "".html_safe unless media&.respond_to?(:file) && media.file&.attached?
    variant = media.file.variant(resize_to_fill: [size, size]).processed
    blob = media.file.blob
    blob_key = blob&.key
    attachment = media.file.attachment
    stamp = [attachment&.id, attachment&.created_at&.to_i, blob&.created_at&.to_i].compact.join("-")

    base_classes = ["w-#{(size/4).round*1}", "h-#{(size/4).round*1}", "rounded-full", "object-cover"] # keep defaults; can be overridden via html_options
    options = {
      alt: media.respond_to?(:title) ? (media.title.presence || "Media") : "Media",
      class: base_classes.join(" "),
      width: size,
      height: size
    }.merge(html_options)

    cache_key = ["media_thumb", media.id, size, blob_key, stamp]
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      src = url_for(variant)
      ver = [blob&.id, stamp].compact.join("-")
      versioned_src = blob_key.present? ? (src.include?("?") ? "#{src}&v=#{ver}" : "#{src}?v=#{ver}") : src
      image_tag(versioned_src, options)
    end
  end

  # Returns the versioned avatar URL used in the navbar to allow preloading
  def navbar_avatar_url(user, size = 32)
    return nil unless user && user.respond_to?(:avatar) && user.avatar&.attached?
    variant = user.avatar.variant(resize_to_fill: [size, size])
    blob = user.avatar.blob
    blob_key = blob&.key
    attachment = user.avatar.attachment
    stamp = [attachment&.id, attachment&.created_at&.to_i, blob&.created_at&.to_i].compact.join("-")
    src = url_for(variant)
    return src unless blob_key.present?
    ver = [blob&.id, stamp].compact.join("-")
    src.include?("?") ? "#{src}&v=#{ver}" : "#{src}?v=#{ver}"
  end

  def default_meta_tags
    {
      title: content_for?(:title) ? "#{app_name} | #{content_for(:title)}" : META_TITLE,
      description: content_for?(:description) ? content_for(:description) : META_DESCRIPTION,
      image: content_for?(:image) ? content_for(:image) : META_IMAGE,
      url: request.original_url,
      type: "website",
      site_name: app_name
    }
  end

  # Render a user avatar with role-based ring color. Falls back to initial if no avatar.
  # Ring colors:
  # - App admin: red ring
  # - Org admin: amber ring
  # - Regular: subtle gray ring
  def user_avatar(user, size: 32, html_options: {})
    return "".html_safe if user.nil?

    ring_class = if user.respond_to?(:is_appadmin?) && user.is_appadmin?
      "ring-2 ring-red-500"
    elsif user.respond_to?(:is_orgadmin?) && user.is_orgadmin?
      "ring-2 ring-amber-500"
    else
      "ring ring-gray-300"
    end

    base_classes = [
      "inline-flex items-center justify-center rounded-full overflow-hidden",
      ring_class
    ]

    style = "width: #{size}px; height: #{size}px;"

    if user.respond_to?(:avatar) && user.avatar&.attached?
      # Use a square cropped variant and ensure it's processed once
      variant = user.avatar.variant(resize_to_fill: [size, size]).processed
      options = {
        alt: user.respond_to?(:full_name) ? (user.full_name.presence || user.email) : user.email,
        class: (base_classes + ["object-cover bg-white"]).join(" "),
        style: style,
        width: size,
        height: size,
        fetchpriority: "high"
      }.merge(html_options)

      # Cache the rendered tag by blob key and size; invalidates automatically when avatar changes
      blob = user.avatar.blob
      blob_key = blob&.key
      attachment = user.avatar.attachment
      # Attachment typically has created_at; blob has created_at. Use these for a stable stamp
      stamp = [attachment&.id, attachment&.created_at&.to_i, blob&.created_at&.to_i].compact.join("-")
      cache_key = ["user_avatar_tag", user.id, size, blob_key, stamp]
      Rails.cache.fetch(cache_key, expires_in: 12.hours) do
        # Force browser refresh when avatar blob changes by adding a version param
        src = url_for(variant)
        ver = [blob&.id, stamp].compact.join("-")
        versioned_src = blob_key.present? ? (src.include?("?") ? "#{src}&v=#{ver}" : "#{src}?v=#{ver}") : src
        image_tag(versioned_src, options)
      end
    else
      initial_source = user.respond_to?(:nickname) && user.nickname.present? ? user.nickname : (user.respond_to?(:firstname) && user.firstname.present? ? user.firstname : user.email.to_s)
      initial = initial_source.to_s[0].to_s.upcase.presence || "?"
      content_tag(:span, initial, { class: (base_classes + ["bg-gray-200 text-gray-700 font-medium"]).join(" "), style: style }.merge(html_options))
    end
  end
end
