class Admin::BaseController < ActionController::Base
  layout "application"
  include Pagy::Backend

  before_action :authorize_admin

  private

  def authorize_admin
    authenticate_user!
    redirect_to root_path, alert: "You do not have site admin privileges. Contact a site administrator for more information" unless current_user.is_appadmin?
  end
end
