## Military Facilities Protection Law Article 36: a soft reply ceiling and unbounded consultation rounds (`CnLaw/Semantics/Administrative/MilitaryFacilities/ConsultationTimeline.lean`)

Corpus basis (`lexifina/china-law@8cfb75cf`, Military Facilities Protection Law, national skeleton `cn_04_016`, in force 1 August 2021):

- Article 36(2): the approving department must review whether the military authority was consulted; if not, it must require supplementary consultation; **if the project changes during approval in a way that may affect military facilities, it must consult the military authority again**.
- Article 36(3): the military authority must reply in writing within **thirty days** of receiving the request; where it must consult a superior authority or conduct survey, measurement or testing, the period may be extended, **but normally must not exceed ninety days**.

The module checks text and arithmetic only. It does not decide whether consultation of a superior authority or survey, measurement or testing is actually needed, whether a change may affect military facilities, or how "normally" applies in a given case.

| Statutory element / purpose | Lean 4 symbols | Theorems |
|---|---|---|
| Article 36(3): thirty-day base and ninety-day extension for one round | `baseReplyDay`, `extendedReplyDay` | `extended_not_before_base` |
| Without further review, a reply from day 31 on is non-compliant | `replyCompliant` | `base_reply_expires` |
| With further review, the paragraph only says "normally" no more than ninety days, so any reply length complies | `replyCompliant` | `extended_reply_always_compliant` |
| Article 36(2): trigger for renewed consultation and the round total | `totalReplyDays`, `art36p2Model` | — |
| For any given bound some number of rounds exceeds it | `totalReplyDays` | `rounds_unbounded` |
| Two rounds total 180 days, beyond any single-round ceiling | `totalReplyDays` | `two_rounds_exceed_single_cap` |
| The round total never decreases as rounds increase | `totalReplyDays` | `rounds_monotone` |

**Two structural features**: first, "normally must not exceed ninety days" is a soft ceiling, so a reply beyond ninety days breaches nothing in this paragraph and a single round has no hard outer bound; second, Article 36(2) requires renewed consultation whenever the project changes but caps neither the number of rounds nor the total approval time, so the cumulative period grows linearly with rounds and has no outer bound. Together, a project that keeps changing can sit in consultation indefinitely without breaching any paragraph of Article 36.

**Model boundary**: dates are integer day numbers on one time base, with no calendar conversion, working-day rules, service time or travel time. `totalReplyDays` only accumulates ninety days per round; it does not assume every round uses the full period, nor does it model other suspension grounds.

## Overlap and coverage

- `data/semantic_coverage` previously registered no article of the Military Facilities Protection Law (72 articles); this topic adds Article 36.
- The unified defect ledger lists only Articles 34/57 (penalty omits building civilian facilities) and 11/19 (authority to delimit military zones) for this law; neither touches the Article 36 reply period or rounds.
- No open pull request covers military facilities protection.

## Re-verification

```sh
lake env lean CnLaw/Semantics/Administrative/MilitaryFacilities/ConsultationTimeline.lean
python scripts/semantic_coverage.py --law-id cn_04_016
python scripts/verify_all.py --stage topic
python scripts/check_semantics_conformance.py --base <base>
```
