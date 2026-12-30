# frozen_string_literal: true

class OnlineUsersController < ApplicationController

  before_action :require_login,
                :only => [:heartbeat]

  before_action :require_admin,
                :only => [:index, :statistics]


  # ==========================================================
  # DASHBOARD
  # ==========================================================

  def index

    @total_users =
      active_users_count


    @online_activities =
      UserActivity
        .online
        .includes(:user)
        .order('last_seen DESC')


    @online_count =
      @online_activities.length


    @offline_count =
      @total_users -
      @online_count


    if @offline_count < 0

      @offline_count = 0

    end


    if @total_users > 0

      @online_percentage =
        (
          @online_count.to_f /
          @total_users.to_f *
          100
        ).round(1)

    else

      @online_percentage = 0

    end


    @recent_activities =
      UserActivity
        .includes(:user)
        .recent
        .limit(100)


    @server_info =
      server_information


    cleanup_old_records

  end


  # ==========================================================
  # HEARTBEAT
  # ==========================================================

  def heartbeat

    unless User.current.logged?

      render :json => {
        :success => false
      },
      :status => 401

      return

    end


    update_activity


    render :json => {
      :success => true,
      :last_seen => Time.now.to_s
    }


  rescue StandardError => error

    Rails.logger.error(
      '[OnlineUsers] Heartbeat error: ' +
      error.message.to_s
    )


    render :json => {
      :success => false
    },
    :status => 500

  end


  # ==========================================================
  # LIVE SERVER STATISTICS
  # ==========================================================

  def statistics

    render :json => {

      :success => true,

      :time => Time.now.to_i,

      :cpu => server_cpu_load,

      :memory => server_memory_percentage,

      :disk => server_disk_percentage,

      :online_users =>
        UserActivity.online_count,

      :total_users =>
        active_users_count

    }

  rescue StandardError => error

    Rails.logger.error(
      '[OnlineUsers] Statistics error: ' +
      error.message.to_s
    )


    render :json => {

      :success => false

    },
    :status => 500

  end


  private


  # ==========================================================
  # USERS
  # ==========================================================

  def active_users_count

    User.where(
      :status => 1
    ).count

  rescue

    User.count

  end


  # ==========================================================
  # UPDATE USER ACTIVITY
  # ==========================================================

  def update_activity

    activity =
      UserActivity.find_by(
        :user_id => User.current.id
      )


    if activity.nil?

      activity =
        UserActivity.new

      activity.user_id =
        User.current.id

    end


    activity.last_seen =
      Time.now


    activity.current_url =
      safe_value(
        params[:current_url],
        500
      )


    activity.ip_address =
      safe_value(
        request.remote_ip,
        45
      )


    activity.browser =
      safe_value(
        request.user_agent,
        255
      )


    activity.save!

  end


  # ==========================================================
  # SERVER CPU
  #
  # Linux load average normalized by CPU count.
  # ==========================================================

  def server_cpu_load

    return 0 unless File.exist?('/proc/loadavg')


    values =
      File.read(
        '/proc/loadavg'
      ).split


    return 0 if values.empty?


    load_average =
      values[0].to_f


    cpu_count =
      detect_cpu_count


    return 0 if cpu_count <= 0


    percentage =
      (
        load_average /
        cpu_count.to_f *
        100
      )


    percentage.round(1)


  rescue

    0

  end


  # ==========================================================
  # CPU COUNT
  # ==========================================================

  def detect_cpu_count

    if File.exist?('/proc/cpuinfo')

      count =
        File.readlines(
          '/proc/cpuinfo'
        ).count do |line|

          line.start_with?(
            'processor'
          )

        end


      return count if count > 0

    end


    1

  rescue

    1

  end


  # ==========================================================
  # MEMORY
  # ==========================================================

  def server_memory_percentage

    return 0 unless File.exist?('/proc/meminfo')


    total = nil

    available = nil


    File.readlines(
      '/proc/meminfo'
    ).each do |line|

      if line.start_with?('MemTotal:')

        total =
          line.split[1].to_f

      elsif line.start_with?('MemAvailable:')

        available =
          line.split[1].to_f

      end

    end


    return 0 if total.nil?

    return 0 if total <= 0

    return 0 if available.nil?


    used =
      total - available


    percentage =
      (
        used /
        total *
        100
      )


    percentage.round(1)


  rescue

    0

  end


  # ==========================================================
  # DISK
  # ==========================================================

  def server_disk_percentage

    output =
      `df -P -k / 2>/dev/null`


    lines =
      output.to_s.lines


    return 0 if lines.length < 2


    parts =
      lines.last.strip.split


    return 0 if parts.length < 5


    value =
      parts[4].to_s


    value =
      value.gsub(
        '%',
        ''
      )


    percentage =
      value.to_f


    if percentage < 0

      percentage = 0

    end


    if percentage > 100

      percentage = 100

    end


    percentage


  rescue

    0

  end


  # ==========================================================
  # SERVER INFORMATION
  # ==========================================================

  def server_information

    {

      :hostname =>
        server_hostname,

      :os =>
        server_os,

      :ruby =>
        RUBY_VERSION,

      :rails =>
        Rails.version,

      :redmine =>
        redmine_version,

      :cpu_cores =>
        detect_cpu_count,

      :uptime =>
        server_uptime,

      :disk =>
        server_disk_percentage

    }

  end


  # ==========================================================
  # HOSTNAME
  # ==========================================================

  def server_hostname

    if File.exist?('/etc/hostname')

      value =
        File.read(
          '/etc/hostname'
        ).strip


      return value unless value.empty?

    end


    `hostname 2>/dev/null`.to_s.strip


  rescue

    'Unknown'

  end


  # ==========================================================
  # OPERATING SYSTEM
  # ==========================================================

  def server_os

    if File.exist?('/etc/os-release')

      File.readlines(
        '/etc/os-release'
      ).each do |line|

        if line.start_with?('PRETTY_NAME=')

          return line
            .split('=', 2)[1]
            .to_s
            .strip
            .gsub('"', '')

        end

      end

    end


    if File.exist?('/etc/redhat-release')

      return File.read(
        '/etc/redhat-release'
      ).strip

    end


    if File.exist?('/etc/centos-release')

      return File.read(
        '/etc/centos-release'
      ).strip

    end


    'Linux'

  rescue

    'Linux'

  end


  # ==========================================================
  # REDMINE VERSION
  # ==========================================================

  def redmine_version

    if defined?(Redmine::VERSION)

      if Redmine::VERSION.respond_to?(:to_s)

        return Redmine::VERSION.to_s

      end

    end


    if defined?(Redmine::VERSION::STRING)

      return Redmine::VERSION::STRING

    end


    'Unknown'

  rescue

    'Unknown'

  end


  # ==========================================================
  # SERVER UPTIME
  # ==========================================================

  def server_uptime

    return 'Unknown' unless File.exist?('/proc/uptime')


    seconds =
      File.read(
        '/proc/uptime'
      ).split.first.to_f


    days =
      (seconds / 86400).floor


    hours =
      (
        seconds % 86400
      ) / 3600


    minutes =
      (
        seconds % 3600
      ) / 60


    if days > 0

      "#{days}d #{hours.floor}h"

    elsif hours >= 1

      "#{hours.floor}h #{minutes.floor}m"

    else

      "#{minutes.floor}m"

    end

  rescue

    'Unknown'

  end


  # ==========================================================
  # SAFE VALUE
  # ==========================================================

  def safe_value(value, length)

    value
      .to_s
      .slice(0, length)

  end


  # ==========================================================
  # CLEANUP
  # ==========================================================

  def cleanup_old_records

    UserActivity.cleanup_old_records(
      30
    )

  rescue StandardError => error

    Rails.logger.error(
      '[OnlineUsers] Cleanup error: ' +
      error.message.to_s
    )

  end

end
