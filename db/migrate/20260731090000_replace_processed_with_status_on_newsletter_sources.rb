class ReplaceProcessedWithStatusOnNewsletterSources < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  SOURCES = {
    articles: :published_at,
    ruby_gems: :version_created_at,
    github_repos: :first_seen_at,
    reddit_posts: :posted_at
  }.freeze

  def up
    SOURCES.each do |table, freshness_column|
      add_column table, :status, :integer, default: 0, null: false unless column_exists?(table, :status)
      add_index table, :status, algorithm: :concurrently, if_not_exists: true

      safety_assured do
        execute <<~SQL
          UPDATE #{table} SET status = 3 WHERE featured_in_issue IS NOT NULL
        SQL

        staleness_conditions = [
          "processed = TRUE",
          "#{freshness_column} IS NULL",
          "#{freshness_column} < NOW() - INTERVAL '14 days'"
        ]
        staleness_conditions << "archived_at IS NOT NULL" if table == :articles

        execute <<~SQL
          UPDATE #{table} SET status = 2 WHERE status = 0 AND (#{staleness_conditions.join(" OR ")})
        SQL

        remove_column table, :processed if column_exists?(table, :processed)
      end
    end
  end

  def down
    SOURCES.each_key do |table|
      add_column table, :processed, :boolean, default: false unless column_exists?(table, :processed)

      safety_assured do
        execute <<~SQL
          UPDATE #{table} SET processed = TRUE WHERE status IN (2, 3)
        SQL

        remove_column table, :status if column_exists?(table, :status)
      end
    end
  end
end
