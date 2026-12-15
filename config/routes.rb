Rails.application.routes.draw do
get "writing_restriction_settings/edit",
    to: "writing_restriction_settings#edit",
    as: :edit_writing_restriction_settings

patch "writing_restriction_settings",
      to: "writing_restriction_settings#update",
      as: :writing_restriction_settings
  devise_for :users, controllers: {
    sessions: "users/sessions"
  }

  root "sessions#new"

  get "signup", to: "users#new"
  post "signup", to: "users#create"

  get "home", to: "home#index"
  get "announcements", to: "home#announcements"
  post "announcements", to: "home#create_announcement"
  get "posts", to: "home#posts"
  post "posts", to: "home#create_post"
  get "consultations", to: "consultations#index"
  post "home", to: "home#create"
  get "comments/:id/edit", to: "comments#edit", as: :edit_comment
  patch "comments/:id", to: "comments#update"

  delete "comments/:id", to: "comments#destroy", as: :comment

  post "posts/:id/like", to: "home#like", as: :like_post
  delete "posts/:id/like", to: "home#like"
  get "posts/:post_id/report", to: "reports#new", as: :new_report
  post "posts/:post_id/report", to: "reports#create"
  get "reports", to: "reports#index", as: :reports
  patch "reports/:id/resolve", to: "reports#resolve", as: :resolve_report
  get "reports/resolved", to: "reports#resolved", as: :resolved_reports
  delete "posts/:id", to: "home#destroy", as: :post

  get "posts/:id/edit", to: "home#edit", as: :edit_post
  patch "posts/:id", to: "home#update"
  post "posts/:id/comments", to: "comments#create", as: :post_comments
  get "up" => "rails/health#show", as: :rails_health_check
  get "profile", to: "users#profile"
  patch "profile", to: "users#up"
  patch "posts/:id/pin", to: "home#pin", as: :pin_post
  post "consultations", to: "consultations#create"
  post "consultations/:id/replies", to: "consultations#create_reply"
  get "consultations", to: "consultations#index"
  delete "notifications", to: "home#clear_notifications", as: :clear_notifications
end