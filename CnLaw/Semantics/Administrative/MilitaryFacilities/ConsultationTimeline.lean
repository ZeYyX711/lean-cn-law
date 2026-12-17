import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《军事设施保护法》第 36 条：征求意见答复期限的软上限与无界轮次

《中华人民共和国军事设施保护法》（2021-08-01 施行，全国骨架 `cn_04_016`）第 36 条：

- 第 1 款：编制规划、安排可能影响军事设施保护的建设项目，应当书面征求有关军事机关意见。
- 第 2 款：审批部门应当审查征求意见情况；未征求意见的应当要求补充；**建设项目内容在审批过程中发生改变可能影响军事设施保护的，应当再次征求意见**。
- 第 3 款：有关军事机关应当自收到征求意见函之日起**三十日**内书面答复；需要请示上级机关或者勘察、测量、测试的，
  答复时间可以适当延长，**但通常不得超过九十日**。

本模块核验第 3 款的两处结构性特征：

1. 「通常不得超过九十日」是软上限：条文明说「通常」，超过九十日不构成违反本款，因此单轮答复没有硬性外部上限；
2. 第 2 款要求内容改变时「再次征求意见」，但未限制再次征求的次数，也未为整个审批设定总期限，
   因此多轮答复的合计时间没有外部上限。

边界：不判断个案是否确需请示、勘察、测量或测试，不判断内容改变是否「可能影响军事设施保护」，
也不判断「通常」在个案中如何认定。日期以同一时基的整数日序号表示。
-/

namespace CnLaw.Semantics.MilitaryFacilities.ConsultationTimeline

open CnLaw CnLaw.Interpretation

/-! ## 一、单轮答复：三十日基准与九十日软上限 -/

/-- 单轮答复的基准期限：收到征求意见函之日起三十日。 -/
@[legal_model] def baseReplyDay (receivedDay : Nat) : Nat :=
  receivedDay + 30

/-- 单轮答复的延长上限：九十日，且条文以「通常」限定，非硬性禁止超过。 -/
@[legal_model] def extendedReplyDay (receivedDay : Nat) : Nat :=
  receivedDay + 90

/-- 一轮答复的合规判定。`needsFurtherReview` 为需要请示上级机关或者勘察、测量、测试。
不需进一步审查时，答复日不得超过三十日；需要时，本款只要求「通常」不超过九十日，不构成硬性禁止。 -/
@[legal_model] def replyCompliant (needsFurtherReview : Bool) (receivedDay replyDay : Nat) : Bool :=
  if needsFurtherReview then true else decide (replyDay ≤ baseReplyDay receivedDay)

@[legal_model] def art36p3Model : LegalModel (Bool → Nat → Nat → Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_04_016", "2021-08-01", ArticleId.ordinary 36, "3"⟩,
       "有关军事机关应当自收到征求意见函之日起三十日内提出书面答复意见；需要请示上级军事机关或者需要勘察、测量、测试的，答复时间可以适当延长，但通常不得超过九十日。"⟩
     methods := [.literal]
     conclusion := "不需请示或勘察、测量、测试时，答复不得超过三十日；需要时本款只有「通常不超过九十日」的表述，超过九十日不构成本款项下的违规。"
     scopeNote := "只核对第三款的答复期限，不涵盖第一、二款的征求意见义务与再次征求意见的触发条件。"
     externalFacts := ["收到征求意见函的日期、是否需要请示上级机关或者勘察、测量、测试、实际答复日。"] },
   replyCompliant⟩

/-- 九十日不是硬上限：需要进一步审查时，任意长的答复都满足本款。防误报；不作为缺陷入库；待法学复核。 -/
theorem extended_reply_always_compliant (receivedDay replyDay : Nat) :
    replyCompliant true receivedDay replyDay = true := by
  unfold replyCompliant
  rfl

/-- 不需进一步审查时，第三十一日起的答复即不合规。防误报；不作为缺陷入库；待法学复核。 -/
theorem base_reply_expires (receivedDay replyDay : Nat)
    (h : baseReplyDay receivedDay < replyDay) :
    replyCompliant false receivedDay replyDay = false := by
  unfold replyCompliant
  simp only [Bool.false_eq_true, ite_false]
  exact decide_eq_false (Nat.not_le.mpr h)

/-- 延长后的期限恒不早于基准期限。防误报；不作为缺陷入库；待法学复核。 -/
theorem extended_not_before_base (receivedDay : Nat) :
    baseReplyDay receivedDay ≤ extendedReplyDay receivedDay := by
  unfold baseReplyDay extendedReplyDay
  omega

/-! ## 二、多轮答复：再次征求意见的次数无上限 -/

/-- 审批过程中内容改变触发再次征求意见；第 2 款未限制触发次数，故轮次为任意自然数。 -/
@[legal_model] def totalReplyDays (rounds : Nat) (receivedDay : Nat) : Nat :=
  rounds * (extendedReplyDay receivedDay - receivedDay)

@[legal_model] def art36p2Model : LegalModel (Nat → Nat → Nat) :=
  ⟨{ source := ⟨⟨.registered "cn_04_016", "2021-08-01", ArticleId.ordinary 36, "2"⟩,
       "国务院有关部门或者县级以上地方人民政府有关部门审批前款规定的建设项目，应当审查征求军事机关意见的情况；对未按规定征求军事机关意见的，应当要求补充征求意见；建设项目内容在审批过程中发生的改变可能影响军事设施保护的，应当再次征求有关军事机关的意见。"⟩
     methods := [.literal]
     conclusion := "内容改变可能影响军事设施保护时应当再次征求意见，条文未限制再次征求意见的次数。"
     scopeNote := "只核对再次征求意见的触发与次数，不判断内容改变是否可能影响军事设施保护。"
     externalFacts := ["审批过程中内容改变的次数、每次改变是否可能影响军事设施保护。"] },
   totalReplyDays⟩

/-- 多轮合计时间随轮次线性增长，且对任意给定上界都存在超过它的轮次。
防误报；不作为缺陷入库；待法学复核。 -/
theorem rounds_unbounded (bound : Nat) :
    ∃ rounds : Nat, totalReplyDays rounds 0 > bound := by
  refine ⟨bound + 1, ?_⟩
  unfold totalReplyDays extendedReplyDay
  omega

/-- 两轮答复的合计时间已达一百八十日，超过任何单轮上限。
防误报；不作为缺陷入库；待法学复核。 -/
theorem two_rounds_exceed_single_cap :
    totalReplyDays 2 0 = 180 ∧ totalReplyDays 2 0 > extendedReplyDay 0 := by
  decide

/-- 轮次增加时合计时间不减。防误报；不作为缺陷入库；待法学复核。 -/
theorem rounds_monotone (receivedDay : Nat) :
    ∀ rounds : Nat, totalReplyDays rounds receivedDay ≤ totalReplyDays (rounds + 1) receivedDay := by
  intro rounds
  unfold totalReplyDays
  have hsub : extendedReplyDay receivedDay - receivedDay = 90 := by
    unfold extendedReplyDay
    omega
  rw [hsub]
  omega

end CnLaw.Semantics.MilitaryFacilities.ConsultationTimeline
