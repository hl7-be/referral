Invariant: be-inv-model-monitoring-threshold
Description: "A threshold of the monitoring plan has either a range or one or more conditions, not both"
Severity: #error
Expression: "range.exists() xor condition.exists()"
