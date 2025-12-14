class CreateFlagRules < ActiveRecord::Migration[8.1]
  def change
    create_table :flag_rules do |t|
      t.references :environment_feature_flag, null: false, foreign_key: true
      t.string :rule_type, null: false
      t.string :operator, null: false
      t.string :value, null: false
      t.integer :priority, null: false, default: 0

      t.timestamps
    end

    add_index :flag_rules,
              [ :environment_feature_flag_id, :priority ],
              name: "idx_flag_rules_priority"
  end
end
