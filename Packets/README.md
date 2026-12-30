# Free spectral handoff and spectral envelopes

[SchrodingerPackets.lean](SchrodingerPackets.lean) applies existing results to the following questions.

- **SCH-DIRAC**. `freeShell` takes the positive energy from [Dirac's exact C19 spectrum](https://github.com/gpartin/LeanDiracDerivation/blob/6e7df577034c353db8ec51e49c96cfb455f3147c/LeanDirac/GlobalSpectrum.lean). The scalar momentum is the nonnegative square root of the transport symbol. `handoff` supplies this result to the original Stage 2 theorem at mass 19. It does not identify that momentum with raw wave number or derive a varying mass.
- **SCH-PACKET**. `packet` uses [Klein–Gordon's finite mode proof](https://github.com/gpartin/LeanKleinGordonDerivation/blob/4b998de2fce96002494dd4073f126c47b00be816/KleinGordonFormal/Core/KleinGordon009SchrodingerOperator.lean). At each spacetime point the scaled finite envelope approaches a sum satisfying the three-dimensional free Schrödinger equation with coefficient 6/19. General initial data remain open.
- **SCH-ERROR**. `bandBound` combines the [scaled frequency remainder](https://github.com/gpartin/LeanKleinGordonDerivation/blob/4b998de2fce96002494dd4073f126c47b00be816/KleinGordonFormal/Core/KleinGordon008SchrodingerLimit.lean) with [Lorentz's phase packet inequality](https://github.com/gpartin/LeanLorentzInvariance/blob/a2e49997be331b41ea31d08fc477d0e92ce9084f/LeanLorentz/PacketPhase.lean). For the same finite amplitudes and phases, |t| ≤ T, kinetic square ≤ B and nonzero scale h, the error is at most T × sum(|a|) × h² × B² / (8 × 19³). This is a linear envelope estimate.

The original c40 stages remain independent. The handoff and the Klein–Gordon envelope are separate results with their own momentum and scaling conventions.

## Infinite spectral series

`summableModes` and `reconstruct` use Mathlib's dominated convergence theorem for series and the single-mode specialization of `packet`. Absolute summability of the complex amplitudes suffices for pointwise convergence of the scaled rest envelope to a position-space series at every fixed spacetime point. The theorem checks summability on both sides.

`infiniteEquation` proves that the limiting series solves the classical free Schrödinger equation with coefficient 6/19. In addition to absolute summability it requires summable amplitudes weighted by absolute frequency and by the first and second absolute moments of each momentum component. These conditions on the input justify differentiating the series with Mathlib's `hasDerivAt_tsum`. This covers infinite spectra in that class. There is no claim that every square-integrable initial state admits this expansion or these derivatives.

## Verification

The root verification command runs this package after the existing checks. To check the packet library alone from this directory with Lean 4.37.0, run

```sh
lake build SchrodingerPackets
lake env lean Audit.lean
```

The parent path is local to this checkout. External dependencies are pinned in [lake-manifest.json](lake-manifest.json). The package shares the parent's package download directory. Existing workspace overrides can point to matching local dependency checkouts. Keep them outside Git. [Audit.lean](Audit.lean) checks the declared results and the axiom dependencies of every compiled declaration in the new module. The only permitted foundations are propext, Classical.choice and Quot.sound.
