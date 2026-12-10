class WorkspaceInvitationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_workspace, only: :create

  def create
    membership = @workspace.membership_for(current_user)
    return head :forbidden unless membership && @workspace.can_manage_members?(current_user)

    role = invitation_params[:role].presence || "member"
    return head :forbidden unless WorkspaceInvitation.roles.key?(role)
    return head :forbidden if role == "admin" && !membership.owner?
    return redirect_to(workspaces_path, alert: "That person is already a workspace member.") if
      @workspace.users.exists?(email: invitation_params[:email].to_s.strip.downcase)

    invitation, token = WorkspaceInvitation.issue!(
      workspace: @workspace,
      inviter: current_user,
      email: invitation_params[:email],
      role: role
    )
    WorkspaceMailer.invitation(invitation, token).deliver_later
    redirect_to workspaces_path, notice: "Invitation sent."
  rescue ActiveRecord::RecordInvalid => error
    redirect_to workspaces_path, alert: error.record.errors.full_messages.to_sentence
  end

  def show
    @invitation = WorkspaceInvitation.pending.find_by!(
      token_digest: WorkspaceInvitation.digest(params[:token])
    )
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "This invitation is invalid or has expired."
  end

  def accept
    invitation = WorkspaceInvitation.pending.find_by!(
      token_digest: WorkspaceInvitation.digest(params[:token])
    )
    invitation.accept!(current_user)
    session[:workspace_id] = invitation.workspace_id
    redirect_to root_path, notice: "You joined the workspace."
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "This invitation is invalid or has expired."
  rescue ActiveRecord::RecordInvalid
    redirect_to root_path, alert: "This invitation cannot be accepted by this account."
  end

  private

  def set_workspace
    @workspace = current_user.workspaces.find(params[:workspace_id])
  end

  def invitation_params
    params.require(:workspace_invitation).permit(:email, :role)
  end
end
