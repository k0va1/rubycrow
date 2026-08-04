require "test_helper"

class NewsletterIssueBuilderTest < ActiveSupport::TestCase
  test "builds a draft issue with default sections" do
    issue = NewsletterIssueBuilder.build_draft!

    assert_equal NewsletterIssue.where.not(id: issue.id).maximum(:issue_number) + 1, issue.issue_number
    assert_equal "RubyCrow ##{issue.issue_number}", issue.subject
    assert_nil issue.sent_at
    assert_equal NewsletterSection::DEFAULT_SECTIONS.map { |s| s.humanize.titleize }, issue.newsletter_sections.map(&:title)
  end

  test "fills sections with shortlisted items of the matching source" do
    article = articles(:rails_performance)
    repo = github_repos(:rails_repo)
    article.shortlist!
    repo.shortlist!

    issue = NewsletterIssueBuilder.build_draft!

    picks = issue.newsletter_sections.find_by(title: "Crows Pick").newsletter_items
    assert_equal [article], picks.map(&:linkable)
    assert_equal article.title, picks.first.title
    assert_equal article.url, picks.first.url
    assert_equal article.summary, picks.first.description

    shiny = issue.newsletter_sections.find_by(title: "Shiny Objects").newsletter_items
    assert_equal [repo], shiny.map(&:linkable)
    assert_equal repo.full_name, shiny.first.title
  end

  test "leaves sections empty when nothing is shortlisted" do
    issue = NewsletterIssueBuilder.build_draft!

    assert_equal 0, issue.newsletter_items.count
  end

  test "creates tracked links for built items" do
    articles(:rails_performance).shortlist!

    issue = NewsletterIssueBuilder.build_draft!

    assert issue.newsletter_items.all? { |item| item.tracked_link.present? }
  end
end
