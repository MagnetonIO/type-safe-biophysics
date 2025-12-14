{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE StandaloneDeriving #-}

{-|
Module      : TypeSafeBiophysics.Sequence
Description : Type-safe amino acid sequences
Copyright   : (c) YonedaAI, 2025
License     : BSD-3-Clause

Amino acid sequences as type-level specifications. Each sequence
serves as a "type signature" that constrains the possible structures.
-}
module TypeSafeBiophysics.Sequence
  ( -- * Amino Acids
    AminoAcid(..)
  , aminoAcidCode
  , aminoAcidName
  , isHydrophobic
  , isCharged
  , isPolar
    -- * Sequences
  , Sequence(..)
  , sequenceLength
  , toList
  , fromString
    -- * Type-Level Sequences
  , SSequence(..)
  , KnownSequence(..)
    -- * Properties
  , hydrophobicRatio
  , chargedRatio
  , molecularWeight
  ) where

import Data.Kind (Type)
import GHC.TypeLits

-- | The 20 standard amino acids
data AminoAcid
  = Ala  -- ^ Alanine (A) - Hydrophobic
  | Arg  -- ^ Arginine (R) - Positively charged
  | Asn  -- ^ Asparagine (N) - Polar
  | Asp  -- ^ Aspartic acid (D) - Negatively charged
  | Cys  -- ^ Cysteine (C) - Special (disulfide bonds)
  | Gln  -- ^ Glutamine (Q) - Polar
  | Glu  -- ^ Glutamic acid (E) - Negatively charged
  | Gly  -- ^ Glycine (G) - Special (flexibility)
  | His  -- ^ Histidine (H) - Positively charged (pH dependent)
  | Ile  -- ^ Isoleucine (I) - Hydrophobic
  | Leu  -- ^ Leucine (L) - Hydrophobic
  | Lys  -- ^ Lysine (K) - Positively charged
  | Met  -- ^ Methionine (M) - Hydrophobic
  | Phe  -- ^ Phenylalanine (F) - Hydrophobic/Aromatic
  | Pro  -- ^ Proline (P) - Special (helix breaker)
  | Ser  -- ^ Serine (S) - Polar
  | Thr  -- ^ Threonine (T) - Polar
  | Trp  -- ^ Tryptophan (W) - Hydrophobic/Aromatic
  | Tyr  -- ^ Tyrosine (Y) - Polar/Aromatic
  | Val  -- ^ Valine (V) - Hydrophobic
  deriving (Eq, Ord, Show, Read, Enum, Bounded)

-- | Single-letter code for an amino acid
aminoAcidCode :: AminoAcid -> Char
aminoAcidCode Ala = 'A'
aminoAcidCode Arg = 'R'
aminoAcidCode Asn = 'N'
aminoAcidCode Asp = 'D'
aminoAcidCode Cys = 'C'
aminoAcidCode Gln = 'Q'
aminoAcidCode Glu = 'E'
aminoAcidCode Gly = 'G'
aminoAcidCode His = 'H'
aminoAcidCode Ile = 'I'
aminoAcidCode Leu = 'L'
aminoAcidCode Lys = 'K'
aminoAcidCode Met = 'M'
aminoAcidCode Phe = 'F'
aminoAcidCode Pro = 'P'
aminoAcidCode Ser = 'S'
aminoAcidCode Thr = 'T'
aminoAcidCode Trp = 'W'
aminoAcidCode Tyr = 'Y'
aminoAcidCode Val = 'V'

-- | Full name of an amino acid
aminoAcidName :: AminoAcid -> String
aminoAcidName Ala = "Alanine"
aminoAcidName Arg = "Arginine"
aminoAcidName Asn = "Asparagine"
aminoAcidName Asp = "Aspartic acid"
aminoAcidName Cys = "Cysteine"
aminoAcidName Gln = "Glutamine"
aminoAcidName Glu = "Glutamic acid"
aminoAcidName Gly = "Glycine"
aminoAcidName His = "Histidine"
aminoAcidName Ile = "Isoleucine"
aminoAcidName Leu = "Leucine"
aminoAcidName Lys = "Lysine"
aminoAcidName Met = "Methionine"
aminoAcidName Phe = "Phenylalanine"
aminoAcidName Pro = "Proline"
aminoAcidName Ser = "Serine"
aminoAcidName Thr = "Threonine"
aminoAcidName Trp = "Tryptophan"
aminoAcidName Tyr = "Tyrosine"
aminoAcidName Val = "Valine"

-- | Check if an amino acid is hydrophobic
isHydrophobic :: AminoAcid -> Bool
isHydrophobic aa = aa `elem` [Ala, Ile, Leu, Met, Phe, Trp, Val]

-- | Check if an amino acid is charged
isCharged :: AminoAcid -> Bool
isCharged aa = aa `elem` [Arg, Asp, Glu, His, Lys]

-- | Check if an amino acid is polar (but not charged)
isPolar :: AminoAcid -> Bool
isPolar aa = aa `elem` [Asn, Gln, Ser, Thr, Tyr]

-- | A sequence of amino acids
newtype Sequence = Sequence { getSequence :: [AminoAcid] }
  deriving (Eq, Show)

-- | Get the length of a sequence
sequenceLength :: Sequence -> Int
sequenceLength (Sequence aas) = length aas

-- | Convert sequence to list of amino acids
toList :: Sequence -> [AminoAcid]
toList (Sequence aas) = aas

-- | Parse a sequence from a single-letter string
fromString :: String -> Maybe Sequence
fromString s = Sequence <$> traverse charToAA s
  where
    charToAA :: Char -> Maybe AminoAcid
    charToAA 'A' = Just Ala
    charToAA 'R' = Just Arg
    charToAA 'N' = Just Asn
    charToAA 'D' = Just Asp
    charToAA 'C' = Just Cys
    charToAA 'Q' = Just Gln
    charToAA 'E' = Just Glu
    charToAA 'G' = Just Gly
    charToAA 'H' = Just His
    charToAA 'I' = Just Ile
    charToAA 'L' = Just Leu
    charToAA 'K' = Just Lys
    charToAA 'M' = Just Met
    charToAA 'F' = Just Phe
    charToAA 'P' = Just Pro
    charToAA 'S' = Just Ser
    charToAA 'T' = Just Thr
    charToAA 'W' = Just Trp
    charToAA 'Y' = Just Tyr
    charToAA 'V' = Just Val
    charToAA _   = Nothing

-- | Type-level singleton for sequences
data SSequence (s :: [AminoAcid]) where
  SNil  :: SSequence '[]
  SCons :: SAminoAcid a -> SSequence as -> SSequence (a ': as)

-- | Singleton for amino acids
data SAminoAcid (a :: AminoAcid) where
  SAla :: SAminoAcid 'Ala
  SArg :: SAminoAcid 'Arg
  SAsn :: SAminoAcid 'Asn
  SAsp :: SAminoAcid 'Asp
  SCys :: SAminoAcid 'Cys
  SGln :: SAminoAcid 'Gln
  SGlu :: SAminoAcid 'Glu
  SGly :: SAminoAcid 'Gly
  SHis :: SAminoAcid 'His
  SIle :: SAminoAcid 'Ile
  SLeu :: SAminoAcid 'Leu
  SLys :: SAminoAcid 'Lys
  SMet :: SAminoAcid 'Met
  SPhe :: SAminoAcid 'Phe
  SPro :: SAminoAcid 'Pro
  SSer :: SAminoAcid 'Ser
  SThr :: SAminoAcid 'Thr
  STrp :: SAminoAcid 'Trp
  STyr :: SAminoAcid 'Tyr
  SVal :: SAminoAcid 'Val

-- | Class for reifying type-level sequences
class KnownSequence (s :: [AminoAcid]) where
  sequenceSing :: SSequence s

-- | Calculate hydrophobic ratio
hydrophobicRatio :: Sequence -> Double
hydrophobicRatio (Sequence []) = 0
hydrophobicRatio (Sequence aas) =
  fromIntegral (length $ filter isHydrophobic aas) / fromIntegral (length aas)

-- | Calculate charged residue ratio
chargedRatio :: Sequence -> Double
chargedRatio (Sequence []) = 0
chargedRatio (Sequence aas) =
  fromIntegral (length $ filter isCharged aas) / fromIntegral (length aas)

-- | Average molecular weight per residue (Daltons)
-- Simplified calculation using average weight
molecularWeight :: Sequence -> Double
molecularWeight (Sequence aas) = sum (map aaWeight aas) - (18.015 * fromIntegral (length aas - 1))
  where
    aaWeight :: AminoAcid -> Double
    aaWeight Ala = 89.09
    aaWeight Arg = 174.20
    aaWeight Asn = 132.12
    aaWeight Asp = 133.10
    aaWeight Cys = 121.16
    aaWeight Gln = 146.15
    aaWeight Glu = 147.13
    aaWeight Gly = 75.07
    aaWeight His = 155.16
    aaWeight Ile = 131.18
    aaWeight Leu = 131.18
    aaWeight Lys = 146.19
    aaWeight Met = 149.21
    aaWeight Phe = 165.19
    aaWeight Pro = 115.13
    aaWeight Ser = 105.09
    aaWeight Thr = 119.12
    aaWeight Trp = 204.23
    aaWeight Tyr = 181.19
    aaWeight Val = 117.15
