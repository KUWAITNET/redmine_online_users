# frozen_string_literal: true

get 'online_users', to: 'online_users#index', as: :online_users
post 'online_users/heartbeat', to: 'online_users#heartbeat', as: :online_users_heartbeat
get 'online_users/statistics', to: 'online_users#statistics', as: :online_users_statistics
