import WindowTransfer
import DyadicParity
import IsolatedExcess

/-!
# The standard sieve through 7

Retain 3, 5, 7 and then the increasing integers coprime to 210. The tail
enumerates the allowed offsets in [8, 218), translated by multiples of 210.
-/

namespace Gilbreath.SevenWheel

private def residues : List Nat :=
  ((List.range 210).map (· + 8)).filter (fun n => Nat.gcd n 210 == 1)

private theorem residues_length : residues.length = 48 := by decide

/-- The increasing survivors of the standard sieve through 7, starting at 3. -/
def endpoint (n : Nat) : Nat :=
  if n < 3 then 3 + 2 * n
  else residues[(n-3) % 48]?.getD 0 + 210 * ((n-3) / 48)

/-- A gap of ordinary width 2 has normalized height 0. -/
def top (j : Nat) : Nat := (endpoint (j+1) - endpoint j) / 2 - 1

private theorem endpoint_period (j : Nat) (hj : 3 ≤ j) :
    endpoint (j + 48) = endpoint j + 210 := by
  simp only [endpoint, if_neg (show ¬j < 3 by omega),
    if_neg (show ¬j + 48 < 3 by omega)]
  have hmod : (j + 48 - 3) % 48 = (j - 3) % 48 := by omega
  have hdiv : (j + 48 - 3) / 48 = (j - 3) / 48 + 1 := by omega
  rw [hmod, hdiv]
  omega

private theorem top_period (j : Nat) (hj : 3 ≤ j) : top (j+48) = top j := by
  unfold top
  rw [show j + 48 + 1 = (j+1)+48 by omega, endpoint_period _ (by omega),
    endpoint_period _ hj]
  omega

private theorem row_period (t j : Nat) (hj : 3 ≤ j) :
    evolve top t (j+48) = evolve top t j := by
  induction t generalizing j with
  | zero => exact top_period j hj
  | succ t ih =>
    simp only [evolve, show j + 48 + 1 = (j+1)+48 by omega, ih j hj, ih (j+1) (by omega)]

-- A finite sample computed one row at a time. Every cell whose cone
-- fits in the initial sample agrees with the infinite triangle.
private def sampleTriangle (a : Nat → Nat) (width : Nat) : Nat → List Nat
  | 0 => (List.range width).map a
  | t+1 => let r := sampleTriangle a width t; List.zipWith gap r r.tail

private theorem sample_cell (a : Nat → Nat) (width t j : Nat) (h : j+t < width) :
    (sampleTriangle a width t)[j]? = some (evolve a t j) := by
  induction t generalizing j with
  | zero => simp [sampleTriangle, List.getElem?_range (by omega : j < width), evolve]
  | succ t ih =>
    simp only [sampleTriangle, List.getElem?_zipWith, List.getElem?_tail, evolve]
    rw [ih j (by omega), ih (j+1) (by omega)]

private abbrev triangle := sampleTriangle top 65
private abbrev triangle_cell := sample_cell top 65

set_option maxRecDepth 8192 in
private theorem final_sample : ∀ j : Fin 51,
    ((triangle 14)[j.val]?).getD 99 ≤ 1 := by decide

/-- The entire infinite row is binary by depth 14. -/
theorem binary_at_fourteen (j : Nat) : evolve top 14 j ≤ 1 := by
  induction j using Nat.strongRecOn with
  | ind j ih =>
    by_cases h : j < 51
    · have hsample := final_sample ⟨j, h⟩
      simpa [triangle_cell 14 j (by omega)] using hsample
    · have hper := row_period 14 (j - 48) (by omega)
      rw [show j - 48 + 48 = j by omega] at hper
      calc
        evolve top 14 j = evolve top 14 (j-48) := hper
        _ ≤ 1 := ih (j-48) (by omega)

theorem witness_at_thirteen : evolve top 13 41 = 2 := by
  have h : (triangle 13)[41]? = some 2 := by decide
  rw [triangle_cell 13 41 (by decide)] at h
  exact Option.some.inj h

set_option maxRecDepth 8192 in
private theorem early_sample : ∀ t : Fin 14,
    ((triangle t.val)[0]?).getD 99 ≤ 1 := by decide

/-- Every wall entry stays binary, including the rows before depth 14. -/
theorem wall_safe (t : Nat) : evolve top t 0 ≤ 1 := by
  by_cases h : t < 14
  · have hr := early_sample ⟨t, h⟩
    simpa only [triangle_cell t 0 (by omega), Option.getD_some] using hr
  · exact binary_persists binary_at_fourteen (by omega) 0

/-- Depth 13 has a 2, ruling out a binary row at every earlier time. -/
theorem binary_at_iff (t : Nat) : (∀ j, evolve top t j ≤ 1) ↔ 14 ≤ t := by
  constructor
  · intro hb
    by_cases h : t ≤ 13
    · have := binary_persists hb h 41
      have hw := witness_at_thirteen
      omega
    · omega
  · exact binary_persists binary_at_fourteen

/-- In the periodic tail, every row has an odd cell. -/
theorem tail_always_odd (t : Nat) : ∃ j, oddBit (evolve top t (3+j)) = true := by
  let b := fun j => oddBit (top (3+j))
  have hp (j : Nat) : b j = b (j + 2^4 * (2*1+1)) := by
    change oddBit (top (3+j)) = oddBit (top (3+(j+48)))
    rw [← Nat.add_assoc, top_period _ (by omega)]
  have hw : b 4 ≠ b (4 + 2^4) := by decide
  apply Classical.byContradiction
  intro hz
  have hall (j : Nat) : xorRow b t j = false := by
    have ho : oddBit (evolve top t (3+j)) = false := by
      cases h : oddBit (evolve top t (3+j)) with
      | false => rfl
      | true => exact False.elim (hz ⟨j,h⟩)
    have he : evolve (fun i => top (3+i)) t j = evolve top t (3+j) := by
      apply window_congr
      intro k _
      simp only [Nat.add_assoc]
    rw [← he, evolve_parity] at ho
    exact ho
  exact hw (((xor_extinction_iff_period_factor b 4 1 hp).mp ⟨t, hall⟩) 4)


-- The 48 tail heights, cached for efficient reduction; `height_lookup`
-- checks them against the sieve, including the seam crossed by a 16-gap window.
private def heights : List Nat :=
  [0, 1, 0, 1, 2, 0, 2, 1, 0, 1, 2, 2, 0, 2, 1, 0, 2, 1, 2, 3, 1, 0, 1, 0,
   1, 3, 2, 1, 2, 0, 1, 2, 0, 2, 2, 1, 0, 1, 2, 0, 2, 1, 0, 1, 0, 4, 0, 4]

set_option maxRecDepth 8192 in
private theorem height_lookup : ∀ i : Fin 63,
    heights[i.val % 48]?.getD 0 = top (3 + i.val) := by decide

/-- The periodic tail with a choice of the gap at column zero. -/
def phase (p : Fin 48) (j : Int) : Nat :=
  heights[((j+p.val) % 48).toNat]?.getD 0

-- Compare an integer-indexed window with a natural-indexed one.
private theorem match_nat {a : Int → Nat} {b : Nat → Nat} {x : Int} {j t : Nat}
    (h : ∀ k : Nat, k ≤ t → a (x+k) = b (j+k)) :
    evolveInt a t x = evolve b t j := by
  induction t generalizing x j with
  | zero => simpa [evolveInt, evolve] using h 0 (by decide)
  | succ t ih =>
    have hl := ih (x := x) (j := j) (fun k hk => h k (by omega))
    have hr : evolveInt a t (x+1) = evolve b t (j+1) := by
      apply ih
      intro k hk
      have h' := h (k+1) (by omega)
      have l : x+1+(k:Int) = x+((k+1:Nat):Int) := by omega
      have r : j+1+k = j+(k+1) := by omega
      exact l ▸ r ▸ h'
    simp only [evolveInt, evolve, hl, hr]

private theorem phase_window (p : Fin 48) (x : Int) (k : Nat) (hk : k ≤ 15) :
    phase p (x+k) = top (3 + ((x+p.val)%48).toNat + k) := by
  let r := ((x+p.val)%48).toNat
  have hr : r < 48 := by dsimp [r]; omega
  have hm : ((x + k + (p.val : Int)) % 48).toNat = (r + k) % 48 := by dsimp [r]; omega
  simp only [phase, hm, Nat.add_assoc]
  exact height_lookup ⟨r+k, by omega⟩

-- One finite 31-gap window contains all the depth-15 cells influenced by a merge.
private def localRow (p : Fin 48) (i : Nat) := joinedGap (phase p) ((i : Int)-15)

private abbrev mergedTriangle (p : Fin 48) := sampleTriangle (localRow p) 31

private theorem merged_cell (p : Fin 48) (t j : Nat) (h : j+t < 31) :
    (mergedTriangle p t)[j]? = some (evolveInt (joinedGap (phase p)) t ((j:Int)-15)) := by
  rw [sample_cell _ _ _ _ h]
  congr 1
  symm
  apply match_nat
  intro k _
  simp only [localRow]
  congr 1
  omega

set_option maxRecDepth 8192 in
private theorem merged_sample : ∀ p : Fin 48, ∀ j : Fin 16,
    ((mergedTriangle p 15)[j.val]?).getD 99 ≤ 1 := by decide

/-- In every one of the 48 possible positions in the old wheel, deleting a
survivor at zero leaves the entire bi-infinite row binary by depth 15. -/
theorem every_single_deletion_binary (p : Fin 48) (x : Int) :
    evolveInt (joinedGap (phase p)) 15 x ≤ 1 := by
  have old (j : Nat) : evolve top 15 j ≤ 1 := binary_persists binary_at_fourteen (by decide) j
  by_cases hleft : x + 15 < 0
  · have eq : evolveInt (joinedGap (phase p)) 15 x =
        evolve top 15 (3 + ((x+p.val)%48).toNat) := by
      apply match_nat
      intro k hk
      simp only [joinedGap, if_pos (show x+k < 0 by omega)]
      exact phase_window p x k hk
    rw [eq]
    exact old _
  by_cases hright : 0 < x
  · have eq : evolveInt (joinedGap (phase p)) 15 x =
        evolve top 15 (3 + ((x+1+p.val)%48).toNat) := by
      apply match_nat
      intro k hk
      simp only [joinedGap, if_neg (show ¬x+k < 0 by omega), if_neg (show x+k ≠ 0 by omega)]
      rw [show x+k+1 = x+1+k by omega]
      exact phase_window p (x+1) k hk
    rw [eq]
    exact old _
  let j := (x+15).toNat
  have hj : j < 16 := by dsimp [j]; omega
  have hx : (j : Int) - 15 = x := by dsimp [j]; omega
  have hs := merged_sample p ⟨j,hj⟩
  simpa only [merged_cell p 15 j (by omega), Option.getD_some, hx] using hs

/-- The lifetime bound is sharp. Phase 19 has a 2 six places left of the merge. -/
theorem single_deletion_witness : evolveInt (joinedGap (phase 19)) 14 (-6) = 2 := by
  have h : (mergedTriangle 19 14)[9]? = some 2 := by decide
  rw [merged_cell 19 14 9 (by decide)] at h
  exact Option.some.inj h

end Gilbreath.SevenWheel
