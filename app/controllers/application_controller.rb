class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :set_current_context

  private

  def hosted_app?
    ENV["HOSTED"] == "true"
  end
  helper_method :hosted_app?

  def current_workspace
    Current.workspace
  end
  helper_method :current_workspace

  def current_team
    Current.team
  end
  helper_method :current_team

  def set_current_context
    Current.user = current_user
    return unless current_user

    workspace =
      current_user.workspaces.includes(:teams).find_by(id: session[:workspace_id]) ||
      current_user.workspaces.includes(:teams).order(:created_at).first
    team =
      workspace&.teams&.order(:created_at).first ||
      current_user.teams.includes(:workspace).order(:created_at).first

    Current.workspace = workspace
    Current.team = team
  end

  protected

  def configure_permitted_parameters
    puts ">>> Here are the parameters: ", params

    devise_parameter_sanitizer.permit(:sign_up, keys: [ :first_name, :last_name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :first_name, :last_name ])
  end
end
