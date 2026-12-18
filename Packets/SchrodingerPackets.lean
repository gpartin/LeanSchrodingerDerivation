import LeanLorentz.PacketPhase
import SchrodingerFormal.Core.Schrodinger002DiracMassShellHandoff
import KleinGordonFormal.Core.KleinGordon009SchrodingerOperator
import LeanDirac.GlobalSpectrum

open LeanDirac SchrodingerFormal

namespace SchrodingerPackets

/-- Nonnegative spectral momentum magnitude. It is generally different from |k|. -/
noncomputable def spectralMomentum (k : LatticeMomentum) := Real.sqrt (c19TransportSymbol k)

/-- Discharge the c40 mass-shell input on the positive native free branch. -/
theorem freeShell (k : LatticeMomentum) :
    c40DiracMassShell c40Chi0 (freeFermionExactC19PositiveEnergy 19 k) (spectralMomentum k) := by
  unfold c40DiracMassShell spectralMomentum
  rw [free_fermion_exact_c19_positive_energy_square,
      free_fermion_exact_c19_energy_sq_eq, Real.sq_sqrt (c19_transport_symbol_nonnegative k),
      c40_vacuum_rest_mass]

/-- Apply the original consumer theorem to that shell, at the vacuum mass. -/
theorem handoff (k : LatticeMomentum) :
    freeFermionExactC19PositiveEnergy 19 k ^ 2 =
      c40OnsiteMassSquared c40Chi0 + spectralMomentum k ^ 2 :=
  c40_dirac_handoff_rewrites_mass_term _ _ _ (freeShell k)

open KleinGordonFormal Filter
open scoped Topology

/-- The scaled finite envelope converges pointwise. Its limiting sum solves the
three-dimensional free equation with the native coefficient. -/
theorem packet (ms : List ComplexModeSpec) (t x y z : ℝ) :
    Tendsto (fun h => scaledEnvelopeWaveSum h ms t x y z) (𝓝[≠] 0)
      (𝓝 (schrodingerWaveSum ms t x y z)) ∧
    Complex.I * deriv (fun a => schrodingerWaveSum ms a x y z) t +
      (6 / 19 : ℝ) * complexLaplacian (schrodingerWaveSum ms) t x y z = 0 :=
  ⟨scaled_envelope_wave_sum_limit ms t x y z,
   finite_schrodinger_waves_solve_native_equation ms t x y z⟩

open LeanLorentz in
/-- Bound phase accumulation for the same amplitudes and spatial phases.
B caps kinetic square and T caps the magnitude of time. -/
theorem bandBound {ι : Type} [Fintype ι] (a : ι → ℂ) (φ : ι → ℝ)
    (k : ι → WaveVector) (h t T B : ℝ) (hh : h ≠ 0) (ht : |t| ≤ T)
    (band : ∀ i, modeKineticSq (k i) ≤ B) :
    ‖phasePacket a φ (fun i => scaledEnvelopeFrequency h (k i)) t -
      phasePacket a φ (fun i => schrodingerSymbol (k i)) t‖ ≤
      T * ((∑ i, ‖a i‖) * (h ^ 2 * B ^ 2 / (8 * KleinGordonFormal.chi0 ^ 3))) := by
  refine (phase_packet_error a φ _ _ t).trans ?_
  rw [Finset.sum_mul]
  refine mul_le_mul ht (Finset.sum_le_sum fun i _ => ?_) (by positivity) (le_trans (abs_nonneg _) ht)
  refine mul_le_mul_of_nonneg_left ((scaled_envelope_error h (k i) hh).trans ?_) (norm_nonneg _)
  have hpos := KleinGordonFormal.chi0_pos
  exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (mode_kinetic_nonnegative (k i)) (band i) 2) (sq_nonneg h)) (by positivity)

end SchrodingerPackets
