class FlagAuditEvent < ApplicationRecord
  belongs_to :environment_feature_flag

  belongs_to :actor, class_name: "User"

  enum :action, {
    created: "created",
    updated: "updated",
    rule_added: "rule_added"
  }
end
