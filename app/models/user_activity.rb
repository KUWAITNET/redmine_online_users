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


  def self.online_count

    online.count

  end


  def self.cleanup_old_records(days)

    where(
      'last_seen < ?',
      days.to_i.days.ago
    ).delete_all

  end

end
