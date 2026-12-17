## 《军事设施保护法》第 36 条：征求意见答复的软上限与无界轮次（`CnLaw/Semantics/Administrative/MilitaryFacilities/ConsultationTimeline.lean`）

语料依据（`lexifina/china-law@8cfb75cf`，《军事设施保护法》，全国骨架 `cn_04_016`，2021-08-01 施行）：

- 第 36 条第 2 款：审批部门应当审查征求意见情况；未征求的应当要求补充；**建设项目内容在审批过程中发生改变可能影响军事设施保护的，应当再次征求意见**。
- 第 36 条第 3 款：有关军事机关应当自收到征求意见函之日起**三十日**内书面答复；需要请示上级机关或者勘察、测量、测试的，
  答复时间可以适当延长，**但通常不得超过九十日**。

本模块只做文本与算术核对，不判断个案是否需要请示、勘察、测量、测试，不判断内容改变是否可能影响军事设施保护，
也不判断「通常」在个案中如何认定。

| 法定条款项 / 核验目的 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| 第 36 条第 3 款：单轮答复基准三十日、延长九十日 | `baseReplyDay`、`extendedReplyDay` | `extended_not_before_base` |
| 不需进一步审查时，第三十一日起答复即不合规 | `replyCompliant` | `base_reply_expires` |
| 需要进一步审查时，本款只有「通常」不超过九十日，任意长的答复都满足本款 | `replyCompliant` | `extended_reply_always_compliant` |
| 第 36 条第 2 款：再次征求意见的触发与轮次合计 | `totalReplyDays`、`art36p2Model` | — |
| 轮次合计对任意给定上界都存在超过它的轮次 | `totalReplyDays` | `rounds_unbounded` |
| 两轮答复合计一百八十日，超过任何单轮上限 | `totalReplyDays` | `two_rounds_exceed_single_cap` |
| 轮次增加时合计时间不减 | `totalReplyDays` | `rounds_monotone` |

**两处结构性特征**：其一，「通常不得超过九十日」是软上限，超过九十日不构成本款项下的违规，单轮答复因此没有硬性外部上限；
其二，第 2 款要求内容改变时再次征求意见，但未限制次数，也未为整个审批设定总期限，多轮合计时间随轮次线性增长、没有外部上限。
两项叠加后，一个反复修改内容的建设项目可以在没有违反第 36 条任何一款的情况下，让审批在征求意见环节停留任意长时间。

**建模边界**：日期为同一时基的整数日序号，不换算日历、不使用工作日规则、不计送达与途中时间。
`totalReplyDays` 只累加每轮延长后的九十日，不判断各轮是否实际用满，也不判断第 2 款之外的其他中止事由。

## 查重与覆盖说明

- `data/semantic_coverage` 此前对《军事设施保护法》零登记（72 条）；本专题新增第 36 条。
- 统一缺陷账本中该法仅有第 34、57 条（罚则漏列搭建民用设施）与第 11、19 条（军事禁区划定主体）两条线索，均不涉及第 36 条的答复期限与轮次。
- 开放 PR 中无军事设施保护专题。

## 复验

```sh
lake env lean CnLaw/Semantics/Administrative/MilitaryFacilities/ConsultationTimeline.lean
python scripts/semantic_coverage.py --law-id cn_04_016
python scripts/verify_all.py --stage topic
python scripts/check_semantics_conformance.py --base <base>
```
