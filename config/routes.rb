Rails.application.routes.draw do
  get '/', to: 'store#index', as: 'store'
  get 'upcoming_deals', to: 'store#upcoming_deals', as: 'upcoming_deals'
  get 'past_deals', to: 'store#past_deals', as: 'past_deals'
  resource :cart, only: [:show, :destroy]
  resources :line_items, only: [:create, :destroy, :update]
  resource :session, only: [:new, :create, :destroy]
  resources :passwords, param: :token, only: %i[new create edit update]
  get 'user/profile', to: 'users#profile', as: :user_profile
  get 'user/addresses', to: 'users#addresses', as: :user_addresses
  resources :users, only: %i[new create destroy]
  resources :addresses, only: %i[new create edit update destroy]
  resources :email_verifications, only: [:new, :create]
  get 'email_verifications/:token', to: 'email_verifications#show', as: :email_verification
  namespace 'admin' do
    resources :deals do
      patch :publish, on: :member
      patch :unpublish, on: :member
    end
  end

  get 'up' => 'rails/health#show', as: :rails_health_check
end
