Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'

  get "up" => "rails/health#show", as: :rails_health_check


  resources :doctors do
    member do
    end
  end

  resources :patients do
    member do
      get 'doctors'
      post 'assign_doctor'
      delete 'remove_doctor/:doctor_id', to: 'patients#remove_doctor'
      get 'bmr'
      get 'bmr/history', to: 'patients#bmr_history'
      get 'bmi'
    end
  end


end
