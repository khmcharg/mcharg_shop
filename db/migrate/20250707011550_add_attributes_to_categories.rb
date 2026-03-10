class AddAttributesToCategories < ActiveRecord::Migration[8.0]
  def change
    add_column :categories, :name, :string
    add_column :categories, :slug, :string
    add_column :categories, :description, :text
  end
end
