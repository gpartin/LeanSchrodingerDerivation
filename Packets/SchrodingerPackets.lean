import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.Analysis.Normed.Group.Tannery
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

namespace SchrodingerPackets
noncomputable section
open KleinGordonFormal Filter Topology

variable {ι : Type} (m : ι → ComplexModeSpec)

def exactMode (h : ℝ) (i : ι) := scaledEnvelopeWaveSum h [m i]
def limitMode (i : ι) := schrodingerWaveSum [m i]
def series : ComplexWave := fun t x y z => ∑' i, limitMode m i t x y z

theorem magnitude (f : ComplexModeSpec → ℝ) (u : ComplexModeSpec) (t x y z : ℝ) :
    ‖complexModeWith f u t x y z‖ = ‖u.amplitude‖ := by
  simp only [complexModeWith,complexWaveAt, norm_mul, Complex.norm_exp]
  simp

theorem summableModes (ha : Summable fun i => ‖(m i).amplitude‖) (h t x y z : ℝ) :
    Summable (fun i => exactMode m h i t x y z) ∧ Summable (fun i => limitMode m i t x y z) := by
  constructor <;> apply ha.of_norm_bounded <;> intro i <;>
    simp [exactMode,limitMode,scaledEnvelopeWaveSum,schrodingerWaveSum,complexWavesWith,magnitude]

theorem reconstruct (ha : Summable fun i => ‖(m i).amplitude‖) (t x y z : ℝ) :
    Tendsto (fun h => ∑' i, exactMode m h i t x y z) (𝓝[≠] 0) (𝓝 (series m t x y z)) := by
  apply tendsto_tsum_of_dominated_convergence (f := fun h i => exactMode m h i t x y z)
    (g := fun i => limitMode m i t x y z) ha (fun i => (packet [m i] t x y z).1)
  exact Eventually.of_forall fun h i => by
    simp [exactMode,scaledEnvelopeWaveSum,complexWavesWith,magnitude]

def affine (A : ℂ) (p b u : ℝ) := A * Complex.exp (Complex.I * (p + b * u))

private theorem affineNorm (A : ℂ) (p b u : ℝ) :
    ‖affine A p b u‖ = ‖A‖ := by simp [affine,Complex.norm_exp]

private theorem dSeries (A : ι → ℂ) (p b : ι → ℝ)
    (ha : Summable fun i => ‖A i‖) (hb : Summable fun i => ‖A i‖ * |b i|) (x : ℝ) :
    deriv (fun y => ∑' i, affine (A i) (p i) (b i) y) x =
      ∑' i, affine (A i * (Complex.I * b i)) (p i) (b i) x := by
  apply HasDerivAt.deriv
  refine hasDerivAt_tsum (g := fun i => affine (A i) (p i) (b i))
    (g' := fun i => affine (A i * (Complex.I * b i)) (p i) (b i))
    (y₀ := x) hb (fun i y => affine_cexp_deriv _ _ _ _) ?_ ?_ x
  · intro i y
    simp [affineNorm]
  · exact ha.of_norm_bounded fun i => by simp [affineNorm]

private theorem ddSeries (A : ι → ℂ) (p b : ι → ℝ)
    (ha : Summable fun i => ‖A i‖) (hb : Summable fun i => ‖A i‖ * |b i|)
    (hc : Summable fun i => ‖A i‖ * |b i| * |b i|) (x : ℝ) :
    complexSecond (fun y => ∑' i, affine (A i) (p i) (b i) y) x =
      ∑' i, -((b i : ℂ)^2) * affine (A i) (p i) (b i) x := by
  unfold complexSecond
  rw [funext (dSeries A p b ha hb), dSeries _ p b (by simpa [norm_mul] using hb)
    (by simpa [norm_mul] using hc)]
  apply tsum_congr
  intro i
  unfold affine
  rw [mul_assoc (A i) (Complex.I * _),complex_I_real_factor_square]
  ring

/-- Absolute moment controls on spectral data only. -/
def Moment (b : ι → ℝ) :=
  Summable (fun i => ‖(m i).amplitude‖ * |b i|) ∧
  Summable (fun i => ‖(m i).amplitude‖ * |b i| * |b i|)

private theorem timeSeries (ha : Summable fun i => ‖(m i).amplitude‖)
    (ht : Summable fun i => ‖(m i).amplitude‖ * |schrodingerSymbol (m i).k|)
    (t x y z : ℝ) :
    deriv (fun w => series m w x y z) t =
      ∑' i, -(Complex.I * (schrodingerSymbol (m i).k : ℂ)) * limitMode m i t x y z := by
  let p (i : ι) := (m i).phase + (m i).k.1 * x + (m i).k.2.1 * y + (m i).k.2.2 * z
  let b (i : ι) := -schrodingerSymbol (m i).k
  have eq (i : ι) (w : ℝ) : limitMode m i w x y z = affine (m i).amplitude (p i) (b i) w := by
    simp [limitMode,schrodingerWaveSum,complexWavesWith,complexModeWith,complexWaveAt,
      affine,p,b,sub_eq_add_neg]
  simp only [series,eq]
  rw [dSeries _ _ _ ha (by simpa [b] using ht)]
  apply tsum_congr
  intro i
  simp only [affine,b,Complex.ofReal_neg]
  ring

private theorem secondSeries (ha : Summable fun i => ‖(m i).amplitude‖)
    (p b : ι → ℝ) (mom : Moment m b)
    (f : ι → ℝ → ℂ) (eq : ∀ i w, f i w = affine (m i).amplitude (p i) (b i) w) (w : ℝ) :
    complexSecond (fun u => ∑' i, f i u) w = ∑' i, -((b i : ℂ)^2) * f i w := by
  simp only [eq]
  exact ddSeries _ p b ha mom.1 mom.2 w

private theorem secondSum (t x y z : ℝ) (b : ι → ℝ) (mom : Moment m b) :
    Summable (fun i => -((b i : ℂ)^2) * limitMode m i t x y z) := by
  apply mom.2.of_norm_bounded
  intro i
  simp [limitMode,schrodingerWaveSum,complexWavesWith,magnitude]
  rw [mul_assoc, ← sq, sq_abs, mul_comm]

/-- A classical free solution reconstructed from countably many spectral modes.
The hypotheses control only the initial coefficients and wave vectors. -/
theorem infiniteEquation (ha : Summable fun i => ‖(m i).amplitude‖)
    (ht : Summable fun i => ‖(m i).amplitude‖ * |schrodingerSymbol (m i).k|)
    (hx : Moment m (fun i => (m i).k.1)) (hy : Moment m (fun i => (m i).k.2.1))
    (hz : Moment m (fun i => (m i).k.2.2)) (t x y z : ℝ) :
    Complex.I * deriv (fun w => series m w x y z) t +
      (6 / 19 : ℝ) * complexLaplacian (series m) t x y z = 0 := by
  have dx := secondSeries m ha
    (fun i => (m i).phase + (m i).k.2.1*y + (m i).k.2.2*z - schrodingerSymbol (m i).k*t)
    _ hx (fun i w => limitMode m i t w y z) (by
      intro i w
      simp [limitMode,schrodingerWaveSum,complexWavesWith,complexModeWith,complexWaveAt,affine]
      ring_nf
      simp) x
  have dy := secondSeries m ha
    (fun i => (m i).phase + (m i).k.1*x + (m i).k.2.2*z - schrodingerSymbol (m i).k*t)
    _ hy (fun i w => limitMode m i t x w z) (by
      intro i w
      simp [limitMode,schrodingerWaveSum,complexWavesWith,complexModeWith,complexWaveAt,affine]
      ring_nf
      simp) y
  have dz := secondSeries m ha
    (fun i => (m i).phase + (m i).k.1*x + (m i).k.2.1*y - schrodingerSymbol (m i).k*t)
    _ hz (fun i w => limitMode m i t x y w) (by
      intro i w
      simp [limitMode,schrodingerWaveSum,complexWavesWith,complexModeWith,complexWaveAt,affine]
      ring_nf
      simp) z
  have sx := secondSum m t x y z _ hx
  have sy := secondSum m t x y z _ hy
  have sz := secondSum m t x y z _ hz
  rw [timeSeries m ha ht, complexLaplacian]
  unfold series
  rw [dx,dy,dz,← sx.tsum_add sy,← (sx.add sy).tsum_add sz]
  rw [← eq_neg_iff_add_eq_zero,← tsum_mul_left,← tsum_mul_left,← tsum_neg]
  apply tsum_congr
  intro i
  have hs : schrodingerSymbol (m i).k = 6/19 * waveNormSq (m i).k := by
    unfold schrodingerSymbol modeKineticSq
    rw [← schrodinger_coefficient_native]
    ring
  rw [hs,waveNormSq]
  push_cast
  ring_nf
  simp [Complex.I_sq]
  ring

end
end SchrodingerPackets
