import Std

/-! # Sampling the XOR wall at a power-of-two interval

Sample every Q-th column of the row at depth b, where Q is a power of two.
Adjacent XOR on the sampled row gives the original rows at depths b+Q*m,
restricted to the same sampled columns. At the edge, a finite all-zero
prefix in one direction is equivalent to an all-zero prefix in the other.
-/

namespace GilbreathEdgeResidues

/-- Adjacent XOR on an infinite row, at depth t and column j. -/
def diff (f : Nat → Bool) : Nat → Nat → Bool
  | 0, j => f j
  | t + 1, j => diff f t j ^^ diff f t (j + 1)

private theorem add_time (f : Nat → Bool) (s t j : Nat) :
    diff f (s + t) j = diff (diff f s) t j := by
  induction t generalizing j with
  | zero => rfl
  | succ t ih =>
    change (diff f (s + t) j ^^ diff f (s + t) (j + 1)) = _
    rw [ih, ih]
    rfl

/-- After 2^k updates every interior bit has cancelled in pairs. -/
theorem dyadic_step (f : Nat → Bool) (k j : Nat) :
    diff f (2^k) j = (f j ^^ f (j + 2^k)) := by
  induction k generalizing f j with
  | zero => rfl
  | succ k ih =>
    have twice : 2^(k+1) = 2^k + 2^k := by rw [Nat.pow_succ]; omega
    rw [twice, add_time, ih, ih, ih, ← Nat.add_assoc]
    have cancel (x y z : Bool) : ((x ^^ y) ^^ (y ^^ z)) = (x ^^ z) := by
      cases x <;> cases y <;> cases z <;> rfl
    exact cancel _ _ _

/-- At every sampled column n*Q, the sampled row evolves by ordinary XOR. -/
theorem dyadic_decimation (f : Nat → Bool) (b k m n : Nat) :
    diff f (b + 2^k * m) (n * 2^k) =
    diff (fun j => diff f b (j * 2^k)) m n := by
  induction m generalizing n with
  | zero => simp [diff]
  | succ m ih =>
    rw [Nat.mul_succ, ← Nat.add_assoc, add_time, dyadic_step]
    rw [ih n, ← Nat.succ_mul, ih (n + 1)]
    rfl

/-- If every earlier input is zero, the rightmost input appears unaltered at the tip. -/
private theorem last_bit (f : Nat → Bool) (t j : Nat)
    (earlier : ∀ i, i < t → f (j + i) = false) : diff f t j = f (j + t) := by
  induction t generalizing j with
  | zero => rfl
  | succ t ih =>
    have left := ih j (fun i hi => earlier i (by omega))
    have right := ih (j + 1) (fun i hi => by
      simpa [Nat.add_assoc, Nat.add_comm 1 i] using earlier (i + 1) (by omega))
    simp only [diff, left, right, earlier t (by omega), Bool.false_xor]
    congr 1
    omega

/-- The first h+1 edge bits vanish exactly when the first h+1 inputs do. -/
theorem zero_wall_iff_zero_prefix (f : Nat → Bool) (h : Nat) :
    (∀ i, i ≤ h → diff f i 0 = false) ↔ ∀ i, i ≤ h → f i = false := by
  constructor
  · intro wall
    induction h with
    | zero =>
      intro i hi
      obtain rfl : i = 0 := by omega
      exact wall 0 hi
    | succ h ih =>
      have before := ih (fun i hi => wall i (by omega))
      intro i hi
      by_cases early : i ≤ h
      · exact before i early
      · have tip := last_bit f i 0 (fun k hk => by simpa using before k (by omega))
        simpa using tip.symm.trans (wall i hi)
  · intro top i hi
    have tip := last_bit f i 0 (fun k hk => by simpa using top k (by omega))
    simpa using tip.trans (by simpa using top i hi)

/-- Test the first h+1 wall samples at depths b modulo Q on row b itself. -/
theorem sampled_wall_zeros (f : Nat → Bool) (b k h : Nat) :
    (∀ i, i ≤ h → diff f (b + 2^k * i) 0 = false) ↔
    ∀ i, i ≤ h → diff f b (i * 2^k) = false := by
  have atWall (i : Nat) : diff f (b + 2^k * i) 0 =
      diff (fun j => diff f b (j * 2^k)) i 0 := by
    simpa using dyadic_decimation f b k i 0
  simp only [atWall]
  exact zero_wall_iff_zero_prefix _ h

end GilbreathEdgeResidues
