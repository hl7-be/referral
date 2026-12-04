Profile: BeReferralServiceRequestNursing
Parent: BeReferralServiceRequest
Id: be-referral-servicerequest-nursing
Description: "The nursing profile, generic version. Please note the nursing referral for medication does NOT depend on this generic version but is a FHIR prodfile on a different FHIR resource (MedicationRequest)"
* ^status = #active
// * ^url = "https://www.ehealth.fgov.be/standards/fhir/drp/StructureDefinition/be-referral-servicerequest-nursing"
// * ^date = "2021-07-15T08:52:50+00:00"
// * ^publisher = "HL7 Belgium"
// * ^contact[0].name = "HL7 Belgium"
// * ^contact[=].telecom.system = #url
// * ^contact[=].telecom.value = "http://hl7belgium.org"
// * ^contact[+].name = "Message-Structure"
// * ^contact[=].telecom.system = #email
// * ^contact[=].telecom.value = "message-structure@ehealth.fgov.be"
// * ^contact[=].telecom.use = #work
// * ^jurisdiction = $jurisdiction#BE "Belgium"
* category.coding.system = "http://snomed.info/sct" (exactly)
* category.coding.code = #9632001 (exactly)
* code 1..
* code from be-vs-requested-services-nurse (example)
* code ^binding.description = "The actual valueset will be provided when a terminology package is available. For current guidance, see the included [ValueSet](ValueSet-be-vs-requested-services-nurse.html)."
* orderDetail ^short = "Details of the nursing activity"
* orderDetail.extension contains
    http://hl7.org/fhir/5.0/StructureDefinition/extension-ServiceRequest.orderDetail.parameterFocus named parameterFocus 0..1 MS and
    http://hl7.org/fhir/5.0/StructureDefinition/extension-ServiceRequest.orderDetail.parameter named parameter 0..* MS
* orderDetail.extension[parameterFocus] ^short = "What the details apply to: a device type (e.g. catheter), or a contained Medication (e.g. oxygen)"
* orderDetail.extension[parameter] ^short = "A detail and its value (e.g. calibre CH 14, oxygen flow 2 L/min)"
* orderDetail.extension[parameter] ^comment = "*TODO* code system for the parameter codes: the R5 codes (catheter-insertion, device-settings, ...) do not cover these."
* orderDetail from be-vs-requested-services-nurse-detail (example)
* orderDetail ^binding.description = "The actual valueset will be provided when a terminology package is available. For current guidance, see the included [ValueSet](ValueSet-be-vs-requested-services-nurse-detail.html)."
* supportingInfo MS
* note MS
* occurrenceTiming.repeat.count MS
* occurrenceTiming.repeat.frequency MS
* occurrenceTiming.repeat.duration MS
* occurrenceTiming.repeat.durationUnit MS
* occurrenceTiming.repeat.when MS
* occurrenceTiming.repeat.boundsDuration MS
* quantityQuantity.value MS
* quantityQuantity.code MS
* quantityQuantity.system MS
* requester MS
* subject MS
* authoredOn MS
* extension[validity] MS
* extension[feedback] MS
* extension[latest] MS
* extension[performerType] MS
* extension[device] MS
* reasonCode 0..1 MS
* basedOn MS
* basedOn only Reference(ServiceRequest or MedicationRequest)
* occurrenceTiming MS
* occurrence[x] only Timing
* bodySite MS
