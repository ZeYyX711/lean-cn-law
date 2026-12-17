## Administrative Penalty Law Articles 68, 69 and 71: two structural gaps in on-site fine collection (`CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean`)

Corpus basis (`lexifina/china-law@8cfb75cf`, Administrative Penalty Law, national skeleton `cn_04_026`, in force 15 July 2021):

- Article 51: on-the-spot penalty ceilings of **200 yuan** for citizens and **3,000 yuan** for legal persons or other organizations.
- Article 67: outside on-site collection, the party must pay within **fifteen days** at a designated bank or by electronic payment.
- Article 68: two grounds for on-site collection — a fine of **no more than 100 yuan**, or **collection later would be difficult to enforce**.
- Article 69: in remote, water or transport-inconvenient areas, where payment is genuinely difficult and the party so requests, on-site collection is allowed.
- Article 71: collected fines must reach the agency within **two days** of collection, or **within two days of landing** where collected on water; the agency then has two days to remit to the bank.

The module checks text and arithmetic only. It does not decide whether collection later would be difficult, whether payment is genuinely difficult, or whether an area is remote, on water or transport-inconvenient.

| Statutory element / purpose | Lean 4 symbols | Theorems |
|---|---|---|
| Article 51: on-the-spot ceilings of 200 / 3,000 yuan | `decisionCap`, `art51Model` | — |
| Article 68(1): on-site collection up to 100 yuan | `collectionCap`, `capAllowsCollection`, `art68CapModel` | — |
| 100 yuan is strictly below both decision ceilings | `collectionCap`, `decisionCap` | `collection_cap_below_both_decision_caps` |
| On-the-spot fines between 100 yuan and the ceilings fall outside the collection cap | `capAllowsCollection` | `citizen_gap_exists`, `organization_gap_exists`, `gap_covers_whole_band` |
| Article 68(2) and Article 69 sit alongside the amount threshold; either alone suffices | `mayCollectOnSite`, `art68FullModel` | `cap_bypassed_by_hard_enforcement`, `cap_bypassed_by_remote_request` |
| The 100-yuan cap binds only when no other ground holds | `mayCollectOnSite` | `cap_binds_only_without_other_grounds` |
| Article 71: two days from collection on land, from landing on water | `remitDay`, `art71Model` | — |
| The water deadline moves arbitrarily with the landing day, which has no deadline of its own | `remitDay` | `water_remit_unbounded` |
| Landing after collection puts the water deadline after the land deadline | `remitDay` | `water_later_than_land` |
| The two on-site stages total four days, always shorter than the fifteen-day bank window | `remitDay` | `on_site_total_shorter_than_bank_window` |

**First gap**: between the 100 yuan of Article 68(1) and the 200 / 3,000 yuan of Article 51 there is indeed a band payable only at a bank. But Article 68(2) and Article 69 carry no amount limit, so either one lets an on-the-spot fine of any size be collected on site. The 100-yuan cap therefore binds only when none of the three grounds holds; it is not an independent ceiling on on-site collection.

**Second gap**: Article 71 starts the water clock at landing, yet sets no deadline for landing itself. The landing day can move arbitrarily, the agency deadline moves with it, and the fifteen-day self-payment window is unaffected.

**Model boundary**: amounts are in yuan, dates are integer day numbers on one time base, with no calendar conversion and no working-day rules. `mayCollectOnSite` only checks how the three grounds combine; it does not assess indeterminate concepts in a concrete case.

## Overlap and coverage

- `AdministrativePenalty/LateSurcharge.lean` covers the Article 72(1) three-percent daily surcharge and its cap; it does not reach Articles 68, 69 or 71.
- `AdministrativePenalty/OnSiteFine.lean` covers the Article 51 decision requirements, not the collection threshold or remittance deadlines.
- The unified defect ledger lists Articles 18/24, 33/57, 61, 66/72 and 72 for this law; none covers the on-site collection structure.
- `data/semantic_coverage` previously registered ten articles (13, 14, 32, 33, 36, 51, 60, 63, 64, 72); this topic adds Articles 67, 68 and 71.

## Re-verification

```sh
lake env lean CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean
python scripts/semantic_coverage.py --law-id cn_04_026
python scripts/verify_all.py --stage topic
python scripts/check_semantics_conformance.py --base <base>
```
