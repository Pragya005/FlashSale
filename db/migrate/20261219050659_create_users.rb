class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, id: :uuid do |t|
      t.string :name, null: false
      t.string :email_address, null: false
      t.string :password_digest, null: false
      t.string :role, default: :customer, null: false
      t.boolean :verified, default: false, null: false
      t.string :auth_token, null: false
      t.timestamps
    end
    add_index :users, :email_address, unique: true
    add_index :users, :auth_token, unique: true
    add_index :users, :verified
    add_index :users, :role
  end
end
