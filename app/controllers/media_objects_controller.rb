class MediaObjectsController < ApplicationController
  before_action :authenticate_user!

  def index
    authorize MediaObject
    @pagy, @media_objects = pagy(
      policy_scope(MediaObject)
        .includes(file_attachment: :blob)
        .with_attached_preview_image
        .order("media_objects.created_at DESC"),
      items: 24
    )
  end

  def library
    authorize MediaObject, :index?
    @pagy, @media_objects = pagy(
      policy_scope(MediaObject)
        .includes(file_attachment: :blob)
        .with_attached_preview_image
        .order("media_objects.created_at DESC"),
      items: 24
    )
    render partial: "media_objects/library", locals: { pagy: @pagy, media_objects: @media_objects }, layout: false
  end

  def rebuild_thumbnails
    authorize MediaObject, :rebuild_thumbnails?
    GenerateAllThumbnailsJob.perform_later
    redirect_to media_objects_path, notice: "Rebuilding thumbnails for all media (enqueued)."
  end

  def create
    authorize MediaObject
    created = []
    errors = []

    # Collect files from either direct upload signed IDs or standard file params
    signed_ids = Array(params[:signed_ids] || params[:signed_id]).compact_blank
    uploaded_files = Array(params[:files] || params[:file]).compact_blank

    attachments = []
    signed_ids.each do |sid|
      begin
        attachments << ActiveStorage::Blob.find_signed(sid)
      rescue ActiveSupport::MessageVerifier::InvalidSignature
        errors << "Invalid upload token"
      end
    end
    attachments.concat(uploaded_files)

    if attachments.blank?
      redirect_to media_objects_path, alert: "No files provided" and return
    end

    attachments.each do |attachable|
      mo = current_user.media_objects.build
      mo.title = params[:title] if params[:title].present?
      mo.description = params[:description] if params[:description].present?
      mo.is_private = params[:is_private].to_s == "true" if params.key?(:is_private)

      mo.file.attach(attachable)
      if mo.file.attached? && mo.save
        created << mo
      else
        errors << (mo.errors.full_messages.presence || [ "Upload failed" ]).join(", ")
      end
    end

    notice = created.any? ? "Uploaded #{created.size} file(s)" : nil
    alert = errors.any? ? errors.uniq.join(". ") : nil

    @created_media = created

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to media_objects_path, notice:, alert: }
      format.json { render json: { created: created.map(&:id), errors: errors.uniq }, status: (errors.any? ? :multi_status : :created) }
    end
  end

  def show
    @media_object = policy_scope(MediaObject).includes(file_attachment: :blob).find(params[:id])
    authorize @media_object
    scope = policy_scope(MediaObject)
    # Index uses created_at desc; define prev (newer) and next (older) relative to current
    @prev_media = scope.where("media_objects.created_at > ?", @media_object.created_at).order("media_objects.created_at ASC").first
    @next_media = scope.where("media_objects.created_at < ?", @media_object.created_at).order("media_objects.created_at DESC").first
  end

  def card
    media = policy_scope(MediaObject).includes(file_attachment: :blob).find(params[:id])
    authorize media, :show?
    # Return a matching <turbo-frame> wrapper so Turbo can replace the requesting frame.
    frame_id = ActionView::RecordIdentifier.dom_id(media, :frame)
    html = view_context.turbo_frame_tag(frame_id) do
      view_context.render(partial: "media_objects/card", locals: { media: media, index: nil })
    end
    render html: html
  end

  def destroy
    @media_object = policy_scope(MediaObject).find(params[:id])
    authorize @media_object
    @media_object.update!(deleted_at: Time.current)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to media_objects_path, notice: "Deleted" }
    end
  end

  def use_as_avatar
    @media_object = policy_scope(MediaObject).includes(file_attachment: :blob).find(params[:id])
    authorize @media_object, :use_as_avatar?

    if @media_object.file.attached?
      current_user.avatar.attach(@media_object.file.blob)
      redirect_to edit_user_registration_path, notice: "Avatar updated"
    else
      redirect_to edit_user_registration_path, alert: "No file attached"
    end
  end
end
