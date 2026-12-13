import SevenWheel
import PrimeCoverage

/-!
# Adding one large prime to the sieve through 7

Keep 3, 5, 7 and the odd numbers coprime to 210. Then choose one more sieve
number `r ≥ 41` coprime to 210, for example a prime, and remove its proper
multiples. For **every** such `r` the normalized wall is at most 1 at every
depth, the entire row is binary at depth 15, and depth 14 still contains a 2.

The removed multiples of `r` are at least `2r ≥ 82` apart, while 16
consecutive old gaps span at most 76. A window of 16 new gaps therefore meets
at most one merged gap. Each depth-15 cell agrees with either the old sieve
or one of the 48 single-deletion models certified in `SevenWheel`.
-/

namespace Gilbreath.AddPrime

open Gilbreath Gilbreath.SevenWheel

/-! ## The sieve -/

/-- Survivors of the sieve through 7, starting at 3. -/
def OldSurv (n : Nat) : Prop :=
  3 ≤ n ∧ n % 2 = 1 ∧ (n % 3 ≠ 0 ∨ n = 3) ∧ (n % 5 ≠ 0 ∨ n = 5) ∧ (n % 7 ≠ 0 ∨ n = 7)

instance (n : Nat) : Decidable (OldSurv n) := by unfold OldSurv; infer_instance

/-- After adding `r`, its proper multiples disappear and `r` itself remains. -/
def NewSurv (r n : Nat) : Prop := OldSurv n ∧ (n % r ≠ 0 ∨ n = r)

/-- An old survivor that `r` removes. -/
def Removed (r n : Nat) : Prop := OldSurv n ∧ n % r = 0 ∧ n ≠ r

/-- The added sieve number: at least 41, and coprime to 2, 3, 5 and 7. -/
structure Admissible (r : Nat) : Prop where
  large : 41 ≤ r
  odd : r % 2 = 1
  not3 : r % 3 ≠ 0
  not5 : r % 5 ≠ 0
  not7 : r % 7 ≠ 0

/-! ## The old survivors, enumerated by `SevenWheel.endpoint` -/

private theorem old_shift (n : Nat) (h : 8 ≤ n) : OldSurv (n + 210) ↔ OldSurv n := by
  unfold OldSurv
  constructor <;> intro h' <;> omega

/-- Lift a statement about indices from the first 51 to all, by periodicity. -/
private theorem by_period {P : Nat → Prop} (base : ∀ i, i < 51 → P i)
    (step : ∀ i, 3 ≤ i → P i → P (i + 48)) : ∀ i, P i := by
  intro i
  induction i using Nat.strongRecOn with
  | ind i ih =>
    by_cases h : i < 51
    · exact base i h
    · have := step (i - 48) (by omega) (ih (i - 48) (by omega))
      rwa [show i - 48 + 48 = i by omega] at this

private theorem step_base : ∀ i : Fin 51,
    endpoint i.val + 2 ≤ endpoint (i.val + 1) ∧ endpoint (i.val + 1) ≤ endpoint i.val + 10 ∧
      endpoint i.val % 2 = 1 := by decide

/-- Successive old survivors differ by an even amount from 2 to 10. -/
theorem endpoint_step (i : Nat) :
    endpoint i + 2 ≤ endpoint (i + 1) ∧ endpoint (i + 1) ≤ endpoint i + 10 ∧
      endpoint i % 2 = 1 := by
  apply by_period (P := fun i => endpoint i + 2 ≤ endpoint (i + 1) ∧
    endpoint (i + 1) ≤ endpoint i + 10 ∧ endpoint i % 2 = 1)
  · intro i hi; exact step_base ⟨i, hi⟩
  · intro i hi h
    rw [endpoint_period i hi, show i + 48 + 1 = (i + 1) + 48 by omega,
      endpoint_period (i + 1) (by omega)]
    omega

theorem endpoint_lt {a b : Nat} (h : a < b) : endpoint a < endpoint b := by
  induction b with
  | zero => omega
  | succ b ih =>
    have := (endpoint_step b).1
    by_cases hab : a = b
    · subst hab; omega
    · have := ih (by omega); omega

theorem endpoint_le {a b : Nat} (h : a ≤ b) : endpoint a ≤ endpoint b := by
  rcases Nat.lt_or_eq_of_le h with h | h
  · exact Nat.le_of_lt (endpoint_lt h)
  · subst h; exact Nat.le_refl _

private theorem span_base : ∀ i : Fin 51, endpoint (i.val + 16) ≤ endpoint i.val + 76 := by
  decide

/-- Sixteen consecutive old gaps span at most 76, including across the seam. -/
theorem endpoint_span (i : Nat) : endpoint (i + 16) ≤ endpoint i + 76 := by
  apply by_period (P := fun i => endpoint (i + 16) ≤ endpoint i + 76)
  · intro i hi; exact span_base ⟨i, hi⟩
  · intro i hi h
    rw [endpoint_period i hi, show i + 48 + 16 = (i + 16) + 48 by omega,
      endpoint_period (i + 16) (by omega)]
    omega

private theorem old_base : ∀ i : Fin 51, OldSurv (endpoint i.val) := by decide

theorem endpoint_old (i : Nat) : OldSurv (endpoint i) := by
  apply by_period (P := fun i => OldSurv (endpoint i))
  · intro i hi; exact old_base ⟨i, hi⟩
  · intro i hi h
    rw [endpoint_period i hi]
    have : 8 ≤ endpoint i := by
      have := endpoint_le (show 3 ≤ i from hi)
      have : endpoint 3 = 11 := by decide
      omega
    exact (old_shift _ this).2 h

private theorem gap_free_base : ∀ i : Fin 51, ∀ d : Fin 10,
    0 < d.val → endpoint i.val + d.val < endpoint (i.val + 1) →
      ¬ OldSurv (endpoint i.val + d.val) := by decide

/-- No old survivor lies strictly between two successive endpoints. -/
theorem endpoint_gap_free (i d : Nat) (hd : 0 < d) (hlt : endpoint i + d < endpoint (i + 1)) :
    ¬ OldSurv (endpoint i + d) := by
  have hstep := endpoint_step i
  have hd10 : d < 10 := by omega
  revert hd hlt
  apply by_period (P := fun i => 0 < d → endpoint i + d < endpoint (i + 1) →
    ¬ OldSurv (endpoint i + d))
  · intro i hi; exact gap_free_base ⟨i, hi⟩ ⟨d, hd10⟩
  · intro i hi h hd hlt
    rw [endpoint_period i hi, show i + 48 + 1 = (i + 1) + 48 by omega,
      endpoint_period (i + 1) (by omega)] at hlt
    rw [endpoint_period i hi, show endpoint i + 210 + d = (endpoint i + d) + 210 by omega]
    have : 8 ≤ endpoint i + d := by
      have := endpoint_le (show 3 ≤ i from hi)
      have : endpoint 3 = 11 := by decide
      omega
    rw [old_shift _ this]
    exact h hd (by omega)

private theorem locate (n : Nat) (hn : 3 ≤ n) : ∃ i, endpoint i ≤ n ∧ n < endpoint (i + 1) := by
  induction n with
  | zero => omega
  | succ n ih =>
    by_cases h3 : n + 1 = 3
    · exact ⟨0, by rw [h3]; decide, by rw [h3]; decide⟩
    · obtain ⟨i, hi, hlt⟩ := ih (by omega)
      by_cases hnext : n + 1 < endpoint (i + 1)
      · exact ⟨i, by omega, hnext⟩
      · have := (endpoint_step (i + 1)).1
        exact ⟨i + 1, by omega, by omega⟩

/-- Every old survivor is an endpoint. -/
theorem endpoint_range {n : Nat} (h : OldSurv n) : ∃ i, endpoint i = n := by
  obtain ⟨i, hi, hlt⟩ := locate n h.1
  refine ⟨i, ?_⟩
  apply Classical.byContradiction
  intro hne
  have free := endpoint_gap_free i (n - endpoint i) (by omega) (by omega)
  rw [show endpoint i + (n - endpoint i) = n by omega] at free
  exact free h

private theorem residue_base : ∀ i : Fin 51,
    endpoint i.val % 210 = 97 → 3 ≤ i.val ∧ (i.val - 3) % 48 = 20 := by decide

/-- The survivors congruent to 97 modulo 210 sit at one phase of the period. -/
theorem endpoint_residue (i : Nat) (h : endpoint i % 210 = 97) : 3 ≤ i ∧ (i - 3) % 48 = 20 := by
  revert h
  apply by_period (P := fun i => endpoint i % 210 = 97 → 3 ≤ i ∧ (i - 3) % 48 = 20)
  · intro i hi; exact residue_base ⟨i, hi⟩
  · intro i hi h hmod
    rw [endpoint_period i hi] at hmod
    have := h (by omega)
    omega

/-! ## Removed multiples are far apart -/

theorem Admissible.old {r : Nat} (hr : Admissible r) : OldSurv r := by
  have := hr.large; have := hr.odd; have := hr.not3; have := hr.not5; have := hr.not7
  unfold OldSurv; omega

private theorem removed_factor {r n : Nat} (hr : Admissible r) (h : Removed r n) :
    ∃ q, n = r * q ∧ q % 2 = 1 ∧ 11 ≤ q := by
  obtain ⟨⟨h3, hodd, hm3, hm5, hm7⟩, hmod, hne⟩ := h
  have hlarge := hr.large
  have hn : n = r * (n / r) := by
    have := Nat.mod_add_div n r
    omega
  refine ⟨n / r, hn, ?_⟩
  generalize n / r = q at hn ⊢
  have hq2 : q % 2 = 1 := by
    have h2 := Nat.mul_mod r q 2
    rw [hr.odd, ← hn] at h2
    omega
  refine ⟨hq2, ?_⟩
  have hnot3 : n ≠ 3 := by
    intro h; rw [h, Nat.mod_eq_of_lt (by omega)] at hmod; omega
  have hnot5 : n ≠ 5 := by
    intro h; rw [h, Nat.mod_eq_of_lt (by omega)] at hmod; omega
  have hnot7 : n ≠ 7 := by
    intro h; rw [h, Nat.mod_eq_of_lt (by omega)] at hmod; omega
  have hq3 : q % 3 ≠ 0 := by
    intro hq
    have h3' := Nat.mul_mod r q 3
    rw [hq, Nat.mul_zero, Nat.zero_mod, ← hn] at h3'
    omega
  have hq5 : q % 5 ≠ 0 := by
    intro hq
    have h5' := Nat.mul_mod r q 5
    rw [hq, Nat.mul_zero, Nat.zero_mod, ← hn] at h5'
    omega
  have hq7 : q % 7 ≠ 0 := by
    intro hq
    have h7' := Nat.mul_mod r q 7
    rw [hq, Nat.mul_zero, Nat.zero_mod, ← hn] at h7'
    omega
  have hq1 : q ≠ 1 := by
    intro hq; rw [hq, Nat.mul_one] at hn; exact hne hn
  have hq0 : q ≠ 0 := by
    intro hq; rw [hq, Nat.mul_zero] at hn; omega
  have small : ∀ u : Fin 11, u.val % 2 = 1 → u.val % 3 ≠ 0 → u.val % 5 ≠ 0 →
      u.val % 7 ≠ 0 → u.val ≠ 1 → False := by decide
  apply Classical.byContradiction
  intro hlt
  exact small ⟨q, by omega⟩ hq2 hq3 hq5 hq7 hq1

/-- The first removed number is at least `11 r`. -/
theorem removed_large {r n : Nat} (hr : Admissible r) (h : Removed r n) : 11 * r ≤ n := by
  obtain ⟨q, hn, _, hq⟩ := removed_factor hr h
  have := Nat.mul_le_mul_left r hq
  rw [hn, Nat.mul_comm 11 r]
  exact this

/-- Distinct removed numbers are odd multiples of `r`, at least `2r` apart. -/
theorem removed_far {r a b : Nat} (hr : Admissible r) (ha : Removed r a) (hb : Removed r b)
    (hab : a < b) : a + 2 * r ≤ b := by
  obtain ⟨qa, rfl, hqa, _⟩ := removed_factor hr ha
  obtain ⟨qb, rfl, hqb, _⟩ := removed_factor hr hb
  have hlt : qa < qb := by
    apply Classical.byContradiction
    intro hge
    have := Nat.mul_le_mul_left r (show qb ≤ qa by omega)
    omega
  have := Nat.mul_le_mul_left r (show qa + 2 ≤ qb by omega)
  rw [Nat.mul_add] at this
  omega

/-- Two removed endpoints are at least 17 old positions apart. -/
theorem removed_index_far {r a b : Nat} (hr : Admissible r) (ha : Removed r (endpoint a))
    (hb : Removed r (endpoint b)) (hab : a < b) : a + 17 ≤ b := by
  apply Classical.byContradiction
  intro hclose
  have far := removed_far hr ha hb (endpoint_lt hab)
  have span := endpoint_span a
  have := endpoint_le (show b ≤ a + 16 by omega)
  have := hr.large
  omega

/-! ## The new survivors -/

/-- Whether `r` removes the old survivor at index `i`. -/
def removedAt (r i : Nat) : Bool := endpoint i % r == 0 && endpoint i != r

theorem removedAt_iff (r i : Nat) : removedAt r i = true ↔ Removed r (endpoint i) := by
  have := endpoint_old i
  unfold removedAt Removed
  simp only [Bool.and_eq_true, beq_iff_eq, bne_iff_ne, ne_eq]
  constructor
  · intro h; exact ⟨this, h.1, h.2⟩
  · intro h; exact ⟨h.2.1, h.2.2⟩

/-- Old index of the `j`-th new survivor. -/
def idx (r : Nat) : Nat → Nat
  | 0 => 0
  | j + 1 => if removedAt r (idx r j + 1) then idx r j + 2 else idx r j + 1

/-- The increasing survivors after adding `r`. -/
def endpointR (r j : Nat) : Nat := endpoint (idx r j)

theorem idx_step (r j : Nat) :
    (idx r (j + 1) = idx r j + 1 ∧ ¬ Removed r (endpoint (idx r j + 1))) ∨
    (idx r (j + 1) = idx r j + 2 ∧ Removed r (endpoint (idx r j + 1))) := by
  by_cases h : removedAt r (idx r j + 1) = true
  · right
    exact ⟨by simp only [idx, h, if_true], (removedAt_iff r _).1 h⟩
  · left
    refine ⟨by simp only [idx, h, if_false, Bool.false_eq_true], ?_⟩
    intro hrem
    exact h ((removedAt_iff r _).2 hrem)

theorem idx_lt_succ (r j : Nat) : idx r j < idx r (j + 1) := by
  rcases idx_step r j with ⟨h, _⟩ | ⟨h, _⟩ <;> omega

theorem idx_lt {r a b : Nat} (h : a < b) : idx r a < idx r b := by
  induction b with
  | zero => omega
  | succ b ih =>
    have := idx_lt_succ r b
    by_cases hab : a = b
    · subst hab; exact this
    · have := ih (by omega); omega

/-- No new endpoint is removed. -/
theorem idx_kept {r : Nat} (hr : Admissible r) (j : Nat) : ¬ Removed r (endpoint (idx r j)) := by
  cases j with
  | zero =>
    intro h
    have h0 : endpoint (idx r 0) = 3 := (by decide : endpoint 0 = 3)
    rw [h0] at h
    have := hr.large
    have := h.2.1
    rw [Nat.mod_eq_of_lt (by omega)] at this
    omega
  | succ j =>
    rcases idx_step r j with ⟨h, hk⟩ | ⟨h, hrem⟩
    · rw [h]; exact hk
    · rw [h]
      intro hrem2
      have := removed_index_far hr hrem hrem2 (by omega)
      omega

private theorem idx_bracket (r i : Nat) : ∃ j, idx r j ≤ i ∧ i < idx r (j + 1) := by
  induction i with
  | zero => exact ⟨0, Nat.zero_le _, by have := idx_lt_succ r 0; simp only [idx] at this ⊢; omega⟩
  | succ i ih =>
    obtain ⟨j, hj, hlt⟩ := ih
    by_cases hnext : i + 1 < idx r (j + 1)
    · exact ⟨j, by omega, hnext⟩
    · have := idx_lt_succ r (j + 1)
      exact ⟨j + 1, by omega, by omega⟩

/-- Every old survivor that `r` keeps is reached. -/
theorem idx_surj {r i : Nat} (hk : ¬ Removed r (endpoint i)) : ∃ j, idx r j = i := by
  obtain ⟨j, hj, hlt⟩ := idx_bracket r i
  rcases idx_step r j with ⟨h, _⟩ | ⟨h, hrem⟩
  · exact ⟨j, by omega⟩
  · by_cases heq : idx r j = i
    · exact ⟨j, heq⟩
    · exact absurd (show i = idx r j + 1 by omega ▸ hrem) hk

/-- `endpointR r` lists exactly the survivors of the larger sieve, in order. -/
theorem endpointR_enumerates {r : Nat} (hr : Admissible r) :
    Enumerates (endpointR r) (NewSurv r) where
  increasing := fun _ _ h => endpoint_lt (idx_lt h)
  range_iff := by
    intro n
    constructor
    · intro ⟨hold, hkeep⟩
      obtain ⟨i, rfl⟩ := endpoint_range hold
      obtain ⟨j, hj⟩ := idx_surj (r := r) (i := i) (by
        intro ⟨_, hmod, hne⟩
        rcases hkeep with h | h
        · exact h hmod
        · exact hne h)
      exact ⟨j, by simp only [endpointR, hj]⟩
    · intro ⟨j, hj⟩
      subst hj
      refine ⟨endpoint_old _, ?_⟩
      by_cases hmod : endpointR r j % r = 0
      · by_cases heq : endpointR r j = r
        · exact Or.inr heq
        · exact absurd ⟨endpoint_old _, hmod, heq⟩ (idx_kept hr j)
      · exact Or.inl hmod

/-! ## Windows of sixteen new gaps -/

private theorem window_prefix {r : Nat} (hr : Admissible r) (j : Nat) : ∀ n, n ≤ 16 →
    (∀ k, k ≤ n → idx r (j + k) = idx r j + k) ∨
    (∃ m, 1 ≤ m ∧ m ≤ n ∧ Removed r (endpoint (idx r j + m)) ∧
      (∀ k, k < m → idx r (j + k) = idx r j + k) ∧
      (∀ k, m ≤ k → k ≤ n → idx r (j + k) = idx r j + k + 1)) := by
  intro n
  induction n with
  | zero =>
    intro _
    left
    intro k hk
    obtain rfl : k = 0 := by omega
    rfl
  | succ n ih =>
    intro hn
    rcases ih (by omega) with hl | ⟨m, hm1, hmn, hrem, hbefore, hafter⟩
    · have hcur := hl n (Nat.le_refl _)
      rcases idx_step r (j + n) with ⟨hs, _⟩ | ⟨hs, hrem⟩
      · left
        intro k hk
        by_cases hkn : k ≤ n
        · exact hl k hkn
        · obtain rfl : k = n + 1 := by omega
          rw [← Nat.add_assoc, hs, hcur]; omega
      · right
        rw [hcur] at hrem
        refine ⟨n + 1, by omega, Nat.le_refl _, by rwa [← Nat.add_assoc], ?_, ?_⟩
        · intro k hk; exact hl k (by omega)
        · intro k hk1 hk2
          obtain rfl : k = n + 1 := by omega
          rw [← Nat.add_assoc, hs, hcur]; omega
    · have hcur := hafter n hmn (Nat.le_refl _)
      rcases idx_step r (j + n) with ⟨hs, _⟩ | ⟨hs, hrem2⟩
      · right
        refine ⟨m, hm1, by omega, hrem, hbefore, ?_⟩
        intro k hk1 hk2
        by_cases hkn : k ≤ n
        · exact hafter k hk1 hkn
        · obtain rfl : k = n + 1 := by omega
          rw [← Nat.add_assoc, hs, hcur]; omega
      · exfalso
        rw [hcur] at hrem2
        have := removed_index_far hr hrem hrem2 (by omega)
        omega

/-- A window of 17 new endpoints either repeats 17 old ones, or skips exactly
one removed old survivor. -/
theorem window_cases {r : Nat} (hr : Admissible r) (j : Nat) :
    (∀ k, k ≤ 16 → idx r (j + k) = idx r j + k) ∨
    (∃ m, 1 ≤ m ∧ m ≤ 16 ∧ Removed r (endpoint (idx r j + m)) ∧
      (∀ k, k < m → idx r (j + k) = idx r j + k) ∧
      (∀ k, m ≤ k → k ≤ 16 → idx r (j + k) = idx r j + k + 1)) :=
  window_prefix hr j 16 (Nat.le_refl _)

/-- The normalized gaps of the larger sieve. -/
abbrev gaps (r : Nat) : Nat → Nat := normalizedGaps (endpointR r)

private theorem gap_single {r k : Nat} (h : idx r (k + 1) = idx r k + 1) :
    gaps r k = top (idx r k) := by
  simp only [gaps, normalizedGaps, endpointR, h, top]

private theorem gap_double {r k : Nat} (h : idx r (k + 1) = idx r k + 2) :
    gaps r k = top (idx r k) + top (idx r k + 1) + 1 := by
  simp only [gaps, normalizedGaps, endpointR, h, top]
  have h1 := endpoint_step (idx r k)
  have h2 := endpoint_step (idx r k + 1)
  rw [show idx r k + 2 = idx r k + 1 + 1 by omega]
  omega

/-- An unchanged window reads the old row directly. -/
private theorem old_window {r j : Nat} (hl : ∀ k, k ≤ 16 → idx r (j + k) = idx r j + k)
    (t : Nat) (ht : t ≤ 15) : evolve (gaps r) t j = evolve top t (idx r j) := by
  apply window_congr
  intro k hk
  have h1 := hl k (by omega)
  have h2 := hl (k + 1) (by omega)
  rw [← Nat.add_assoc] at h2
  rw [gap_single (by rw [h2, h1]; omega), h1]

private theorem phase_at (p : Fin 48) (x : Int) (n : Nat)
    (h : ((x + p.val) % 48).toNat = n % 48) : phase p x = top (3 + n) := by
  rw [phase_eq_top, h, ← top_reduce]

/-- A window that skips one removed survivor reads a single-deletion model. -/
private theorem merged_window {r j m : Nat} (hi : 3 ≤ idx r j) (hm1 : 1 ≤ m) (hm : m ≤ 16)
    (hbefore : ∀ k, k < m → idx r (j + k) = idx r j + k)
    (hafter : ∀ k, m ≤ k → k ≤ 16 → idx r (j + k) = idx r j + k + 1)
    (t : Nat) (ht : t ≤ 15) :
    evolve (gaps r) t j =
      evolveInt (joinedGap (phase ⟨(idx r j + m - 4) % 48, by omega⟩)) t (1 - (m : Int)) := by
  symm
  apply match_nat
  intro k hk
  let i := idx r j
  have hstep : j + (k + 1) = j + k + 1 := by omega
  by_cases hlow : k + 1 < m
  · have h1 := hbefore k (by omega)
    have h2 := hbefore (k + 1) hlow
    rw [hstep] at h2
    rw [gap_single (by rw [h2, h1]; omega), h1]
    simp only [joinedGap, if_pos (show (1 - (m : Int)) + k < 0 by omega)]
    rw [phase_at _ _ (i + k - 3) (by dsimp [i]; omega)]
    congr 1; omega
  · by_cases hmid : k + 1 = m
    · have h1 := hbefore k (by omega)
      have h2 := hafter (k + 1) (by omega) (by omega)
      rw [hstep] at h2
      rw [gap_double (by rw [h2, h1]; omega), h1]
      simp only [joinedGap, if_neg (show ¬ (1 - (m : Int)) + k < 0 by omega),
        if_pos (show (1 - (m : Int)) + k = 0 by omega)]
      rw [phase_at _ 0 (i + k - 3) (by dsimp [i]; omega),
        phase_at _ 1 (i + k + 1 - 3) (by dsimp [i]; omega)]
      have e1 : 3 + (i + k - 3) = idx r j + k := by dsimp [i]; omega
      have e2 : 3 + (i + k + 1 - 3) = idx r j + k + 1 := by dsimp [i]; omega
      rw [e1, e2]
    · have h1 := hafter k (by omega) (by omega)
      have h2 := hafter (k + 1) (by omega) (by omega)
      rw [hstep] at h2
      rw [gap_single (by rw [h2, h1]; omega), h1]
      simp only [joinedGap, if_neg (show ¬ (1 - (m : Int)) + k < 0 by omega),
        if_neg (show ¬ (1 - (m : Int)) + k = 0 by omega)]
      rw [phase_at _ _ (i + k + 1 - 3) (by dsimp [i]; omega)]
      congr 1; omega

/-- A removed survivor is at least 451, so its window lies in the periodic tail. -/
private theorem merged_start {r j m : Nat} (hr : Admissible r) (hm : m ≤ 16)
    (hrem : Removed r (endpoint (idx r j + m))) : 3 ≤ idx r j := by
  have hbig := removed_large hr hrem
  have := hr.large
  have hspan := endpoint_span (idx r j)
  have := endpoint_le (show idx r j + m ≤ idx r j + 16 by omega)
  apply Classical.byContradiction
  intro hsmall
  have := endpoint_le (show idx r j ≤ 2 by omega)
  have : endpoint 2 = 7 := by decide
  omega

/-! ## The theorem -/

/-- After adding any admissible `r`, the entire row is binary at depth 15. -/
theorem binary_at_fifteen {r : Nat} (hr : Admissible r) (j : Nat) : evolve (gaps r) 15 j ≤ 1 := by
  rcases window_cases hr j with hl | ⟨m, hm1, hm, hrem, hbefore, hafter⟩
  · rw [old_window hl 15 (Nat.le_refl _)]
    exact binary_persists binary_at_fourteen (by decide) _
  · rw [merged_window (merged_start hr hm hrem) hm1 hm hbefore hafter 15 (Nat.le_refl _)]
    exact every_single_deletion_binary _ _

/-- The first 16 gaps are unchanged, so the wall agrees with the old wall at early depths. -/
theorem wall_safe {r : Nat} (hr : Admissible r) (t : Nat) : evolve (gaps r) t 0 ≤ 1 := by
  by_cases ht : t ≤ 15
  · rcases window_cases hr 0 with hl | ⟨m, hm1, hm, hrem, _, _⟩
    · rw [old_window hl t ht]
      have : idx r 0 = 0 := rfl
      rw [this]
      exact SevenWheel.wall_safe t
    · exfalso
      have hbig := removed_large hr hrem
      have := hr.large
      have : idx r 0 = 0 := rfl
      rw [this, Nat.zero_add] at hbig
      have := endpoint_le hm
      have : endpoint 16 = 61 := by decide
      omega
  · exact binary_persists (binary_at_fifteen hr) (by omega) 0

set_option maxRecDepth 20000 in
/-- The inverse of a unit modulo 210 is its 47th power. -/
private theorem inverse_table : ∀ u : Fin 210, u.val % 2 = 1 → u.val % 3 ≠ 0 → u.val % 5 ≠ 0 →
    u.val % 7 ≠ 0 → ((97 * u.val ^ 47) % 210 * u.val) % 210 = 97 := by decide

/-- Some removed survivor is congruent to 97 modulo 210. -/
private theorem removed_97 {r : Nat} (hr : Admissible r) :
    ∃ d, Removed r d ∧ d % 210 = 97 := by
  have := hr.large; have := hr.odd; have := hr.not3; have := hr.not5; have := hr.not7
  let k := (97 * (r % 210) ^ 47) % 210 + 210
  have hk : (k * r) % 210 = 97 := by
    have hu := inverse_table ⟨r % 210, by omega⟩ (by simp; omega) (by simp; omega)
      (by simp; omega) (by simp; omega)
    simp only at hu
    rw [Nat.mul_mod, show k % 210 = (97 * (r % 210) ^ 47) % 210 by omega]
    exact hu
  refine ⟨k * r, ⟨?_, Nat.mul_mod_left k r, ?_⟩, hk⟩
  · have : 210 * 41 ≤ k * r := Nat.mul_le_mul (by omega) (by omega)
    unfold OldSurv; omega
  · intro h
    have : 210 * r ≤ k * r := Nat.mul_le_mul_right r (by omega)
    omega

/-- Depth 14 still holds a 2, at a deletion in phase 19. -/
theorem witness_at_fourteen {r : Nat} (hr : Admissible r) : ∃ j, evolve (gaps r) 14 j = 2 := by
  obtain ⟨d, hrem, hd⟩ := removed_97 hr
  obtain ⟨I, rfl⟩ := endpoint_range hrem.1
  obtain ⟨hI3, hIphase⟩ := endpoint_residue I hd
  have hbig := removed_large hr hrem
  have := hr.large
  have hI7 : 7 ≤ I := by
    apply Classical.byContradiction
    intro h
    have := endpoint_le (show I ≤ 6 by omega)
    have : endpoint 6 = 19 := by decide
    omega
  have hkept : ¬ Removed r (endpoint (I - 7)) := by
    intro h
    have := removed_index_far hr h hrem (by omega)
    omega
  obtain ⟨j, hj⟩ := idx_surj hkept
  refine ⟨j, ?_⟩
  rcases window_cases hr j with hl | ⟨m, hm1, hm, hrem2, hbefore, hafter⟩
  · exfalso
    have h7 := hl 7 (by omega)
    rw [hj, show I - 7 + 7 = I by omega] at h7
    have := idx_kept hr (j + 7)
    rw [h7] at this
    exact this hrem
  · rw [hj] at hrem2 hbefore hafter
    have hm7 : m = 7 := by
      apply Classical.byContradiction
      intro hne
      rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
      · have := removed_index_far hr hrem2 (show Removed r (endpoint (I - 7 + 7)) by
          rwa [show I - 7 + 7 = I by omega]) (by omega)
        omega
      · have := removed_index_far hr (show Removed r (endpoint (I - 7 + 7)) by
          rwa [show I - 7 + 7 = I by omega]) hrem2 (by omega)
        omega
    subst hm7
    have hstart : 3 ≤ idx r j := by rw [hj]; omega
    rw [merged_window hstart hm1 hm (by rw [hj]; exact hbefore) (by rw [hj]; exact hafter) 14
      (by omega)]
    have hp : (⟨(idx r j + 7 - 4) % 48, by omega⟩ : Fin 48) = 19 := by
      apply Fin.ext
      simp only [hj]
      show (I - 7 + 7 - 4) % 48 = 19
      omega
    rw [hp]
    exact single_deletion_witness

/-- The first entirely binary row is exactly row 15. -/
theorem binary_at_iff {r : Nat} (hr : Admissible r) (t : Nat) :
    (∀ j, evolve (gaps r) t j ≤ 1) ↔ 15 ≤ t := by
  constructor
  · intro hb
    apply Classical.byContradiction
    intro ht
    obtain ⟨j, hj⟩ := witness_at_fourteen hr
    have := binary_persists hb (show t ≤ 14 by omega) j
    omega
  · intro ht
    exact binary_persists (binary_at_fifteen hr) ht

/-! ## Any enumeration, and the prime case -/

/-- Two increasing enumerations of the same set agree. -/
theorem enumerations_eq {a b : Nat → Nat} {P : Nat → Prop}
    (ha : Enumerates a P) (hb : Enumerates b P) (i : Nat) : a i = b i := by
  induction i using Nat.strongRecOn with
  | ind i ih =>
    have mono {f : Nat → Nat} (hf : Enumerates f P) {x y : Nat} (h : f x < f y) : x < y := by
      apply Classical.byContradiction
      intro hxy
      rcases Nat.lt_or_eq_of_le (show y ≤ x by omega) with hlt | heq
      · have := hf.increasing y x hlt; omega
      · subst heq; omega
    by_cases hlt : a i < b i
    · obtain ⟨k, hk⟩ := (hb.range_iff (a i)).1 ((ha.range_iff (a i)).2 ⟨i, rfl⟩)
      have hki := mono hb (show b k < b i by omega)
      have := ih k hki
      have := ha.increasing k i hki
      omega
    · by_cases hgt : b i < a i
      · obtain ⟨k, hk⟩ := (ha.range_iff (b i)).1 ((hb.range_iff (b i)).2 ⟨i, rfl⟩)
        have hki := mono ha (show a k < a i by omega)
        have := ih k hki
        have := hb.increasing k i hki
        omega
      · omega

/-- The statement for every increasing enumeration of the survivors. -/
theorem first_binary_depth {r : Nat} (hr : Admissible r) {e : Nat → Nat}
    (he : Enumerates e (NewSurv r)) :
    (∀ t, evolve (normalizedGaps e) t 0 ≤ 1) ∧
      ∀ t, (∀ j, evolve (normalizedGaps e) t j ≤ 1) ↔ 15 ≤ t := by
  have same : normalizedGaps e = gaps r := by
    funext j
    simp only [gaps, normalizedGaps, enumerations_eq he (endpointR_enumerates hr)]
  rw [same]
  exact ⟨wall_safe hr, binary_at_iff hr⟩

private theorem small_prime_2 : SievePrime 2 := ⟨by decide, fun d h1 h2 => by omega⟩

private theorem small_prime_3 : SievePrime 3 := by
  refine ⟨by decide, fun d h1 h2 => ?_⟩
  obtain rfl : d = 2 := by omega
  decide

private theorem small_prime_5 : SievePrime 5 := by
  refine ⟨by decide, fun d h1 h2 => ?_⟩
  have : d = 2 ∨ d = 3 ∨ d = 4 := by omega
  rcases this with rfl | rfl | rfl <;> decide

private theorem small_prime_7 : SievePrime 7 := by
  refine ⟨by decide, fun d h1 h2 => ?_⟩
  have : d = 2 ∨ d = 3 ∨ d = 4 ∨ d = 5 ∨ d = 6 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl <;> decide

/-- A prime at least 41 is admissible. -/
theorem admissible_of_prime {r : Nat} (hp : SievePrime r) (h41 : 41 ≤ r) : Admissible r := by
  have nd (d : Nat) (hd : 2 ≤ d) (hdr : d < r) : r % d ≠ 0 := fun h =>
    hp.2 d hd hdr (Nat.dvd_of_mod_eq_zero h)
  exact ⟨h41, by have := nd 2 (by omega) (by omega); omega, nd 3 (by omega) (by omega),
    nd 5 (by omega) (by omega), nd 7 (by omega) (by omega)⟩

/-- The sieve selecting 2, 3, 5, 7 and `r`, in the sense of `PrimeCoverage`. -/
abbrev selected (r p : Nat) : Prop := p = 2 ∨ p = 3 ∨ p = 5 ∨ p = 7 ∨ p = r

private theorem not_dvd_of_mod {p n : Nat} (h : n % p ≠ 0) : ¬ p ∣ n :=
  fun hd => h (Nat.mod_eq_zero_of_dvd hd)

theorem survives_iff {r : Nat} (hp : SievePrime r) (h41 : 41 ≤ r) (n : Nat) :
    Survives (selected r) n ↔ NewSurv r n := by
  constructor
  · intro ⟨h3, hodd, hall⟩
    have keep (p : Nat) (hsel : selected r p) (hprime : SievePrime p) :
        n % p ≠ 0 ∨ n = p := by
      by_cases hn : n = p
      · exact Or.inr hn
      · exact Or.inl (fun hmod => hall p hsel hprime (Ne.symm hn) (Nat.dvd_of_mod_eq_zero hmod))
    exact ⟨⟨h3, hodd, keep 3 (by simp [selected]) small_prime_3,
      keep 5 (by simp [selected]) small_prime_5, keep 7 (by simp [selected]) small_prime_7⟩,
      keep r (by simp [selected]) hp⟩
  · intro ⟨⟨h3, hodd, hm3, hm5, hm7⟩, hmr⟩
    refine ⟨h3, hodd, ?_⟩
    intro p hsel _ hne
    rcases hsel with rfl | rfl | rfl | rfl | rfl
    · exact not_dvd_of_mod (by omega)
    · exact not_dvd_of_mod (by omega)
    · exact not_dvd_of_mod (by omega)
    · exact not_dvd_of_mod (by omega)
    · exact not_dvd_of_mod (by omega)

/-- The survivors do have an increasing enumeration, namely `endpointR r`. -/
theorem survivors_enumerated {r : Nat} (hp : SievePrime r) (h41 : 41 ≤ r) :
    Enumerates (endpointR r) (Survives (selected r)) := by
  have same : Survives (selected r) = NewSurv r := funext fun n => propext (survives_iff hp h41 n)
  rw [same]
  exact endpointR_enumerates (admissible_of_prime hp h41)

/-- **Adding any prime `r ≥ 41` to the sieve through 7.** For every increasing
enumeration of the survivors, the normalized wall stays at most 1 at every
depth, and the first entirely binary row is row 15. -/
theorem add_prime {r : Nat} (hp : SievePrime r) (h41 : 41 ≤ r) {e : Nat → Nat}
    (he : Enumerates e (Survives (selected r))) :
    (∀ t, evolve (normalizedGaps e) t 0 ≤ 1) ∧
      ∀ t, (∀ j, evolve (normalizedGaps e) t j ≤ 1) ↔ 15 ≤ t := by
  have same : Survives (selected r) = NewSurv r := funext fun n => propext (survives_iff hp h41 n)
  rw [same] at he
  exact first_binary_depth (admissible_of_prime hp h41) he

end Gilbreath.AddPrime
