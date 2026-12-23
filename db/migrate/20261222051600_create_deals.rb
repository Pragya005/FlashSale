class CreateDeals < ActiveRecord::Migration[8.1]
  def change
    create_table :deals do |t|
      t.string :title, null: false
      t.string :permalink, null: false
      t.text :description, null: false
      t.decimal :price, null: false
      t.decimal :discounted_price, null: false
      t.integer :quantity, default: 0, null: false
      t.string :status, default: :draft, null: false
      t.decimal :tax_percentage, precision: 5, scale: 2, null: false, default: 0
      t.timestamp :publishes_at, null: false
      t.boolean :publishable, default: false
      t.timestamp :expires_at
      t.timestamps
    end
    add_index :deals, :title
    add_index :deals, :permalink, unique: true
    add_index :deals, :publishes_at
    add_index :deals, :status
    add_index :deals, :publishable
  end
end
