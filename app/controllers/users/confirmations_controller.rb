class Users::ConfirmationsController < Devise::ConfirmationsController
  # POST /resource/confirmation
  def create
    self.resource = resource_class.send_confirmation_instructions(resource_params)
    yield resource if block_given?

    if successfully_sent?(resource)
      respond_with({}, location: after_resending_confirmation_instructions_path_for(resource_name))
    else
      flash.now[:alert] = resource.errors.full_messages.to_sentence
      resource.errors.clear
      render :new, status: :unprocessable_content
    end
  end

  # GET /resource/confirmation?confirmation_token=abcdef
  def show
    super do |resource|
      # After the user is confirmed, sign them out and redirect to the sign-in page
      # with a success message. This prevents a `signed_in` user from being redirected
      # to the `after_confirmation_path_for` if they are already signed in.
      sign_out(resource)
      set_flash_message!(:notice, :confirmed)
      redirect_to new_user_session_path and return
    end
  end

  protected

  # The path used after confirmation.
  def after_confirmation_path_for(resource_name, resource)
    new_user_session_path
  end
end
