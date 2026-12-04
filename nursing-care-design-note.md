# Design note: the constructs of a nursing prescription

Status: draft, 2026-11-07, as built on the `nursing-care` branch. Points that are still open are marked *Open*. The field-by-field mapping is in [nursing-care-fhir-approach.md](nursing-care-fhir-approach.md).

This note explains each construct: which resource it is, which elements it uses, and why. The examples are [40 urogenital](input/fsh/instances/example40-referralprescription-nursing-grouped-urogenital.fsh), [41 catheter](input/fsh/instances/example41-referralprescription-nursing-grouped-catheter.fsh) and [42 respiratory](input/fsh/instances/example42-referralprescription-nursing-grouped-respiratory.fsh).

## 1. The order has one of two shapes

| What the prescriber creates | The order is | Example |
|---|---|---|
| One action | A stand-alone **`ServiceRequest`**, `intent = order` | Only "placement" ticked |
| Several actions created together | A **`RequestGroup`**, `intent = order`, with each action as a **contained `ServiceRequest`**, `intent = option` | Placement + surveillance + remplacement + retrait |

The stand-alone ServiceRequest is the normal pattern. The RequestGroup is used only when there are several actions. Both shapes are "the order": a receiver looks at the resource type to know which one it has. *Open: implementers are asked whether handling both shapes is acceptable.*

The rest of this note describes the group shape, because the stand-alone ServiceRequest is what the IG already had.

```mermaid
classDiagram
    direction TB
    class RequestGroup {
        identifier[SHORT]
        code
        status
        intent = order
        category (extension)
        contained
    }
    class action {
        id
        relatedAction
        resource
    }
    class ServiceRequest {
        (contained)
        identifier[SHORT]
        code
        intent = option
        occurrenceTiming
        orderDetail
    }
    class Medication {
        (contained)
        code
    }
    RequestGroup "1" *-- "1..*" ServiceRequest : contained
    RequestGroup "1" *-- "0..*" Medication : contained
    RequestGroup "1" *-- "1..*" action
    action --> ServiceRequest : resource = #id
    ServiceRequest ..> Medication : orderDetail parameterFocus = #id
```

## 2. The RequestGroup: the order as a whole

Profile: [BeReferralRequestGroup](input/fsh/profiles/BeReferralRequestGroup.fsh).

| Element | Holds | Example 40 |
|---|---|---|
| `code` | **What the group is**, i.e. the type of care of the screen | `118674002` Procedure on genitourinary system |
| `identifier[SHORT]` | The patient-friendly code of the group | `G7U4XN` |
| `status` | The status of **the whole prescription** | `active` |
| `intent` | Always `order` | `order` |
| `extension[category]` | Discipline and prescription type. R4 RequestGroup has no `category` element, so it is an extension (`BeRequestGroupCategory`), with the same content as `ServiceRequest.category` | `9632001` Nursing procedure |
| `subject`, `author`, `authoredOn` | Patient, prescriber, date of prescription | |
| `extension[validity]`, `extension[feedback]`, ... | The same top-level extensions as a ServiceRequest | |
| `reasonCode` | The diagnosis | "Rétention urinaire chronique ..." |
| `replaces` | The group this one replaces, when the order was changed. See section 9 | |
| `contained` | The actions (ServiceRequests) and any Medication. See section 3 | |
| `action` | One entry per action, pointing to its contained ServiceRequest. See section 4 | |

## 3. Contained: the actions live inside the group

The actions are **contained** in the RequestGroup: they are written inside it, in `RequestGroup.contained`, and are not resources on the server of their own.

What this means:

- **They are created with the group.** Creating the RequestGroup creates its actions, as one resource. No transaction is needed to create them together.
- **Their ids are local.** `placement`, `surveillance` ... are only unique inside this group.
- **Inside the group, they are referenced as `#id`.** For example `action.resource = #placement`.
- **They can't be changed on their own.** To change one action, the group is replaced (section 9).
- **They aren't searched directly.** A server doesn't return contained resources by default. Searches go to the RequestGroup (section 11).

A contained `Medication` (the oxygen in example 42) is contained in the **group**, not in the ServiceRequest. FHIR doesn't allow a contained resource to contain another one. The ServiceRequest still refers to it as `#oxygen-medication`, which is resolved within the container.

## 4. action: the list of things to do

`RequestGroup.action` is the group's list of actions. Each entry has:

| Element | Holds | Example 40 |
|---|---|---|
| `id` | A name for the action within the group, used by `relatedAction` | `surveillance` |
| `resource` | The contained ServiceRequest for the action | `#surveillance` |
| `relatedAction` | How this action relates to another one: `actionId` + `relationship` | after-end `placement`; before-start `removal` |

`relatedAction` carries the dependencies on the screen. "Jusqu'au retrait" means that surveillance and replacement start after the placement has ended, and come before the start of the removal. The computed end date (15/01/2027) and the number of sessions are also kept on the action, because the screen shows them.

## 5. The contained ServiceRequest: one action

Profile: [BeReferralServiceRequestNursing](input/fsh/profiles/BeReferralServiceRequestNursing.fsh), the same profile as a stand-alone order.

| Element | Holds | Example 40, surveillance |
|---|---|---|
| `code` | **What this action is**, i.e. the prestation, pre-coordinated with the nature of care | `tmp-blad-sion-4` bladder tube supervision |
| `identifier[SHORT]` | The patient-friendly code of this action, shown on the screen | `R2K7MA` |
| `intent` | Always `option` (see below) | `option` |
| `status` | Present, because ServiceRequest requires it, but **not maintained**. See section 8 | `active` |
| `category` | Discipline and prescription type, as on a stand-alone order | `9632001` |
| `occurrenceTiming` | When the action happens: a date, or frequency + duration + number of sessions | weekly, until 15/01/2027, 11 sessions |
| `orderDetail` | The details of the action. See section 7 | catheter type, CH 14 |
| `reasonCode`, `note` | Diagnosis, remarks, medical reason (a `note` coded `410666004`) | |
| `subject`, `requester`, `authoredOn`, validity, feedback | **Repeated** from the group, because the profile requires them and the screen copies them ("reprises dans chaque prescription") | |

**Why `intent = option`.** FHIR R4 says that a RequestGroup defining actions "will always reference other Request resources with an intent of 'option'". An option is not an order on its own: it is part of the group, which is the order.

## 6. `code` and identifier are different things

This is easy to mix up, because the screens call the identifier "Code".

| | Says | Example |
|---|---|---|
| `RequestGroup.code` | What the **group** is | Procedure on genitourinary system |
| `ServiceRequest.code` | What the **action** is | Insertion of urethral catheter |
| `identifier[SHORT]` on the RequestGroup | The patient-friendly code of the **group** | G7U4XN |
| `identifier[SHORT]` on a ServiceRequest | The patient-friendly code of the **action**; the "Code" on the screen | P9W3HD, R2K7MA, ... |

So both the group and each action have a `code` (what it is) and an `identifier[SHORT]` (its patient-friendly code).

*Open: the catheter screen shows one identifier (M4R8TB) for its three actions. In example 41 it is the group's identifier, and each action has its own. Confirm.*

## 7. orderDetail: the details of an action

Details such as a catheter type and calibre, or an oxygen flow, describe **how** to do an action. They are not separate orders. They go in `ServiceRequest.orderDetail`, using two R5 extensions that R4 pre-adopts (package `hl7.fhir.uv.xver-r5.r4#0.1.0`):

| Extension | Holds | Required content |
|---|---|---|
| `parameterFocus` | **What** the details are about: a concept (e.g. a device type) or a reference (e.g. a contained Medication) | `_datatype` = "CodeableReference", then `concept` or `reference` |
| `parameter` (0..*) | **Each detail**: a `code` saying which detail, and a `value` | `value` is a Quantity, Ratio, Range, boolean, CodeableConcept, string or Period. **No Timing** |

One `orderDetail` groups the parameters that apply to the same focus:

| Example | `parameterFocus` | `parameter`s |
|---|---|---|
| 40, each action | concept `23973005` Indwelling urinary catheter | calibre = 14 `[Ch]` |
| 41, each action | concept `398176008` PICC | |
| 42, suction | concept "Sonde d'aspiration" | calibre = 14 `[Ch]` |
| 42, oxygen, 1st `orderDetail` | reference `#oxygen-medication` | flow = 2 L/min; may increase = true; maximum = 3 L/min; modality = "Plage horaire" |
| 42, oxygen, 2nd `orderDetail` | concept `261974006` Nasal prongs | |

*Open: the parameter codes are text for now; the R5 codes (`catheter-insertion`, `device-settings`, ...) don't cover these. The oxygen hours (22:00–07:00) are on hold, because `parameter` can't hold a Timing. The saturation target (88–92 %) will use the monitoring extension from the `telemonitoring` branch.*

**Medication.** Medication that the nurse administers is a contained `Medication`, referenced from `parameterFocus.reference`. A MedicationRequest is only used if a separate system has to dispense the medication. For oxygen it would also be a poor fit: a MedicationRequest has a place for the oxygen schedule but not for the nurse's visits. In example 42, `occurrenceTiming` is the visits (daily, 3 months, 90 sessions).

## 8. Status: where it lives

| Status of | Is on |
|---|---|
| The whole prescription | `RequestGroup.status`, and the upper Task |
| One action | Its lower Task |
| A contained ServiceRequest | Nowhere: its `status` is not maintained |

FHIR treats a RequestGroup and its options as "a single integrated Request whose status is the status of the RequestGroup". The state of one action therefore can't be on its ServiceRequest, and is on its Task instead.

## 9. Changing an order

A contained action can't be updated on its own. To change one (e.g. a new removal date), the application creates a new RequestGroup with `replaces` → the old one, and the old one is ended.

## 10. Task: tracking the execution

Tasks are **not contained**. They are created by the prescription management system, not by the prescriber. There are two levels, both `BeReferralTask`:

| Task | `focus` | `partOf` | Status means |
|---|---|---|---|
| Upper Task, one per group | `RequestGroup/<id>` | | The whole prescription |
| Lower Task, one per action | `RequestGroup/<id>#<containedId>`, e.g. `RequestGroup/example40-urogenital-care#placement` | The upper Task | That action |

`BePerformerTask` stays below these, one per nurse who performs part of the work. It can't be the action level, because it requires an `owner`, and the owner isn't known when the order is created.

- Cancelling the **upper** Task ends the whole prescription.
- Cancelling a **lower** Task ends that action only; the group stays active.

For a stand-alone ServiceRequest there is only one level: the Task's `focus` points to the ServiceRequest.

*Open: "Disponible" isn't mapped to a Task status yet; the examples use `requested`.*

## 11. References: from inside and from outside the group

| From | To | Written as |
|---|---|---|
| Inside the group (`action.resource`, `parameterFocus.reference`) | A contained resource | `#placement` |
| Outside the group (a Task) | The group | `RequestGroup/example40-urogenital-care` |
| Outside the group (a Task) | A contained action | `RequestGroup/example40-urogenital-care#placement` |

The last form is defined in R5 (`references.html#contained`). R4 says that references to contained resources "are never resolved outside the container resource", so this IG adopts the R5 form as a convention.

*Open: not tested yet with a validator or a server. If it doesn't work, the lower Task's `focus` points to the group, and `Task.input` carries the `action.id`.*

## 12. Exchange and search

**Exchange.** The group and its Tasks are exchanged in one Bundle. The Bundle reports resources that already exist: it does not create the order. *Open: the Bundle type, either `subscription-notification` (pre-adopted) or `history` following the R4 Subscriptions Backport.*

**Search.** Search on the RequestGroup; a match returns the whole group. The contained actions aren't searched: they aren't returned by default, and their intent is always `option`, so the intent of the prescription is only on the group. Both shapes can be searched together with `_type=ServiceRequest,RequestGroup`.

*Open: how to find an order from the identifier of one action (e.g. R2K7MA). Proposed: a search parameter on RequestGroup that also indexes the identifiers of its contained ServiceRequests.*

## 13. Summary

| Construct | Resource / element | Key rule |
|---|---|---|
| Order with one action | `ServiceRequest`, `intent = order` | The normal pattern |
| Order with several actions | `RequestGroup`, `intent = order` | Holds the status of the whole |
| Action in a group | Contained `ServiceRequest`, `intent = option` | Own `code` and `identifier[SHORT]`; status not maintained |
| What it is | `code`, on the group and on each action | Not the identifier |
| Patient-friendly code | `identifier[SHORT]`, on the group and on each action | The "Code" on the screen |
| Dependencies | `action.relatedAction` | |
| Details | `orderDetail` with `parameterFocus` + `parameter` | Not separate orders |
| Medication | Contained `Medication` | MedicationRequest only if dispensing is needed |
| Category of a group | `BeRequestGroupCategory` extension | R4 RequestGroup has no `category` |
| Change | New group with `replaces` | |
| Execution | Upper and lower `BeReferralTask` | Not contained |
