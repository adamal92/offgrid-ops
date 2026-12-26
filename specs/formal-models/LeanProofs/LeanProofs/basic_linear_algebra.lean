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

end BasicLinearAlgebra
