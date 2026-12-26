class CreateDeals < ActiveRecord::Migration[8.1]
  def change
    create_table :deals do |t|
      t.string :title, null: false
      t.string :permalink, null: false
      t.text :description
      t.decimal :price
      t.decimal :discounted_price
      t.integer :quantity, default: 0
      t.string :status, default: :draft
      t.decimal :tax_percentage, precision: 5, scale: 2
      t.date :publishes_on
      t.boolean :publishable, default: false
      t.timestamps
    end
    add_index :deals, :title
    add_index :deals, :permalink, unique: true
    add_index :deals, :publishes_on
    add_index :deals, :status
    add_index :deals, :publishable
  end
end
