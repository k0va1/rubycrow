class NewsletterIssueBuilder
  SECTION_SOURCES = {
    "crows_pick" => "articles",
    "shiny_objects" => "github_repos",
    "crow_call" => "reddit_posts",
    "quick_gems" => "ruby_gems"
  }.freeze

  def self.build_draft!
    issue_number = (NewsletterIssue.maximum(:issue_number) || 0) + 1

    issue = NewsletterIssue.transaction do
      issue = NewsletterIssue.create!(
        issue_number: issue_number,
        subject: "RubyCrow ##{issue_number}"
      )

      NewsletterSection::DEFAULT_SECTIONS.each_with_index do |section_name, section_position|
        section = issue.newsletter_sections.create!(
          title: section_name.humanize.titleize,
          position: section_position
        )

        queue = ReviewQueue.new(SECTION_SOURCES.fetch(section_name))
        queue.shortlisted.each_with_index do |item, position|
          section.newsletter_items.create!(
            title: item.newsletter_title,
            url: item.newsletter_url,
            description: item.newsletter_description,
            position: position,
            linkable: item
          )
        end
      end

      issue
    end

    issue.create_tracked_links!
    issue
  end
end
