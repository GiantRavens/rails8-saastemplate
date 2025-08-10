# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  include Pundit::Authorization
  before_action :configure_account_update_params, only: [ :update ]

  # GET /resource/edit
  def edit
    load_media_images
    super
  end

  # POST /resource
  def create
    build_resource(sign_up_params)

    resource.save
    yield resource if block_given?
    if resource.persisted?
      if resource.active_for_authentication?
        set_flash_message! :notice, :signed_up
        sign_up(resource_name, resource)
        respond_with resource, location: after_sign_up_path_for(resource)
      else
        set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
        expire_data_after_sign_in!
        respond_with resource, location: after_inactive_sign_up_path_for(resource)
      end
    else
      clean_up_passwords resource
      set_minimum_password_length
      flash.now[:alert] = resource.errors.full_messages.to_sentence
      resource.errors.clear
      render :new, status: :unprocessable_content
    end
  end

  # PUT /resource
  def update
    self.resource = resource_class.to_adapter.get!(send(:"current_#{resource_name}").to_key)

    prev_unconfirmed_email = resource.unconfirmed_email if resource.respond_to?(:unconfirmed_email)

    resource_updated = update_resource(resource, account_update_params)
    yield resource if block_given?
    if resource_updated
      ensure_media_object_for_avatar(resource)
      set_flash_message_for_update(resource, prev_unconfirmed_email)
      bypass_sign_in resource, scope: resource_name if sign_in_after_change_password?
      respond_with resource, location: after_update_path_for(resource)
    else
      clean_up_passwords resource
      set_minimum_password_length
      flash.now[:alert] = resource.errors.full_messages.to_sentence
      resource.errors.clear
      load_media_images
      render :edit, status: :unprocessable_content
    end
  end

  protected

  # Allow updating profile (including avatar) without current password
  # Only require password when the user is changing their password.
  def update_resource(resource, params)
    if params[:password].present? || params[:password_confirmation].present?
      super
    else
      params.delete(:current_password)
      resource.update_without_password(params)
    end
  end

  def configure_account_update_params
    devise_parameter_sanitizer.permit(:account_update, keys: [ :firstname, :middlename, :lastname, :nickname, :organization, :bio, :avatar ])
  end

  def load_media_images
    @media_images = policy_scope(MediaObject)
                      .includes(file_attachment: :blob)
                      .where(user_id: current_user.id)
                      .where("active_storage_blobs.content_type LIKE ?", "image/%")
                      .references(:active_storage_blobs)
                      .order(created_at: :desc)
  end

  # If user uploaded a new avatar file via the form, mirror it into MediaObjects
  def ensure_media_object_for_avatar(user)
    return unless user.avatar.attached?

    blob = user.avatar.blob

    exists = MediaObject
               .joins(file_attachment: :blob)
               .where(user_id: user.id, active_storage_blobs: { id: blob.id })
               .exists?
    return if exists

    media = MediaObject.new(user: user, title: "Avatar upload")
    media.file.attach(blob)
    media.save!
  rescue => e
    Rails.logger.warn("Failed to mirror avatar to MediaObject: #{e.class}: #{e.message}")
  end
end
