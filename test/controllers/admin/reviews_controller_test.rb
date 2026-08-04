require "test_helper"

class Admin::ReviewsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in_admin
  end

  test "redirects when not authenticated" do
    delete admin_session_path
    get admin_review_path
    assert_redirected_to new_admin_session_path
  end

  test "show renders the articles queue by default" do
    get admin_review_path
    assert_response :success
    assert_select "#review_items"
  end

  test "show renders each source queue" do
    ReviewQueue::SOURCES.each_key do |source|
      get admin_review_path(source: source)
      assert_response :success
    end
  end

  test "show falls back to articles for unknown source" do
    get admin_review_path(source: "nonsense")
    assert_response :success
  end

  test "show renders the shortlisted filter" do
    articles(:rails_performance).shortlist!

    get admin_review_path(source: "articles", filter: "shortlisted")
    assert_response :success
    assert_select "##{ActionView::RecordIdentifier.dom_id(articles(:rails_performance))}"
  end

  test "shortlist moves item to shortlisted and streams row removal" do
    article = articles(:rails_performance)

    patch admin_review_shortlist_path(source: "articles", id: article.id), as: :turbo_stream

    assert_response :success
    assert article.reload.shortlisted?
    assert_match "turbo-stream action=\"remove\"", response.body
    assert_match "review_tabs", response.body
  end

  test "skip moves item to skipped" do
    post = reddit_posts(:ruby_post)

    patch admin_review_skip_path(source: "reddit_posts", id: post.id), as: :turbo_stream

    assert_response :success
    assert post.reload.skipped?
  end

  test "restore moves item back to pending" do
    gem = ruby_gems(:new_gem)
    gem.shortlist!

    patch admin_review_restore_path(source: "ruby_gems", id: gem.id, filter: "shortlisted"), as: :turbo_stream

    assert_response :success
    assert gem.reload.pending?
  end

  test "html request redirects back to the queue" do
    repo = github_repos(:rails_repo)

    patch admin_review_shortlist_path(source: "github_repos", id: repo.id)

    assert_redirected_to admin_review_path(source: "github_repos", filter: "pending")
    assert repo.reload.shortlisted?
  end
end
