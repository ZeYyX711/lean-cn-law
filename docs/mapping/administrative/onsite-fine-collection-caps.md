## 《行政处罚法》第 68、69、71 条：当场收缴的两个结构性缺口（`CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean`）

语料依据（`lexifina/china-law@8cfb75cf`，《行政处罚法》，全国骨架 `cn_04_026`，2021-07-15 施行）：

- 第 51 条：当场处罚的罚款封顶，公民**二百元**、法人或者其他组织**三千元**。
- 第 67 条：除当场收缴外，当事人应当自收到决定书之日起**十五日**内到指定银行或者通过电子支付系统缴纳。
- 第 68 条：当场处罚可当场收缴的两种情形——**一百元以下**罚款；**不当场收缴事后难以执行**。
- 第 69 条：边远、水上、交通不便地区，当事人缴纳确有困难且经其提出，可以当场收缴。
- 第 71 条：当场收缴的罚款自收缴之日起**二日**内交至行政机关；**水上收缴的自抵岸之日起二日内**交至；行政机关再于二日内缴付银行。

本模块只做文本与算术核对，不判断个案是否「事后难以执行」、当事人是否「确有困难」、地区是否「边远、水上、交通不便」。

| 法定条款项 / 核验目的 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| 第 51 条：当场处罚封顶二百元 / 三千元 | `decisionCap`、`art51Model` | — |
| 第 68 条第（一）项：一百元以下可当场收缴 | `collectionCap`、`capAllowsCollection`、`art68CapModel` | — |
| 一百元严格低于两档当场处罚封顶 | `collectionCap`、`decisionCap` | `collection_cap_below_both_decision_caps` |
| 公民一百至二百元、法人一百至三千元的当场处罚落在收缴封顶之外 | `capAllowsCollection` | `citizen_gap_exists`、`organization_gap_exists`、`gap_covers_whole_band` |
| 第 68 条第（二）项、第 69 条与金额门槛并列，任一成立即可收缴 | `mayCollectOnSite`、`art68FullModel` | `cap_bypassed_by_hard_enforcement`、`cap_bypassed_by_remote_request` |
| 只有三项事由均不成立时，一百元封顶才单独起作用 | `mayCollectOnSite` | `cap_binds_only_without_other_grounds` |
| 第 71 条：陆上自收缴日、水上自抵岸日起二日交至行政机关 | `remitDay`、`art71Model` | — |
| 水上交款截止日随抵岸日任意后移，抵岸本身无期限 | `remitDay` | `water_remit_unbounded` |
| 抵岸晚于收缴时，水上截止日晚于陆上截止日 | `remitDay` | `water_later_than_land` |
| 当场收缴两段各二日，合计四日，恒短于当事人自缴的十五日 | `remitDay` | `on_site_total_shorter_than_bank_window` |

**第一个缺口**：第 68 条第（一）项的「一百元以下」与第 51 条的二百元 / 三千元之间，确实存在一个只能走银行缴纳的区间；
但第（二）项「不当场收缴事后难以执行」与第 69 条的「确有困难」都不设金额上限，任一项成立即可让任意金额的当场处罚当场收缴。
因此一百元封顶只在三项事由均不成立时才单独起作用，并不构成对当场收缴的独立金额约束。

**第二个缺口**：第 71 条对水上收缴以「抵岸之日」起算，但条文没有为抵岸设定任何期限。
抵岸日可以任意后移，交至行政机关的截止日随之任意后移，而当事人自行缴纳的十五日窗口不受影响。

**建模边界**：金额以元计，日期为同一时基的整数日序号，不换算日历、不使用工作日规则。
`mayCollectOnSite` 只核对三项事由的并列结构，不评价不确定概念在个案中是否成立，也不判断执法实践中的适用比例。

## 查重与覆盖说明

- `AdministrativePenalty/LateSurcharge.lean` 覆盖第 72 条第（一）项的每日 3% 加处罚款与封顶，不涉及第 68、69、71 条的当场收缴。
- `AdministrativePenalty/OnSiteFine.lean` 覆盖第 51 条的当场处罚决定要件，不涉及收缴金额门槛与交款期限。
- `AdministrativePenalty/Hearing.lean`、`DecisionRules.lean` 分别处理听证与决定规则，均未涉及本条。
- 统一缺陷账本中《行政处罚法》的线索为第 18/24、33/57、61、66/72、72 条，均不涉及第 68、69、71 条的当场收缴结构。
- `data/semantic_coverage` 此前登记该法 10 条（第 13、14、32、33、36、51、60、63、64、72 条）；本专题新增第 67、68、71 条。

## 复验

```sh
lake env lean CnLaw/Semantics/Administrative/AdministrativePenalty/OnSiteCollection.lean
python scripts/semantic_coverage.py --law-id cn_04_026
python scripts/verify_all.py --stage topic
python scripts/check_semantics_conformance.py --base <base>
```
