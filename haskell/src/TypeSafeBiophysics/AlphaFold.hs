{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}

{-|
Module      : TypeSafeBiophysics.AlphaFold
Description : AlphaFold as learned proof search
Copyright   : (c) YonedaAI, 2025
License     : BSD-3-Clause

Models AlphaFold2's architecture through the lens of proof search.
AlphaFold doesn't discover protein physics—it learns efficient heuristics
for navigating the constraint space that thermodynamics already defines.
-}
module TypeSafeBiophysics.AlphaFold
  ( -- * MSA (Type Annotations)
    MSA(..)
  , msaDepth
  , coEvolutionSignal
  , sufficientAnnotations
    -- * Evoformer (Constraint Propagation)
  , EvoformerBlock(..)
  , triangleAttention
  , triangleMultiplicativeUpdate
  , propagateConstraints
    -- * Structure Module (Proof Construction)
  , StructureModule(..)
  , invariantPointAttention
  , constructProof
    -- * Recycling (Iterative Proof Search)
  , Recycling(..)
  , recycle
  , convergedRecycling
    -- * Full Pipeline
  , AlphaFoldPipeline(..)
  , runAlphaFold
    -- * Confidence (Proof Quality)
  , pLDDT(..)
  , pTM(..)
  , predictConfidence
  ) where

import TypeSafeBiophysics.Sequence
import TypeSafeBiophysics.Structure
import TypeSafeBiophysics.Folding (Energy(..), FoldingResult(..))

-- ============================================================================
-- MSA: Type Annotations
-- ============================================================================

-- | Multiple Sequence Alignment (MSA)
-- Provides evolutionary type constraints that narrow the proof search space
data MSA = MSA
  { msaSequences  :: ![Sequence]    -- ^ Aligned sequences
  , msaQuery      :: !Sequence      -- ^ Query sequence
  , msaPairwiseCo :: ![[Double]]    -- ^ Co-evolution matrix
  } deriving (Show)

-- | Depth of MSA (number of sequences)
msaDepth :: MSA -> Int
msaDepth = length . msaSequences

-- | Extract co-evolution signal from MSA
-- Co-evolving residues indicate spatial proximity (dependent constraints)
coEvolutionSignal :: MSA -> [(Int, Int, Double)]
coEvolutionSignal msa =
  [ (i, j, score)
  | (i, row) <- zip [0..] (msaPairwiseCo msa)
  , (j, score) <- zip [0..] row
  , i < j
  , score > 0.5  -- Significant co-evolution
  ]

-- | Check if MSA has sufficient type annotations
-- AlphaFold requires ~30 sequences for reliable inference
sufficientAnnotations :: MSA -> Bool
sufficientAnnotations msa = msaDepth msa >= 30

-- ============================================================================
-- Evoformer: Constraint Propagation
-- ============================================================================

-- | A single Evoformer block (48 total in AlphaFold2)
-- Implements constraint propagation for both MSA and pair representations
data EvoformerBlock = EvoformerBlock
  { blockIndex     :: !Int
  , msaRepresentation  :: ![[Double]]  -- ^ N_seq x N_res
  , pairRepresentation :: ![[Double]]  -- ^ N_res x N_res
  } deriving (Show)

-- | Triangle attention: propagates constraints via triplets
-- Enforces triangle inequality: |d_ij - d_jk| <= d_ik <= d_ij + d_jk
triangleAttention :: EvoformerBlock -> EvoformerBlock
triangleAttention block = block  -- Would implement actual attention

-- | Triangle multiplicative update
-- Edge (i,j) updated based on edges (i,k) and (k,j)
-- z_ij <- z_ij + sum_k f(z_ik, z_kj)
triangleMultiplicativeUpdate :: EvoformerBlock -> EvoformerBlock
triangleMultiplicativeUpdate block =
  let pairs = pairRepresentation block
      updated = propagatePairs pairs
  in block { pairRepresentation = updated }
  where
    propagatePairs :: [[Double]] -> [[Double]]
    propagatePairs ps = ps  -- Simplified

-- | Full constraint propagation through Evoformer block
propagateConstraints :: EvoformerBlock -> EvoformerBlock
propagateConstraints = triangleMultiplicativeUpdate . triangleAttention

-- ============================================================================
-- Structure Module: Proof Construction
-- ============================================================================

-- | The Structure Module constructs 3D coordinates from representations
-- This is proof CONSTRUCTION: building the term from the constraints
data StructureModule = StructureModule
  { smResidueFrames :: ![(Rotation, Translation)]  -- ^ Per-residue rigid bodies
  , smIterations    :: !Int                         -- ^ Refinement iterations
  } deriving (Show)

-- | Rotation matrix (3x3)
type Rotation = [[Double]]

-- | Translation vector (3D)
type Translation = (Double, Double, Double)

-- | Invariant Point Attention (IPA)
-- Attention over 3D points, invariant to global rotation/translation
-- Key innovation: operates in geometric space while respecting symmetries
invariantPointAttention :: StructureModule -> EvoformerBlock -> StructureModule
invariantPointAttention sm _ = sm  -- Would implement IPA

-- | Construct proof (structure) from constraints
constructProof :: EvoformerBlock -> StructureModule -> Structure
constructProof block sm =
  let n = length (pairRepresentation block)
      residues = map mkDummyResidue [0..n-1]
  in Structure residues (Sequence $ replicate n Ala)
  where
    mkDummyResidue :: Int -> Residue
    mkDummyResidue i = Residue
      { residueAA = Ala
      , residueBackbone = BackboneAtom
          { atomN  = Coord3D (fromIntegral i * 3.8) 0 0
          , atomCA = Coord3D (fromIntegral i * 3.8 + 1.5) 0 0
          , atomC  = Coord3D (fromIntegral i * 3.8 + 2.3) 0 0
          , atomO  = Coord3D (fromIntegral i * 3.8 + 2.3) 1.2 0
          }
      , residueIndex = i
      }

-- ============================================================================
-- Recycling: Iterative Proof Search
-- ============================================================================

-- | Recycling: feed prediction back for iterative refinement
-- This is iterative proof search: progressively narrowing to solution
data Recycling = Recycling
  { recycleIteration  :: !Int
  , recycleStructure  :: !Structure
  , recycleConfidence :: !Double
  } deriving (Show)

-- | Perform one recycling iteration
recycle :: Recycling -> EvoformerBlock -> StructureModule -> Recycling
recycle r block sm =
  let newStructure = constructProof block sm
      newConfidence = recycleConfidence r + 0.1
  in Recycling (recycleIteration r + 1) newStructure (min 1.0 newConfidence)

-- | Check if recycling has converged
convergedRecycling :: Recycling -> Bool
convergedRecycling r = recycleIteration r >= 3 || recycleConfidence r > 0.9

-- ============================================================================
-- Full Pipeline
-- ============================================================================

-- | Complete AlphaFold pipeline
data AlphaFoldPipeline = AlphaFoldPipeline
  { afpMSA            :: !MSA
  , afpEvoformer      :: ![EvoformerBlock]  -- ^ 48 blocks
  , afpStructureModule :: !StructureModule
  , afpRecycling      :: !Recycling
  } deriving (Show)

-- | Run AlphaFold prediction (simplified)
-- This demonstrates the flow: MSA -> Evoformer -> Structure -> Recycle
runAlphaFold :: Sequence -> MSA -> FoldingResult
runAlphaFold seq msa
  | not (sufficientAnnotations msa) = Unfolded
  | otherwise =
      let -- Initialize representations
          n = sequenceLength seq
          initMSA = replicate (msaDepth msa) (replicate n 0.0)
          initPair = replicate n (replicate n 0.0)
          initBlock = EvoformerBlock 0 initMSA initPair

          -- Run 48 Evoformer blocks
          finalBlock = iterate propagateConstraints initBlock !! 48

          -- Construct initial structure
          initSM = StructureModule [] 8
          initStructure = constructProof finalBlock initSM

          -- Recycle 3 times
          initRecycle = Recycling 0 initStructure 0.5
          finalRecycle = until convergedRecycling
                               (\r -> recycle r finalBlock initSM)
                               initRecycle

      in Folded (recycleStructure finalRecycle) (Energy (-100.0))

-- ============================================================================
-- Confidence Metrics
-- ============================================================================

-- | pLDDT: predicted Local Distance Difference Test
-- Per-residue confidence score (0-100)
newtype pLDDT = PLDDT { getPLDDT :: [Double] }
  deriving (Show)

-- | pTM: predicted Template Modeling score
-- Global structure confidence (0-1)
newtype pTM = PTM { getPTM :: Double }
  deriving (Show)

-- | Predict confidence scores
-- Low confidence indicates IDPs or prediction uncertainty
predictConfidence :: Structure -> MSA -> (pLDDT, pTM)
predictConfidence s msa =
  let n = numResidues s
      depth = msaDepth msa
      baseConf = if depth >= 30 then 80.0 else fromIntegral depth * 2.0
      plddt = PLDDT $ replicate n baseConf
      ptm = PTM $ baseConf / 100.0
  in (plddt, ptm)
