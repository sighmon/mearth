Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "home/localwx", to: "home#localwx"

  root "home#index"
end
