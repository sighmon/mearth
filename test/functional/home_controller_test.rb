require 'test_helper'

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url
    assert_response :success
  end

  test "should get local weather partial" do
    get "/home/localwx"
    assert_response :success
  end
end
