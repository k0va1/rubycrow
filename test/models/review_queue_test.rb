require "test_helper"

class ReviewQueueTest < ActiveSupport::TestCase
  test "raises on unknown source" do
    assert_raises(ArgumentError) { ReviewQueue.new("subscribers") }
  end

  test "window_start uses the last sent issue" do
    assert_in_delta newsletter_issues(:issue_one).sent_at.to_i, ReviewQueue.window_start.to_i, 5
  end

  test "window_start falls back when no issue was sent" do
    NewsletterIssue.update_all(sent_at: nil)
    assert_in_delta ReviewQueue::FALLBACK_WINDOW.ago.to_i, ReviewQueue.window_start.to_i, 5
  end

  test "pending returns only pending items inside the window" do
    queue = ReviewQueue.new("articles")

    assert_includes queue.pending, articles(:rails_performance)
    assert_not_includes queue.pending, articles(:older_article)
    assert_not_includes queue.pending, articles(:featured_article)
  end

  test "pending excludes archived articles" do
    articles(:rails_performance).archive!

    assert_not_includes ReviewQueue.new("articles").pending, articles(:rails_performance)
  end

  test "pending orders articles by blog tier" do
    blogs(:evil_martians).update!(tier: 1)
    blogs(:speedshop).update!(tier: 3)

    titles = ReviewQueue.new("articles").pending.map(&:blog_id)
    assert_equal titles.sort_by { |id| Blog.find(id).tier }, titles
  end

  test "shortlisted returns shortlisted items regardless of window" do
    articles(:older_article).shortlist!

    assert_includes ReviewQueue.new("articles").shortlisted, articles(:older_article)
  end

  test "pending_counts returns a count per source" do
    counts = ReviewQueue.pending_counts

    assert_equal ReviewQueue::SOURCES.keys.sort, counts.keys.sort
    assert_equal ReviewQueue.new("articles").pending.count, counts["articles"]
  end
end
