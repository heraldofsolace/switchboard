module Switchboard
  EvaluationResult = Struct.new(
    :value,
    :reason,
    :rule,
    :rollout,
    :bucket,
    keyword_init: true
  )
end
