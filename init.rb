# frozen_string_literal: true

Redmine::Plugin.register :online_users do

  name 'Online Users'

  author 'KUWAITNET'
  author_url 'https://kuwaitnet.com'
  url 'https://github.com/KUWAITNET/redmine_online_users'

  description 'Online users and live server monitoring dashboard'

  version '1.0.0'

  requires_redmine :version_or_higher => '3.0.0'


  permission :view_online_users,
             {
               :online_users => [:index, :statistics]
             },
             :require => :admin


  # Dashboard in the main Redmine top menu
  menu :top_menu,
       :online_users_dashboard,
       {
         :controller => 'online_users',
         :action => 'index'
       },
       :caption => :label_dashboard,
       :after => :administration


  # Online Users inside Administration
  menu :admin_menu,
       :online_users,
       {
         :controller => 'online_users',
         :action => 'index'
       },
       :caption => :label_online_users

end


require_relative 'lib/online_users_hooks'
