import TierAdvance

namespace Gilbreath

/-- A one on the binary driver lowers the strip cap by one. At time s+t
the improved cap covers every column j whose distance from the driver
is at most t. It remains in force at all later times. -/
theorem pulse_wave {a : Nat → Nat} {k h s : Nat} (positive : 1 ≤ h)
    (initial : ∀ j, j < k → evolve a s j ≤ h + 1)
    (driver : ∀ t, s ≤ t → evolve a t k ≤ 1) (pulse : evolve a s k = 1)
    (t j : Nat) (inside : j ≤ k) (reached : k ≤ j + t) :
    evolve a (s + t) j ≤ h := by
  induction t generalizing j with
  | zero =>
    obtain rfl : j = k := by omega
    simp [pulse, positive]
  | succ t ih =>
    by_cases boundary : j = k
    · exact boundary ▸ Nat.le_trans (driver _ (by omega)) positive
    by_cases edge : j + (t + 1) = k
    · rw [← evolve_add]
      apply one_tier_drop (k := t + 1)
      · intro i hi
        by_cases extreme : i = t + 1
        · rw [extreme, edge, pulse]; omega
        · exact initial _ (by omega)
      · exact Nat.le_refl _
      · rw [edge, pulse]; decide
      · rw [edge, pulse]; exact positive
    · have l := ih j inside (by omega)
      have r := ih (j + 1) (by omega) (by omega)
      change gap (evolve a (s + t) j) (evolve a (s + t) (j + 1)) ≤ h
      unfold gap
      omega

/-- A strip initially below a stated cap stays under that cap for as long
as the right driver does. -/
private theorem strip_preserved {a : Nat → Nat} {k H : Nat}
    (initial : ∀ j, j < k → a j ≤ H) (driver : ∀ t, evolve a t k ≤ H)
    (t j : Nat) (inside : j ≤ k) : evolve a t j ≤ H := by
  induction t generalizing j with
  | zero =>
    by_cases eqn : j = k
    · exact eqn ▸ driver 0
    · exact initial j (by omega)
  | succ t ih =>
    by_cases eqn : j = k
    · exact eqn ▸ driver (t + 1)
    · have l := ih j inside
      have r := ih (j + 1) (by omega)
      simp only [evolve, gap]
      omega

/-- If H−1 pulses are spaced at least k steps apart by time T−k, the
entire strip (and driver) is binary at T and for all subsequent times.
Write H as n+1 to include H=1 by using an empty schedule. -/
theorem spaced_pulses {a : Nat → Nat} (k n T : Nat) (p : Nat → Nat)
    (initial : ∀ j, j < k → a j ≤ n + 1)
    (driver : ∀ t, evolve a t k ≤ 1)
    (ones : ∀ i, i < n → evolve a (p i) k = 1)
    (spaced : ∀ i, i + 1 < n → p i + k ≤ p (i + 1))
    (ended : ∀ i, i < n → p i + k ≤ T) :
    ∀ t j, T ≤ t → j ≤ k → evolve a t j ≤ 1 := by
  have scheduled (d i : Nat) (hi : i < n) (hd : d < i) : p d + k ≤ p i := by
    induction i with
    | zero => omega
    | succ q ih =>
      have prev := spaced q (by omega)
      by_cases last : d = q
      · simpa [last] using prev
      · have old := ih (by omega) (by omega)
        omega
  have gradu (i : Nat) (hi : i ≤ n) : ∀ t, (∀ d, d < i → p d + k ≤ t) →
      ∀ j, j ≤ k → evolve a t j ≤ n + 1 - i := by
    induction i with
    | zero =>
      intro t _ j hj
      exact strip_preserved initial (fun s => Nat.le_trans (driver s) (by omega)) t j hj
    | succ i ih =>
      have ready (d : Nat) (hd : d < i) : p d + k ≤ p i := scheduled d i (by omega) hd
      intro t times j hj
      have old : ∀ j, j < k → evolve a (p i) j ≤ (n - i) + 1 := by
        intro j hj
        have original := ih (by omega) (p i) ready j (by omega)
        omega
      have wave := pulse_wave (h := n - i) (by omega) old (fun s _ => driver s)
        (ones i (by omega)) (t - p i) j hj (by have := times i (by omega); omega)
      have clock : p i + (t - p i) = t := by have := times i (by omega); omega
      rw [clock] at wave
      omega
  intro t j ht hj
  have done := gradu n (Nat.le_refl _) t (fun d hd => Nat.le_trans (ended d hd) ht) j hj
  omega

/-- k*n distinct driver ones before (strictly before) T suffice when the
initial strip bound is n+1. The first n*k values of w list these times in
increasing order. Its values after this finite list are unrestricted
apart from strict increase. -/
theorem counted_pulses {a : Nat → Nat} (k n T : Nat) (hk : 0 < k) (w : Nat → Nat)
    (initial : ∀ j, j < k → a j ≤ n + 1) (driver : ∀ t, evolve a t k ≤ 1)
    (ordered : ∀ i, w i < w (i + 1))
    (counted : ∀ i, i < n * k → w i < T ∧ evolve a (w i) k = 1) :
    ∀ t j, T ≤ t → j ≤ k → evolve a t j ≤ 1 := by
  have stretch (i d : Nat) : w i + d ≤ w (i + d) := by
    induction d with
    | zero => exact Nat.le_refl _
    | succ d ih =>
      have next := ordered (i + d)
      change w i + (d + 1) ≤ w ((i + d) + 1)
      omega
  have block (i : Nat) (hi : i < n) : i*k + k ≤ n*k := by
    simpa only [Nat.succ_mul] using Nat.mul_le_mul_right k (show i + 1 ≤ n by omega)
  apply spaced_pulses k n T (fun i => w (i*k)) initial driver
  · intro i hi
    exact (counted (i*k) (by have := block i hi; omega)).2
  · intro i _
    simpa only [Nat.succ_mul] using stretch (i*k) k
  · intro i hi
    have last := (counted (i*k + (k-1)) (by have := block i hi; omega)).1
    have spread := stretch (i*k) (k-1)
    omega

end Gilbreath
