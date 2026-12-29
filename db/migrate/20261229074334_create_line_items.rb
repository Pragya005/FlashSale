class CreateLineItems < ActiveRecord::Migration[8.1]
  def change
    create_table :line_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.decimal :price
      t.references :deal, null: false, foreign_key: true

      t.timestamps
    end
  end
end
