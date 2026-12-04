Profile: BeReferralRequestGroup
Parent: RequestGroup
Id: be-referral-request-group
Description: "A referral prescription with several actions created together by the prescriber (e.g. placement, monitoring and removal of a bladder catheter). Each action is a contained ServiceRequest with intent = option. A prescription with one action is a stand-alone ServiceRequest, without RequestGroup."
* ^status = #active

* insert TopLevelIndentifier
* identifier MS
* insert TopLevelPrescription
* extension contains BeRequestGroupCategory named category 1..* MS
* extension[category] ^short = "Discipline and prescription type of the group (as ServiceRequest.category)"

* replaces MS
* replaces ^short = "The group this one replaces: an action is changed by replacing the group"
* status MS
* status ^short = "Status of the prescription, for the group and all its actions"
* intent MS
* code 1.. MS
* code ^short = "What the group is (e.g. urogenital care)"
* subject 1.. MS
* subject only Reference(BePatient)
* authoredOn 1.. MS
* authoredOn obeys be-inv-long-date
* author 1.. MS
* author only Reference(BePractitionerRole)
* reasonCode MS
* note MS

* action 1.. MS
* action ^short = "One action of the prescription"
* action.id 1.. MS
* action.id ^short = "Identifies the action within the group, for relatedAction"
* action.relatedAction MS
* action.relatedAction.actionId MS
* action.relatedAction.relationship MS
* action.resource 1.. MS
* action.resource only Reference(BeReferralServiceRequest)
* action.resource ^short = "The contained ServiceRequest for the action, with intent = option"
