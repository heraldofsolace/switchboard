class AddArchivedAtToEnvironments < ActiveRecord::Migration[8.1]
  def change
    add_column :environments, :archived_at, :datetime
    add_index :environments, :archived_at
  end
end
