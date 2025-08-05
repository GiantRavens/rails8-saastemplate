module ApplicationHelper
  def app_name
    "Rails 8 SaaS Template"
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
end
