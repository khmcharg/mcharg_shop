class AddAttributesToOrders < ActiveRecord::Migration[8.0]
  def change
    add_reference :orders, :user, null: false, foreign_key: true
    add_column :orders, :total_amount, :decimal
    add_column :orders, :status, :integer
    add_column :orders, :shipping_address, :text
    add_column :orders, :payment_method, :string
  end
end
