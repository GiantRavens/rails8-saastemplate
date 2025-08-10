class Admin::ImpersonationsController < Admin::BaseController
  skip_before_action :authorize_admin, only: :destroy
  before_action :authenticate_user!, only: :destroy
  # Stop impersonating and restore original admin
  def destroy
    impersonator_id = session.delete(:impersonator_id)
    if impersonator_id.present?
      if (impersonator = User.find_by(id: impersonator_id))
        return_to = session.delete(:impersonate_return_to).presence || admin_root_path
        bypass_sign_in(impersonator)
        redirect_to return_to, notice: "Stopped impersonating"
      else
        redirect_to root_path, alert: "Original admin not found"
      end
    else
      redirect_to root_path, alert: "Not impersonating"
    end
  end
end
