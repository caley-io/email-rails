class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :set_current_workspace, if: :user_signed_in?

  helper_method :current_workspace

  private

  def hosted_app?
    ENV["HOSTED"] == "true"
  end
  helper_method :hosted_app?

  def current_workspace
    Current.workspace
  end

  def set_current_workspace
    workspace = current_user.workspaces.find_by(id: session[:workspace_id])
    workspace ||= current_user.workspaces.order(:created_at).first
    session[:workspace_id] = workspace&.id
    Current.user = current_user
    Current.workspace = workspace
  end

  def require_workspace!
    return if current_workspace.present?

    redirect_to root_path, alert: "Create or join a workspace to continue."
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :first_name, :last_name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :first_name, :last_name ])
  end
end
