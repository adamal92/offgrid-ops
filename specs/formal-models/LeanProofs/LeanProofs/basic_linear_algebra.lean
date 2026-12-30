/-
Copyright (c) 2026 Adam Livne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Adam Livne
-/

import Mathlib.Data.Set.Basic
import Mathlib.Basic.Real.Basic
import Mathlib.Data.Set.Operations

/-! A namespace for basic linear algebra definitions and theorems. -/
open Set

namespace BasicLinearAlgebra

-- Chapter 1.1: Operations On a Set

-- H 1.1.1
-- def closed_group { α : Type } (A: Set α) (a, b : α) (f: A × A → A) : Prop :=
--   (∀a,b ∈ A (f(a, b) ∈ A))

-- Def 1.1.1
def set_closed_under {α : Type} (A : Set α) (f : α → α → α) : Prop :=
  ∀ a ∈ A, ∀ b ∈ A, f a b ∈ A

def typed_set_closed_under {α : Type} (f : α → α → α) : Prop :=
  ∀ a : α, ∀ b : α, f a b ∈ (Set.univ : Set α)

-- Def 1.1.2
def associative {α : Type} (A : Set α) (f : α → α → α) : Prop :=
  ∀ a∈ A, ∀ b ∈ A, ∀ c ∈ A, f (f a b) c = f a (f b c) ∧ set_closed_under A f

-- Def 1.1.3
def commutative {α : Type} (A : Set α) (f : α → α → α) : Prop :=
  ∀ a ∈ A, ∀ b ∈ A, f a b = f b a

-- Def 1.1.4
def distributive {α : Type} (A : Set α) (f g : α → α → α) : Prop :=
  ∀ a ∈ A, ∀ b ∈ A, ∀ c ∈ A, f a (g b c) = g (f a b) (f a c)
    ∧ set_closed_under A f ∧ set_closed_under A g

-- Def 1.1.5
def identity_element {α : Type} (A : Set α) (f : α → α → α) (e : α) : Prop :=
  ∀ a ∈ A, f a e = a ∧ f e a = a

-- claim
-- theorem n {α : Type}

-- theorem identity_element_unique {α : Type} (A : Set α) (f : α → α → α) (e₁ e₂ : α)
--     (h₁ : identity_element A f e₁) (h₂ : identity_element A f e₂) : e₁ = e₂ := by
--   have h₁' := h₁ e₁ (by simp [Set.mem_univ])
--   have h₂' := h₂ e₂ (by simp [Set.mem_univ])
--   rw [h₁'.1, h₂'.2]

-- Theorem 1.1.6 & Conclusion 1.1.7
theorem one_identity_element {α : Type} (A : Set α) (f : α → α → α) (e : α) (e' : α)
  : (∀ a ∈ A, identity_element A f a ↔ a = e) :=
  by sorry
  -- intro a ha
  -- constructor
  -- · intro h
  --   have h' := h e (by [Set.mem_univ])
  --   rw [h'.1]
  -- · intro h
  --   rw [h]
  --   exact identity_element A f e

-- Def 1.1.8
def inverse_element {α : Type} (A : Set α) (f : α → α → α) (e : α) (inv : α → α) : Prop :=
  ∀ a ∈ A, f a (inv a) = e ∧ f (inv a) a = e

-- Claim 1.1.9
theorem linear_rationals : (
  set_closed_under (Set.univ : Set ℚ) (· + ·)
  ∧ set_closed_under (Set.univ : Set ℚ) (· * ·)
  ∧ associative (Set.univ : Set ℚ) (· + ·)
  ∧ associative (Set.univ : Set ℚ) (· * ·)
  ∧ commutative (Set.univ : Set ℚ) (· + ·)
  ∧ commutative (Set.univ : Set ℚ) (· * ·)
  ∧ distributive (Set.univ : Set ℚ) (· * ·) (· + ·)
  ∧ identity_element (Set.univ : Set ℚ) (· + ·) 0
  ∧ identity_element (Set.univ : Set ℚ) (· * ·) 1
  ∧ ∀ a : ℚ, ∀ b : ℚ, b ≠ 0 → a/b + -a/b = 0 ∧ -a/b + a/b = 0
  ∧ ∀ a : ℚ, ∀ b : ℚ, a ≠ 0 → b ≠ 0 → a/b * b/a = 1 ∧ b/a * a/b = 1
  -- ∧ inverse_element ℚ (· + ·) 0 (fun a => -a)
  -- ∧ ∀a∈ ℕ, ∀b∈ ℕ, b ≠ 0 → ∃q∈ ℚ, a = q * b
) := by sorry


-- Chapter 1.2: Fields

-- Def 1.2.1
def isField {α : Type} (A : Set α) (f g : α → α → α) (e₁ e₂ : α) : Prop :=
  set_closed_under A f
  ∧ set_closed_under A g
  ∧ associative A f
  ∧ associative A g
  ∧ commutative A f
  ∧ commutative A g
  ∧ distributive A f g
  ∧ identity_element A f e₁
  ∧ identity_element A g e₂
  ∧ e₁ ≠ e₂
  ∧ ∀ a ∈ A, ∃ inv₁ ∈ A, f a inv₁ = e₁ ∧ f inv₁ a = e₁
  ∧ ∀ b ∈ A, b ≠ e₁ → ∃ inv₂ ∈ A, g b inv₂ = e₂ ∧ g inv₂ b = e₂

structure FieldStructure {α : Type} (A : Set α) (f g : α → α → α) (e₁ e₂ : α) where
  closed_under_f : set_closed_under A f
  closed_under_g : set_closed_under A g
  associative_f : associative A f
  associative_g : associative A g
  commutative_f : commutative A f
  commutative_g : commutative A g
  distributive_fg : distributive A f g
  identity_element_f : identity_element A f e₁
  identity_element_g : identity_element A g e₂
  distinct_identities : e₁ ≠ e₂
  additive_inverse_exists : ∀ a ∈ A, ∃ inv₁ ∈ A, f a inv₁ = e₁ ∧ f inv₁ a = e₁
  multiplicative_inverse_exists : ∀ b ∈ A, b ≠ e₁ → ∃ inv₂ ∈ A, g b inv₂ = e₂ ∧ g inv₂ b = e₂

structure FullFieldStructure {α : Type} (A : Set α) (f g : α → α → α) (e₁ e₂ : α) where
  closed_under_f : set_closed_under A f
  closed_under_g : set_closed_under A g
  associative_f : associative A f
  associative_g : associative A g
  commutative_f : commutative A f
  commutative_g : commutative A g
  distributive_fg : distributive A f g
  identity_element_f : identity_element A f e₁
  identity_element_g : identity_element A g e₂
  distinct_identities : e₁ ≠ e₂
  additive_inverse_exists : ∀ a ∈ A, ∃ inv₁ ∈ A, f a inv₁ = e₁ ∧ f inv₁ a = e₁
  multiplicative_inverse_exists : ∀ b ∈ A, b ≠ e₁ → ∃ inv₂ ∈ A, g b inv₂ = e₂ ∧ g inv₂ b = e₂
  f: α → α → α
  g: α → α → α
  e₁: α
  e₂: α
  A: Set α

theorem exact_single_identity_element {α : Type} (A : Set α) (f g : α → α → α) (e₁ e₂ : α)
  (h : FieldStructure A f g e₁ e₂) : e₁ ≠ e₂ := by
  exact h.distinct_identities

-- Claim 1.2.2
theorem single_identity_element {α : Type} (A : Set α) (f g : α → α → α) (e₁ e₂ a : α)
  (ha : a ∈ A) (field : FieldStructure A f g e₁ e₂) : ∃! b ∈ A, f a b = e₁ := by
  obtain ⟨i, hiA, hi⟩ := field.additive_inverse_exists a ha
  have unique_solutions :
      ∀ b ∈ A, ∀ c ∈ A, f a b = e₁ → f a c = e₁ → b = c := by
    intro b hb c hc hab hac
    calc
      b = f e₁ b := (field.identity_element_f b hb).2.symm
      _ = f (f i a) b := by rw [← hi.2]
      _ = f i (f a b) := (field.associative_f i hiA a ha b hb).1
      _ = f i e₁ := by rw [hab]
      _ = f i (f a c) := by rw [hac]
      _ = f (f i a) c := (field.associative_f i hiA a ha c hc).1.symm
      _ = f e₁ c := by rw [hi.2]
      _ = c := (field.identity_element_f c hc).2
  refine ⟨i, ⟨hiA, hi.1⟩, ?_⟩
  intro b hb
  exact (unique_solutions i hiA b hb.1 hi.1 hb.2).symm

theorem single_identity_element_1 {α : Type} (A : Set α) (f g : α → α → α) (e₁ e₂ a : α)
  (ha : a ∈ A) (field : FieldStructure A f g e₁ e₂) : ∃! b ∈ A, f a b = e₁ := by
  obtain ⟨i, hiA, hi⟩ := field.additive_inverse_exists a ha
  refine ⟨i, ⟨hiA, hi.1⟩, ?_⟩
  intro b hb
  calc
    b = f e₁ b := (field.identity_element_f b hb.1).2.symm
    _ = f (f i a) b := by rw [← hi.2]
    _ = f i (f a b) := (field.associative_f i hiA a ha b hb.1).1
    _ = f i e₁ := by rw [hb.2]
    _ = i := (field.identity_element_f i hiA).1

-- Def 1.2.3
def the_opposite_element {α : Type} (A : Set α) (f : α → α → α) (a a_1 : α) : Prop :=
  ∃ inv ∈ A, f a inv = a_1 ∧ f inv a = a_1

-- Claim 1.2.4
def single_inverse_element {α : Type} (A : Set α) (f g : α → α → α) (a a₁ e₁ e₂ : α)
  (F : FieldStructure A f g e₁ e₂) (ha: a ∈ A) (hb: a ≠ e₁) : Prop :=
  ∃! a₁ ∈ A, g a a₁ = e₂
  -- ∃ inv ∈ A, f a inv = e₁ ∧ f inv a = e₁

-- def single_inverse_element {α : Type} (A : Set α) (g : α → α → α) (a e₂ : α) : Prop :=
--   ∃! a₁ ∈ A, g a a₁ = e₂

-- Def 1.2.5
def the_inverse_element {α : Type} (A : Set α) (f g : α → α → α) (e₁ e₂ : α) (a : α) : Prop :=
  ∃ inv ∈ A, g a inv = e₂ ∧ g inv a = e₂

-- Claim
theorem additive_identity_multiplication_a {α : Type}
  (A : Set α)
  (f g : α → α → α)
  (e₁ e₂ : α)
  (F : FieldStructure A f g e₁ e₂) :
    ∀ F : FieldStructure A f g e₁ e₂, ∀ a ∈ A, g a e₂ = e₂ ∧ g e₂ a = e₂ := by sorry
    -- f (g a (f e₁ e₁))

-- Claim
theorem additive_identity_multiplication {α : Type}
  (A : Set α)
  (f g : α → α → α)
  (e₁ e₂ : α)
  (F : FieldStructure A f g e₁ e₂) :
    ∀ F : FieldStructure A f g e₁ e₂, ∀ a ∈ A, g a e₁ = e₁ ∧ g e₁ a = e₁ := by sorry
    -- f (g a (f e₁ e₁))

-- Theorem 1.2.6
theorem zero_multiplication_auto {α : Type}
  (A : Set α)
  (f g : α → α → α)
  (e₁ e₂ a b : α)
  (F : FieldStructure A f g e₁ e₂) :
    ∀ a ∈ A, g a e₁ = e₁ ∧ g e₁ a = e₁ := by
  intro a ha
  have h := additive_identity_multiplication A f g e₁ e₂ F F a ha
  exact h

theorem zero_multiplication {α : Type}
  (A : Set α)
  (f g : α → α → α)
  (e₁ e₂ a b : α)
  (F : FieldStructure A f g e₁ e₂)
  (hab : a ∈ A ∧ b ∈ A) :
    g a b = e₁ ↔ a = e₁ ∨ b = e₁ := by
  sorry

-- Conclusion 1.2.7
theorem zero_not_inversable {α : Type}
  (A : Set α)
  (f g : α → α → α)
  (e₁ e₂ a b : α)
  (F : FieldStructure A f g e₁ e₂)
  (hab : a ∈ A ∧ b ∈ A) :
    ¬∃a, g e₁ a = e₂ := by sorry
  -- have zm := zero_multiplication A f g e₁ e₂ a b F hab
  -- have zero := ∀ a ∈ A, g a e₁ = e₁
  -- have ne := e₁ ≠ e₂
  -- zm
  -- intro ∀ a ∈ A, g e₁ a ≠ e₂ by
  --   intro a ha
  --   have h := zero_multiplication_auto A f g e₁ e₂ F F a ha
  --   have h1 := h.1
  --   have h2 := h.2
  --   have h3 := ne
  --   contradiction

-- should return [propext, Classical.choice, Quot.sound] (or some subset of these axioms)
#print axioms single_identity_element

-- Commutativity:

-- p ∧ q ↔ q ∧ p

-- p ∨ q ↔ q ∨ p

-- Associativity:

-- (p ∧ q) ∧ r ↔ p ∧ (q ∧ r)

-- (p ∨ q) ∨ r ↔ p ∨ (q ∨ r)

-- Distributivity:

-- p ∧ (q ∨ r) ↔ (p ∧ q) ∨ (p ∧ r)

-- p ∨ (q ∧ r) ↔ (p ∨ q) ∧ (p ∨ r)

end BasicLinearAlgebra
