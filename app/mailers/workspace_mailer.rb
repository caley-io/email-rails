class WorkspaceMailer < ApplicationMailer
  def invitation(invitation, token)
    @invitation = invitation
    @workspace = invitation.workspace
    @accept_url = accept_workspace_invitation_url(token: token)
    mail(to: invitation.email, subject: "Invitation to join #{@workspace.name} on Caley")
  end
end
