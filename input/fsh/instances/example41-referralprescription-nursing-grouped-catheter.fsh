// Mock-up "Soins de cathéter" (nursing prescription mock-ups, 23/10/2026):
// PICC line, 3 prestations with the same frequency (1x/week) and duration (3 months, 13 sessions),
// shown as one prescription. One RequestGroup with 3 contained ServiceRequests (intent = option).
// *TODO* the screen shows one identifier (M4R8TB) for the 3 prestations: confirm that it is the group's.

RuleSet: Example41Common
* subject.identifier.system = "https://www.ehealth.fgov.be/standards/fhir/core/NamingSystem/ssin"
* subject.identifier.value = "99999999999"
* authoredOn = "2026-10-23T10:00:00+02:00"
* reasonCode.text = "Patient sous traitement nécessitant l'utilisation et l'entretien régulier d'un cathéter central de type PICC"
* extension[validity].valuePeriod.start = "2026-10-23"
* extension[feedback].valueBoolean = false
* extension[performerType][+].valueCodeableConcept = https://www.ehealth.fgov.be/standards/fhir/core/CodeSystem/cd-hcparty#persnurse

RuleSet: Example41Action
* insert Example41Common
* status = #active
* intent = #option
* category = $sct#9632001
* requester.reference = "PractitionerRole/DOCTOR-10829059004"
* orderDetail[0].extension[parameterFocus].extension[_datatype].valueString = "CodeableReference"
* orderDetail[0].extension[parameterFocus].extension[concept].valueCodeableConcept = $sct#398176008 "Peripherally inserted central catheter"
* occurrenceTiming.repeat.boundsDuration = 3 'mo' "month"
* occurrenceTiming.repeat.frequency = 1
* occurrenceTiming.repeat.period = 1
* occurrenceTiming.repeat.periodUnit = #wk
* occurrenceTiming.repeat.count = 13

Instance: example41-monitoring
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "monitoring"
* insert Example41Action
* identifier[SHORT].value = "K3P9VD"
* code = BeTempRequestedService#tmp-moni-eter-9 "Monitoring catheter"

Instance: example41-flush
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "flush"
* insert Example41Action
* identifier[SHORT].value = "L6W2TF"
* code = $sct#175852005 "Flushing of central line"

Instance: example41-dressing
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "dressing"
* insert Example41Action
* identifier[SHORT].value = "Q8D5HJ"
* code = BeTempRequestedService#tmp-dres-eter-4 "Dressing change catheter"

Instance: example41-catheter-care
InstanceOf: BeReferralRequestGroup
Title: "Example 41: Nursing - Grouped catheter care"
Description: "Care of a PICC line: weekly monitoring, flush and dressing change for 3 months (13 sessions). One prescription with 3 actions, each a contained ServiceRequest."
Usage: #example
* contained[+] = example41-monitoring
* contained[+] = example41-flush
* contained[+] = example41-dressing
* insert Example41Common
* identifier[SHORT].value = "M4R8TB"
* status = #active
* intent = #order
* extension[category].valueCodeableConcept = $sct#9632001
* code = $sct#276272002 "Catheter procedure"
* author.reference = "PractitionerRole/DOCTOR-10829059004"
* action[+].id = "monitoring"
* action[=].resource = Reference(example41-monitoring)
* action[+].id = "flush"
* action[=].resource = Reference(example41-flush)
* action[+].id = "dressing"
* action[=].resource = Reference(example41-dressing)

// *TODO* the status of the Tasks for "Disponible" is not defined yet
RuleSet: Example41Task
* status = #requested
* intent = #order
* authoredOn = "2026-10-23T10:00:00+02:00"
* for.identifier.system = "https://www.ehealth.fgov.be/standards/fhir/core/NamingSystem/ssin"
* for.identifier.value = "99999999999"

Instance: example41-task
InstanceOf: BeReferralTask
Title: "Example 41: Task for the grouped catheter care"
Description: "Upper Task for the whole prescription of example 41."
Usage: #example
* insert Example41Task
* focus = Reference(example41-catheter-care)

Instance: example41-task-monitoring
InstanceOf: BeReferralTask
Title: "Example 41: Task for the catheter monitoring"
Description: "Lower Task for the monitoring action of example 41."
Usage: #example
* insert Example41Task
* partOf = Reference(example41-task)
* focus.reference = "RequestGroup/example41-catheter-care#monitoring"

Instance: example41-task-flush
InstanceOf: BeReferralTask
Title: "Example 41: Task for the catheter flush"
Description: "Lower Task for the flush action of example 41."
Usage: #example
* insert Example41Task
* partOf = Reference(example41-task)
* focus.reference = "RequestGroup/example41-catheter-care#flush"

Instance: example41-task-dressing
InstanceOf: BeReferralTask
Title: "Example 41: Task for the catheter dressing change"
Description: "Lower Task for the dressing change action of example 41."
Usage: #example
* insert Example41Task
* partOf = Reference(example41-task)
* focus.reference = "RequestGroup/example41-catheter-care#dressing"
