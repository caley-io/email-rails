class EmailThreadsController < ApplicationController
  layout "email_thread", only: [ :new, :show ]

  before_action :authenticate_user!
  before_action :initialize_filters
  before_action :require_workspace!

  def inbox
    @email_servers = current_workspace.email_servers
    @email_threads = EmailThread.joins(:email_server).left_joins(email_server: :team)
      .where("email_servers.workspace_id = :workspace_id OR teams.workspace_id = :workspace_id",
             workspace_id: current_workspace.id)
      .distinct.includes(:messages)
  end

  def new; end

  def show
    @thread = EmailThread.joins(:email_server).left_joins(email_server: :team)
      .where("email_servers.workspace_id = :workspace_id OR teams.workspace_id = :workspace_id",
             workspace_id: current_workspace.id)
      .distinct.find(params[:id])
    @messages = @thread.messages.includes(:user)
  end

  private

  def initialize_filters
    @filters = [ "Inbox", "Reply later", "All" ]
  end
end
