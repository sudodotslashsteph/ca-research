# Lean interval theorem

This source was reconstructed from the complete text of Steph's uploaded `ca-interval-lean4.zip` recorded in the conversation. The original ZIP bytes could not be recovered. The reconstructed file was compiled again on 2 December 2026; see [build-output.txt](build-output.txt).

From this directory, using Lean **4.14.0** (pinned by `lean-toolchain`):

```sh
lean --version
lean Interval.lean
```

No Mathlib is required. `Sensitivity.intervalTheorem` and `Sensitivity.rule54Interval` certify interval reachability and containment of actual damage, on the infinite binary line with one initial flip and baseline sensitivity edges. The reported dependencies are only `propext`, `Classical.choice`, and `Quot.sound`.

The file does not formalize the complete 32/76/10 classification, assert novelty, or establish extensions to arbitrary multiple flips, wider neighborhoods, or narrow rings.
