class AddAttributesToProducts < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :name, :string
    add_column :products, :description, :text
    add_column :products, :price, :decimal
    add_column :products, :stock_quantity, :integer
    add_reference :products, :category, null: false, foreign_key: true
  end
end
