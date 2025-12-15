
class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: %i[ show edit update destroy ]

  def index
    @search = User.all.ransack(params[:q])

    respond_to do |format|
      format.html { @pagy, @users = pagy(@search.result.with_attached_avatar) }
      format.csv  { render csv: @search.result }
    end
  end

  def show
  end

  def new
    @user = User.new
  end

  def edit
  end

  def create
    # Separate Devise-specific attributes from standard user attributes
    user_attributes = user_params.except(:confirm_user, :lock_user)
    @user = User.new(user_attributes)

    if @user.save
      # Manually confirm or lock the user after creation if specified
      @user.confirm if user_params[:confirm_user] == "1"
      @user.lock_access! if user_params[:lock_user] == "1"

      redirect_to [ :admin, @user ], notice: "User was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    # Handle avatar removal first
    if params[:user][:remove_avatar] == "1"
      @user.avatar.purge
    end

    # Devise-specific logic for confirming and locking users
    confirm_user = params[:user].delete(:confirm_user) == "1"
    lock_user = params[:user].delete(:lock_user) == "1"

    # Optional password update
    if params[:user][:password].blank?
      params[:user].delete(:password)
      params[:user].delete(:password_confirmation)
    end

    if @user.update(user_params)
      @user.confirm if confirm_user && !@user.confirmed?

      if lock_user
        @user.lock_access! unless @user.access_locked?
      else
        @user.unlock_access! if @user.access_locked?
      end

      if turbo_frame_request?
        render partial: "admin/users/details_panel", locals: { user: @user }
      else
        redirect_to [ :admin, @user ], notice: "User was successfully updated."
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy!
    redirect_to admin_users_url, notice: "User was successfully destroyed.", status: :see_other
  end

  # POST /admin/users/:id/impersonate
  def impersonate
    user = User.find(params[:id])

    unless current_user.is_appadmin?
      redirect_to admin_users_path, alert: "Not authorized" and return
    end

    if user.id == current_user.id
      redirect_to admin_user_path(user), alert: "Cannot impersonate yourself" and return
    end

    if user.is_appadmin?
      redirect_to admin_user_path(user), alert: "Cannot impersonate another app admin" and return
    end

    session[:impersonator_id] ||= current_user.id
    # Remember where to return after stopping impersonation
    session[:impersonate_return_to] = request.referer.presence || admin_user_path(user)
    bypass_sign_in(user)
    redirect_to root_path, notice: "Now impersonating #{user.full_name}"
  end

  private
    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:firstname, :middlename, :lastname, :nickname, :organization, :email, :password, :password_confirmation, :is_appadmin, :is_orgadmin, :confirm_user, :lock_user, :avatar, :bio, :remove_avatar)
    end
end
