require "sidekiq/web"
require "sidekiq-scheduler/web"

Rails.application.routes.draw do
  root "home#index"

  resources :subscribers, only: [:create]
  resources :articles, only: [:index]

  get "/go/:token", to: "redirects#show", as: :tracked_redirect
  get "/unsubscribe/:signed_id", to: "unsubscribes#show", as: :unsubscribe
  get "/confirm/:signed_id", to: "confirmations#show", as: :confirm_subscription

  namespace :admin do
    root "dashboard#index"

    resource :session, only: [:new, :create, :destroy]

    get "review", to: "reviews#show", as: :review
    scope "review/:source", constraints: {source: /articles|github_repos|ruby_gems|reddit_posts/} do
      patch ":id/shortlist", to: "reviews#shortlist", as: :review_shortlist
      patch ":id/skip", to: "reviews#skip", as: :review_skip
      patch ":id/restore", to: "reviews#restore", as: :review_restore
    end

    resources :blogs
    resources :articles do
      member do
        patch :archive
        patch :unarchive
      end
    end
    resources :ruby_gems
    resources :github_repos
    resources :reddit_posts
    resources :newsletter_issues do
      collection do
        post :build_draft
      end
      member do
        get :preview
        post :publish
      end
    end
    resources :article_searches, only: [:index]
    resources :gem_searches, only: [:index]
    resources :github_repo_searches, only: [:index]
    resources :reddit_post_searches, only: [:index]
    resources :subscribers
    resources :tracked_links
    resources :clicks, only: [:index, :show, :destroy]

    constraints(->(request) { request.session[:admin_authenticated] }) do
      mount Sidekiq::Web => "/sidekiq"
    end
  end

  get "up" => "rails/health#show", :as => :rails_health_check
end
