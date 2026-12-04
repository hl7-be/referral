// Mock-up "Soins urogénitaux" (nursing prescription mock-ups, 23/10/2026):
// sondage vésical transurétral, cathéter à demeure CH 14. The prescriber ticks 4 natures of care,
// which are created together: placement, surveillance, remplacement, retrait.
// One RequestGroup with 4 contained ServiceRequests (intent = option), each with its own code and identifier[SHORT].
// The Tasks are created by the management system: one upper Task for the group, one lower Task per action.

RuleSet: Example40Common
* subject.identifier.system = "https://www.ehealth.fgov.be/standards/fhir/core/NamingSystem/ssin"
* subject.identifier.value = "99999999999"
* authoredOn = "2026-10-23T10:00:00+02:00"
* reasonCode.text = "Rétention urinaire chronique sur hypertrophie bénigne de la prostate"
* extension[validity].valuePeriod.start = "2026-10-23"
* extension[feedback].valueBoolean = true
* extension[performerType][+].valueCodeableConcept = https://www.ehealth.fgov.be/standards/fhir/core/CodeSystem/cd-hcparty#persnurse

RuleSet: Example40Action
* insert Example40Common
* status = #active
* intent = #option
* category = $sct#9632001
* requester.reference = "PractitionerRole/DOCTOR-10829059004"
// Catheter type and calibre, repeated on each action ("reprises dans chaque prescription")
* orderDetail[0].extension[parameterFocus].extension[_datatype].valueString = "CodeableReference"
* orderDetail[0].extension[parameterFocus].extension[concept].valueCodeableConcept = $sct#23973005 "Indwelling urinary catheter"
* orderDetail[0].extension[parameter][0].extension[code].valueCodeableConcept.text = "Calibre du cathéter (Charrière-CH)"
* orderDetail[0].extension[parameter][0].extension[value].valueQuantity = 14 '[Ch]' "CH"

Instance: example40-placement
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "placement"
* insert Example40Action
* identifier[SHORT].value = "P9W3HD"
* code = $sct#410021007 "Insertion of urethral catheter"
* occurrenceTiming.event = "2026-10-30"
* occurrenceTiming.repeat.count = 1

Instance: example40-surveillance
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "surveillance"
* insert Example40Action
* identifier[SHORT].value = "R2K7MA"
* code = BeTempRequestedService#tmp-blad-sion-4 "bladder tube supervision"
// "Jusqu'au retrait (15/01/2027)": the computed date stays on the request, the dependency is in relatedAction
* occurrenceTiming.repeat.boundsPeriod.start = "2026-10-30"
* occurrenceTiming.repeat.boundsPeriod.end = "2027-01-15"
* occurrenceTiming.repeat.frequency = 1
* occurrenceTiming.repeat.period = 1
* occurrenceTiming.repeat.periodUnit = #wk
* occurrenceTiming.repeat.count = 11

Instance: example40-replacement
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "replacement"
* insert Example40Action
* identifier[SHORT].value = "T5N8QB"
* code = $sct#176192000 "Change of urethral catheter"
* occurrenceTiming.repeat.boundsPeriod.start = "2026-11-27"
* occurrenceTiming.repeat.boundsPeriod.end = "2027-01-15"
* occurrenceTiming.repeat.frequency = 1
* occurrenceTiming.repeat.period = 4
* occurrenceTiming.repeat.periodUnit = #wk
* occurrenceTiming.repeat.count = 2

Instance: example40-removal
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "removal"
* insert Example40Action
* identifier[SHORT].value = "W3H6LC"
* code = $sct#55449009 "Removal of urethral catheter"
* occurrenceTiming.event = "2027-01-15"
* occurrenceTiming.repeat.count = 1

Instance: example40-urogenital-care
InstanceOf: BeReferralRequestGroup
Title: "Example 40: Nursing - Grouped urogenital care"
Description: "Urogenital care for an indwelling transurethral bladder catheter (CH 14): placement on 30/10/2026, weekly monitoring and replacement every 4 weeks until removal on 15/01/2027. One prescription with 4 actions, each a contained ServiceRequest with its own identifier."
Usage: #example
* contained[+] = example40-placement
* contained[+] = example40-surveillance
* contained[+] = example40-replacement
* contained[+] = example40-removal
* insert Example40Common
* identifier[SHORT].value = "G7U4XN"
* status = #active
* intent = #order
* extension[category].valueCodeableConcept = $sct#9632001
* code = $sct#118674002 "Procedure on genitourinary system"
* author.reference = "PractitionerRole/DOCTOR-10829059004"
* action[+].id = "placement"
* action[=].resource = Reference(example40-placement)
* action[+].id = "surveillance"
* action[=].relatedAction[+].actionId = "placement"
* action[=].relatedAction[=].relationship = #after-end
* action[=].relatedAction[+].actionId = "removal"
* action[=].relatedAction[=].relationship = #before-start
* action[=].resource = Reference(example40-surveillance)
* action[+].id = "replacement"
* action[=].relatedAction[+].actionId = "placement"
* action[=].relatedAction[=].relationship = #after-end
* action[=].relatedAction[+].actionId = "removal"
* action[=].relatedAction[=].relationship = #before-start
* action[=].resource = Reference(example40-replacement)
* action[+].id = "removal"
* action[=].resource = Reference(example40-removal)

// *TODO* the status of the Tasks for "Disponible" is not defined yet
RuleSet: Example40Task
* status = #requested
* intent = #order
* authoredOn = "2026-10-23T10:00:00+02:00"
* for.identifier.system = "https://www.ehealth.fgov.be/standards/fhir/core/NamingSystem/ssin"
* for.identifier.value = "99999999999"

Instance: example40-task
InstanceOf: BeReferralTask
Title: "Example 40: Task for the grouped urogenital care"
Description: "Upper Task for the whole prescription of example 40: cancelling it ends all the actions."
Usage: #example
* insert Example40Task
* focus = Reference(example40-urogenital-care)

Instance: example40-task-placement
InstanceOf: BeReferralTask
Title: "Example 40: Task for the catheter placement"
Description: "Lower Task for the placement action of example 40."
Usage: #example
* insert Example40Task
* partOf = Reference(example40-task)
* focus.reference = "RequestGroup/example40-urogenital-care#placement"

Instance: example40-task-surveillance
InstanceOf: BeReferralTask
Title: "Example 40: Task for the catheter monitoring"
Description: "Lower Task for the monitoring action of example 40."
Usage: #example
* insert Example40Task
* partOf = Reference(example40-task)
* focus.reference = "RequestGroup/example40-urogenital-care#surveillance"

Instance: example40-task-replacement
InstanceOf: BeReferralTask
Title: "Example 40: Task for the catheter replacement"
Description: "Lower Task for the replacement action of example 40."
Usage: #example
* insert Example40Task
* partOf = Reference(example40-task)
* focus.reference = "RequestGroup/example40-urogenital-care#replacement"

Instance: example40-task-removal
InstanceOf: BeReferralTask
Title: "Example 40: Task for the catheter removal"
Description: "Lower Task for the removal action of example 40."
Usage: #example
* insert Example40Task
* partOf = Reference(example40-task)
* focus.reference = "RequestGroup/example40-urogenital-care#removal"
