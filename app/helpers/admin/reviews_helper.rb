module Admin
  module ReviewsHelper
    def review_item_meta(item)
      case item
      when Article
        [item.blog.name, "#{item.blog.tier_name} tier", item.published_at&.strftime("%b %d")].compact.join(" · ")
      when GithubRepo
        ["★ #{number_with_delimiter(item.stars)}", item.language, item.description&.truncate(80)].compact.join(" · ")
      when RubyGem
        [item.activity_type.humanize, "#{number_with_delimiter(item.downloads)} downloads", item.info&.truncate(80)].compact.join(" · ")
      when RedditPost
        ["r/#{item.subreddit}", "#{item.score} points", "#{item.num_comments} comments", item.posted_at&.strftime("%b %d")].compact.join(" · ")
      end
    end
  end
end
