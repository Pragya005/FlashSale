class AddEmailVerificationAttributesToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :verification_sent_at, :timestamp
    add_column :users, :verified_at, :timestamp
  end
end