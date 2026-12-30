# frozen_string_literal: true

module OnlineUsersHelper


  def online_users_status(activity)

    if activity.online?

      content_tag(
        :span,
        l(:label_online),
        :class => 'online-users-online'
      )

    else

      content_tag(
        :span,
        l(:label_offline),
        :class => 'online-users-offline'
      )

    end

  end


  def online_users_last_seen(activity)

    if activity.last_seen.nil?

      '-'

    else

      format_time(
        activity.last_seen
      )

    end

  end


  def online_users_current_url(activity)

    if activity.current_url.present?

      h(
        activity.current_url
      )

    else

      '-'

    end

  end


  def online_users_ip(activity)

    if activity.ip_address.present?

      h(
        activity.ip_address
      )

    else

      '-'

    end

  end


  def online_users_browser(activity)

    if activity.browser.present?

      h(
        activity.browser
      )

    else

      '-'

    end

  end

end
