class Users::RegistrationsController < Devise::RegistrationsController
  layout "auth"

  def create
    super do |resource|
      if resource.persisted?
        user = resource
        user.owned_workspaces.create!(name: "#{user.first_name}'s Workspace")
      end
    end
  end
end
