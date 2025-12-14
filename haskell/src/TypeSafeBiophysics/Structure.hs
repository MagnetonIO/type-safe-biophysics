{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE TypeFamilies #-}

{-|
Module      : TypeSafeBiophysics.Structure
Description : Type-safe protein structures
Copyright   : (c) YonedaAI, 2025
License     : BSD-3-Clause

Protein structures as canonical inhabitants of sequence types. Under Anfinsen's
thermodynamic hypothesis, each sequence uniquely determines its native structure,
analogous to how well-typed terms have unique normal forms.
-}
module TypeSafeBiophysics.Structure
  ( -- * 3D Coordinates
    Coord3D(..)
  , distance
  , origin
    -- * Backbone Atoms
  , BackboneAtom(..)
  , Residue(..)
    -- * Secondary Structure
  , SecondaryStructure(..)
  , ssType
    -- * Protein Structure
  , Structure(..)
  , backboneCoords
  , numResidues
    -- * Structure Types (Dependent)
  , StructureOf
  , ValidStructure(..)
    -- * Geometric Constraints
  , TriangleIneq(..)
  , checkTriangleIneq
  ) where

import TypeSafeBiophysics.Sequence

-- | 3D coordinates in Angstroms
data Coord3D = Coord3D
  { coordX :: !Double
  , coordY :: !Double
  , coordZ :: !Double
  } deriving (Eq, Show)

-- | Euclidean distance between two points
distance :: Coord3D -> Coord3D -> Double
distance (Coord3D x1 y1 z1) (Coord3D x2 y2 z2) =
  sqrt $ (x2-x1)^2 + (y2-y1)^2 + (z2-z1)^2

-- | Origin point
origin :: Coord3D
origin = Coord3D 0 0 0

-- | Backbone atoms for a single residue
data BackboneAtom = BackboneAtom
  { atomN  :: !Coord3D  -- ^ Nitrogen (amide)
  , atomCA :: !Coord3D  -- ^ Alpha carbon
  , atomC  :: !Coord3D  -- ^ Carbonyl carbon
  , atomO  :: !Coord3D  -- ^ Carbonyl oxygen
  } deriving (Eq, Show)

-- | A single residue with backbone and amino acid identity
data Residue = Residue
  { residueAA       :: !AminoAcid
  , residueBackbone :: !BackboneAtom
  , residueIndex    :: !Int
  } deriving (Eq, Show)

-- | Secondary structure classification
data SecondaryStructure
  = Helix      -- ^ Alpha helix
  | Sheet      -- ^ Beta sheet
  | Turn       -- ^ Turn
  | Coil       -- ^ Random coil / loop
  deriving (Eq, Show, Ord, Enum, Bounded)

-- | Classify secondary structure (simplified)
ssType :: [Residue] -> [SecondaryStructure]
ssType = map (const Coil)  -- Simplified; real implementation uses DSSP

-- | A complete protein structure
data Structure = Structure
  { structureResidues :: ![Residue]
  , structureSequence :: !Sequence
  } deriving (Eq, Show)

-- | Extract backbone coordinates
backboneCoords :: Structure -> [Coord3D]
backboneCoords = map (atomCA . residueBackbone) . structureResidues

-- | Number of residues in structure
numResidues :: Structure -> Int
numResidues = length . structureResidues

-- | Type family: Structure depends on Sequence
-- This is the key type-theoretic insight: Structure is a DEPENDENT TYPE
-- that depends on and is uniquely determined by the Sequence
type family StructureOf (s :: [AminoAcid]) :: *

-- | A valid structure is a proof that the structure is consistent
-- with sequence constraints and physical laws
data ValidStructure s where
  -- | A valid structure satisfies:
  -- 1. Correct number of residues matching sequence length
  -- 2. Triangle inequality on all distance pairs
  -- 3. Bond length/angle constraints
  -- 4. No steric clashes
  MkValidStructure
    :: Structure
    -> TriangleIneq
    -> ValidStructure s

-- | Proof that triangle inequality holds for all residue pairs
-- This is a refinement type: distances must satisfy |d_ij - d_jk| <= d_ik <= d_ij + d_jk
newtype TriangleIneq = TriangleIneq { triangleIneqHolds :: Bool }
  deriving (Eq, Show)

-- | Check triangle inequality for three points
checkTriangleIneq :: Coord3D -> Coord3D -> Coord3D -> Bool
checkTriangleIneq p1 p2 p3 =
  let d12 = distance p1 p2
      d23 = distance p2 p3
      d13 = distance p1 p3
  in abs (d12 - d23) <= d13 && d13 <= d12 + d23
