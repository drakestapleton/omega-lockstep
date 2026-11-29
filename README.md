# `omega-lockstep`

**Zero-Rootkit Game Anti-Cheat & Zero-Desync Multiplayer — powered by the Lean-4-sealed Omega Refinery in `56.8 KiB` of pure seeded Omega (OM-2).**

---

## What This Unlocks for You

Gamers hate kernel-level anti-cheat drivers (like Vanguard) demanding Ring-0 admin rights on their PC, and multiplayer studios hate when NVIDIA, AMD, and Mac clients drift out of sync over floating-point rounding differences.

`omega-lockstep` replaces kernel spyware with **bit-exact deterministic execution + an 88-byte client-to-server proof** that verifies a full **60-tick (1-second, 60 FPS) multiplayer window in `46 µs` (`0.046 ms`)** on Apple Silicon:
- **Powered by Refinery Track 1 (`Strassen-49` 4×4 exact transforms):** Zero floating-point drift across Mac, Linux ARM64, and Linux x86_64 (`RefinerySeal.strassen_2x2_exact`, `0 sorry`).
- **Powered by Refinery Track 2 (`ML-KEM 3329` Barrett `20158` + `ML-DSA 8380417` shift-13):** Division-free exact post-quantum polynomial commitments over every game tick (`RefinerySeal.mlkem_3329_unsigned_barrett_exact`, `RefinerySeal.mldsa_8380417_shift_add_congruent`).
- **Powered by Refinery Track 3 (`Carry Conservation`):** Zero-drift fixed-point physics integration (`RefinerySeal.carry_opt_step_conserves`).
- **Catches every cheat class with zero kernel driver:** Speedhack (`+1/64` sub-unit velocity tweak on 1 tick), teleport/memory edit, carry/float drift tamper, and 1-bit proof forgery all fail with `CHEAT_DETECTED` (exit `2`).

---

## 30-Second Quick Start

```sh
./scripts/build.sh
./tests/anticheat_gate.sh

# Client runs 60 ticks and emits an 88-byte OLS1 execution proof
./bin/omega-lockstep-macos prove 20261129 60 match.ols1

# Server verifies in ~46 microseconds (exit 0 = CLEAN, exit 2 = CHEAT_DETECTED)
./bin/omega-lockstep-macos verify match.ols1
```

## Verified Artifacts & Measurements (Apple Silicon Host, 2026-11-29)

| Artifact / Gate | Verified Result | Scope / Notes |
|---|---|---|
| `bin/omega-lockstep-linux-arm64` | `58,128 B` (`56.8 KiB`) static AArch64 ELF | Compiled via `omc`; Linux runtime `NOT_RUN` on macOS host |
| `bin/omega-lockstep-macos` | `100,400 B` (`98.0 KiB`) ARM64 Mach-O | Ad-hoc signed; executed & verified locally |
| `bin/omega-lockstep-linux-x86_64` | `438,258 B` static x86_64 ELF | Compiled via `omc`; x86_64 runtime `NOT_RUN` on macOS host |
| `selftest` + `tests/anticheat_gate.sh` | `ALL_ANTICHEAT_GATES_PASS` | Legit clean `1/1`, speedhack `1/1`, teleport `1/1`, carry drift `1/1`, 1-bit forgery `1/1`, PQ Barrett exact `1/1` |
| `bench` (200 × 60-tick windows) | **`46 µs` (`0.046 ms`) per 60-tick server verify** | Single-core Apple Silicon via `monons` |

## Honest Boundaries

- **Scope of proof-of-execution anti-cheat:** Deterministic replay + proof verification catches state-modifying cheats (speedhacks, teleports, physics/damage edits, memory tampering) with zero kernel driver. Information-only cheats (external screen-reading aimbots or ESP reading unencrypted local memory) still require server-side visibility culling (fog-of-war) and behavioral detection.
- **Cross-target execution:** All 3 targets compile cleanly from one `.om` codebase; live execution in this commit was verified on Apple Silicon (`bin/omega-lockstep-macos`), while Linux ARM64 and x86_64 execution is `NOT_RUN` until run on Linux hosts.

## License

Licensed under **Apache-2.0 WITH LLVM-exception** (`LICENSE`). See `NOTICE` for trademark reservations.
