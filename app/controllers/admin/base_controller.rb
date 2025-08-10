class Admin::BaseController < ApplicationController
  layout "application"
  include Pagy::Backend

  before_action :authorize_admin

  private

  def authorize_admin
    authenticate_user!
    if impersonating?
      redirect_to root_path, alert: "Admin area is unavailable while impersonating. Stop impersonating to continue." and return
    end
    redirect_to root_path, alert: "You do not have site admin privileges. Contact a site administrator for more information" unless current_user&.is_appadmin?
  end
end
