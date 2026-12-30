# frozen_string_literal: true

Rails.application.routes.draw do

  get '/online_users',
      :to => 'online_users#index'


  post '/online_users/heartbeat',
       :to => 'online_users#heartbeat'


  get '/online_users/statistics',
      :to => 'online_users#statistics'

end
