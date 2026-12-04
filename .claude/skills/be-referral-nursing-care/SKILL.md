---
name: be-referral-nursing-care
description: The accumulated design for nursing prescriptions in the Belgian referral IG (hl7.fhir.be.drp, FHIR R4), covering RequestGroup with contained ServiceRequests, orderDetail parameters, two levels of Task, the exchange Bundle, search parameters and monitoring. Use this whenever working in the be-referral repo on nursing or grouped prescriptions, orderDetail, RequestGroup, RequestOrchestration, Task.focus, Bundle.type, the intent-or-prescription-type or group-or-identifier search parameters, oxygen or catheter examples, or guidance.md, even if the user doesn't say "nursing". Also use it when the user records or changes a design decision on these topics.
---

# Nursing prescriptions: accumulated design

Status as of 2026-11-06. This records the decisions already made, so that they aren't reopened or forgotten. Since 2026-11-07 the FSH implements part of it: `BeReferralRequestGroup`, `BeRequestGroupCategory`, `orderDetail` parameters on the nursing profile, `Task.focus` allowing RequestGroup, and examples 40–42. Check the repo and `nursing-care-todo.md` for the rest.

## Where the detail is

- `nursing-care-fhir-approach.md` (repo root): full design, field mapping, oxygen example and gaps G1–G9. Read it when mapping a field or writing an example.
- `nursing-care-todo.md` (repo root): remaining work, and candidates for global guidance.
- `input/pagecontent/guidance.md`: the implementer-facing text.
- The `telemonitoring` branch has the monitoring extension and the #510 search parameter.

Both root files are untracked until the user commits them. If one is missing, say so and don't recreate it from memory.

## The design

**One action: a stand-alone `ServiceRequest` with `intent = order`.** This is the pattern. A RequestGroup is the exception.

**Several actions created together: one `RequestGroup`.**

| Concept | Representation |
|---|---|
| Prescription | `RequestGroup`, with its `code`, `identifier[SHORT]` and the overall `status` |
| Action | Contained `ServiceRequest`, `intent = option`, with its own `code` and `identifier[SHORT]`, referenced from `action.resource` |
| Details (catheter, calibre, flow) | `orderDetail`, with the R5 `parameter` and `parameterFocus` extensions. Nothing on the RequestGroup says the catheter type |
| Medication | Contained `Medication`, referenced from `orderDetail.parameterFocus`. Use a MedicationRequest only if really needed |
| Time window (oxygen) | On hold: `orderDetail.parameter` with a Period or a code, or a Timing. See open questions |
| Monitoring target | The monitoring extension from `telemonitoring` |
| Dependencies | `action.relatedAction` |
| Category of the group | A new extension on `RequestGroup`, because R4 has no `RequestGroup.category` |
| Creation | The group is created with its orders. The management system creates the Tasks |
| Execution, cancellation | Non-contained `Task` |
| Upper Task | `focus` = `RequestGroup/<id>` |
| Lower Task, one per action | `partOf` = upper, `focus` = `RequestGroup/<id>#<containedId>` |
| Exchange | One Bundle with the group and Tasks. It does not create the order |
| Search | On the RequestGroup, returning the whole group. Contained requests aren't searched directly |

Consequences that are easy to get wrong:

- `code` and `identifier` are different things. `code` means `RequestGroup.code` or `ServiceRequest.code`. The "Code" on the screens (e.g. P9W3HD) is an identifier, `identifier[SHORT]`.
- Changing an action means replacing the group (`RequestGroup.replaces`), because contained requests can't be edited on their own.
- The contained requests' `status` isn't maintained. State lives on the group and the Tasks.
- Cancelling the upper Task ends the whole prescription. Cancelling a lower Task ends one action, and the group stays active.
- `BePerformerTask` can't be the action level, because it requires an `owner`, which isn't known at creation.
- Discipline and prescription type stay in `ServiceRequest.category` on stand-alone requests.

## Decision log

Add to this when the user decides something. Newest last.

| Decision | Replaced or ruled out |
|---|---|
| One RequestGroup per set created together | Separate requests linked by `requisition` |
| Single-item requests are the pattern, RequestGroup the exception (in principle) | A RequestGroup for every order |
| Tasks may point at `RequestGroup/<id>#<containedId>` | Focus on the RequestGroup only (this is now the fallback) |
| Monitoring uses the extension from `telemonitoring` | |
| Signature is descoped | |
| RequestGroup category is an extension | Putting it in `RequestGroup.code` |
| Search for option requests goes through the RequestGroup | `_contained` search. For intent and category, indexing inside `contained` (for identifiers, see "Finding a child by its identifier" below) |
| A transaction doesn't create the order | The transaction Bundle in the old guidance |
| Bundle type: pre-adopt `subscription-notification` (see open questions) | `transaction` |
| Oxygen window and hours: on hold, including the earlier choice of a Period over a Timing | |
| The mock-ups are the requirements: the design meets them and doesn't change them | Changing the mock-ups to fit the exchange |
| The RequestGroup has a `code`, and each child ServiceRequest has a `code` too | |
| The RequestGroup has `identifier[SHORT]`, and each contained ServiceRequest has its own | The identifier on the lower Task. One identifier per group only |
| The group is created with its orders, and the management system creates the Tasks | The prescriber creating Tasks. A transaction Bundle |

## Open questions

Don't present these as decided, and don't settle them without the user.

1. **Bundle type.** `subscription-notification` conflicts with R4's required binding, and R5 requires a first entry of `SubscriptionStatus`, which R4 lacks. Proposed but not accepted: the R4 approach in Subscriptions R5 Backport (`history`, with a `Parameters` first entry). That needs `entry.request` and `entry.response` on every entry and a required `Reference(Subscription)`. Does a real Subscription exist?
2. **Oxygen time window (on hold, don't press for it).** The user may consider Timing. A Timing needs its own extension, because `parameter.value[x]` doesn't allow it. `Period.start` and `.end` must include a date, and a Period doesn't say that it repeats, so it would need a rule: the first window, repeating daily within `occurrenceTiming.repeat.bounds[x]`, as local clock time.
4. **Implementers.** Is handling both shapes acceptable, or do they prefer a RequestGroup always?
5. **Where the search parameter is built.** Proposed: `nursing-care`, with the expression fix also on `telemonitoring`.
6. **Finding a child by its identifier.** A plain `ServiceRequest` search doesn't find an identifier on a contained request. Proposed but not accepted: a search parameter on `RequestGroup` that also indexes `RequestGroup.contained.ofType(ServiceRequest).identifier`, and returns the group. Not tested on a server.
7. **Catheter screen.** It shows one identifier for 3 prestations. Is that the group's?

## Spec facts already checked

Rely on these instead of researching them again. A re-check is only needed if the versions change.

- **Intent:** requests referenced by a RequestGroup's actions have `intent = option`. This is FHIR R4 core (`requestgroup.html`), not COW.
- **Contained reference:** `Observation/123#pat` is in the R5/build page `references.html#contained`. R4 lacks it and says references to contained resources "are never resolved outside the container resource". So this is an IG convention on R4. It hasn't been tested on a validator or server.
- **Search:** `_contained` defaults to `false` in R4. With `_type`, all other parameters must be common to the listed types.
- **RequestGroup:** R4 has no `category`, and `code` is 0..1.
- **Package:** the R5 extensions are in `hl7.fhir.uv.xver-r5.r4#0.1.0`. `current` doesn't resolve. `hl7.fhir.extensions.r4` maps to the unresolvable `hl7.fhir.uv.xver-r4.r4#latest`.
- **`parameter.value[x]`:** Quantity, Ratio, Range, boolean, CodeableConcept, string, Period. No Timing.
- **`parameterFocus`:** the `_datatype` sub-extension is required, and its URL is `http://hl7.org/fhir/StructureDefinition/_datatype`. Sub-extension URLs are `concept` and `reference`.
- **`Bundle.type`:** R4 has a required binding without `subscription-notification`, and R5 `bdl-13` requires a `SubscriptionStatus` first. R4 `history` Bundles require `entry.request` and `entry.response`.
- **Backport v1.1.0:** the profile `backport-subscription-notification-r4` has `type = history`, with `Parameters` first (`subscription`, `status` and `type` required).

## Keeping this current

When the user makes or changes a decision:

1. Update the design table and the decision log here, keeping what it replaced.
2. Update `nursing-care-fhir-approach.md`, then `guidance.md` if implementers see the change.
3. Tick off or add items in `nursing-care-todo.md`.

Separate what is decided from what is proposed, and untested from tested. A proposal from Claude isn't a decision until the user accepts it.
