class WorkspaceMailer < ApplicationMailer
  def invitation(invitation, token)
    @invitation = invitation
    @workspace = invitation.workspace
    host = Rails.application.config.action_mailer.default_url_options&.dig(:host) || "localhost:5000"
    @accept_url = accept_workspace_invitation_url(token: token, host: host)
    mail(to: invitation.email, subject: "Invitation to join #{@workspace.name} on Caley")
  end
end
