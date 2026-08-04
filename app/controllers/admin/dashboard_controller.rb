module Admin
  class DashboardController < BaseController
    def index
      @total_subscribers = Subscriber.count
      @active_subscribers = Subscriber.active.count
      @total_blogs = Blog.count
      @active_blogs = Blog.active.count
      @total_articles = Article.count
      @pending_articles = Article.pending.count
      @total_issues = NewsletterIssue.count
      @sent_issues = NewsletterIssue.sent.count
      @total_clicks = Click.count
      @total_ruby_gems = RubyGem.count
      @pending_ruby_gems = RubyGem.pending.count
      @total_github_repos = GithubRepo.count
      @pending_github_repos = GithubRepo.pending.count
      @total_reddit_posts = RedditPost.count
      @pending_reddit_posts = RedditPost.pending.count
      @recent_issues = NewsletterIssue.order(created_at: :desc).limit(5)
      @recent_articles = Article.includes(:blog).archived_last.by_publish_date.recent(10)
    end
  end
end
