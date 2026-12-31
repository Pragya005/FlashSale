class ChangeColumnTypeOfEmailInUsers < ActiveRecord::Migration[8.1]
  def up
    enable_extension 'citext'
    change_column :users, :email_address, :citext
  end

  def down
    change_column :users, :email_address, :string
  end
end
