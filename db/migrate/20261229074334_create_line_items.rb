class CreateLineItems < ActiveRecord::Migration[8.1]
  def change
    create_table :line_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.decimal :price, precision: 10, scale: 2
      t.references :deal, null: false, foreign_key: true

      t.timestamps
    end

    add_index :line_items, [:cart_id, :deal_id], unique: true
  end
end
