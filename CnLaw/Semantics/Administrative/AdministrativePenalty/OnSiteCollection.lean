import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《行政处罚法》第 68、69、71 条：当场收缴的两个结构性缺口

《中华人民共和国行政处罚法》（2021-01-22 修订，2021-07-15 施行），全国骨架 `cn_04_026`。

- 第 51 条：违法事实确凿并有法定依据，对公民处以**二百元以下**、对法人或者其他组织处以**三千元以下**罚款或者警告的，
  可以当场作出行政处罚决定。
- 第 67 条：除第 68、69 条当场收缴外，当事人应当自收到决定书之日起**十五日**内到指定银行或者通过电子支付系统缴纳罚款。
- 第 68 条：当场作出处罚决定，有下列情形之一的，执法人员可以当场收缴罚款：（一）依法给予**一百元以下**罚款的；
  （二）**不当场收缴事后难以执行**的。
- 第 69 条：边远、水上、交通不便地区，当事人到指定银行或者通过电子支付系统缴纳确有困难，经当事人提出，可以当场收缴。
- 第 71 条：当场收缴的罚款，执法人员应当自收缴之日起**二日**内交至行政机关；**在水上当场收缴的，自抵岸之日起二日内**交至；
  行政机关应当在二日内缴付指定银行。

本模块核验两处结构：

1. 第 68 条第（一）项的一百元封顶严格低于第 51 条的当场处罚封顶，两者之间留下一个只能走银行缴纳的区间；
   但第 68 条第（二）项与第 69 条都以不确定概念或当事人申请为条件、不设金额上限，使一百元封顶不产生独立约束；
2. 第 71 条对水上收缴以「抵岸之日」起算，条文未规定抵岸本身的期限，故交至行政机关的截止日没有外部上限。

边界：不判断个案是否「事后难以执行」、当事人是否「确有困难」、地区是否「边远、水上、交通不便」，
也不判断执法人员是否实际当场收缴。金额以元计，日期以同一时基的整数日序号表示。
-/

namespace CnLaw.Semantics.AdministrativePenalty.OnSiteCollection

open CnLaw CnLaw.Interpretation

@[legal_source] def art68 : LawSource.SourceText where
  provision := ⟨.registered "cn_04_026", "2021-07-15", ArticleId.ordinary 68, "1"⟩
  quotation := "依照本法第五十一条的规定当场作出行政处罚决定，有下列情形之一，执法人员可以当场收缴罚款：（一）依法给予一百元以下罚款的；（二）不当场收缴事后难以执行的。"

/-! ## 一、当场处罚封顶与当场收缴封顶 -/

/-- 第 51 条的当场处罚封顶：公民二百元，法人或者其他组织三千元。 -/
@[legal_model] def decisionCap (citizen : Bool) : Nat :=
  if citizen then 200 else 3000

@[legal_model] def art51Model : LegalModel (Bool → Nat) :=
  ⟨{ source := ⟨⟨.registered "cn_04_026", "2021-07-15", ArticleId.ordinary 51, "1"⟩,
       "违法事实确凿并有法定依据，对公民处以二百元以下、对法人或者其他组织处以三千元以下罚款或者警告的行政处罚的，可以当场作出行政处罚决定。法律另有规定的，从其规定。"⟩
     methods := [.literal]
     conclusion := "当场处罚的罚款封顶，公民二百元、法人或者其他组织三千元。"
     scopeNote := "只核对金额封顶，不涵盖违法事实确凿、有法定依据等其他要件。"
     externalFacts := ["被处罚主体是公民还是法人或者其他组织。"] },
   decisionCap⟩

/-- 第 68 条第（一）项的当场收缴封顶：一百元。 -/
@[legal_model] def collectionCap : Nat :=
  100

/-- 第 68 条第（一）项下的当场收缴资格：罚款不超过一百元。 -/
@[legal_model] def capAllowsCollection (fine : Nat) : Bool :=
  decide (fine ≤ collectionCap)

@[legal_model] def art68CapModel : LegalModel (Nat → Bool) :=
  ⟨{ source := art68
     methods := [.literal]
     conclusion := "一百元以下罚款可以当场收缴。"
     scopeNote := "只核对第（一）项的金额门槛，不涵盖第（二）项的不确定概念。"
     externalFacts := ["罚款数额。"] },
   capAllowsCollection⟩

/-- 一百元封顶严格低于公民与法人两档当场处罚封顶。防误报；不作为缺陷入库；待法学复核。 -/
theorem collection_cap_below_both_decision_caps :
    collectionCap < decisionCap true ∧ collectionCap < decisionCap false := by
  decide

/-- 公民一百元以上二百元以下的当场处罚，落在一百元收缴封顶之外。
防误报；不作为缺陷入库；待法学复核。 -/
theorem citizen_gap_exists :
    ∃ fine, capAllowsCollection fine = false ∧ fine ≤ decisionCap true :=
  ⟨150, by decide⟩

/-- 法人或者其他组织一百元以上三千元以下的当场处罚，同样落在收缴封顶之外。
防误报；不作为缺陷入库；待法学复核。 -/
theorem organization_gap_exists :
    ∃ fine, capAllowsCollection fine = false ∧ fine ≤ decisionCap false :=
  ⟨2000, by decide⟩

/-- 该区间对任何一百元以上的当场处罚都成立，不止算例。
防误报；不作为缺陷入库；待法学复核。 -/
theorem gap_covers_whole_band (citizen : Bool) (fine : Nat)
    (hLow : collectionCap < fine) (hHigh : fine ≤ decisionCap citizen) :
    capAllowsCollection fine = false ∧ fine ≤ decisionCap citizen := by
  refine ⟨?_, hHigh⟩
  unfold capAllowsCollection collectionCap
  exact decide_eq_false (Nat.not_le.mpr hLow)

/-! ## 二、第 68 条第（二）项与第 69 条使一百元封顶不产生独立约束 -/

/-- 当场收缴的三项法定事由：一百元以下、事后难以执行、边远水上交通不便且当事人提出确有困难。 -/
@[legal_model] structure CollectionGrounds where
  fine : Nat
  hardToEnforceLater : Bool
  remoteAndRequested : Bool
  deriving Repr, DecidableEq

/-- 任一法定事由成立即可当场收缴；后两项不设金额上限。 -/
@[legal_model] def mayCollectOnSite (g : CollectionGrounds) : Bool :=
  capAllowsCollection g.fine || g.hardToEnforceLater || g.remoteAndRequested

@[legal_model] def art68FullModel : LegalModel (CollectionGrounds → Bool) :=
  ⟨{ source := art68
     methods := [.literal, .systematic]
     supporting := [⟨⟨⟨.registered "cn_04_026", "2021-07-15", ArticleId.ordinary 69, "1"⟩,
       "在边远、水上、交通不便地区，行政机关及其执法人员依照本法第五十一条、第五十七条的规定作出罚款决定后，当事人到指定的银行或者通过电子支付系统缴纳罚款确有困难，经当事人提出，行政机关及其执法人员可以当场收缴罚款。"⟩,
       .relatedProvision, "边远、水上、交通不便地区经当事人提出可以当场收缴，同样不设金额上限。"⟩]
     conclusion := "第（一）项的金额门槛与第（二）项、第 69 条并列，任一成立即可当场收缴；后两项不设金额上限。"
     scopeNote := "只核对三项事由的并列关系，不判断「事后难以执行」「确有困难」等不确定概念是否成立。"
     externalFacts := ["罚款数额、是否不当场收缴事后难以执行、是否属边远水上交通不便地区且当事人提出确有困难。"] },
   mayCollectOnSite⟩

/-- 事后难以执行一项成立时，任意金额的当场处罚都可以当场收缴，一百元封顶不构成约束。
防误报；不作为缺陷入库；待法学复核。 -/
theorem cap_bypassed_by_hard_enforcement (fine : Nat) :
    mayCollectOnSite ⟨fine, true, false⟩ = true := by
  unfold mayCollectOnSite
  simp

/-- 边远水上交通不便且当事人提出时，同样可以绕过一百元封顶。
防误报；不作为缺陷入库；待法学复核。 -/
theorem cap_bypassed_by_remote_request (fine : Nat) :
    mayCollectOnSite ⟨fine, false, true⟩ = true := by
  unfold mayCollectOnSite
  simp

/-- 三项事由均不成立时，只有一百元以下的罚款可以当场收缴。
防误报；不作为缺陷入库；待法学复核。 -/
theorem cap_binds_only_without_other_grounds (fine : Nat) :
    mayCollectOnSite ⟨fine, false, false⟩ = capAllowsCollection fine := by
  unfold mayCollectOnSite
  simp

/-! ## 三、水上收缴以抵岸日起算，抵岸本身无期限 -/

/-- 当场收缴罚款交至行政机关的截止日：陆上自收缴日起二日，水上自抵岸日起二日。 -/
@[legal_model] def remitDay (onWater : Bool) (collectedDay landingDay : Nat) : Nat :=
  if onWater then landingDay + 2 else collectedDay + 2

@[legal_model] def art71Model : LegalModel (Bool → Nat → Nat → Nat) :=
  ⟨{ source := ⟨⟨.registered "cn_04_026", "2021-07-15", ArticleId.ordinary 71, "1"⟩,
       "执法人员当场收缴的罚款，应当自收缴罚款之日起二日内，交至行政机关；在水上当场收缴的罚款，应当自抵岸之日起二日内交至行政机关；行政机关应当在二日内将罚款缴付指定的银行。"⟩
     methods := [.literal]
     supporting := [⟨⟨⟨.registered "cn_04_026", "2021-07-15", ArticleId.ordinary 67, "3"⟩,
       "当事人应当自收到行政处罚决定书之日起十五日内，到指定的银行或者通过电子支付系统缴纳罚款。银行应当收受罚款，并将罚款直接上缴国库。"⟩,
       .relatedProvision, "非当场收缴时当事人自缴窗口为十五日。"⟩]
     conclusion := "陆上自收缴之日起二日内交至行政机关，水上自抵岸之日起二日内交至；行政机关再于二日内缴付银行。"
     scopeNote := "只核对交至行政机关的起算点与二日，不涵盖行政机关缴付银行的二日。"
     externalFacts := ["是否在水上收缴、收缴日、抵岸日。"] },
   remitDay⟩

/-- 水上收缴的交款截止日随抵岸日任意后移，条文未给抵岸设期限。
防误报；不作为缺陷入库；待法学复核。 -/
theorem water_remit_unbounded (collectedDay : Nat) :
    ∀ bound : Nat, ∃ landingDay : Nat, remitDay true collectedDay landingDay > bound := by
  intro bound
  exact ⟨bound + 1, by unfold remitDay; simp; omega⟩

/-- 抵岸日晚于收缴日时，水上交款截止日晚于陆上截止日。
防误报；不作为缺陷入库；待法学复核。 -/
theorem water_later_than_land (collectedDay landingDay : Nat) (h : collectedDay < landingDay) :
    remitDay false collectedDay landingDay < remitDay true collectedDay landingDay := by
  unfold remitDay
  simp
  omega

/-- 两日交款与两日缴付银行合计四日，恒短于当事人自行缴纳的十五日。
防误报；不作为缺陷入库；待法学复核。 -/
theorem on_site_total_shorter_than_bank_window :
    2 + 2 < 15 ∧ remitDay false 0 0 = 2 := by
  decide

end CnLaw.Semantics.AdministrativePenalty.OnSiteCollection
