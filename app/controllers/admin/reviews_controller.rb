module Admin
  class ReviewsController < BaseController
    FILTERS = %w[pending shortlisted].freeze

    before_action :set_queue

    def show
      @items = (@filter == "shortlisted") ? @queue.shortlisted : @queue.pending
      set_counts
    end

    def shortlist
      update_status(:shortlisted)
    end

    def skip
      update_status(:skipped)
    end

    def restore
      update_status(:pending)
    end

    private

    def set_queue
      @source = ReviewQueue::SOURCES.key?(params[:source]) ? params[:source] : ReviewQueue::SOURCES.keys.first
      @filter = FILTERS.include?(params[:filter]) ? params[:filter] : "pending"
      @queue = ReviewQueue.new(@source)
    end

    def set_counts
      @pending_counts = ReviewQueue.pending_counts
      @shortlisted_counts = ReviewQueue.shortlisted_counts
    end

    def update_status(status)
      @item = @queue.find(params[:id])
      @item.update!(status: status)
      set_counts

      respond_to do |format|
        format.turbo_stream { render :update_status }
        format.html { redirect_to admin_review_path(source: @source, filter: @filter) }
      end
    end
  end
end
