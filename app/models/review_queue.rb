class ReviewQueue
  FALLBACK_WINDOW = 7.days
  QUEUE_LIMIT = 100

  SOURCES = {
    "articles" => Article,
    "github_repos" => GithubRepo,
    "ruby_gems" => RubyGem,
    "reddit_posts" => RedditPost
  }.freeze

  attr_reader :source

  def self.window_start
    NewsletterIssue.sent.maximum(:sent_at) || FALLBACK_WINDOW.ago
  end

  def self.pending_counts
    SOURCES.keys.index_with { |source| new(source).pending.count }
  end

  def self.shortlisted_counts
    SOURCES.keys.index_with { |source| new(source).shortlisted.count }
  end

  def initialize(source)
    raise ArgumentError, "Unknown review source: #{source}" unless SOURCES.key?(source)

    @source = source
  end

  def model
    SOURCES.fetch(source)
  end

  def find(id)
    model.find(id)
  end

  def pending
    scoped(model.pending.fresh_since(self.class.window_start))
  end

  def shortlisted
    scoped(model.shortlisted)
  end

  private

  def scoped(scope)
    scope = scope.not_archived.includes(:blog) if source == "articles"
    scope.by_review_priority.limit(QUEUE_LIMIT)
  end
end
