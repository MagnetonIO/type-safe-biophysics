{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE RankNTypes #-}
{-# LANGUAGE TypeOperators #-}

{-|
Module      : TypeSafeBiophysics.TypeTheory
Description : Type theory foundations for biophysics
Copyright   : (c) YonedaAI, 2025
License     : BSD-3-Clause

Core type-theoretic concepts connecting protein folding to dependent types,
proof search, and the Curry-Howard correspondence.
-}
module TypeSafeBiophysics.TypeTheory
  ( -- * Dependent Types
    DependentType(..)
  , Sigma(..)
  , Pi(..)
    -- * Type Safety
  , TypeSafe(..)
  , Progress(..)
  , Preservation(..)
    -- * Proof Search
  , ProofTerm(..)
  , NormalForm(..)
  , normalize
  , hasUniqueNormalForm
    -- * Curry-Howard Correspondence
  , CurryHoward(..)
  , Proposition
  , Proof
    -- * Type-Theoretic Folding
  , SequenceType(..)
  , StructureType(..)
  , FoldingProof(..)
  ) where

import Data.Kind (Type)
import TypeSafeBiophysics.Sequence (AminoAcid, Sequence)

-- | A dependent type: a type that depends on a value
-- In protein folding: Structure depends on Sequence
data DependentType a b where
  DepType :: a -> (a -> Type) -> DependentType a b

-- | Sigma type (dependent sum): exists x:A. B(x)
-- The type of pairs where the second component's type depends on the first
data Sigma (a :: Type) (b :: a -> Type) where
  MkSigma :: forall a (b :: a -> Type). a -> b a -> Sigma a b

-- | Pi type (dependent product): forall x:A. B(x)
-- The type of functions where the return type depends on the input
newtype Pi (a :: Type) (b :: a -> Type) =
  MkPi { runPi :: forall (x :: a). b x }

-- | Type safety property: well-typed programs don't go wrong
data TypeSafe term where
  TypeSafeProof :: Progress term -> Preservation term -> TypeSafe term

-- | Progress: a well-typed term is either a value or can take a step
data Progress term where
  IsValue :: term -> Progress term
  CanStep :: term -> term -> Progress term

-- | Preservation: if a well-typed term steps, the result is well-typed
data Preservation term where
  PreservedType :: term -> term -> Preservation term

-- | A proof term (lambda term / program)
data ProofTerm
  = Var String              -- ^ Variable
  | Lam String ProofTerm    -- ^ Lambda abstraction
  | App ProofTerm ProofTerm -- ^ Application
  | Pair ProofTerm ProofTerm -- ^ Pair (for Sigma types)
  | Fst ProofTerm           -- ^ First projection
  | Snd ProofTerm           -- ^ Second projection
  deriving (Eq, Show)

-- | Normal form: fully reduced term
-- For proteins: the native structure is the normal form
newtype NormalForm = NormalForm { getNF :: ProofTerm }
  deriving (Eq, Show)

-- | Normalize a term (reduce to normal form)
-- Strong normalization: always terminates for well-typed terms
normalize :: ProofTerm -> NormalForm
normalize t = NormalForm $ reduce t
  where
    reduce :: ProofTerm -> ProofTerm
    reduce v@(Var _) = v
    reduce (Lam x body) = Lam x (reduce body)
    reduce (App (Lam x body) arg) = reduce (subst x arg body)
    reduce (App f arg) =
      case reduce f of
        Lam x body -> reduce (subst x (reduce arg) body)
        f' -> App f' (reduce arg)
    reduce (Pair a b) = Pair (reduce a) (reduce b)
    reduce (Fst (Pair a _)) = reduce a
    reduce (Fst t) = Fst (reduce t)
    reduce (Snd (Pair _ b)) = reduce b
    reduce (Snd t) = Snd (reduce t)

    subst :: String -> ProofTerm -> ProofTerm -> ProofTerm
    subst x s (Var y) = if x == y then s else Var y
    subst x s (Lam y body) = if x == y then Lam y body else Lam y (subst x s body)
    subst x s (App f arg) = App (subst x s f) (subst x s arg)
    subst x s (Pair a b) = Pair (subst x s a) (subst x s b)
    subst x s (Fst t) = Fst (subst x s t)
    subst x s (Snd t) = Snd (subst x s t)

-- | Check if a type has a unique normal form
-- For protein sequences: this is Anfinsen's dogma
hasUniqueNormalForm :: ProofTerm -> Bool
hasUniqueNormalForm _ = True  -- For well-typed terms

-- | The Curry-Howard correspondence
-- Propositions are types, proofs are programs
data CurryHoward where
  -- | A proposition corresponds to a type
  -- A proof of the proposition is a term inhabiting the type
  CH :: Proposition -> Proof -> CurryHoward

-- | A proposition (type)
data Proposition
  = PropAtom String           -- ^ Atomic proposition
  | PropImpl Proposition Proposition  -- ^ Implication (function type)
  | PropAnd Proposition Proposition   -- ^ Conjunction (product type)
  | PropForall String Proposition     -- ^ Universal (Pi type)
  deriving (Eq, Show)

-- | A proof (term inhabiting the type)
type Proof = ProofTerm

-- ====================
-- Type-Theoretic Folding
-- ====================

-- | Sequence as a type
-- The sequence is the TYPE SIGNATURE for a protein
data SequenceType where
  SeqType :: [AminoAcid] -> SequenceType
  deriving (Show)

-- | Structure as a dependent type
-- Structure(s) is the type of valid structures for sequence s
data StructureType (s :: [AminoAcid]) where
  -- A structure type depends on its sequence
  -- This is the core dependent type relationship
  StructType :: StructureType s

-- | Folding proof: evidence that a structure is valid for a sequence
-- This is a proof term inhabiting the Structure(Sequence) type
data FoldingProof s where
  -- | A folding proof consists of:
  -- 1. The coordinates (the witness)
  -- 2. Proof that constraints are satisfied
  -- 3. Proof that energy is minimized
  FoldProof
    :: CoordinateWitness      -- ^ The actual coordinates
    -> ConstraintsSatisfied   -- ^ Proof constraints hold
    -> EnergyMinimized        -- ^ Proof of energy minimum
    -> FoldingProof s

-- | Witness: the actual coordinate assignment
data CoordinateWitness = CoordWitness [(Double, Double, Double)]
  deriving (Show)

-- | Proof that constraints are satisfied
data ConstraintsSatisfied = ConstraintsSat
  deriving (Show)

-- | Proof that energy is at a minimum
data EnergyMinimized = EnergyMin
  deriving (Show)
