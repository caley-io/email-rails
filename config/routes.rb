Rails.application.routes.draw do
  root "email_threads#inbox"

  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  resources :workspaces, only: [ :index, :create ] do
    post :switch, on: :member
    resources :invitations, only: :create, controller: "workspace_invitations"
  end
  get "workspace-invitations/:token", to: "workspace_invitations#show", as: :workspace_invitation
  post "workspace-invitations/:token/accept", to: "workspace_invitations#accept", as: :accept_workspace_invitation

  resources :email_threads, only: [ :new, :show ] do
    collection do
      get :inbox
      get :reply_later
      get :all
    end
  end

  resources :email_servers
  resource :settings, only: %i[edit update]

  get "up", to: "rails/health#show", as: :rails_health_check
  get "service-worker", to: "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest", to: "rails/pwa#manifest", as: :pwa_manifest
end
