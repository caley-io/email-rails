require "openssl"

class WorkspaceInvitation < ApplicationRecord
  TOKEN_TTL = 7.days

  belongs_to :workspace
  belongs_to :invited_by, class_name: "User"

  enum :role, { admin: "admin", member: "member" }, default: :member

  before_validation :normalize_email
  before_validation :set_expiration, on: :create

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: {
    scope: :workspace_id,
    conditions: -> { where(accepted_at: nil) },
    message: "already has a pending invitation for this workspace"
  }
  validates :token_digest, presence: true, uniqueness: true
  validates :expires_at, presence: true

  scope :pending, -> { where(accepted_at: nil).where("expires_at > ?", Time.current) }

  def self.issue!(workspace:, inviter:, email:, role:)
    raw_token = SecureRandom.urlsafe_base64(32)
    invitation = create!(
      workspace: workspace,
      invited_by: inviter,
      email: email,
      role: role,
      token_digest: digest(raw_token)
    )
    [ invitation, raw_token ]
  end

  def self.digest(token)
    OpenSSL::Digest::SHA256.hexdigest(token.to_s)
  end

  def accept!(user)
    with_lock do
      raise ActiveRecord::RecordInvalid, self unless pending?
      raise ActiveRecord::RecordInvalid, self unless user.email.to_s.casecmp?(email)

      workspace.workspaces_users.find_or_create_by!(user: user) do |membership|
        membership.role = role
      end
      update!(accepted_at: Time.current)
    end
  end

  def pending?
    accepted_at.nil? && expires_at.present? && expires_at.future?
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def set_expiration
    self.expires_at ||= TOKEN_TTL.from_now
  end
end
