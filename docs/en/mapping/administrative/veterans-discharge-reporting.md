## Military Service Law Articles 17 and 29 with the Veterans Placement Regulation Article 51: mismatched start points for post-discharge reporting (`CnLaw/Semantics/Administrative/Veterans/DischargeReporting.lean`)

Corpus basis (`lexifina/china-law@8cfb75cf`):

- Military Service Law (national skeleton `cn_04_006`, in force 1 October 2021) Article 17: a discharged **soldier** must update the military service registration within forty days of discharge; a discharged **officer**, within thirty days of the placement location being fixed.
- Article 29(2) of the same law: a soldier's discharge **takes effect on the day the unit issues the discharge order**.
- Veterans Placement Regulation (in force 1 September 2024) Article 51(2): self-employed discharged non-commissioned officers and conscripts must report within 30 days of **being approved for discharge**; failing to report for more than 30 days without good cause is **deemed a waiver of placement benefits**.

The module checks text and arithmetic only. It does not decide the actual gap between approval and order in any case, whether good cause exists, or whether the mismatch is deliberate.

| Statutory element / purpose | Lean 4 symbols | Theorems |
|---|---|---|
| Articles 17 and 29: forty days from the discharge order for a soldier's registration | `registrationDeadline`, `registrationModel` | — |
| Regulation Article 51: thirty days from approval for a self-employed soldier to report | `reportDeadline`, `reportModel` | — |
| Regulation Article 51: waiver after thirty extra days, i.e. sixty days from approval | `waiverDay` | — |
| Approval and order on the same day: the waiver falls after the registration deadline | `registrationDeadline`, `waiverDay` | `same_day_waiver_after_registration` |
| Order 21 or more days after approval: the placement waiver precedes the registration deadline | `waiverDay`, `registrationDeadline` | `waiver_before_registration` |
| Boundary: a 20-day gap makes both expire together, a 21-day gap puts the waiver first | `waiverDay`, `registrationDeadline` | `gap_boundary_witness` |
| The reporting and registration deadlines coincide at a 10-day gap | `reportDeadline`, `registrationDeadline` | `report_and_registration_cross_at_ten` |
| The thirty-day grace period is never swallowed: the waiver always follows the reporting deadline | `waiverDay`, `reportDeadline` | `waiver_after_report` |
| The officer period runs thirty days from the placement location being fixed, a point the text leaves undefined | `officerDeadline`, `officerModel` | — |
| The soldier deadline precedes the officer deadline exactly when the order is more than ten days earlier than the fixed placement date | `registrationDeadline`, `officerDeadline` | `officer_later_iff` |

**Where the mismatch comes from**: Article 17 uses the discharge date for soldiers; Article 29 defines it as the day the discharge order is issued; Regulation Article 51 uses the day discharge is approved. Approval first and order later is the ordinary sequence. Within a 20-day gap the two deadlines still run in the intuitive order; beyond 20 days a soldier can lose placement benefits before the registration deadline has even expired.

**Model boundary**: dates are integer day numbers on one time base, with no calendar conversion, working-day rules, service time or travel time. The officer's "placement location fixed" date is established externally.

## Overlap and coverage

- `Reservists/Service.lean` covers the Reservists Law (`cn_04_078`) on rank reduction, call-up and exit; it does not touch Articles 17 or 29 or the placement reporting period.
- `data/semantic_coverage` previously registered no article of the Military Service Law (65 articles, zero coverage); this topic adds Articles 17 and 29.
- The unified defect ledger has no Military Service Law entry, and no open pull request covers military service or veterans placement.

## Re-verification

```sh
lake env lean CnLaw/Semantics/Administrative/Veterans/DischargeReporting.lean
python scripts/semantic_coverage.py --law-id cn_04_006
python scripts/verify_all.py --stage topic
python scripts/check_semantics_conformance.py --base <base>
```
