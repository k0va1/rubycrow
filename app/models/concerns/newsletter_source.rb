module NewsletterSource
  extend ActiveSupport::Concern

  STATUSES = {pending: 0, shortlisted: 1, skipped: 2, featured: 3}.freeze

  included do
    has_many :newsletter_items, as: :linkable, dependent: :nullify

    enum :status, STATUSES, default: :pending

    scope :recent, ->(limit = 15) { limit(limit) }
    scope :fresh_since, ->(time) { where(freshness_column => time..) }
  end

  class_methods do
    def freshness_column
      raise NotImplementedError, "#{name} must define .freshness_column"
    end
  end

  def newsletter_title = title

  def newsletter_url = url

  def newsletter_description = nil

  def shortlist!
    update!(status: :shortlisted)
  end

  def skip!
    update!(status: :skipped)
  end

  def restore!
    update!(status: :pending)
  end

  def feature_in!(issue_number)
    update!(status: :featured, featured_in_issue: issue_number)
  end
end
