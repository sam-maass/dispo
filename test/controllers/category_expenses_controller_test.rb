require "test_helper"

class CategoryExpensesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get category_expenses_index_url
    assert_response :success
  end

  test "should get edit" do
    get category_expenses_edit_url
    assert_response :success
  end

  test "should get update" do
    get category_expenses_update_url
    assert_response :success
  end
end
