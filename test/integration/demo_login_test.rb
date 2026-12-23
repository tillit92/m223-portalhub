require "test_helper"

class DemoLoginTest < ActionDispatch::IntegrationTest
  test "is off by default: no buttons and no way in" do
    get new_session_path
    assert_select ".demo-login", count: 0

    assert_no_difference -> { Session.count } do
      post demo_session_path, params: { persona: "rick" }
    end
    assert_response :not_found
  end

  test "signs Morty in with one click" do
    with_demo_login do
      get new_session_path
      assert_select ".demo-login button", text: /Als Morty testen/

      post demo_session_path, params: { persona: "morty" }
      assert_redirected_to root_url
      assert_equal users(:morty), Session.last.user

      get admin_portals_path
      assert_redirected_to root_url
    end
  end

  test "signs Rick in as admin" do
    with_demo_login do
      post demo_session_path, params: { persona: "rick" }
      get admin_portals_path
      assert_response :success
    end
  end

  test "only knows the demo personas" do
    with_demo_login do
      [ "summer", "", nil ].each do |persona|
        assert_no_difference -> { Session.count } do
          post demo_session_path, params: { persona: persona }
        end
        assert_redirected_to new_session_path
      end
    end
  end

  private
    def with_demo_login
      Rails.configuration.x.demo_login = true
      yield
    ensure
      Rails.configuration.x.demo_login = false
    end
end
