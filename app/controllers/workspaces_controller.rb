class WorkspacesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_workspace!, only: :switch

  def index
    @workspaces = current_user.workspaces.includes(:workspaces_users)
    @invitations = WorkspaceInvitation.pending.where(workspace_id: @workspaces.select(:id))
  end

  def create
    workspace = current_user.owned_workspaces.create!(name: workspace_params[:name])
    session[:workspace_id] = workspace.id
    redirect_to workspaces_path, notice: "Workspace created."
  rescue ActiveRecord::RecordInvalid => error
    redirect_to workspaces_path, alert: error.record.errors.full_messages.to_sentence
  end

  def switch
    workspace = current_user.workspaces.find(params[:id])
    session[:workspace_id] = workspace.id
    Current.workspace = workspace
    redirect_to root_path, notice: "Workspace switched."
  end

  private

  def workspace_params
    params.require(:workspace).permit(:name)
  end
end
