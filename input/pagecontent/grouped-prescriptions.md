<div class="note-to-balloters" markdown="1">
**Draft.** This page describes the approach for prescriptions with several actions. It is written to apply beyond nursing, and is expected to move to the Belgian workflow guide (BREW). The nursing examples stay in this guide.
</div>

### One action or several

* A prescription with **one action** is a stand-alone ServiceRequest with `intent` = `order`. It has no RequestGroup.
* A prescription with **several actions created together** is one RequestGroup. Each action is a ServiceRequest contained in the RequestGroup.

Each ServiceRequest holds one action. The action can be repeated, for example a weekly check.

### Structure of a grouped prescription

<div>{% include grouped-prescription.svg %}</div>

| Concept | Representation |
|---|---|
| The prescription | `RequestGroup` with `intent` = `order` |
| What the prescription is | `RequestGroup.code` |
| Patient-friendly identifier of the prescription | `RequestGroup.identifier[SHORT]` |
| Status of the prescription | `RequestGroup.status` |
| Discipline and prescription type | The `category` extension on the RequestGroup, and `ServiceRequest.category` on each action, with the same content |
| One action | A contained `ServiceRequest` with `intent` = `option`, referenced from `RequestGroup.action.resource` |
| What the action is | `ServiceRequest.code` |
| Patient-friendly identifier of the action | `ServiceRequest.identifier[SHORT]` |
| Details of the action | `ServiceRequest.orderDetail` (see [Details of an action](#details-of-an-action)) |
| Order of the actions | `RequestGroup.action.relatedAction` |
| Execution and cancellation | `Task` (see [Tracking a grouped prescription](#tracking-a-grouped-prescription)) |

Rules for the contained ServiceRequests:

* `intent` is `option`.
* `status` is not maintained separately. The status of the prescription is `RequestGroup.status`.
* Elements required by the ServiceRequest profile, such as `subject`, `requester` and `authoredOn`, have the same values as on the RequestGroup.
* A contained ServiceRequest is not changed on its own. To change an action, create a new RequestGroup that `replaces` the previous one.
* A resource used by an action, such as a Medication, is contained in the RequestGroup, not in the ServiceRequest, and referenced from the ServiceRequest.

### Example: urogenital care

The prescription in [Example 40](RequestGroup-example40-urogenital-care.html) has four actions for an indwelling bladder catheter: placement, weekly monitoring, replacement every four weeks, and removal. The JSON below is shortened to the elements discussed on this page, and shows two of the four actions:

```json
{
  "resourceType": "RequestGroup",
  "id": "example40-urogenital-care",
  "contained": [
    {
      "resourceType": "ServiceRequest",
      "id": "placement",
      "identifier": [
        {
          "system": "https://www.ehealth.fgov.be/standards/fhir/drp/NamingSystem/uhmep-short",
          "value": "P9W3HD"
        }
      ],
      "status": "active",
      "intent": "option",
      "category": [
        { "coding": [ { "system": "http://snomed.info/sct", "code": "9632001" } ] }
      ],
      "code": {
        "coding": [
          { "system": "http://snomed.info/sct", "code": "410021007", "display": "Insertion of urethral catheter" }
        ]
      },
      "occurrenceTiming": { "event": [ "2026-10-30" ], "repeat": { "count": 1 } }
    },
    {
      "resourceType": "ServiceRequest",
      "id": "removal",
      "identifier": [
        {
          "system": "https://www.ehealth.fgov.be/standards/fhir/drp/NamingSystem/uhmep-short",
          "value": "W3H6LC"
        }
      ],
      "status": "active",
      "intent": "option",
      "code": {
        "coding": [
          { "system": "http://snomed.info/sct", "code": "55449009", "display": "Removal of urethral catheter" }
        ]
      },
      "occurrenceTiming": { "event": [ "2027-01-15" ], "repeat": { "count": 1 } }
    }
  ],
  "identifier": [
    {
      "system": "https://www.ehealth.fgov.be/standards/fhir/drp/NamingSystem/uhmep-short",
      "value": "G7U4XN"
    }
  ],
  "status": "active",
  "intent": "order",
  "code": {
    "coding": [
      { "system": "http://snomed.info/sct", "code": "118674002", "display": "Procedure on genitourinary system" }
    ]
  },
  "action": [
    { "id": "placement", "resource": { "reference": "#placement" } },
    { "id": "removal", "resource": { "reference": "#removal" } }
  ]
}
```

### Order of the actions

`RequestGroup.action.id` identifies an action within the group. It is a free string. `RequestGroup.action.relatedAction` says how an action relates to another action, named in `relatedAction.actionId`.

In Example 40, monitoring starts after placement has ended, and comes before the start of removal:

```json
{
  "id": "surveillance",
  "relatedAction": [
    { "actionId": "placement", "relationship": "after-end" },
    { "actionId": "removal", "relationship": "before-start" }
  ],
  "resource": { "reference": "#surveillance" }
}
```

### Details of an action

Details of an action go in `ServiceRequest.orderDetail`, using the R5 cross-version extensions:

* `parameterFocus` says what the details apply to: a concept, such as the catheter type, or a reference, such as a contained Medication.
* `parameter` holds a coded parameter and its value, of type Quantity, Ratio, Range, boolean, CodeableConcept, string or Period.

In [Example 42](RequestGroup-example42-respiratory-care.html), the oxygen action refers to the oxygen, contained in the RequestGroup, and gives the flow:

```json
"orderDetail": [
  {
    "extension": [
      {
        "url": "http://hl7.org/fhir/5.0/StructureDefinition/extension-ServiceRequest.orderDetail.parameterFocus",
        "extension": [
          { "url": "http://hl7.org/fhir/StructureDefinition/_datatype", "valueString": "CodeableReference" },
          { "url": "reference", "valueReference": { "reference": "#oxygen-medication" } }
        ]
      },
      {
        "url": "http://hl7.org/fhir/5.0/StructureDefinition/extension-ServiceRequest.orderDetail.parameter",
        "extension": [
          { "url": "code", "valueCodeableConcept": { "text": "Débit d'oxygène" } },
          { "url": "value", "valueQuantity": { "value": 2, "unit": "L/min", "system": "http://unitsofmeasure.org", "code": "L/min" } }
        ]
      }
    ]
  }
]
```

A target to monitor, such as an oxygen saturation range, uses the monitoring plan extension.

### Tracking a grouped prescription

Tasks are separate resources; they are not contained. A grouped prescription has two levels of Task, both using BeReferralTask:

* **One upper Task** for the prescription, with `focus` = the RequestGroup.
* **One lower Task per action**, with `partOf` = the upper Task and `focus` = the contained ServiceRequest, written as `RequestGroup/<id>#<containedId>`.

<div>{% include grouped-prescription-tasks.svg %}</div>

BePerformerTask stays below these levels, as described in [Many performers for one prescription](guidance.html#many-performers-for-one-prescription).

The Tasks are created by the management system, not by the prescriber.

Example 40, the upper Task and the lower Task for the placement:

```json
{
  "resourceType": "Task",
  "id": "example40-task",
  "status": "requested",
  "intent": "order",
  "focus": { "reference": "RequestGroup/example40-urogenital-care" }
}
```

```json
{
  "resourceType": "Task",
  "id": "example40-task-placement",
  "status": "requested",
  "intent": "order",
  "partOf": [ { "reference": "Task/example40-task" } ],
  "focus": { "reference": "RequestGroup/example40-urogenital-care#placement" }
}
```

<div class="note-to-balloters" markdown="1">
**Open issue: reference to a contained request.** FHIR R4 does not define a reference to a contained resource from outside its container. The form `[type]/[id]#[containedId]` is taken from R5 and still has to be tested with validators and servers. The alternative is `focus` = the RequestGroup, with the `action.id` in `Task.input`.
</div>

### Changing and cancelling

| To ... | Do this |
|---|---|
| cancel the whole prescription | Cancel the upper Task. This ends all its lower Tasks. |
| cancel one action | Cancel its lower Task. The RequestGroup stays active. |
| change an action | Create a new RequestGroup that `replaces` the previous one. |

### Exchanging a grouped prescription

A RequestGroup and its Tasks are exchanged in one Bundle with `type` = `subscription-notification`, pre-adopted from R5. The Bundle reports resources that already exist, with their final ids. It does not create the prescription.

```json
{
  "resourceType": "Bundle",
  "type": "subscription-notification",
  "entry": [
    { "fullUrl": ".../RequestGroup/example40-urogenital-care", "resource": { "resourceType": "RequestGroup", "...": "..." } },
    { "fullUrl": ".../Task/example40-task", "resource": { "resourceType": "Task", "...": "..." } },
    { "fullUrl": ".../Task/example40-task-placement", "resource": { "resourceType": "Task", "...": "..." } }
  ]
}
```

<div class="note-to-balloters" markdown="1">
**Open issue: Bundle type.** `subscription-notification` is not in the required R4 value set for `Bundle.type`, and in R5 it needs a SubscriptionStatus as its first entry. The alternative is the Subscriptions R5 Backport approach for R4: `type` = `history`, with a Parameters resource as the first entry.
</div>

### Searching

Search for a grouped prescription on the RequestGroup, not on its contained ServiceRequests. A match returns the whole RequestGroup.

<div class="note-to-balloters" markdown="1">
**Open issue: finding an action by its identifier.** A search on ServiceRequest does not find the `identifier[SHORT]` of a contained ServiceRequest. How to search for it is still to be defined.
</div>

### Examples

| Example | Actions |
|---|---|
| [Example 40: Grouped urogenital care](RequestGroup-example40-urogenital-care.html) | Catheter placement, monitoring, replacement and removal, ordered with `relatedAction`. Tasks: [upper](Task-example40-task.html), [placement](Task-example40-task-placement.html), [monitoring](Task-example40-task-surveillance.html), [replacement](Task-example40-task-replacement.html), [removal](Task-example40-task-removal.html) |
| [Example 41: Grouped catheter care](RequestGroup-example41-catheter-care.html) | Catheter monitoring, flush and dressing change. Tasks: [upper](Task-example41-task.html), [monitoring](Task-example41-task-monitoring.html), [flush](Task-example41-task-flush.html), [dressing](Task-example41-task-dressing.html) |
| [Example 42: Grouped respiratory care](RequestGroup-example42-respiratory-care.html) | Airway suction and oxygen administration, with the oxygen as a contained Medication. Tasks: [upper](Task-example42-task.html), [suction](Task-example42-task-suction.html), [oxygen](Task-example42-task-oxygen.html) |
