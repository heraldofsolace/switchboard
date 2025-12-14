class CreateEnvironmentFeatureFlags < ActiveRecord::Migration[8.1]
  def change
    create_table :environment_feature_flags do |t|
      t.references :environment, null: false, foreign_key: true
      t.references :feature_flag, null: false, foreign_key: true
      t.boolean :enabled, null: false, default: false
      t.integer :rollout, null: false, default: 0
      t.bigint :updated_by_id, null: false

      t.timestamps
    end

    add_index :environment_feature_flags,
              [ :environment_id, :feature_flag_id ],
              unique: true,
              name: "idx_env_feature_flag_uniqueness"

    add_foreign_key :environment_feature_flags,
                    :users,
                    column: :updated_by_id

    add_check_constraint :environment_feature_flags,
                          "rollout >= 0 AND rollout <= 100",
                          name: "rollout_percentage_check"
  end
end
