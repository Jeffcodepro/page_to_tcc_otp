Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: "users/sessions" }

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Root: deslogado vai para o login custom, logado vai para o painel
  devise_scope :user do
    authenticated :user do
      root to: "pages#home", as: :authenticated_root
    end

    unauthenticated do
      root to: "users/sessions#new", as: :unauthenticated_root
    end
  end

  # Páginas do app
  get "/financeiro",    to: "financeiros#index",   as: :financeiro
  get "/configuracoes", to: "configuracoes#index", as: :configuracoes
  get "/relatorios",    to: "relatorios#index",    as: :relatorios
end
