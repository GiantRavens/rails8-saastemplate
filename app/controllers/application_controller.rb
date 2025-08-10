class ApplicationController < ActionController::Base
  include Pagy::Backend
  include Pagy::Frontend
  include Pundit::Authorization
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?

  helper_method :impersonating?, :impersonator

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :firstname, :middlename, :lastname, :nickname, :bio, :organization ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :firstname, :middlename, :lastname, :nickname, :bio, :organization, :avatar ])
  end

  def after_confirmation_path_for(resource_name, resource)
    new_user_session_path
  end

  private

  def after_sign_in_path_for(resource)
    welcome_path
  end

  def impersonating?
    session[:impersonator_id].present?
  end

  def impersonator
    return nil unless impersonating?
    @impersonator ||= User.find_by(id: session[:impersonator_id])
  end

  rescue_from Pundit::NotAuthorizedError do
    redirect_to(request.referer.presence || root_path, alert: "You are not authorized to perform this action.")
  end
end
