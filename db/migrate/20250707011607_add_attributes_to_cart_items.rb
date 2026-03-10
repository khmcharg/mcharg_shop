class AddAttributesToCartItems < ActiveRecord::Migration[8.0]
  def change
    add_reference :cart_items, :user, null: false, foreign_key: true
    add_reference :cart_items, :product, null: false, foreign_key: true
    add_column :cart_items, :quantity, :integer
  end
end
