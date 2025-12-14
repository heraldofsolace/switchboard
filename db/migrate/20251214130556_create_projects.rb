class CreateProjects < ActiveRecord::Migration[8.1]
  def change
    create_table :projects do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.string :key, null: false

      t.timestamps
    end

    add_index :projects, [ :account_id, :key ], unique: true
  end
end
