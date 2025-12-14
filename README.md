# Type-Safe Biophysics

**The Protein Folding Problem as Type Inference: Why AlphaFold Works and What It Teaches Us About Machine Learning**

A comprehensive framework connecting protein folding to type theory, providing a principled explanation for AlphaFold's revolutionary success in solving the 50-year protein structure prediction problem.

## Overview

This repository presents a novel theoretical framework demonstrating that **protein folding is fundamentally type-safe**: Anfinsen's thermodynamic hypothesis guarantees that amino acid sequences deterministically map to native structures, analogous to how well-typed programs in dependently typed programming languages have unique normal forms.

### Key Insights

1. **Protein folding is type-safe** — Anfinsen's dogma guarantees sequences uniquely determine structures
2. **AlphaFold learns proof search** — The network learns efficient heuristics for navigating a constraint space defined by thermodynamics
3. **Architecture reflects type structure** — MSAs provide type annotations, triangle attention enforces refinement types
4. **Type safety predicts ML tractability** — The framework extends to other domains

## Repository Structure

```
type-safe-biophysics/
├── tex/                          # LaTeX source files
│   └── TypeSafe_Protein_Folding_Paper.tex
├── pdf/                          # Compiled papers
│   └── TypeSafe_Protein_Folding_Paper.pdf
├── haskell/                      # Haskell implementation
│   ├── src/
│   │   └── TypeSafeBiophysics/   # Core library
│   ├── app/                      # Executable
│   └── test/                     # Test suite
├── docs/                         # GitHub Pages site
│   ├── assets/
│   ├── images/
│   └── modules/
└── chat_export.json              # Original conversation
```

## The Type-Theoretic Framework

### The Fundamental Correspondence

| Protein Folding Domain | Type Theory Domain |
|------------------------|-------------------|
| Amino acid sequence | Type signature |
| Native 3D structure | Canonical term / normal form |
| Folding process | Term normalization / proof search |
| Thermodynamic constraints | Typing rules |
| Energy minimum | Normal form |
| Chaperone proteins | Type checker / proof assistant |
| Multiple sequence alignment | Type annotations / hints |

### Anfinsen's Dogma as Type Safety

```haskell
-- Protein folding as type inference
fold :: (s :: Sequence) -> Maybe (Structure s)
fold s = search (constraints s) (searchSpace s)

-- For type-safe sequences, there's exactly one valid Structure s
```

## Quick Start

### Read the Paper

Download the [PDF paper](pdf/TypeSafe_Protein_Folding_Paper.pdf) for the full theoretical treatment.

### Run the Haskell Code

```bash
cd haskell
stack build
stack exec type-safe-biophysics-exe
```

## Citation

```bibtex
@article{long2025typesafe,
  title={The Protein Folding Problem as Type Inference:
         Why AlphaFold Works and What It Teaches Us About Machine Learning},
  author={Long, Matthew and {The YonedaAI Collaboration}},
  year={2025},
  note={YonedaAI Research Collective}
}
```

## Related Work

- [AlphaFold2](https://www.nature.com/articles/s41586-021-03819-2) - Jumper et al. (2021)
- [Anfinsen's Nobel Lecture](https://www.nobelprize.org/prizes/chemistry/1972/anfinsen/lecture/) - The Thermodynamic Hypothesis
- [Type-Safe Physics](https://github.com/MagnetonIO/type-safe-physics) - Related framework for physics

## Authors

**Matthew Long**
Independent Researcher
YonedaAI Research Collective

## License

This work is licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
