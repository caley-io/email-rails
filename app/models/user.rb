class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
    :recoverable, :rememberable

  has_many :workspaces_users, dependent: :destroy
  has_many :workspaces, through: :workspaces_users
  has_many :owned_workspaces, class_name: "Workspace", foreign_key: :owner_id, dependent: :destroy
  has_many :teams_users
  has_many :teams, through: :teams_users
  has_many :email_servers, dependent: :destroy
  has_many :messages
  has_many :sent_workspace_invitations, class_name: "WorkspaceInvitation", foreign_key: :invited_by_id, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  normalizes :email, with: ->(email) { email.strip.downcase }
  validate :validate_email_format, on: [ :create, :update ]

  validates :password, presence: true, length: { minimum: 6, maximum: 128 }, on: :create
  validates :password, length: { minimum: 6, maximum: 128 }, on: :update, allow_blank: true

  before_save :postfix_email
  before_create :set_profile_color

  def full_name
    "#{first_name} #{last_name}"
  end

  private

  def postfix_email
    self.email = "#{email}@caley.to" unless email.include?("@")
  end

  def set_profile_color
    self.profile_color = [ "amber", "blue", "green", "purple", "red" ].sample
  end

  def validate_email_format
    if email.include?("@")
      errors.add(:email, "must not include an '@' symbol followed by the domain name")
    end
  end
end
