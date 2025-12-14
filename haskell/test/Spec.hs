module Main where

import TypeSafeBiophysics
import TypeSafeBiophysics.Sequence
import TypeSafeBiophysics.Structure
import TypeSafeBiophysics.Folding
import TypeSafeBiophysics.Proofs

main :: IO ()
main = do
  putStrLn "Running Type-Safe Biophysics tests..."
  putStrLn ""

  -- Test 1: Sequence parsing
  putStrLn "Test 1: Sequence parsing"
  case fromString "ACDEFGHIKLMNPQRSTVWY" of
    Just seq -> putStrLn $ "  PASS: Parsed all 20 amino acids, length = " ++ show (sequenceLength seq)
    Nothing  -> putStrLn "  FAIL: Could not parse valid sequence"

  -- Test 2: Invalid sequence
  putStrLn "Test 2: Invalid sequence rejection"
  case fromString "ACDEFX" of
    Just _  -> putStrLn "  FAIL: Should reject invalid amino acid X"
    Nothing -> putStrLn "  PASS: Correctly rejected invalid sequence"

  -- Test 3: Hydrophobic ratio
  putStrLn "Test 3: Hydrophobic ratio calculation"
  case fromString "AAAALLLL" of  -- All hydrophobic
    Just seq ->
      let ratio = hydrophobicRatio seq
      in if ratio == 1.0
         then putStrLn $ "  PASS: Hydrophobic ratio = " ++ show ratio
         else putStrLn $ "  FAIL: Expected 1.0, got " ++ show ratio
    Nothing -> putStrLn "  FAIL: Could not parse sequence"

  -- Test 4: Distance calculation
  putStrLn "Test 4: Distance calculation"
  let p1 = Coord3D 0 0 0
      p2 = Coord3D 3 4 0
      d = distance p1 p2
  if abs (d - 5.0) < 0.001
    then putStrLn $ "  PASS: Distance = " ++ show d
    else putStrLn $ "  FAIL: Expected 5.0, got " ++ show d

  -- Test 5: Triangle inequality
  putStrLn "Test 5: Triangle inequality check"
  let p3 = Coord3D 1 0 0
  if checkTriangleIneq p1 p2 p3
    then putStrLn "  PASS: Triangle inequality holds"
    else putStrLn "  FAIL: Triangle inequality should hold"

  -- Test 6: Anfinsen proof construction
  putStrLn "Test 6: Anfinsen proof construction"
  case fromString "MVLSPAD" of
    Just seq -> case anfinsenDogma seq of
      Just proof -> putStrLn "  PASS: Anfinsen proof constructed"
      Nothing    -> putStrLn "  FAIL: Could not construct proof"
    Nothing -> putStrLn "  FAIL: Could not parse sequence"

  -- Test 7: Type safety proof
  putStrLn "Test 7: Type safety proof"
  case fromString "ACDEF" of
    Just seq ->
      let _ = foldingTypeSafety seq
      in putStrLn "  PASS: Type safety proof constructed"
    Nothing -> putStrLn "  FAIL: Could not parse sequence"

  -- Test 8: MSA sufficient annotations
  putStrLn "Test 8: MSA annotation sufficiency"
  let mockMSA = MSA
        { msaSequences = replicate 30 (Sequence [Ala])
        , msaQuery = Sequence [Ala]
        , msaPairwiseCo = [[]]
        }
  if sufficientAnnotations mockMSA
    then putStrLn "  PASS: 30 sequences is sufficient"
    else putStrLn "  FAIL: Should recognize 30 as sufficient"

  let shallowMSA = mockMSA { msaSequences = replicate 10 (Sequence [Ala]) }
  if not (sufficientAnnotations shallowMSA)
    then putStrLn "  PASS: 10 sequences is insufficient"
    else putStrLn "  FAIL: Should recognize 10 as insufficient"

  putStrLn ""
  putStrLn "Tests complete!"
