# frozen_string_literal: true

class OnlineUsersController < ApplicationController

  before_action :require_login
  before_action :authorize_global, only: %i[index statistics]

  def index
    @total_users = visible_users.count
    @online_activities = visible_activities.online.recent.includes(:user)
    @online_count = @online_activities.length
    @offline_count = [@total_users - @online_count, 0].max
    @online_percentage = @total_users.zero? ? 0 : (100.0 * @online_count / @total_users).round(1)
    @recent_activities = visible_activities.recent.includes(:user).limit(100)
    @server_info = server_information if User.current.admin?
    cleanup_old_records
  end

  def heartbeat
    activity = UserActivity.find_or_initialize_by(user_id: User.current.id)
    activity.update!(
      last_seen: Time.current,
      current_url: UserActivity.page_path(params[:current_url]),
      ip_address: request.remote_ip.to_s.first(45),
      browser: request.user_agent.to_s.first(255)
    )
    render json: { success: true, last_seen: activity.last_seen }
  end

  def statistics
    data = {
      success: true, time: Time.current.to_i,
      online_users: visible_activities.online.count, total_users: visible_users.count
    }
    if User.current.admin?
      data.merge!(cpu: server_cpu_load, memory: server_memory_percentage, disk: server_disk_percentage)
    end
    render json: data
  end

  private

  def visible_users
    @visible_users ||= User.active.visible(User.current)
  end

  def visible_activities
    UserActivity.where(user_id: visible_users.select(:id))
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
