{-|
Module      : TypeSafeBiophysics
Description : Type-Safe Biophysics Framework
Copyright   : (c) YonedaAI, 2025
License     : BSD-3-Clause
Maintainer  : contact@yonedaai.com

This module provides the core framework for type-safe biophysics, implementing
the mathematical foundations described in "The Protein Folding Problem as Type
Inference: Why AlphaFold Works."

The key insight is that protein folding is fundamentally type-safe: Anfinsen's
thermodynamic hypothesis guarantees that amino acid sequences deterministically
map to native structures, analogous to how well-typed programs in dependently
typed programming languages have unique normal forms.
-}
module TypeSafeBiophysics
  ( -- * Re-exports
    module TypeSafeBiophysics.Sequence
  , module TypeSafeBiophysics.Structure
  , module TypeSafeBiophysics.Folding
  , module TypeSafeBiophysics.TypeTheory
  , module TypeSafeBiophysics.Proofs
  , module TypeSafeBiophysics.AlphaFold
  ) where

import TypeSafeBiophysics.Sequence
import TypeSafeBiophysics.Structure
import TypeSafeBiophysics.Folding
import TypeSafeBiophysics.TypeTheory
import TypeSafeBiophysics.Proofs
import TypeSafeBiophysics.AlphaFold
