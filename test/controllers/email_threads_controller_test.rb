require "test_helper"

class EmailThreadsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
    users(:bob).owned_workspaces.create!(name: "Bob's workspace")
  end

  test "inbox" do
    get root_path
    assert_response :ok
  end

  test "new" do
    get new_email_thread_path
    assert_response :ok
  end
end
