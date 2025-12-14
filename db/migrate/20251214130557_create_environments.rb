class CreateEnvironments < ActiveRecord::Migration[8.1]
  def change
    create_table :environments do |t|
      t.references :project, null: false, foreign_key: true
      t.string :name, null: false
      t.string :key, null: false
      t.boolean :protected, null: false, default: false

      t.timestamps
    end

    add_index :environments, [ :project_id, :key ], unique: true
  end
end
