// Monitoring with a coded threshold: alert when the urine dipstick for protein is + or more for at least 2 days.
// The threshold uses condition (the values that raise the alert), not range.

Instance: example43-proteinuria-monitoring
InstanceOf: BeReferralServiceRequestNursing
Title: "Example 43: Nursing - Proteinuria monitoring"
Description: "Daily urine dipstick for protein for 4 weeks, with an alert when the result is +, ++, +++ or ++++ for at least 2 days."
Usage: #example
* extension[validity].valuePeriod.start = "2026-12-07"
* extension[feedback].valueBoolean = true
* extension[performerType][+].valueCodeableConcept = https://www.ehealth.fgov.be/standards/fhir/core/CodeSystem/cd-hcparty#persnurse
* status = #active
* intent = #order
* category = $sct#9632001
* code = $sct#271346009 "Urine dipstick for protein"
* subject.identifier.system = "https://www.ehealth.fgov.be/standards/fhir/core/NamingSystem/ssin"
* subject.identifier.value = "99999999999"
* requester.reference = "PractitionerRole/DOCTOR-10829059004"
* authoredOn = "2026-12-07T10:00:00+01:00"
* reasonCode.text = "Surveillance d'une protéinurie"
* occurrenceTiming.repeat.boundsDuration = 4 'wk' "week"
* occurrenceTiming.repeat.frequency = 1
* occurrenceTiming.repeat.period = 1
* occurrenceTiming.repeat.periodUnit = #d
// Alert when proteinuria is + or ++ or +++ or ++++ for at least 2 days
* extension[BeExtMonitoringPlan].extension[parameter].valueCodeableConcept = http://loinc.org#20454-5 "Protein [Presence] in Urine by Test strip"
* extension[BeExtMonitoringPlan].extension[threshold].extension[condition][0].valueCodeableConcept = $sct#260347006 "+"
* extension[BeExtMonitoringPlan].extension[threshold].extension[condition][+].valueCodeableConcept = $sct#260348001 "++"
* extension[BeExtMonitoringPlan].extension[threshold].extension[condition][+].valueCodeableConcept = $sct#260349009 "+++"
* extension[BeExtMonitoringPlan].extension[threshold].extension[condition][+].valueCodeableConcept = $sct#260350009 "++++"
* extension[BeExtMonitoringPlan].extension[threshold].extension[sustainedFor].valueDuration = 2 'd' "days"
