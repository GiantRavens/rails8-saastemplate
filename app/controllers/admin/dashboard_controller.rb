class Admin::DashboardController < Admin::BaseController
  def show
    @user_count = User.count
  end
end
