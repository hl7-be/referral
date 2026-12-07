Logical: BeModelTelemonitoringPrescription
Parent: BeModelReferralPrescription
Description: "Data model for the telemonitoring prescription."
Characteristics: #can-be-target


//* measurementSchedule 0..1 Timing "Monitoring duration and (optional) measurement frequency"

* monitoringPlan 1..* Base "Parameter to monitor"
  * parameter 1..1 CodeableConcept "What is measured (LOINC)"
    // 29463-7 Body weight, 8480-6 Systolic BP, 8462-4 Diastolic BP, 8867-4 Heart rate
  * baseline 0..1 Reference(Observation) "Baseline/reference measurement the rules are evaluated against (e.g. reference weight 80 kg)"
  * threshold 0..* Base "Alert threshold: a numeric range (BP, HR) or coded conditions (e.g. proteinuria)"
    * range 0..1 Range "Alert when the value is outside this range (max and/or min values, with unit)"
    * condition 0..* CodeableConcept "Alert when the coded value is one of these (e.g. proteinuria +, ++, +++, ++++)"
    * sustainedFor 0..1 Duration "Trigger only if breached for this long (e.g. 3 days)"
  
  // targetRange is the clinically *desired* range (the goal, e.g. SpO2 88-92 % or systolic BP 110-130 mmHg),
  // distinct from `threshold.range`, the *breach* range that fires an alert (e.g. >160 or <90).
  * targetRange 0..1 Range "Clinically desired range (e.g. SpO2 88-92 %)"


  // In the FHIR profile, the two slots below collapse into a single signed
  // `change` Ratio (positive numerator = increase, negative = decrease).
  * maxIncrease 0..* Ratio "Max allowed increase per time window (e.g. 2 kg / 7 d)"
  * maxDecrease 0..* Ratio "Max allowed decrease per time window (e.g. 3 kg / 14 d)"

* monitoringPlan.threshold obeys be-inv-model-monitoring-threshold
