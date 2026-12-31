# frozen_string_literal: true

class CreateUserActivities < ActiveRecord::Migration[7.2]

  def self.up

    unless table_exists?(:user_activity)

      create_table :user_activity do |t|

        t.integer :user_id,
                  :null => false

        t.datetime :last_seen,
                   :null => false

        t.string :current_url,
                 :limit => 500

        t.string :ip_address,
                 :limit => 45

        t.string :browser,
                 :limit => 255

        t.datetime :created_at

        t.datetime :updated_at

      end

    end


    unless index_exists?(:user_activity, :user_id)

      add_index(
        :user_activity,
        :user_id,
        :unique => true
      )

    end


    unless index_exists?(:user_activity, :last_seen)

      add_index(
        :user_activity,
        :last_seen
      )

    end

  end


  def self.down

    if table_exists?(:user_activity)

      drop_table :user_activity

    end

  end

end
