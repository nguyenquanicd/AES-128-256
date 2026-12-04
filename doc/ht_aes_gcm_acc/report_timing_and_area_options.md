# AES-GCM accelerator: options that resolve timing and configurations that reduce area

Date: 2026-12-04. Scope: `rtl/ht_aes_gcm_acc` and `rtl/ht_aes128_256`, specification
`VLSIT_AES_GCM_ACCELERATOR_HDS.md` (DEC-040 to DEC-048, sections 8, 13.1 to 13.4, 15.2, 15.3, 20).
Supporting detail: `timing_area_analysis_800MHz.md` (path families, area tables), `dma_out_partial_entry_cdc_analysis.md`
(DEC-047), `verification/ht_aes_gcm_acc/README.md`, `bug_ledger.md`, `fault_results.md`.

## 1. Result in five lines

1. The Design Compiler run of the 220 MHz design (GF22FDX, SSG 0.72 V, -40 C, 143 745 um2) shows eight path
   families that block 800 MHz. Every one has an option or a code change; none was a false path.
2. With the CFG-800 options every logic path **inside the AES batch core** is estimated at 26 two-input levels or
   less (budget at 800 MHz: about 30 mapped cells, 900 ps of logic). **Scope correction of 2026-12-04:** on the whole
   accelerator the same flow gives 31 to 35 levels in the AES core and 40 to 66 in the control logic; the follow-up
   study for fewer than 20 levels is `report_logic_depth_below_20.md`. This is a Yosys depth estimate, **not a timing
   result**.
3. The 50 % area goal is met by the one-lane iterative profiles: CFG-800 is estimated at 39 500 um2 (27 % of
   143 745), CFG-800-LITE (no context slot, FIFO depth 8) 30 500 um2 (21 %), CFG-800-MIN (LITE with encrypt only) 29 700
   um2 (21 %). The four-lane iterative profile (81 200 um2, 56 %) and the unrolled pipeline CFG-800-PERF (83 400 um2,
   58 %) need the reductions to get under 50 % (58 000 um2, 40 %, and 63 200 um2, 44 %).
4. All options are bit-identical to the 220 MHz behaviour. They were verified by simulation: 12 build families, 0
   assertion failures, line coverage 95.9 %, branch 89.8 %, toggle 78.7 % (goal 70 %).
5. **Open (not closable here): Design Compiler sign-off of the changed RTL (TBD-009).** Every area and depth figure
   in this report is a Yosys generic estimate calibrated to the DC areas of the same reports (plus or minus 5 000 um2 on
   a total). **Correction of 2026-12-04:** the first version of this report counted every cell and flop twice; the area
   tables below are the corrected ones (DEC-049).

## 2. Timing: what blocked 800 MHz and what resolves it

Budget at 800 MHz: 1250 ps - 200 ps uncertainty - about 95 ps clock-to-Q - about 45 ps setup = about 900 ps of
logic, roughly 30 mapped cells. Arrival times below are from the 220 MHz run (it stops optimising at slack 0, so they
are not minimal depths).

| # | Path family (220 MHz run) | Arrival ps / cells | Root cause | Resolving option or change | Estimated depth after |
|---|---|---:|---|---|---:|
| 1 | `reg_key` to `reg_round_keys` | 4327 / 158 | whole key schedule in one clock, 10 or 14 chained S-box levels | `PARA_AES_KEY_EXP_ITER` = 1 (DEC-045) | 26 |
| 2 | unpacker `reg_rem`, Gray synchronisers to `reg_dma_cond`, `reg_thr` | 3908 / 85 | the DMA condition divides by the entry size | divider-free threshold (DEC-046, ASM-013: bytes per beat a power of two) | below 30 |
| 3, 4 | `reg_decipher` to pipe stage data and feedback | 3173 / 2691 (49 / 43) | one round per stage, two table S-boxes, both mixers selected by the direction | `PARA_AES_SBOX_IMPL` = 1, `PARA_AES_RND_SPLIT` = 1, one mixer for both directions, `PARA_AES_DIR_MODE` (DEC-042, 043, 044) | 22 and 13 |
| 5, 6 | packer block fill to `u_axi_win` and `o_aes_axi_wready` | 2656 / 30 | `o_beat_ready` is a long function of fill, entry counter and FIFO flag | registered room-for-a-beat flag (DEC-046) | below 30 |
| 7 | remaining-length counters to the status bundle | 2550 | 32-bit subtract and compare chains | registered zero flags (DEC-046) | below 30 |
| 8 | CSR, clock-gate enables | below 2500 | long but not critical at 800 MHz | none | not critical |

Option effects measured or estimated per parameter (all default to the 220 MHz behaviour; every legal combination
gives bit-identical results):

| Parameter | Value | Resolves | Price |
|---|---|---|---|
| `PARA_AES_KEY_EXP_ITER` | 1 (800 MHz); 2 or more doubles the depth (about 48) and does not reach 800 MHz | path 1 | batch input closed for about L / n + 2 clocks after a key change |
| `PARA_AES_SBOX_IMPL` | 1 composite field GF((2^4)^2), shared inversion for both directions | S-box area (about 4 times smaller) and path 3, 4 with the split | deeper S-box (about 22 levels per round half) |
| `PARA_AES_RND_SPLIT` | 1 substitution half, then mixing and key half | path 3, 4 | latency 2L + 1 instead of L |
| `PARA_AES_ARCH` | 1 one round of hardware reused for all rounds | area (about 1/4 to 1/7 of the unrolled lane) | one block per lane every 2L + 1 clocks (21 for AES-128, 29 for AES-256) |
| `PARA_AES_DIR_MODE` | 1 encrypt only (2 decrypt only, not with GCM) | direction multiplexers and the inverse datapath | ECB and CBC decryption rejected with `CFG_ERR` |
| `PARA_GHASH_ARCH` / `PARA_GHASH_DIGIT_W` | 0 with digit 8 (1 lane) or 32 (4 lanes) | GHASH area and depth 12 | rate D / 128 block per clock; keeps up with an iterative AES |
| `PARA_GHASH_MUL_IMPL` | 1 Karatsuba and closed-form reduction | multiplier area minus 54 % (30.3 k against 66.4 k GE) | depth 23 against 21 |
| `PARA_GHASH_PIPE` | 1 feed-forward pipeline | accumulator loop for 2 to 4 lanes | one more GHASH clock, N x 128 more flops |

Not intended for 800 MHz: GHASH ARCH 2 with four multipliers (depth 35 to 37), key expansion with 2 or more steps
per clock (depth 48 or more), the iterative lane without the split round (depth 41). The deepest path of the
iterative cores (35 to 36) is the 32-bit CTR counter written as `+`; the area-mapped netlist is a ripple chain and a
timing-driven DC run maps it to a fast adder (ASM-014).

## 3. Area: configurations that reduce resources

Baseline (DC, 220 MHz design): 143 745 um2 (combinational 116 834, sequential 26 762, 18 692 flops). AES core 73 %, GHASH
9.6 %, the rest (context slots, sequencer, crossings and FIFOs, CSR, bus) about 25 000 um2. Goal: at most 71 900 um2.

Method: the whole accelerator is elaborated with Yosys (yosys-slang), the cells are counted per group (AES core, GHASH,
rest) and calibrated to the three DC areas (0.191, 0.200 and 0.069 um2 per gate equivalent, 1.43 um2 per flop); the model
has 18 933 flops against 18 692 in the report. The factor of the rest group is derived by difference (plus or minus 5 000 um2
on a total). Details: specification section 13.3 and `timing_area_analysis_800MHz.md` section 5.

| Profile | AES core | GHASH | Rest | Total um2 | Share | AES rate at 800 MHz |
|---|---:|---:|---:|---:|---:|---|
| 220 MHz design (DC) | 104 900 | 13 800 | 25 000 | 143 700 | 100 % | 1 block per clock at 220 MHz = 28 Gb/s |
| **CFG-800** (iterative, composite, split, 1 step, 1 lane, GHASH ARCH 0 digit 8) | 11 800 | 2 700 | 25 000 | **39 500** | **27 %** | 4.9 Gb/s AES-128, 3.5 AES-256 |
| CFG-800 with GHASH ARCH 1 Karatsuba | 11 800 | 6 400 | 25 000 | 43 200 | 30 % | same |
| **CFG-800-LITE** (no context slot, FIFO depth 8) | 11 800 | 2 700 | 16 000 | **30 500** | **21 %** | same |
| **CFG-800-MIN** (LITE with encrypt only) | 11 000 | 2 700 | 16 000 | **29 700** | **21 %** | same |
| CFG-800, 4 lanes, GHASH ARCH 0 digit 32 | 26 000 | 6 100 | 49 100 | 81 200 | 56 % | 19.5 Gb/s AES-128, 14.1 AES-256 |
| CFG-800, 4 lanes, no slot, FIFO depth 8, encrypt only (APB) | 22 600 | 6 100 | 29 200 | 58 000 | 40 % | same |
| **CFG-800-PERF** (unrolled, composite, split, 1 step, GHASH ARCH 1 Karatsuba) | 51 900 | 6 400 | 25 000 | 83 400 | 58 % | 1 block per clock = 102 Gb/s |
| CFG-800-PERF, no slot, FIFO depth 8, encrypt only (APB) | 40 800 | 6 400 | 16 000 | 63 200 | 44 % | same |

The three profiles that reduce resources:

| Profile | Parameters on top of CFG-800 | Keeps | Loses |
|---|---|---|---|
| CFG-800 | none (1 lane, GHASH ARCH 0 digit 8 or ARCH 1 Karatsuba, 2 context slots, FIFO depth 16) | everything | AES rate (21 or 29 clocks per block) |
| CFG-800-LITE | `PARA_GCM_CTX_NUM` = 0, `PARA_FIFO_DEPTH` = 8, `PARA_GCM_REL_POLICY` = 0 | GCM (AES-128, AES-256, encryption and decryption), CTR, ECB, CBC, CFB, OFB | suspend, resume and context export; FIFO capacity 8 blocks per direction |
| CFG-800-MIN | LITE with `PARA_AES_DIR_MODE` = 1 | GCM encryption and decryption and CTR, AES-128 and AES-256 (they use the forward cipher) | also ECB and CBC decryption (`CFG_ERR`) |

Effect of each reduction, one at a time from CFG-800 (39 500 um2): no context slot -5 300 um2; FIFO depth 16 to 8
-3 700 um2; encrypt only -800 um2 (iterative lane; -11 000 um2 in the unrolled lane). AXI to APB, policy C instead of A,
synchronous clocks, no round split and GHASH digit 4 each move the total by less than 0.5 %, so they are not area options;
digit 4 also makes GHASH (32 clocks per block) slower than an iterative AES lane. No parameter removes the ECB, CBC, CFB and
OFB logic of the AES core.

Reading: the 50 % goal is met by the one-lane iterative profiles. With four lanes every FIFO entry is four blocks wide
and the rest group grows to 29 000 to 49 000 um2, so the profile needs the reductions (40 %, against 56 %). The unrolled
pipeline holds 9 970 flops for 28 stages and needs them too (44 %, against 58 %). Even four iterative lanes (19.5 Gb/s)
stay below the 28 Gb/s of the 220 MHz single unrolled lane; a product that needs that rate keeps CFG-800-PERF.

The largest block left in the small profiles is the rest group, about 16 000 um2 (CSR about 1 500 flops, the two bundle
crossings about 1 900, the two FIFOs about 2 350, the sequencer about 1 060). Reducing it further needs RTL changes
(for example narrower bundles or fewer CSR copies) that are not part of this work.

## 4. Which configuration for which product

| Product need | Profile | Why |
|---|---|---|
| GCM and CTR with AES-128 and AES-256, encryption and decryption, smallest area | CFG-800-MIN | 29 700 um2, 21 % of the 220 MHz design; 4.9 and 3.5 Gb/s at 800 MHz |
| The same plus ECB or CBC decryption | CFG-800-LITE | 30 500 um2, 21 % |
| Same, with suspend and resume of messages or a DMA burst of more than 8 blocks | CFG-800 | 39 500 um2, 27 %; 2 context slots, FIFO depth 16 |
| Link of 10 Mb/s class, packets of 16 to 280 bytes (ASM-002) | CFG-800-MIN or CFG-800-LITE | 4.9 Gb/s is far above the need (the 100 us goal of PERF-005 was not re-measured) |
| Secure-boot image of 8 MiB in 100 ms, two passes (PERF-006) | CFG-800 with 4 lanes and the reductions, or CFG-800-PERF | 19.5 Gb/s covers the 6.4 Gb/s read rate; unrolled only above that |
| Full rate at 800 MHz (102 Gb/s) | CFG-800-PERF | 83 400 um2, 58 % (63 200 um2, 44 % with the reductions) |

## 5. Verification of the options (2026-12-04, testbench with all checks, final RTL)

All runs `+TEST=ALL +SEED=1` unless noted; each has 0 assertion failures and no assertion left unexercised.

| Build (CFG-800 options unless noted) | Pass / fail / skip |
|---|---|
| Default (4 lanes, asynchronous, table S-box), probe-bound | 49 / 0 / 5 |
| CFG-800 asynchronous, probe-bound | 49 / 0 / 5 |
| Synchronous clocks, PIPE 1, Karatsuba, probe-bound | 49 / 0 / 5 |
| CFG-800 toggle build | 49 / 0 / 5 |
| CFG-MIN with the options | 32 / 0 / 22 |
| CFG-LINK with the options | 33 / 0 / 21 |
| EXPORT (context export) | 50 / 0 / 4 |
| LEGACY (no GCM) | 10 / 0 / 44 |
| AXI 128-bit, one lane | 46 / 0 / 8 |
| Metastability model, seeds 1, 2, 3 | 49 / 0 / 5 each; `vlsit_sim_evidence.py cdc` passes |
| **CFG-800-LITE** (APB, no context slot, FIFO depth 8, GHASH digit 8, both directions), seeds 1, 2, 3 | 32 / 0 / 22 each |
| **CFG-800-MIN** (LITE with `PARA_AES_DIR_MODE` = 1), seeds 1, 2, 3 | 32 / 0 / 22 each |
| CFG-800-PERF (unrolled, composite, split, 1 step, Karatsuba), seed 1 | 49 / 0 / 5 |

AES-core regression (TEST-038, TEST-039): composite S-box 0 mismatches over 256 inputs, and the matrix of unrolled and
iterative lanes, table and composite S-box, split on and off, key expansion 0 to 13 steps, 1 and 4 lanes, encrypt-only
and decrypt-only builds, all 0 failures.

Coverage (Verilator 5.053, per instance merge): line 95.9 % (748 / 780), branch 89.8 % (1113 / 1240), toggle 78.7 %
(62 865 / 79 868). Lowest modules: `m_aesgcm_ctx` and `m_aesgcm_dma_ch` 86 % line. Toggle includes the generated CSR
(40 %, many write-only configuration bits).

### 5.1 Defects found while verifying the options

| ID | Finding | Resolution |
|---|---|---|
| BUG-001 | with `PARA_AES_DIR_MODE` = 1 an ECB or CBC decrypt was not rejected with `CFG_ERR` | direction check added in `m_aesgcm_bus_ctl` |
| BUG-002 | DMA output request rose before the beats existed when an early output entry (idle flush, DEC-026) held fewer blocks than lanes; showed with synchronous clocks and the iterative lane | DEC-047: block-count FIFO (CDC-008), analysis in `dma_out_partial_entry_cdc_analysis.md` |
| BUG-003 | rule-check errors (P21, CMT-05) and lint MODMISSING of the new AES sub-modules | fixed, rule check PASS, lint 0 errors |
| EST-001 | the Yosys area tables of this report (first version) and of the specification counted every cell and flop twice | redone on the whole accelerator and calibrated to the DC run (DEC-049); CFG-800-PERF 66 % to 58 %, four lanes 42 % to 56 % |
| TB-001 to TB-004 | four testbench gaps (key_new, CORE key store reset, partial-entry census, tail latency) found by the fault campaign | checks TC01-C9, TC13-C7, TC10-C7, TC15-C4, each with a mutant that fails it |

Scope of TB-004 (fault 27, 64 idle core clocks before the length block): detected on the unrolled lane. On the
iterative lane it adds 0.5 to 0.8 us to a 2 to 4 us message and stays inside the PERF-001 budget, so it is not
detected there; accepted by the designer (DEC-048).

## 6. Open items

| ID | Item | Owner |
|---|---|---|
| TBD-009 / SIGNOFF-001 | Design Compiler run on CFG-800 and CFG-800-PERF at 800 MHz (same library, corner, constraints): WNS, area, longest paths. Every figure in this report is a Yosys estimate | Integrator |
| TBD-001 | Library, corner and SDC values for the frequency, area and power goals | Integrator |
| TBD-004 | SDC form of the synchronous clock mode for the real ratio | Integrator |
| ASM-013, ASM-014 | bytes per beat a power of two; the CTR increment is left to the synthesis adder | Designer |
| Not measured | formal equivalence of the composite S-box netlist; formal proof of the block-count FIFO count; commercial code-coverage run | Designer |

Nothing has been committed or pushed.
