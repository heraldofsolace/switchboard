class CreateFlagAuditEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :flag_audit_events do |t|
      t.references :environment_feature_flag, null: false, foreign_key: true
      t.bigint :actor_id, null: false
      t.string :action, null: false
      t.jsonb :before_state
      t.jsonb :after_state

      t.timestamps
    end

    add_foreign_key :flag_audit_events,
                    :users,
                    column: :actor_id

    add_index :flag_audit_events, :action
    add_index :flag_audit_events, :created_at
  end
end
