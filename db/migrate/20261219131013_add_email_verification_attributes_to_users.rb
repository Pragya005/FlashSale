class AddEmailVerificationAttributesToUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :verified, :boolean
    add_column :users, :verification_token, :string
    add_column :users, :verification_sent_at, :timestamp
    add_column :users, :verified_at, :timestamp

    add_index :users, :verification_token, unique: true
  end
end
