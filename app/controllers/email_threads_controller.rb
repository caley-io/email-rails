class EmailThreadsController < ApplicationController
  layout "email_thread", only: [ :new, :show ]

  before_action :authenticate_user!
  before_action :initialize_filters
  before_action :require_workspace!

  def inbox
    @email_servers = current_workspace.email_servers
    @email_threads = EmailThread.joins(:email_server)
      .where(email_servers: { id: @email_servers.select(:id) })
      .includes(:messages)
  end

  def new; end

  def show
    @thread = EmailThread.joins(:email_server)
      .where(email_servers: { workspace_id: current_workspace.id })
      .find(params[:id])
    @messages = @thread.messages.includes(:user)
  end

  private

  def initialize_filters
    @filters = [ "Inbox", "Reply later", "All" ]
  end
end
