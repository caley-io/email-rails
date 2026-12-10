class Workspace < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :workspaces_users, dependent: :destroy
  has_many :users, through: :workspaces_users
  has_many :teams, dependent: :destroy
  has_many :email_servers, dependent: :nullify
  has_many :email_threads, through: :email_servers
  has_many :workspace_invitations, dependent: :destroy

  validates :name, presence: true, length: { maximum: 80 }

  after_create :ensure_owner_membership!

  def membership_for(user)
    workspaces_users.find_by(user: user)
  end

  def role_for(user)
    membership_for(user)&.role
  end

  def member?(user)
    workspaces_users.exists?(user: user)
  end

  def can_manage_members?(user)
    %w[owner admin].include?(role_for(user))
  end

  private

  def ensure_owner_membership!
    workspaces_users.find_or_create_by!(user: owner) do |membership|
      membership.role = :owner
    end
  end
end
