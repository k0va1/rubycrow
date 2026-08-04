class AddTierToBlogs < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_column :blogs, :tier, :integer, default: 2, null: false
    add_index :blogs, :tier, algorithm: :concurrently
  end
end
