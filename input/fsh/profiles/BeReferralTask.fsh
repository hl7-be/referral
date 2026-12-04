Profile: BeReferralTask
Parent: Task
Id: be-referral-task
Description: "The task that is referred to in the referral prescription (this is the common task for the execution of the prescription). The subtasks per performer can be found in BePerformerTask"
* identifier ^slicing.discriminator.type = #value
* identifier ^slicing.discriminator.path = "system"
* identifier ^slicing.rules = #open
* identifier contains UHMEP 0..1 MS
* identifier[UHMEP] ^short = "Reference ID of the UHMEP once available there"
* identifier[UHMEP].system 1..
* identifier[UHMEP].system = "https://www.ehealth.fgov.be/standards/fhir/drp/NamingSystem/uhmep" (exactly)
* identifier[UHMEP].value 1..
* statusReason MS
* statusReason from BeVSTreatmentStatusReason (example)
* statusReason ^binding.description = "The actual valueset will be provided when a terminology package is available. For current guidance, see the included [ValueSet](ValueSet-be-vs-treatment-status-reason.html)."

* executionPeriod MS 
* executionPeriod ^short = "Start and end date of the treatment"
//* executionPeriod.start only BeYearMonthDay
//* executionPeriod.end only BeYearMonthDay
* intent MS
* focus 1.. MS
* focus only Reference(BeReferralServiceRequest or BeAnnex81 or BeReferralRequestGroup)
* focus ^comment = "For a group of actions, the upper Task points to the RequestGroup, and the Task of one action points to its contained request, as RequestGroup/[id]#[containedId]. *TODO* test this contained reference form with validators and servers."
//* intent from BeVSTaskIntent
* intent ^binding.description = "The actual valueset will be provided when a terminology package is available. For current guidance, see the included [ValueSet](ValueSet-be-vs-task-intent.html)."
