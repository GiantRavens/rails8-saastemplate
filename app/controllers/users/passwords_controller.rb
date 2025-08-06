# frozen_string_literal: true

class Users::PasswordsController < Devise::PasswordsController
  respond_to :html

  # POST /resource/password
  def create
    self.resource = resource_class.send_reset_password_instructions(resource_params)
    yield resource if block_given?

    if successfully_sent?(resource)
      respond_with({}, location: after_sending_reset_password_instructions_path_for(resource_name))
    else
      # Move validation errors to a flash message for a consistent UI
      flash.now[:alert] = resource.errors.full_messages.to_sentence
      # Clear errors from the resource to prevent Devise from rendering them inline
      resource.errors.clear
      render :new, status: :unprocessable_content
    end
  end

  # PUT /resource/password
  def update
    self.resource = resource_class.reset_password_by_token(resource_params)
    yield resource if block_given?

    if resource.errors.empty?
      resource.unlock_access! if unlockable?(resource)
      if Devise.sign_in_after_reset_password
        flash_message = resource.active_for_authentication? ? :updated : :updated_not_active
        set_flash_message!(:notice, flash_message)
        resource.after_database_authentication
        sign_in(resource_name, resource)
      else
        set_flash_message!(:notice, :updated_not_active)
      end
      respond_with resource, location: after_resetting_password_path_for(resource)
    else
      flash.now[:alert] = resource.errors.full_messages.to_sentence
      resource.errors.clear
      set_minimum_password_length
      render :edit, status: :unprocessable_content
    end
  end
end
