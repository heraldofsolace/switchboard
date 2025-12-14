class CreateFeatureFlags < ActiveRecord::Migration[8.1]
  def change
    create_table :feature_flags do |t|
      t.references :project, null: false, foreign_key: true
      t.string :key, null: false
      t.text :description
      t.datetime :archived_at

      t.timestamps
    end

    add_index :feature_flags, [ :project_id, :key ], unique: true
    add_index :feature_flags, :archived_at
  end
end
