/- 
Copyright (c) 2026 Adam Livne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Adam Livne
-/

import Mathlib.Data.Set.Basic
import Mathlib.Basic.Real.Basic

open Set

namespace BasicLinearAlgebra

-- H 1.1.1
-- def closed_group { α : Type } (A: Set α) (a, b : α) (f: A × A → A) : Prop :=
--   (∀a,b ∈ A (f(a, b) ∈ A))

-- Def 1.1.1
def set_closed_under {α : Type} (A : Set α) (f : α → α → α) : Prop :=
  ∀ a ∈ A, ∀ b ∈ A, f a b ∈ A

end BasicLinearAlgebra
