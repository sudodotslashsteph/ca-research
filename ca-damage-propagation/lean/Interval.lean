import Lean

namespace Sensitivity

abbrev Row := Int → Bool
abbrev Rule := Bool → Bool → Bool → Bool

def CenterPermutive (f : Rule) : Prop :=
  ∀ a b c, f a (!b) c ≠ f a b c

def step (f : Rule) (x : Row) : Row :=
  fun i => f (x (i - 1)) (x i) (x (i + 1))

def evolve (f : Rule) (x : Row) : Nat → Row
  | 0 => x
  | t+1 => step f (evolve f x t)

def flip (x : Row) (j : Int) : Row :=
  fun i => if i = j then !(x i) else x i

def leftEdge (f : Rule) (x : Row) (i : Int) : Prop :=
  f (!(x (i - 1))) (x i) (x (i + 1)) ≠ step f x i

def centerEdge (f : Rule) (x : Row) (i : Int) : Prop :=
  f (x (i - 1)) (!(x i)) (x (i + 1)) ≠ step f x i

def rightEdge (f : Rule) (x : Row) (i : Int) : Prop :=
  f (x (i - 1)) (x i) (!(x (i + 1))) ≠ step f x i

def advance (f : Rule) (x : Row) (R : Int → Prop) (i : Int) : Prop :=
  (R (i - 1) ∧ leftEdge f x i) ∨
  (R i ∧ centerEdge f x i) ∨
  (R (i + 1) ∧ rightEdge f x i)

def reached (f : Rule) (x : Row) (j : Int) : Nat → Int → Prop
  | 0 => fun i => i = j
  | t+1 => advance f (evolve f x t) (reached f x j t)

def Interval (R : Int → Prop) : Prop :=
  ∃ L U : Int, L ≤ U ∧ ∀ i, R i ↔ L ≤ i ∧ i ≤ U

theorem advanceInterval (f : Rule) (cp : CenterPermutive f)
    (x : Row) (R : Int → Prop) (hr : Interval R) :
    Interval (advance f x R) := by
  classical
  rcases hr with ⟨L, U, hlu, hr⟩
  let A := if rightEdge f x (L - 1) then L - 1 else L
  let B := if leftEdge f x (U + 1) then U + 1 else U
  have hAL : A ≤ L := by dsimp [A]; split <;> omega
  have hUB : U ≤ B := by dsimp [B]; split <;> omega
  have hA : L - 1 ≤ A := by dsimp [A]; split <;> omega
  have hB : B ≤ U + 1 := by dsimp [B]; split <;> omega
  have lo : advance f x R (L - 1) ↔ rightEdge f x (L - 1) := by
    unfold advance
    rw [hr, hr, hr]
    constructor
    · rintro (⟨h, _⟩ | ⟨h, _⟩ | ⟨_, h⟩) <;> first | exact h | omega
    · intro h
      exact Or.inr (Or.inr ⟨by omega, h⟩)
  have hi : advance f x R (U + 1) ↔ leftEdge f x (U + 1) := by
    unfold advance
    rw [hr, hr, hr]
    constructor
    · rintro (⟨_, h⟩ | ⟨h, _⟩ | ⟨h, _⟩) <;> first | exact h | omega
    · intro h
      exact Or.inl ⟨by omega, h⟩
  refine ⟨A, B, by omega, ?_⟩
  intro i
  by_cases hleft : i < L
  · constructor
    · intro h
      have hil : i = L - 1 := by
        unfold advance at h
        rcases h with ⟨h, _⟩ | ⟨h, _⟩ | ⟨h, _⟩ <;> rw [hr] at h <;> omega
      subst i
      have he := lo.mp h
      have ha : A = L - 1 := if_pos he
      omega
    · intro h
      have hil : i = L - 1 := by omega
      subst i
      apply lo.mpr
      apply Classical.byContradiction
      intro he
      have ha : A = L := if_neg he
      omega
  · by_cases hright : U < i
    · constructor
      · intro h
        have hiu : i = U + 1 := by
          unfold advance at h
          rcases h with ⟨h, _⟩ | ⟨h, _⟩ | ⟨h, _⟩ <;> rw [hr] at h <;> omega
        subst i
        have he := hi.mp h
        have hb : B = U + 1 := if_pos he
        omega
      · intro h
        have hiu : i = U + 1 := by omega
        subst i
        apply hi.mpr
        apply Classical.byContradiction
        intro he
        have hb : B = U := if_neg he
        omega
    · constructor
      · intro _; omega
      · intro _
        exact Or.inr (Or.inl ⟨(hr i).mpr (by omega), cp _ _ _⟩)

theorem advanceContains (f : Rule) (cp : CenterPermutive f)
    (x y : Row) (R : Int → Prop) (hr : Interval R)
    (cover : ∀ i, x i ≠ y i → R i) :
    ∀ i, step f x i ≠ step f y i → advance f x R i := by
  rcases hr with ⟨L, U, hlu, hr⟩
  intro i h
  by_cases hc : R i
  · exact Or.inr (Or.inl ⟨hc, cp _ _ _⟩)
  · have same : ∀ k, ¬ R k → x k = y k := by
      intro k hk
      apply Classical.byContradiction
      intro hne
      exact hk (cover k hne)
    by_cases hleft : i < L
    · have hl : x (i - 1) = y (i - 1) := same _ (by rw [hr]; omega)
      have hm : x i = y i := same _ hc
      have hd : x (i + 1) ≠ y (i + 1) := by
        intro he
        apply h
        simp only [step, hl, hm, he]
      have hf : y (i + 1) = !(x (i + 1)) := by
        cases hx : x (i + 1) <;> cases hy : y (i + 1) <;> simp_all
      refine Or.inr (Or.inr ⟨cover _ hd, ?_⟩)
      intro he
      apply h
      change step f x i = step f y i
      unfold step at he ⊢
      rw [← hl, ← hm, hf, he]
    · have hright : U < i := by rw [hr] at hc; omega
      have hl : x (i + 1) = y (i + 1) := same _ (by rw [hr]; omega)
      have hm : x i = y i := same _ hc
      have hd : x (i - 1) ≠ y (i - 1) := by
        intro he
        apply h
        simp only [step, hl, hm, he]
      have hf : y (i - 1) = !(x (i - 1)) := by
        cases hx : x (i - 1) <;> cases hy : y (i - 1) <;> simp_all
      refine Or.inl ⟨cover _ hd, ?_⟩
      intro he
      apply h
      change step f x i = step f y i
      unfold step at he ⊢
      rw [← hl, ← hm, hf, he]

theorem intervalTheorem (f : Rule) (cp : CenterPermutive f) (x : Row)
    (j : Int) (t : Nat) :
    Interval (reached f x j t) ∧
    ∀ i, evolve f x t i ≠ evolve f (flip x j) t i → reached f x j t i := by
  induction t with
  | zero =>
    constructor
    · exact ⟨j, j, by omega, fun i => by simp only [reached]; omega⟩
    · intro i h
      simp only [evolve, reached] at *
      apply Classical.byContradiction
      intro hne
      exact h (by simp [flip, hne])
  | succ t ih =>
    exact ⟨advanceInterval f cp _ _ ih.1,
      advanceContains f cp _ _ _ ih.1 ih.2⟩

def rule54 : Rule := fun a b c => Bool.xor b (a || c)

theorem rule54CenterPermutive : CenterPermutive rule54 := by
  intro a b c
  cases a <;> cases b <;> cases c <;> decide

theorem rule54Interval (x : Row) (j : Int) (t : Nat) :
    Interval (reached rule54 x j t) ∧
    ∀ i, evolve rule54 x t i ≠ evolve rule54 (flip x j) t i →
      reached rule54 x j t i :=
  intervalTheorem rule54 rule54CenterPermutive x j t

#print axioms intervalTheorem
#print axioms rule54Interval

end Sensitivity
