import SchrodingerPackets

#check SchrodingerPackets.freeShell
#print axioms SchrodingerPackets.freeShell
#check SchrodingerPackets.handoff
#print axioms SchrodingerPackets.handoff
#check SchrodingerPackets.packet
#print axioms SchrodingerPackets.packet
#check SchrodingerPackets.bandBound
#print axioms SchrodingerPackets.bandBound

#check SchrodingerPackets.summableModes
#print axioms SchrodingerPackets.summableModes
#check SchrodingerPackets.reconstruct
#print axioms SchrodingerPackets.reconstruct
#check SchrodingerPackets.infiniteEquation
#print axioms SchrodingerPackets.infiniteEquation

-- Audit every declaration in the downstream module, including unused helpers.
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let idx := env.header.moduleNames.idxOf `SchrodingerPackets
  if idx >= env.header.moduleNames.size then throwError "Missing packet module"
  let names := env.header.moduleData[idx]!.constNames
  if names.isEmpty then throwError "Empty packet module"
  for name in names do
    let some info := env.find? name | throwError "Missing declaration {name}"
    if let .axiomInfo _ := info then throwError "Declared axiom {name}"
    for ax in ← Lean.collectAxioms name do
      unless [``propext, ``Classical.choice, ``Quot.sound].contains ax do
        throwError "Forbidden dependency {ax} in {name}"
  logInfo m!"SchrodingerPackets audited {names.size} declarations"
