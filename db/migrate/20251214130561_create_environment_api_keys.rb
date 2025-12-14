class CreateEnvironmentApiKeys < ActiveRecord::Migration[8.1]
  def change
    create_table :environment_api_keys do |t|
      t.references :environment, null: false, foreign_key: true
      t.string :token, null: false
      t.datetime :revoked_at
      t.datetime :last_used_at

      t.timestamps
    end

    add_index :environment_api_keys, :token, unique: true
    add_index :environment_api_keys, :revoked_at
  end
end
