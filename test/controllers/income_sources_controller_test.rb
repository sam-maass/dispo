require "test_helper"

class IncomeSourcesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get income_sources_index_url
    assert_response :success
  end

  test "should get new" do
    get income_sources_new_url
    assert_response :success
  end

  test "should get create" do
    get income_sources_create_url
    assert_response :success
  end

  test "should get edit" do
    get income_sources_edit_url
    assert_response :success
  end

  test "should get update" do
    get income_sources_update_url
    assert_response :success
  end

  test "should get destroy" do
    get income_sources_destroy_url
    assert_response :success
  end
end
