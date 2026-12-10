class AddWorkspaceRolesAndInvitations < ActiveRecord::Migration[7.1]
  def up
    add_column :workspaces_users, :role, :string, null: false, default: "member"

    # Remove historical duplicate memberships before enforcing uniqueness.
    execute <<~SQL
      DELETE FROM workspaces_users older
      USING workspaces_users newer
      WHERE older.id > newer.id
        AND older.workspace_id = newer.workspace_id
        AND older.user_id = newer.user_id
    SQL

    add_index :workspaces_users, [ :workspace_id, :user_id ], unique: true,
      name: "index_workspace_memberships_on_workspace_and_user"

    add_reference :email_servers, :workspace, foreign_key: true, index: true

    # Existing team-owned accounts inherit their team's workspace.
    execute <<~SQL
      UPDATE email_servers
      SET workspace_id = teams.workspace_id
      FROM teams
      WHERE email_servers.team_id = teams.id
    SQL

    # Ensure existing workspace owners are members with the owner role.
    execute <<~SQL
      INSERT INTO workspaces_users (workspace_id, user_id, role, created_at, updated_at)
      SELECT workspaces.id, workspaces.owner_id, 'owner', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
      FROM workspaces
      WHERE NOT EXISTS (
        SELECT 1 FROM workspaces_users
        WHERE workspaces_users.workspace_id = workspaces.id
          AND workspaces_users.user_id = workspaces.owner_id
      )
    SQL

    execute <<~SQL
      UPDATE workspaces_users
      SET role = 'owner'
      FROM workspaces
      WHERE workspaces_users.workspace_id = workspaces.id
        AND workspaces_users.user_id = workspaces.owner_id
    SQL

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

  def down
    drop_table :workspace_invitations
    remove_reference :email_servers, :workspace, foreign_key: true
    remove_index :workspaces_users, name: "index_workspace_memberships_on_workspace_and_user"
    remove_column :workspaces_users, :role
  end
end
