# frozen_string_literal: true

Redmine::Plugin.register :online_users do
  name 'Online Users'
  author 'KUWAITNET'
  author_url 'https://kuwaitnet.com'
  url 'https://github.com/KUWAITNET/redmine_online_users'
  description 'Online users and live server monitoring dashboard'
  version '1.1.0'
  requires_redmine version_or_higher: '6.1.0'

  permission :view_users_dashboard, { online_users: %i[index statistics] }, require: :loggedin, read: true

  menu :top_menu, :online_users, { controller: 'online_users', action: 'index' },
       caption: :label_online_users, after: :projects,
       if: proc { User.current.logged? && User.current.allowed_to?(:view_users_dashboard, nil, global: true) }

  menu :admin_menu, :online_users, { controller: 'online_users', action: 'index' },
       caption: :label_online_users, if: proc { User.current.admin? }
end

require_relative 'lib/online_users_hooks'
