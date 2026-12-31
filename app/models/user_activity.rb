# frozen_string_literal: true

class UserActivity < ActiveRecord::Base

  self.table_name = 'user_activity'


  ONLINE_TIMEOUT = 5.minutes


  belongs_to :user


  validates_presence_of :user_id

  validates_presence_of :last_seen


  scope :online,
        lambda {
          where(
            'last_seen >= ?',
            ONLINE_TIMEOUT.ago
          )
        }


  scope :recent,
        lambda {
          order(
            'last_seen DESC'
          )
        }


  def online?

    last_seen >= ONLINE_TIMEOUT.ago

  end


  # Strip query strings and fragments from new heartbeats and older stored URLs.
  def self.page_path(value)
    path = value.to_s.split(/[?#]/, 2).first
    path.first(500) if path&.start_with?('/') && !path.start_with?('//')
  end

  def self.cleanup_old_records(days)

    where(
      'last_seen < ?',
      days.to_i.days.ago
    ).delete_all

  end

end
