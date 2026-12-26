class CreateAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :addresses do |t|
      t.string :house_no, null: false
      t.string :street
      t.string :city, null: false
      t.string :state, null: false
      t.string :country, null: false
      t.string :postal_code, null: false
      t.string :landmark
      t.string :save_as, null: false
      t.string :phone_no, null: false
      t.string :alternate_phone_no
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :addresses, [:country, :state, :city]
    add_index :addresses, :postal_code
  end
end
