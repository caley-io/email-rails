require "test_helper"

class WorkspaceMultitenancyTest < ActiveSupport::TestCase
  test "creating a workspace creates an owner membership" do
    user = users(:bob)
    workspace = user.owned_workspaces.create!(name: "Personal")

    membership = workspace.workspaces_users.find_by!(user: user)
    assert membership.owner?
  end

  test "workspace membership is unique at the database level" do
    user = users(:bob)
    workspace = user.owned_workspaces.create!(name: "Unique membership")

    assert_raises(ActiveRecord::RecordNotUnique) do
      WorkspacesUser.insert_all!([{
        workspace_id: workspace.id,
        user_id: user.id,
        role: "member",
        created_at: Time.current,
        updated_at: Time.current
      }])
    end
  end

  test "invitation token is stored as a digest" do
    inviter = users(:bob)
    workspace = inviter.owned_workspaces.create!(name: "Invites")
    invitation, raw_token = WorkspaceInvitation.issue!(
      workspace: workspace, inviter: inviter, email: "newperson@example.com", role: "member"
    )

    refute_equal raw_token, invitation.token_digest
    assert_equal WorkspaceInvitation.digest(raw_token), invitation.token_digest
    assert invitation.pending?
    assert_equal "member", invitation.role
  end

  test "invitation cannot be accepted by a different email address" do
    inviter = users(:bob)
    workspace = inviter.owned_workspaces.create!(name: "Private")
    invitation, = WorkspaceInvitation.issue!(
      workspace: workspace, inviter: inviter, email: "newperson@example.com", role: "member"
    )

    assert_raises(ActiveRecord::RecordInvalid) { invitation.accept!(users(:bob)) }
    refute invitation.reload.accepted_at
  end
end
