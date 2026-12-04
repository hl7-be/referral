# Nursing prescriptions: to do

Status as of 2026-11-06. The design is in [nursing-care-fhir-approach.md](nursing-care-fhir-approach.md).

## Decisions needed first

- [ ] **Bundle type:** keep the pre-adopted `subscription-notification`, or use `history` with the Subscriptions Backport profile? Check whether a real `Subscription` exists, because the backport requires a reference to one. (G9)
- [ ] **Oxygen hours (on hold):** a parameter with `valuePeriod` or a code, or a Timing, which would need its own extension. A Period needs dates and doesn't say that it repeats. If Period is kept, it could hold the first window and repeat daily within `occurrenceTiming.repeat.bounds[x]`, as local clock time. (G1)
- [x] **Creation:** the group is created with its orders, and the management system creates the Tasks. (G9)
- [ ] **Implementers:** ask whether handling both shapes is acceptable, or whether they prefer a RequestGroup always. (D2)
- [x] **Identifiers of child requests:** each contained ServiceRequest has its own `identifier[SHORT]`. (D1)
- [ ] **Catheter screen:** it shows one identifier for 3 prestations. Confirm that this is the group's. (D1)
- [ ] **"Disponible":** map it to a status value. (G6)
- [ ] **Validity end date:** it is 1..1 in the logical model, but the mock-ups only have a start date. (G7)
- [x] **Typo in the logical models:** renamed to `validityStartDate` and `validityEndDate` in `BeModelReferralPrescription` and `BeModelAnnex81`.
- [ ] **Feedback:** define what it is and how it is delivered. (G4)

## Search parameters

- [ ] **`intent-or-prescription-type` (#510):** add `RequestGroup` as a second base, using `RequestGroup.intent` and the new category extension. Rename the id to `be-sp-intent-or-prescription-type`.
- [ ] **Fix on `telemonitoring`:** change `where(coding.system = ...)` to `where(coding.exists(system = ...))`. The current form fails when a `category` has more than one coding.
- [ ] **Decide the branch:** proposed is to make the `RequestGroup` change on `nursing-care`, where the extension will be.
- [ ] **`group-or-identifier`:** add a local copy derived from COW, covering ServiceRequest and RequestGroup. The May 2025 ballot covers only MedicationRequest, so use the current source.
- [ ] **Finding a child by its identifier (open issue):** a plain `ServiceRequest` search doesn't find an identifier on a contained request. Decide how to search for it. Proposed: a search parameter on `RequestGroup` that also indexes `RequestGroup.contained.ofType(ServiceRequest).identifier`, and returns the group. (G5)
- [ ] **`telemonitoring.md`:** update the search section for the new base and `_type`.
- [ ] **CapabilityStatement or guidance:** say which search parameters servers are expected to support.

## Extensions and packages

- [x] **Category extension:** created as `BeRequestGroupCategory` (`be-ext-requestgroup-category`). Create it on `RequestGroup`, with the same content as `ServiceRequest.category`.
- [x] **`sushi-config.yaml`:** set `hl7.fhir.uv.xver-r5.r4: 0.1.0`, replacing `hl7.fhir.extensions.r5`. `hl7.fhir.extensions.r4` is still there and still fails to load (the remaining SUSHI error).
- [ ] **Monitoring extension:** merge `telemonitoring`, or move the extension across. Restore `targetRange`, move it to its own file, and consider renaming it to `BeMonitoringPlan`. (G3)

## Profiles

- [x] **`RequestGroup` profile:** `BeReferralRequestGroup`. Revive `profiles/old/BeReferralRequestGroup.fsh_bla`, and drop its R4 cross-version extensions.
- [x] **`RequestGroup.code`:** require it on the `RequestGroup` profile.
- [x] **`identifier[SHORT]`:** apply it to the `RequestGroup`, and to its contained ServiceRequests.
- [x] **`BeReferralTask` and `BePerformerTask`:** allow `RequestGroup` in `focus`, and the contained reference form (used in the examples, still to test: see Tests).
- [ ] **`BeVSRequestIntent`:** add `option`, or define how contained requests are constrained.
- [ ] **Invariant:** require the medical reason from 2 passages a day.
- [ ] **Bundle profile:** define the group and Tasks as required entries, once the Bundle type is decided.

## Terminology

- [ ] Code system for parameter codes. The R5 codes don't cover these.
- [ ] Value set for the oxygen time of day. `event-timing` may be a starting point, but it hasn't been checked.
- [ ] Oxygen modalities and delivery means.
- [ ] A prestation code for oxygen, as `tmp-oxyg-tion-1` is commented out.

## Examples

- [x] Rewrite examples 40, 41 and 42 as RequestGroups with contained requests.
- [x] Add the oxygen request and the lower-level Tasks. The oxygen hours and the SpO₂ target are `*TODO*` comments in example 42.
- [ ] Add a stand-alone, single-item example.
- [ ] Add a complete Bundle example.

## Tests

None of these has been run.

- [ ] **R4 validator:** does it resolve `RequestGroup/<id>#<containedId>`, and accept it against `Task.focus only Reference(...)`?
- [ ] **Servers:** `Task?focus=RequestGroup/rg1#placement`, and whether `Task?focus=RequestGroup/rg1` also finds the lower Tasks.
- [ ] **Servers:** the updated `intent-or-prescription-type`, including `_type=ServiceRequest,RequestGroup`.
- [ ] **Servers:** whether a `RequestGroup` search finds a child's identifier through `contained.ofType(ServiceRequest).identifier`.- [ ] **Validator and SUSHI:** the Bundle type chosen, and whether the backport package resolves alongside the other dependencies.
- [ ] **IG Publisher:** the oxygen example against the BE profiles.

If the contained reference fails, the fallback is `focus` → RequestGroup, with `Task.input` carrying the `action.id`.

## Documents

- [x] Update the nursing sections of `guidance.md`, marked as draft.
- [ ] Remove the draft note and open issues from `guidance.md` as they are resolved.
- [x] Update the `requisition` comment, example 40's header and `groupIdentifier` in the logical model. `requisition` is back to its master state.

## Unrelated finding

- [ ] **`BeInvUhmepShort`:** the invariant checks `.../referral/NamingSystem/uhmep-short`, but `TopLevelIdentifier` fixes the system to `.../drp/NamingSystem/uhmep-short`. So the format check appears never to apply to the slice.

## Candidates for global guidance

These go beyond nursing, so each may deserve a ticket.

1. **Single-item or group:** a stand-alone request is the pattern, and a RequestGroup is the exception for several actions created together. Includes the question for implementers.
2. **How to represent a group:** contained requests with `intent = option`, `code` and `identifier[SHORT]` on the group and on each child, one status per group, and changes made by replacing the group. The laboratory guidance still combines orders with `.requisition`, so decide whether that stays.
3. **References to contained resources:** adopt the R5 `Type/id#containedId` form as a convention in this R4 IG.
4. **Where prescription details go:** `orderDetail` with the R5 parameter extensions, and how this relates to the `be-ext-codeable-reference` device slice.
5. **Medication in non-medication prescriptions:** a referenced `Medication`, with a MedicationRequest only if really needed.
6. **Task levels:** upper and lower Tasks, `focus`, the status rule and cancellation. The general rule that a Task's status equals the prescription's status needs an exception.
7. **Creation and exchange:** the group is created with its orders, the management system creates the Tasks, no transaction is used, and the notification Bundle type.
8. **Search across both shapes:** search on the container, multi-base search parameters and `_type`, and what servers must support.
9. **R5 cross-version dependency policy:** use `hl7.fhir.uv.xver-r5.r4#0.1.0`, and avoid `current` and `hl7.fhir.extensions.r4`.
10. **Monitoring across disciplines:** a general extension, not one specific to telemonitoring.
11. **Feedback and copying the prescriber:** the extension for yes/no, and `CommunicationRequest` for other recipients or alerts.
12. **Recurring time windows (on hold):** Period or code as a parameter, or a Timing.
