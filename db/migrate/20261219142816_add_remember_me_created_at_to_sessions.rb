class AddRememberMeCreatedAtToSessions < ActiveRecord::Migration[8.1]
  def change
    add_column :sessions, :remember_me_created_at, :timestamp
  end
end
