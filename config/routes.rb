Rails.application.routes.draw do
  get '/', to: 'store#index', as: 'store'
  resource :session, only: [:new, :create, :destroy]
  resources :passwords, param: :token, only: %i[new create edit update]
  resources :users, only: %i[new create destroy]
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
