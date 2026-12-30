# frozen_string_literal: true

class OnlineUsersHooks < Redmine::Hook::ViewListener

  render_on(
    :view_layouts_base_html_head,
    :partial => 'online_users/heartbeat'
  )

end
