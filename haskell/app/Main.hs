{-|
Module      : Main
Description : Type-Safe Biophysics Demo
Copyright   : (c) YonedaAI, 2025
License     : BSD-3-Clause

Demonstrates the type-safe biophysics framework by running through
key examples and proofs from the paper.
-}
module Main where

import TypeSafeBiophysics

main :: IO ()
main = do
  putStrLn "======================================"
  putStrLn " Type-Safe Biophysics Framework"
  putStrLn " The Protein Folding Problem as Type Inference"
  putStrLn "======================================"
  putStrLn ""

  -- Demo 1: Sequence as Type
  putStrLn "1. SEQUENCE AS TYPE"
  putStrLn "   A protein sequence is a type signature."
  putStrLn ""
  case fromString "MVLSPADKTNVKAAWGKVGAHAGEYGAEALERMFLSFPTTKTYFPHFDLSH" of
    Just seq -> do
      putStrLn $ "   Sequence: " ++ show (map aminoAcidCode $ toList seq)
      putStrLn $ "   Length: " ++ show (sequenceLength seq) ++ " residues"
      putStrLn $ "   Hydrophobic ratio: " ++ show (hydrophobicRatio seq)
      putStrLn $ "   Charged ratio: " ++ show (chargedRatio seq)
      putStrLn $ "   Molecular weight: " ++ show (molecularWeight seq) ++ " Da"
    Nothing -> putStrLn "   Invalid sequence!"
  putStrLn ""

  -- Demo 2: Type Safety (Anfinsen's Dogma)
  putStrLn "2. ANFINSEN'S DOGMA AS TYPE SAFETY"
  putStrLn "   For type-safe sequences, |Structure(s)| = 1"
  putStrLn ""
  putStrLn "   The type-theoretic formulation:"
  putStrLn "     fold :: (s :: Sequence) -> Maybe (Structure s)"
  putStrLn ""
  putStrLn "   Key insight: Anfinsen's dogma guarantees that"
  putStrLn "   well-typed sequences have UNIQUE normal forms."
  putStrLn ""

  -- Demo 3: AlphaFold as Proof Search
  putStrLn "3. ALPHAFOLD AS PROOF SEARCH"
  putStrLn "   AlphaFold learns proof search heuristics, not protein physics."
  putStrLn ""
  putStrLn "   The physics (constraint space) is FIXED by thermodynamics."
  putStrLn "   AlphaFold learns EFFICIENT NAVIGATION of this space."
  putStrLn ""
  putStrLn "   Components:"
  putStrLn "   - MSA: Type annotations narrowing search space"
  putStrLn "   - Triangle attention: Enforces geometric refinement types"
  putStrLn "   - Recycling: Iterative proof search"
  putStrLn ""

  -- Demo 4: MSA as Type Hints
  putStrLn "4. MSA AS TYPE ANNOTATIONS"
  putStrLn "   Multiple Sequence Alignments provide type hints."
  putStrLn ""
  putStrLn "   Co-evolution signals reveal DEPENDENT CONSTRAINTS:"
  putStrLn "   If positions i,j co-evolve -> they're spatially close"
  putStrLn ""
  putStrLn "   Minimum depth threshold: ~30 sequences"
  putStrLn "   (Insufficient annotations -> inference fails)"
  putStrLn ""

  -- Demo 5: Failure Modes
  putStrLn "5. PREDICTED FAILURE MODES"
  putStrLn "   The framework predicts where AlphaFold will fail:"
  putStrLn ""
  putStrLn "   - IDPs (Intrinsically Disordered Proteins):"
  putStrLn "     Type is UNDERDETERMINED (|Structure(s)| > 1)"
  putStrLn ""
  putStrLn "   - Prions:"
  putStrLn "     NON-CONFLUENCE (multiple stable normal forms)"
  putStrLn ""
  putStrLn "   - Shallow MSAs:"
  putStrLn "     Insufficient type annotations for inference"
  putStrLn ""

  -- Demo 6: Key Theorems
  putStrLn "6. KEY THEOREMS (from TypeSafeBiophysics.Proofs)"
  putStrLn ""
  putStrLn "   Theorem 1: Anfinsen's Dogma"
  putStrLn "     For most natural sequences s: |Structure(s)| = 1"
  putStrLn ""
  putStrLn "   Theorem 2: Type Safety of Folding"
  putStrLn "     Progress + Preservation for well-typed sequences"
  putStrLn ""
  putStrLn "   Theorem 3: AlphaFold is Proof Search"
  putStrLn "     Network learns heuristics; physics guarantees correctness"
  putStrLn ""
  putStrLn "   Theorem 4: Chaperones are Type Checkers"
  putStrLn "     Isolation + Validation + Guidance + Reset"
  putStrLn ""

  -- Summary
  putStrLn "======================================"
  putStrLn " SUMMARY: The Deep Insight"
  putStrLn "======================================"
  putStrLn ""
  putStrLn " Machine learning systems don't need to discover"
  putStrLn " the laws of physics or protein chemistry."
  putStrLn ""
  putStrLn " They need to learn efficient NAVIGATION of"
  putStrLn " constraint spaces that physics has already defined."
  putStrLn ""
  putStrLn " When those spaces are TYPE-SAFE, learning succeeds."
  putStrLn " When they lack such structure, no amount of data helps."
  putStrLn ""
  putStrLn "======================================"
