# frozen_string_literal: true

module OnlineUsersHelper
  def online_users_status(activity)
    if activity.online?
      content_tag(:span, l(:online_users_online), class: 'online-users-status-online')
    else
      content_tag(:span, l(:online_users_offline), class: 'online-users-status-offline')
    end
  end
end
