import Mathlib.Algebra.Order.Ring.Star
import Mathlib.Algebra.Order.Star.Int
import Mathlib.Algebra.Ring.IsFormallyReal

-- Bézout for natural numbers, with integer coefficients.
lemma bezout_nat (a b : ℕ) : ∃ u v g : ℤ,
    a * u + b * v = g ∧ g ∣ a ∧ g ∣ b := by
  by_cases bpos : b ≤ 0
  · have : b = 0 := by
      omega
    use 1, 0, a
    constructor
    · ring
    rw [this]
    constructor
    · use 1
      norm_num
    · use 0
      norm_num

  push Not at bpos

  by_cases ha : a < b
  · obtain ⟨u, v, g, huv, hga, hgb⟩ := bezout_nat b a
    use v, u, g
    constructor
    · linarith
    exact ⟨hgb, hga⟩

  push Not at ha

  let a' : ℕ := a - b
  -- Record the subtraction cast once, for both later calculations.
  have ha' : (a' : ℤ) = ↑a - ↑b := by
    exact Int.ofNat_sub ha

  obtain ⟨u, v, g, huv, hga', hgb⟩ := bezout_nat a' b

  use u, v - u, g

  obtain ⟨k, hk⟩ := hga'
  obtain ⟨l, hl⟩ := hgb

  constructor
  · rw [← huv, ha']
    ring
  constructor
  · use l + k
    rw [ha'] at hk
    linarith
  · use l

-- Change signs as needed, then apply the natural-number case.
lemma bezout (a b : ℤ) : ∃ u v g : ℤ,
    a * u + b * v = g ∧ g ∣ a ∧ g ∣ b := by
  wlog ha : a ≥ 0
  · specialize this (-a) b (by linarith [ha])
    obtain ⟨u, v, g, huv, hga, hgb⟩ := this
    use (-u), v, g
    constructor
    · linarith
    constructor
    · obtain ⟨q, hq⟩ := hga
      use (-q)
      linarith
    · exact hgb

  wlog hb : b ≥ 0
  · specialize this a (-b) ha (by linarith)
    obtain ⟨u, v, g, huv, hga, hgb⟩ := this
    use u, (-v), g
    constructor
    · linarith
    constructor
    · exact hga
    · obtain ⟨q, hq⟩ := hgb
      use -q
      linarith

  -- Nonnegativity lets us recover a and b after converting to ℕ.
  have helper := bezout_nat a.toNat b.toNat

  have anat : (a.toNat : ℤ) = a := by
    norm_num
    exact ha

  have bnat : (b.toNat : ℤ) = b := by
    norm_num
    exact hb

  obtain ⟨u, v, g, huv, hga, hgb⟩ := helper
  use u, v, g
  constructor
  · rw [← huv, anat, bnat]
  constructor
  · rw [anat] at hga
    exact hga
  · rw [bnat] at hgb
    exact hgb

-- Our classroom definition, rather than Mathlib's Nat.Prime.
def IsPrime (p : ℕ) : Prop := p ≥ 2 ∧ ∀ a b : ℕ, a * b = p → a = 1 ∨ b = 1

lemma prime_nonsquare {p : ℕ} (hp : IsPrime p) : ¬ ∃ m : ℕ, m ^ 2 = p := by
  intro h
  obtain ⟨m, hm⟩ := h
  have hfactor : m * m = p := by nlinarith
  have hm_one : m = 1 := by
    obtain h | h := hp.2 m m hfactor <;> exact h
  have hpge : p ≥ 2 := hp.1
  nlinarith

lemma prime_two : IsPrime 2 := by
  constructor
  · -- Prove 2 ≥ 2
    norm_num
  intro a b hab
  -- Goal: a = 1 ∨ b = 1, given hab : a * b = 2
  by_cases ha : a ≤ 1
  · left
    nlinarith
  · right
    nlinarith

lemma euclid {a b p : ℕ} (hp : IsPrime p) (h : p ∣ a * b) :
    p ∣ a ∨ p ∣ b := by
  by_cases ha : p ∣ a
  · left
    exact ha
  right
  obtain ⟨u, v, g, huv, hga, hgp⟩ := bezout a p

  obtain ⟨q, hq⟩ := hgp
  have : p = (g * q).natAbs := by
    omega
  have : p = g.natAbs * q.natAbs := by
    rw [this]
    exact Int.natAbs_mul g q
  have : g.natAbs = 1 ∨ q.natAbs = 1 := by
    exact hp.right g.natAbs q.natAbs this.symm

  have : g.natAbs = 1 := by
    obtain hg | hg := this
    · assumption
    rw [hg, mul_one] at this
    absurd ha
    obtain ⟨k, hk⟩ := hga
    rw [this]
    have : a = g.natAbs * k.natAbs := by
      have := Int.natAbs_mul_natAbs_eq hk.symm
      rw [this]
    use k.natAbs

  have hpgb : ↑p ∣ (g * b) := by
    obtain ⟨q, hq⟩ := h
    use q * u + b * v
    rw [← huv]
    calc
      (↑a * u + ↑p * v) * ↑b = ↑a * ↑b * u + ↑p * b * ↑v := by ring
      _ = ↑(a * b) * u + ↑p * ↑b * v := by norm_num
      _ = ↑(p * q) * u + ↑p * b * v := by rw [← hq]
      _ = ↑p * ↑q * u + ↑p * b * v := by norm_num
      _ = ↑p * (↑q * u + ↑b * v) := by ring

  suffices (p : ℤ) ∣ (b : ℤ) by
    exact Int.ofNat_dvd.mp this
  have : g = 1 ∨ g = -1 := Int.natAbs_eq_natAbs_iff.mp this
  obtain g1 | gneg1 := this
  · rwa [g1, one_mul] at hpgb
  · rw [gneg1] at hpgb
    obtain ⟨q, hq⟩ := hpgb
    use -q
    rw [mul_neg, ← hq]
    ring

-- Infinite descent: divide both a and b by p to get a smaller denominator.
lemma prime_diophantine_nat (a b : ℕ) {p : ℕ} (hp : IsPrime p) :
    a ^ 2 = p * b ^ 2 → a = 0 ∧ b = 0:= by
  intro hab

  suffices b = 0 by
    rw [this] at hab
    constructor <;> nlinarith

  have pge : p ≥ 2 := hp.1
  have : p ∣ a * a := by
    use b ^ 2
    rw [← hab]
    ring
  apply euclid hp at this
  have hpa : p ∣ a := by
    obtain h | h := this <;> exact h

  obtain ⟨c, hc⟩ := hpa
  have : p ^ 2 * (c ^ 2) = p * b ^ 2 := by
    rw [hc] at hab
    linarith
  have hab2 : b ^ 2 = p * c ^ 2 := by nlinarith

  by_cases hb0 : b = 0
  · exact hb0

  have hsmaller : c < b := by
    have : b ≥ 1 := by omega
    nlinarith

  have inductive_hypothesis : b^2 = p * c^2 → b = 0 ∧ c = 0 :=
    prime_diophantine_nat b c hp

  exact (inductive_hypothesis hab2).1

-- This is the same as the theorem above, but stated for integers instead of natural numbers.
lemma prime_diophantine (a b : ℤ) {p : ℕ} (hp : IsPrime p)
    (h : a ^ 2 = p * b ^ 2) : a = 0 ∧ b = 0 := by
  set a1 := a.natAbs
  set b1 := b.natAbs
  have h1 : a1 ^ 2 = p * b1 ^ 2 := by
    calc
      a1 ^ 2 = (a.natAbs) ^ 2 := by rfl
      _ = (a^2).natAbs := by rw [Int.natAbs_pow]
      _ = (p * b^2).natAbs := by rw [h]
      _ = p * (b^2).natAbs := by rw [Int.natAbs_mul, Int.natAbs_natCast]
      _ = p * b1^2 := by rw [Int.natAbs_pow]
  have h0 : a1 = 0 ∧ b1 = 0 := prime_diophantine_nat a1 b1 hp h1

  constructor
  · rw [← Int.natAbs_eq_zero]
    exact h0.1
  · rw [← Int.natAbs_eq_zero]
    exact h0.2

-- Bézout reduces a rational square root to an integer square root.
lemma int_sqrt_of_ratl (m n d : ℤ) (hn : n ≠ 0)
    (hmn : m ^ 2 = d * n ^ 2) : ∃ N : ℤ, N ^ 2 = d := by
  obtain ⟨u, v, g, huv, ⟨a, rfl⟩, ⟨b, rfl⟩⟩ := bezout m n
  have g_nonzero : g ≠ 0 := by
    contrapose! hn with gzero
    rw [gzero]
    norm_num

  have hab : a * u + b * v = 1 := by
    calc
      a * u + b * v = (a * u + b * v) * g / g :=
        Int.eq_ediv_of_mul_eq_left g_nonzero rfl
      _ = (g * a * u + g * b * v) / g := by ring_nf
      _ = g / g := by rw [huv]
      _ = 1 := Int.ediv_self g_nonzero

  have g2_nonzero : g ^ 2 ≠ 0 := by
    contrapose! g_nonzero
    exact eq_zero_of_pow_eq_zero g_nonzero

  have hsmall : a ^ 2 = d * b ^ 2 := by
    calc
      a ^ 2 = g ^ 2 * a ^ 2 / g ^ 2 := by
        exact Eq.symm (Int.mul_ediv_cancel_left (a ^ 2) g2_nonzero)
      _ = (g * a) ^ 2 / g ^ 2 := by ring_nf
      _ = d * (g * b) ^ 2 / g ^ 2 := by rw [hmn]
      _ = d * b ^ 2 * g ^ 2 / g ^ 2 := by ring_nf
      _ = d * b ^ 2 := by
        apply Int.mul_ediv_cancel (d * b ^ 2) g2_nonzero

  have heq' : a ^ 2 - d * b ^ 2 = 0 := by linarith
  have heq'' : (a * v + d * b * u) ^ 2 - d = 0 := by
    calc
      (a * v + d * b * u) ^ 2 - d = (a * v + d * b * u) ^ 2 - d * (a * u + b * v) ^ 2 := by
        rw [hab]
        ring
      _ = (a ^ 2 - d * b ^ 2) * (v ^ 2 - d * u ^ 2) := by ring
      _ = 0 := by
        rw [heq']
        ring

  set c := a * v + d * b * u
  use c
  linarith

lemma diophantine_from_ratl (q : ℚ) (n : ℤ) (h : q ^ 2 = n) :
    ∃ a b : ℤ, b ≠ 0 ∧ a ^ 2 = n * b ^ 2 := by
  use q.num, q.den -- Access the numerator and denominator of q
  constructor -- We're proving an "and" -- split it into two goals
  · -- First part of the "and": b ≠ 0.
    -- This is a basic fact about ℚ; we'll get it from Mathlib
    suffices q.den ≠ 0 by
      exact Int.ofNat_ne_zero.mpr this
    exact q.den_ne_zero
  suffices (q.num : ℚ) ^ 2 = n * (q.den : ℚ) ^ 2 by
    norm_cast at this
  rw [← q.den_mul_eq_num, ← h]
  ring

theorem sqrt_prime_irrational (p : ℕ) (hp : IsPrime p) :
    ¬ ∃ q : ℚ, q ^ 2 = p := by
  intro h
  obtain ⟨q, hq⟩ := h
  obtain ⟨a, b, bne, hab⟩ := diophantine_from_ratl q p hq
  have hzero : a = 0 ∧ b = 0 := prime_diophantine a b hp hab
  exact bne hzero.2

theorem sqrt_integer_of_rational (n : ℤ)  :
    (∃ q : ℚ, q ^ 2 = n) ↔ (∃ m : ℕ, m ^ 2 = n) := by
  constructor -- Split the iff into two goals: ⇒ and ⇐
  · -- ⇒ direction: from rational to integer
    intro ⟨q, hq⟩ -- Name the rational number q
    obtain ⟨a, b, bne, hab⟩ := diophantine_from_ratl q n hq
    obtain ⟨N, hN⟩ := int_sqrt_of_ratl a b n bne hab
    use N.natAbs
    rw [← hN]
    norm_num
  · intro ⟨m, hm⟩
    use m
    rw [← hm]
    norm_num

-- The same irrationality statement, using the rational-to-integer theorem.
example (p : ℕ) (hp : IsPrime p) :
    ¬ ∃ q : ℚ, q ^ 2 = p := by
  intro h
  apply prime_nonsquare hp
  obtain ⟨m, hm⟩ := (sqrt_integer_of_rational p).mp h
  use m
  norm_cast at hm

example : ¬ ∃ q : ℚ, q^2 = 2 :=
  sqrt_prime_irrational 2 prime_two

example : ¬ ∃ q : ℚ, q^2 = 42 := by
  intro h
  have : ∃ m : ℕ, m^2 = (42 : ℤ) := by
    exact (sqrt_integer_of_rational (42 : ℤ)).mp h
  obtain ⟨m, hm⟩ := this
  by_cases hm : m ≤ 6
  · nlinarith
  · nlinarith
