require "test_helper"

class WorkspacesControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
  end

  test "switching workspace updates the active workspace in the navbar" do
    patch select_workspace_path(workspaces(:bob_secondary_workspace)), headers: {
      "HTTP_REFERER" => root_url
    }

    assert_redirected_to root_path

    follow_redirect!

    assert_response :ok
    assert_select "nav", text: /Bob Secondary Workspace/
  end
end
