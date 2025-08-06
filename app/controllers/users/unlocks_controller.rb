# frozen_string_literal: true

class Users::UnlocksController < Devise::UnlocksController
  # POST /resource/unlock
  def create
    self.resource = resource_class.send_unlock_instructions(resource_params)
    yield resource if block_given?

    if successfully_sent?(resource)
      respond_with({}, location: after_sending_unlock_instructions_path_for(resource))
    else
      flash.now[:alert] = resource.errors.full_messages.to_sentence
      resource.errors.clear
      render :new, status: :unprocessable_content
    end
  end
end
