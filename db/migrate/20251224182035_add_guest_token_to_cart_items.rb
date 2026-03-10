class AddGuestTokenToCartItems < ActiveRecord::Migration[8.0]
  def change
    add_column :cart_items, :guest_token, :string
    add_index :cart_items, :guest_token
    change_column_null :cart_items, :user_id, true # Add this now!
  end
end