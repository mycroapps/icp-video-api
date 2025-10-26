# frozen_string_literal: true

Rails.application.routes.draw do
  defaults format: :json do
    post '/set_input_file', to: 'jobs#create'
    get '/run', to: 'jobs#run'
    get '/get_result', to: 'jobs#show'
  end
end
