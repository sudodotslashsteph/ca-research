import Std

/-!
# Rule 27 at all times

The local map is evaluated on (left, center, right). A cone is indexed by
its *leftmost initial position*. The last theorem gives the usual centered
evolution on an arbitrary bi-infinite configuration.
-/

namespace Rule27

def localRule (p q r : Bool) : Bool := (!q) ^^ (r && (p ^^ q))

/-- Right-tail summary. Index zero takes just the first bit of the suffix. -/
def scan (e f g z : Bool) : Bool := e ^^ (f && !g && (e ^^ z))

def summary (x : Nat → Bool) : Nat → Nat → Bool
  | 0, j => x j
  | k + 1, j => scan (x j) (x (j+1)) (x (j+2)) (summary x k (j+3))

def evenForm (a b c d z : Bool) : Bool :=
  b ^^ ((a ^^ b) && c && !d) ^^ (c && !a && !d && z)

def oddForm (a b c d e z : Bool) : Bool :=
  (!b) ^^ ((a ^^ b) && c) ^^ (a && !b && d && !e && (c ^^ z))

private theorem summary_zero_next (x : Nat → Bool) (k j : Nat) :
    x (j+1) = false → summary x k j = x j := by
  intro hf
  cases k <;> simp [summary, scan, hf]

private theorem base_identity (a b c d e : Bool) :
    localRule (localRule a b c) (localRule b c d) (localRule c d e) =
    evenForm a b c d e := by revert a b c d e; decide

private theorem even_to_odd (a b c d e f u v w : Bool) (hu : f = false → u = e) :
    localRule (evenForm a b c d u) (evenForm b c d e v) (evenForm c d e f w) =
    oddForm b c d e f w := by revert a b c d e f u v w; decide

private theorem odd_to_even (a b c d e f g u v w : Bool) :
    localRule (oddForm a b c d e u) (oddForm b c d e f v) (oddForm c d e f g w) =
    evenForm a b c d (scan e f g w) := by revert a b c d e f g u v w; decide

/-- At depth t, the starting positions of the three parent cones are j, j+1, j+2. -/
def cone (x : Nat → Bool) : Nat → Nat → Bool
  | 0, j => x j
  | t + 1, j => localRule (cone x t j) (cone x t (j+1)) (cone x t (j+2))

def E (x : Nat → Bool) (n j : Nat) : Bool :=
  evenForm (x j) (x (j+1)) (x (j+2)) (x (j+3)) (summary x n (j+4))

def O (x : Nat → Bool) (n j : Nat) : Bool :=
  oddForm (x j) (x (j+1)) (x (j+2)) (x (j+3)) (x (j+4)) (summary x n (j+5))

private theorem E_step (x : Nat → Bool) (n j : Nat) :
    localRule (E x n j) (E x n (j+1)) (E x n (j+2)) = O x n (j+1) := by
  exact even_to_odd _ _ _ _ _ _ _ _ _ (summary_zero_next x n (j+4))

private theorem O_step (x : Nat → Bool) (n j : Nat) :
    localRule (O x n j) (O x n (j+1)) (O x n (j+2)) = E x (n+1) j := by
  exact odd_to_even _ _ _ _ _ _ _ _ _ _

/-- The two successive times 2n+2 and 2n+3 are given by the same tail
summary depth n. For a left-anchored cone their origins differ by one. -/
theorem cone_forms (x : Nat → Bool) (n : Nat) :
    (∀ j, cone x (2*n+2) j = E x n (j+n)) ∧
    (∀ j, cone x (2*n+3) j = O x n (j+n+1)) := by
  have finish (k : Nat) (hE : ∀ j, cone x (2*k+2) j = E x k (j+k)) :
      ∀ j, cone x (2*k+3) j = O x k (j+k+1) := by
    intro j
    change localRule (cone x (2*k+2) j) (cone x (2*k+2) (j+1)) (cone x (2*k+2) (j+2)) = _
    simp only [hE]
    rw [show j+1+k = (j+k)+1 by omega, show j+2+k = (j+k)+2 by omega]
    exact E_step _ _ _
  induction n with
  | zero =>
    have base : ∀ j, cone x (2*0+2) j = E x 0 (j+0) :=
      fun _ => base_identity _ _ _ _ _
    exact ⟨base, finish 0 base⟩
  | succ n ih =>
    have next : ∀ j, cone x (2*(n+1)+2) j = E x (n+1) (j+(n+1)) := by
      intro j
      rw [show 2*(n+1)+2 = (2*n+3)+1 by omega]
      change localRule (cone x (2*n+3) j) (cone x (2*n+3) (j+1)) (cone x (2*n+3) (j+2)) = _
      simp only [ih.2]
      rw [show j+1+n+1 = j+(n+1)+1 by omega, show j+2+n+1 = j+(n+1)+2 by omega]
      exact O_step _ _ _
    exact ⟨next, finish _ next⟩

/-- Reading outputs in Wolfram order 111 through 000 gives the bits of 27. -/
theorem wolfram_number : ([localRule true true true, localRule true true false,
    localRule true false true, localRule true false false, localRule false true true,
    localRule false true false, localRule false false true, localRule false false false].foldl
    (fun acc bit => 2*acc + bit.toNat) 0) = 27 := by decide

/-- The ordinary radius-one dynamics, at integer site i. -/
def evolve (x : Int → Bool) : Nat → Int → Bool
  | 0, i => x i
  | t+1, i => localRule (evolve x t (i-1)) (evolve x t i) (evolve x t (i+1))

private theorem centered_cone (x : Int → Bool) (start : Int) (t j : Nat) :
    evolve x t (start + j + t) = cone (fun k => x (start + k)) t j := by
  induction t generalizing j with
  | zero => simp [evolve, cone]
  | succ t ih =>
    change localRule (evolve x t (start + j + (t+1 : Nat) - 1))
      (evolve x t (start + j + (t+1 : Nat)))
      (evolve x t (start + j + (t+1 : Nat) + 1)) = _
    rw [show start + j + (t+1 : Nat) - 1 = start + j + t by omega,
        show start + j + (t+1 : Nat) = start + (j+1 : Nat) + t by omega,
        show start + (j+1 : Nat) + t + 1 = start + (j+2 : Nat) + t by omega,
        ih, ih, ih]
    rfl

private theorem summary_shift (x : Nat → Bool) (n h j : Nat) :
    summary (fun k => x (h+k)) n j = summary x n (h+j) := by
  induction n generalizing j with
  | zero => rfl
  | succ n ih => simp only [summary, ih, Nat.add_assoc]

private theorem E_shift (x : Nat → Bool) (n h : Nat) :
    E (fun k => x (h+k)) n 0 = E x n h := by
  simp [E, summary_shift]
private theorem O_shift (x : Nat → Bool) (n h : Nat) :
    O (fun k => x (h+k)) n 0 = O x n h := by
  simp [O, summary_shift]

/-- For both t=2n+2 and t=2n+3, the closed form starts at site i-n-2.
The input x is arbitrary on the entire integer line. -/
theorem centered_forms (x : Int → Bool) (n : Nat) (i : Int) :
    let z := fun k : Nat => x (i - n - 2 + k)
    evolve x (2*n+2) i = E z n 0 ∧ evolve x (2*n+3) i = O z n 0 := by
  dsimp only
  constructor
  · let start : Int := i - (2*n+2 : Nat)
    let row := fun k : Nat => x (start + k)
    have hc : evolve x (2*n+2) i = cone row (2*n+2) 0 := by
      have h := centered_cone x start (2*n+2) 0
      simpa only [start, Int.ofNat_zero, Int.add_zero, Int.sub_add_cancel, row] using h
    rw [hc, (cone_forms row n).1 0, Nat.zero_add, ← E_shift]
    congr 1
    funext k
    dsimp [row, start]
    congr 1
    omega
  · let start : Int := i - (2*n+3 : Nat)
    let row := fun k : Nat => x (start + k)
    have hc : evolve x (2*n+3) i = cone row (2*n+3) 0 := by
      have h := centered_cone x start (2*n+3) 0
      simpa only [start, Int.ofNat_zero, Int.add_zero, Int.sub_add_cancel, row] using h
    rw [hc, (cone_forms row n).2 0, Nat.zero_add, ← O_shift]
    congr 1
    funext k
    dsimp [row, start]
    congr 1
    omega

end Rule27
