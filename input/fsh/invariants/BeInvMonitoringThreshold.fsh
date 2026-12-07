Invariant: be-inv-monitoring-threshold
Description: "A threshold has either a range or one or more conditions, not both"
Severity: #error
Expression: "extension('range').exists() xor extension('condition').exists()"
