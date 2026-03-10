class AddAttributesToOrderItems < ActiveRecord::Migration[8.0]
  def change
    add_reference :order_items, :order, null: false, foreign_key: true
    add_reference :order_items, :product, null: false, foreign_key: true
    add_column :order_items, :quantity, :integer
    add_column :order_items, :price, :decimal
  end
end
