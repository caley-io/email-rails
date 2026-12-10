class EmailServer < ApplicationRecord
  belongs_to :user
  belongs_to :team, optional: true
  belongs_to :workspace, optional: true

  has_many :email_threads, dependent: :destroy
  has_many :messages, dependent: :destroy

  # Establishes an IMAP connection using email_server credentials.
  def establish_imap_connection
    @imap_connection ||= Net::IMAP.new(imap_server, port: imap_port, ssl: imap_ssl)
    @imap_connection.login(email, password)
    @imap_connection
  rescue Net::IMAP::Error => error
    Rails.logger.error("Failed to connect to IMAP: #{error.message}")
    nil
  end

  # Retrieves the 20 most recent emails from the server inbox.
  def retrieve_recent_emails
    establish_imap_connection
    return [] unless @imap_connection

    @imap_connection.select("INBOX")
    email_uids = @imap_connection.uid_search([ "ALL" ])
    recent_uids = email_uids.last(20)
    @recent_emails ||= @imap_connection.uid_fetch(recent_uids, [ "ENVELOPE" ]).map do |email_item|
      envelope = email_item.attr["ENVELOPE"]
      {
        date: envelope.date,
        subject: envelope.subject,
        from: "#{envelope.from[0].mailbox}@#{envelope.from[0].host}",
        to: "#{envelope.to[0].mailbox}@#{envelope.to[0].host}"
      }
    end
    @imap_connection.logout
    @imap_connection.disconnect
    @recent_emails
  rescue Net::IMAP::Error => error
    Rails.logger.error("Failed to retrieve emails: #{error.message}")
    []
  ensure
    @imap_connection = nil
  end
end
