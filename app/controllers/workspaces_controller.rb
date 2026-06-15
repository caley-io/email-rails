class WorkspacesController < ApplicationController
  before_action :authenticate_user!

  def select
    workspace = current_user.workspaces.find(params[:id])
    session[:workspace_id] = workspace.id

    redirect_back fallback_location: root_path, notice: "Workspace switched to #{workspace.name}."
  end
end
