// Mock-up "Soins respiratoires" (nursing prescription mock-ups, 23/10/2026):
// 2 prestations ticked, with different schedules: airway suction and oxygen administration.
// One RequestGroup with 2 contained ServiceRequests (intent = option). The oxygen is a contained Medication,
// referenced from orderDetail; no MedicationRequest.

RuleSet: Example42Common
* subject.identifier.system = "https://www.ehealth.fgov.be/standards/fhir/core/NamingSystem/ssin"
* subject.identifier.value = "99999999999"
* authoredOn = "2026-10-23T10:00:00+02:00"
* reasonCode.text = "BPCO avec encombrement bronchique"
* extension[validity].valuePeriod.start = "2026-10-23"
* extension[feedback].valueBoolean = false
* extension[performerType][+].valueCodeableConcept = https://www.ehealth.fgov.be/standards/fhir/core/CodeSystem/cd-hcparty#persnurse

RuleSet: Example42Action
* insert Example42Common
* status = #active
* intent = #option
* category = $sct#9632001
* requester.reference = "PractitionerRole/DOCTOR-10829059004"

Instance: example42-suction
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "suction"
* insert Example42Action
* identifier[SHORT].value = "H2L6QN"
* code = $sct#427391006 "Clearance of secretions of respiratory tract"
* orderDetail[0].extension[parameterFocus].extension[_datatype].valueString = "CodeableReference"
* orderDetail[0].extension[parameterFocus].extension[concept].valueCodeableConcept.text = "Sonde d'aspiration"
* orderDetail[0].extension[parameter][0].extension[code].valueCodeableConcept.text = "Calibre de la sonde d'aspiration (CH)"
* orderDetail[0].extension[parameter][0].extension[value].valueQuantity = 14 '[Ch]' "CH"
* occurrenceTiming.repeat.boundsDuration = 2 'wk' "week"
* occurrenceTiming.repeat.frequency = 3
* occurrenceTiming.repeat.period = 1
* occurrenceTiming.repeat.periodUnit = #d
* occurrenceTiming.repeat.count = 42
// "Raison médicale": mandatory from 2 sessions a day
* note[+].extension[https://www.ehealth.fgov.be/standards/fhir/core/StructureDefinition/be-ext-codeableconcept].valueCodeableConcept = $sct#410666004
* note[=].text = "Encombrement bronchique important nécessitant des aspirations répétées"

Instance: example42-oxygen-medication
InstanceOf: Medication
Usage: #inline
* id = "oxygen-medication"
* code.text = "Oxygène"

Instance: example42-oxygen
InstanceOf: BeReferralServiceRequestNursing
Usage: #inline
* id = "oxygen"
* insert Example42Action
* identifier[SHORT].value = "N7B4VS"
* code = $sct#57485005 "Oxygen therapy"
// The oxygen and how it is given
* orderDetail[0].extension[parameterFocus].extension[_datatype].valueString = "CodeableReference"
* orderDetail[0].extension[parameterFocus].extension[reference].valueReference = Reference(example42-oxygen-medication)
* orderDetail[0].extension[parameter][0].extension[code].valueCodeableConcept.text = "Débit d'oxygène"
* orderDetail[0].extension[parameter][0].extension[value].valueQuantity = 2 'L/min' "L/min"
* orderDetail[0].extension[parameter][1].extension[code].valueCodeableConcept.text = "Le débit peut être augmenté en cas d'effort physique ou d'essoufflement"
* orderDetail[0].extension[parameter][1].extension[value].valueBoolean = true
* orderDetail[0].extension[parameter][2].extension[code].valueCodeableConcept.text = "Débit maximal autorisé"
* orderDetail[0].extension[parameter][2].extension[value].valueQuantity = 3 'L/min' "L/min"
* orderDetail[0].extension[parameter][3].extension[code].valueCodeableConcept.text = "Modalité d'administration"
* orderDetail[0].extension[parameter][3].extension[value].valueCodeableConcept.text = "Plage horaire"
// *TODO* "Plage horaire de 22:00 à 07:00": on hold (parameter with a Period or a code, or a Timing)
// "Cible de saturation 88 – 92 %"
* extension[BeExtMonitoringPlan].extension[parameter].valueCodeableConcept = http://loinc.org#59408-5 "Oxygen saturation in Arterial blood by Pulse oximetry"
* extension[BeExtMonitoringPlan].extension[targetRange].valueRange.low = 88 '%' "%"
* extension[BeExtMonitoringPlan].extension[targetRange].valueRange.high = 92 '%' "%"
// Moyen d'administration
* orderDetail[1].extension[parameterFocus].extension[_datatype].valueString = "CodeableReference"
* orderDetail[1].extension[parameterFocus].extension[concept].valueCodeableConcept = $sct#261974006 "Nasal prongs"
// Nurse visits, not the oxygen schedule
* occurrenceTiming.repeat.boundsDuration = 3 'mo' "month"
* occurrenceTiming.repeat.frequency = 1
* occurrenceTiming.repeat.period = 1
* occurrenceTiming.repeat.periodUnit = #d
* occurrenceTiming.repeat.count = 90

Instance: example42-respiratory-care
InstanceOf: BeReferralRequestGroup
Title: "Example 42: Nursing - Grouped respiratory care"
Description: "Respiratory care: airway suction 3 times a day for 2 weeks (suction catheter CH 14), and oxygen administration (2 L/min, up to 3 L/min on effort, nasal prongs) with a daily visit for 3 months. One prescription with 2 actions, each a contained ServiceRequest; the oxygen is a contained Medication."
Usage: #example
* contained[+] = example42-suction
* contained[+] = example42-oxygen-medication
* contained[+] = example42-oxygen
* insert Example42Common
* identifier[SHORT].value = "B5R9WM"
* status = #active
* intent = #order
* extension[category].valueCodeableConcept = $sct#9632001
* code = $sct#53950000 "Respiratory therapy"
* author.reference = "PractitionerRole/DOCTOR-10829059004"
* action[+].id = "suction"
* action[=].resource = Reference(example42-suction)
* action[+].id = "oxygen"
* action[=].resource = Reference(example42-oxygen)

// *TODO* the status of the Tasks for "Disponible" is not defined yet
RuleSet: Example42Task
* status = #requested
* intent = #order
* authoredOn = "2026-10-23T10:00:00+02:00"
* for.identifier.system = "https://www.ehealth.fgov.be/standards/fhir/core/NamingSystem/ssin"
* for.identifier.value = "99999999999"

Instance: example42-task
InstanceOf: BeReferralTask
Title: "Example 42: Task for the grouped respiratory care"
Description: "Upper Task for the whole prescription of example 42."
Usage: #example
* insert Example42Task
* focus = Reference(example42-respiratory-care)

Instance: example42-task-suction
InstanceOf: BeReferralTask
Title: "Example 42: Task for the airway suction"
Description: "Lower Task for the suction action of example 42."
Usage: #example
* insert Example42Task
* partOf = Reference(example42-task)
* focus.reference = "RequestGroup/example42-respiratory-care#suction"

Instance: example42-task-oxygen
InstanceOf: BeReferralTask
Title: "Example 42: Task for the oxygen administration"
Description: "Lower Task for the oxygen action of example 42."
Usage: #example
* insert Example42Task
* partOf = Reference(example42-task)
* focus.reference = "RequestGroup/example42-respiratory-care#oxygen"
