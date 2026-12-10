class AddWorkspaceRolesAndInvitations < ActiveRecord::Migration[7.1]
  def change
    add_column :workspaces_users, :role, :string, null: false, default: "member"
    add_index :workspaces_users, [ :workspace_id, :user_id ], unique: true,
      name: "index_workspace_memberships_on_workspace_and_user"

    add_reference :email_servers, :workspace, foreign_key: true, index: true

    create_table :workspace_invitations do |t|
      t.references :workspace, null: false, foreign_key: true
      t.references :invited_by, null: false, foreign_key: { to_table: :users }
      t.string :email, null: false
      t.string :role, null: false, default: "member"
      t.string :token_digest, null: false
      t.datetime :expires_at, null: false
      t.datetime :accepted_at
      t.timestamps
    end

    add_index :workspace_invitations, :token_digest, unique: true
    add_index :workspace_invitations, [ :workspace_id, :email ]
  end
end
