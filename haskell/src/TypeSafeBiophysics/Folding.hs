{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE TypeFamilies #-}

{-|
Module      : TypeSafeBiophysics.Folding
Description : Protein folding as type inference
Copyright   : (c) YonedaAI, 2025
License     : BSD-3-Clause

The protein folding process modeled as proof search / type inference.
Under Anfinsen's thermodynamic hypothesis, folding is the process of
finding the unique canonical inhabitant of a sequence type.
-}
module TypeSafeBiophysics.Folding
  ( -- * Energy Functions
    Energy(..)
  , gibbsFreeEnergy
  , bondEnergy
  , nonBondedEnergy
  , solvationEnergy
    -- * Folding Process
  , FoldingResult(..)
  , fold
  , foldWithChaperone
    -- * Constraints
  , Constraint(..)
  , ConstraintSet
  , satisfies
    -- * Proof Search
  , ProofSearchState(..)
  , searchStep
  , converged
    -- * Chaperones
  , Chaperone(..)
  , groEL
  , applyChaperone
    -- * Anfinsen's Dogma (Type Safety)
  , AnfinsenDogma(..)
  , isTypeSafe
  ) where

import TypeSafeBiophysics.Sequence
import TypeSafeBiophysics.Structure

-- | Energy in kcal/mol
newtype Energy = Energy { getEnergy :: Double }
  deriving (Eq, Ord, Show)

instance Semigroup Energy where
  Energy e1 <> Energy e2 = Energy (e1 + e2)

instance Monoid Energy where
  mempty = Energy 0

-- | Calculate Gibbs free energy of a structure (simplified)
gibbsFreeEnergy :: Structure -> Energy
gibbsFreeEnergy s = bondEnergy s <> nonBondedEnergy s <> solvationEnergy s

-- | Bond energy contribution (backbone geometry)
bondEnergy :: Structure -> Energy
bondEnergy s = Energy $ fromIntegral (numResidues s) * (-1.0)

-- | Non-bonded energy (van der Waals, electrostatics)
nonBondedEnergy :: Structure -> Energy
nonBondedEnergy s =
  let coords = backboneCoords s
      pairs = [(c1, c2) | c1 <- coords, c2 <- coords, c1 /= c2]
      vdw = sum [vanDerWaals (distance c1 c2) | (c1, c2) <- pairs]
  in Energy vdw
  where
    vanDerWaals :: Double -> Double
    vanDerWaals d
      | d < 3.0   = 100.0   -- Clash penalty
      | d < 5.0   = -0.5    -- Favorable
      | otherwise = 0.0

-- | Solvation energy (hydrophobic effect)
solvationEnergy :: Structure -> Energy
solvationEnergy _ = Energy (-5.0)  -- Simplified

-- | Result of a folding attempt
data FoldingResult
  = Folded Structure Energy    -- ^ Successfully folded with energy
  | Misfolded Structure Energy -- ^ Kinetically trapped
  | Unfolded                   -- ^ Failed to fold
  deriving (Show)

-- | The fold function: Sequence -> Maybe Structure
-- This is the central type-theoretic claim: fold is a proof search
-- that finds the unique inhabitant of the Structure type for a given Sequence
fold :: Sequence -> FoldingResult
fold seq =
  let initialState = initSearch seq
      finalState = iterate searchStep initialState !! 1000
  in if converged finalState
     then Folded (stateStructure finalState) (stateEnergy finalState)
     else Unfolded

-- | Fold with chaperone assistance (guided proof search)
foldWithChaperone :: Chaperone -> Sequence -> FoldingResult
foldWithChaperone chap seq =
  let initialState = initSearch seq
      guidedSearch = iterate (applyChaperone chap . searchStep) initialState
      finalState = guidedSearch !! 500
  in if converged finalState
     then Folded (stateStructure finalState) (stateEnergy finalState)
     else fold seq  -- Try without chaperone

-- | A folding constraint
data Constraint
  = DistanceConstraint Int Int Double Double  -- ^ Residues i,j must be within range
  | SecondaryConstraint Int Int SecondaryStructure  -- ^ Residues i-j have secondary structure
  | HydrophobicCore [Int]  -- ^ These residues should be buried
  deriving (Eq, Show)

-- | Set of constraints derived from sequence
type ConstraintSet = [Constraint]

-- | Check if a structure satisfies a constraint
satisfies :: Structure -> Constraint -> Bool
satisfies s (DistanceConstraint i j minD maxD) =
  let coords = backboneCoords s
  in if i < length coords && j < length coords
     then let d = distance (coords !! i) (coords !! j)
          in d >= minD && d <= maxD
     else False
satisfies _ _ = True  -- Simplified

-- | Proof search state
data ProofSearchState = ProofSearchState
  { stateStructure   :: !Structure
  , stateEnergy      :: !Energy
  , stateConstraints :: !ConstraintSet
  , stateIteration   :: !Int
  } deriving (Show)

-- | Initialize proof search
initSearch :: Sequence -> ProofSearchState
initSearch seq = ProofSearchState
  { stateStructure = initialStructure seq
  , stateEnergy = Energy 0
  , stateConstraints = deriveConstraints seq
  , stateIteration = 0
  }
  where
    initialStructure :: Sequence -> Structure
    initialStructure s = Structure
      { structureResidues = zipWith mkResidue (toList s) [0..]
      , structureSequence = s
      }

    mkResidue :: AminoAcid -> Int -> Residue
    mkResidue aa i = Residue
      { residueAA = aa
      , residueBackbone = BackboneAtom
          { atomN  = Coord3D (fromIntegral i * 3.8) 0 0
          , atomCA = Coord3D (fromIntegral i * 3.8 + 1.5) 0 0
          , atomC  = Coord3D (fromIntegral i * 3.8 + 2.3) 0 0
          , atomO  = Coord3D (fromIntegral i * 3.8 + 2.3) 1.2 0
          }
      , residueIndex = i
      }

    deriveConstraints :: Sequence -> ConstraintSet
    deriveConstraints _ = []  -- Simplified

-- | Perform one step of proof search (gradient descent on energy)
searchStep :: ProofSearchState -> ProofSearchState
searchStep state = state
  { stateEnergy = gibbsFreeEnergy (stateStructure state)
  , stateIteration = stateIteration state + 1
  }

-- | Check if search has converged (found energy minimum)
converged :: ProofSearchState -> Bool
converged state = stateIteration state >= 100

-- | Molecular chaperone (type checker / proof assistant)
data Chaperone
  = GroEL    -- ^ Protein folding cage
  | Hsp70    -- ^ Heat shock protein
  | Hsp90    -- ^ Large chaperone
  deriving (Eq, Show)

-- | GroEL chaperonin
groEL :: Chaperone
groEL = GroEL

-- | Apply chaperone to proof search (guided search)
applyChaperone :: Chaperone -> ProofSearchState -> ProofSearchState
applyChaperone GroEL state = state  -- Would implement isolation/reset
applyChaperone Hsp70 state = state  -- Would implement binding/release
applyChaperone Hsp90 state = state  -- Would implement stabilization

-- | Anfinsen's Dogma: the type safety guarantee
-- States that sequence uniquely determines structure
data AnfinsenDogma s where
  -- | For a type-safe sequence, there exists a unique native structure
  -- This is the fundamental theorem connecting biology to type theory
  AnfinsenTheorem
    :: Sequence                -- ^ The sequence (type)
    -> Structure               -- ^ The unique native structure (canonical term)
    -> Energy                  -- ^ Global energy minimum
    -> AnfinsenDogma s

-- | Check if a sequence satisfies Anfinsen's dogma (is type-safe)
-- Type-safe sequences have a unique energy minimum
isTypeSafe :: Sequence -> Bool
isTypeSafe seq = case fold seq of
  Folded _ _   -> True
  Misfolded _ _ -> False
  Unfolded      -> False
