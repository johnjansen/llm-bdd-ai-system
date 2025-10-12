Rails.application.routes.draw do
  get "constraints/index"
  get "projects/index"
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Root route
  root "home#index"
  
  # Main resources
  resources :projects
  resources :constraints  
  resources :constraint_types

  # MCP API endpoints
  post "mcp", to: "mcp#index"
  get "mcp", to: "mcp#index"
end
