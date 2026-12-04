# AES-GCM accelerator: consolidated report on timing, area, defects and options

Date: 2026-12-04. Specification `VLSIT_AES_GCM_ACCELERATOR_HDS.md`, version 0.1 Draft (unchanged). RTL: `rtl/ht_aes_gcm_acc`
and `rtl/ht_aes128_256`. This is the single entry point; it brings together the timing analysis, the resource
profiles, the defect record and the proposals. Nothing in it has been committed or pushed.

How to read the evidence: **Measured** = result of a run in this repository (simulation, Yosys on the RTL or on a
prototype). **Estimate** = derived from measurements by a stated rule. **Proposal** = not in the RTL. Every area and
depth figure is a Yosys generic estimate, not a Design Compiler result (TBD-009).

## 1. Status in one table

| Goal | Status | Basis |
|---|---|---|
| 800 MHz from the 220 MHz design | Options implemented and verified by simulation; timing closure **not shown** (needs Design Compiler) | Estimate; section 4 |
| At most 50 % of the 143 745 um2 | **Met** by the one-lane iterative profiles: CFG-800 27 %, LITE 21 %, MIN 21 %; four lanes and unrolled need the reductions (40 %, 44 %) | Estimate; section 3 |
| All defects fixed, coverage at least 70 % | **Done**: ledger closed (section 6), line 95.9 %, branch 89.8 %, toggle 78.7 % | Measured |
| Logic depth below 20 | **Specified in the spec** (DEC-050 to DEC-052, REQ-PERF-004, HDS 13.5; profiles CFG-800-MIN-D20, CFG-800-LITE-D20, CFG-800-D20); **RTL pending**. Today: AES core 31 to 35, control 40 to 66 | Measured on prototypes and estimate; section 5 |
| Design Compiler sign-off | **Open** (TBD-009, SIGNOFF-001), the designer's run | Not run |

## 2. Baseline: the Design Compiler run of the 220 MHz design

GF22FDX 7.5T, SSG 0.72 V, -40 C, three asynchronous clocks of 4545 ps (220 MHz), uncertainty 200 ps, WNS 0.00 (the run
stops optimising at slack 0, so its depths are not minimal). Instance: one AES lane, GCM, GHASH ARCH 1 digit 16, two
context slots, FIFO depth 16, AXI 32 bit.

| Block | Area um2 | Share |
|---|---:|---:|
| AES core (14 unrolled rounds with both directions and table S-boxes 78 929; key expansion in one cloud 20 903; registers about 5 000) | 104 872 | 73.0 % |
| GHASH (ARCH 1, one 128 x 128 multiplier) | 13 844 | 9.6 % |
| Rest (context slots 4 889, sequencer 3 352, crossings and FIFOs 12 518, CSR 3 185, bus 823) | about 25 000 | 17 % |
| **Total** (combinational 116 834, sequential 26 762, 18 692 flops) | **143 745** | 100 % |

Goal: at most 71 900 um2. Budget at 800 MHz: 1250 - 200 (uncertainty) - 95 (clock to Q) - 45 (setup) = about 900 ps of
logic, roughly 30 mapped cells.

## 3. Timing options, area options and what each costs

### 3.1 Path families that blocked 800 MHz and their resolution (all implemented)

| # | Path family (arrival ps / cells) | Cause | Resolution | Depth after (AES block level) |
|---|---|---|---|---:|
| 1 | `reg_key` to `reg_round_keys` (4327 / 158) | whole key schedule in one clock | `PARA_AES_KEY_EXP_ITER` = 1 (DEC-045) | 26 |
| 2 | unpacker and DMA condition (3908 / 85) | division by the entry size | divider-free threshold (DEC-046, ASM-013) | below 30 |
| 3, 4 | `reg_decipher` to pipe stage data (3173 / 2691) | one round per stage, two table S-boxes, two mixers | composite S-box, round split, one mixer, direction option (DEC-042 to 044) | 22 and 13 |
| 5, 6 | packer fill to AXI window and `wready` (2656 / 30) | long `o_beat_ready` | registered room flag (DEC-046) | below 30 |
| 7 | length counters to status (2550) | 32-bit subtract and compare | registered zero flags (DEC-046) | below 30 |
| 8 | CSR and clock-gate enables | not critical | none | not critical |

### 3.2 Option catalogue (every default keeps the 220 MHz behaviour; every legal combination is bit-identical)

| Option | Value | Timing effect | Area effect | Price |
|---|---|---|---|---|
| `PARA_AES_ARCH` | 1 iterative lane | one round of logic reused | AES core to 1/4 to 1/7 | block every 2L + 1 clocks (21 AES-128, 29 AES-256) |
| `PARA_AES_SBOX_IMPL` | 1 composite field | S-box 16 (forward) or 19 (shared) levels against 11 to 14 for the table | S-box about 4 to 6 times smaller | deeper S-box, needs the split |
| `PARA_AES_RND_SPLIT` | 1 two halves per round | halves of 24 and 13 levels (both directions), 18 and 5 (encrypt only) | none | latency 2L + 1 |
| `PARA_AES_KEY_EXP_ITER` | 1 | key step 20 levels; 2 steps or more about 48 | key expansion cloud removed | batch input closed about L + 2 clocks after a key change |
| `PARA_AES_DIR_MODE` | 1 encrypt only | halves 18 and 5 | -800 um2 iterative, -11 000 um2 unrolled | ECB and CBC decrypt give `CFG_ERR`; GCM and CTR unaffected |
| `PARA_GHASH_ARCH`, `PARA_GHASH_DIGIT_W` | ARCH 0 digit 8 (1 lane) or 32 (4 lanes) | multiplier 12 levels | GHASH 2 700 um2 against 13 800 | D / 128 block per clock; keeps up with an iterative AES |
| `PARA_GHASH_MUL_IMPL` | 1 Karatsuba | 23 levels against 21 | multiplier -54 % | none |
| `PARA_GHASH_PIPE` | 1 | accumulator loop for 2 to 4 lanes | N x 128 flops | one more clock |
| `PARA_GCM_CTX_NUM` | 0 no slot | none | -5 300 um2 | no suspend, resume or export |
| `PARA_FIFO_DEPTH` | 8 | none | -3 700 um2 | 8-block DMA burst limit |
| `PARA_GCM_REL_POLICY` | 0 | none | under 0.5 % | policy A fixed |

Not for 800 MHz: GHASH ARCH 2 with four multipliers (35 to 37 levels), key expansion with 2 steps or more, the iterative
lane without the split (41 levels). AXI to APB, synchronous clocks, no split and GHASH digit 4 move the area by under
0.5 %; digit 4 also makes GHASH (32 clocks per block) slower than an iterative AES lane.

### 3.3 Profiles and area (Yosys, calibrated to the DC run; plus or minus 5 000 um2 on a total)

Method (DEC-049): yosys-slang on the whole accelerator, last `stat` block only, three groups calibrated to the DC areas
(0.191, 0.200, 0.069 um2 per gate equivalent, 1.43 um2 per flop), rest group by difference.

| Profile | Parameters | AES | GHASH | Rest | Total um2 | Share | AES rate at 800 MHz |
|---|---|---:|---:|---:|---:|---:|---|
| 220 MHz design (DC) | | 104 900 | 13 800 | 25 000 | 143 700 | 100 % | 28 Gb/s at 220 MHz |
| **CFG-800** | iterative, composite, split, 1 step, GHASH ARCH 0 digit 8, 2 slots, FIFO 16 | 11 800 | 2 700 | 25 000 | **39 500** | **27 %** | 4.9 Gb/s AES-128, 3.5 AES-256 |
| CFG-800 with GHASH Karatsuba ARCH 1 | | 11 800 | 6 400 | 25 000 | 43 200 | 30 % | same |
| **CFG-800-LITE** | CFG-800 with no slot, FIFO 8, policy 0 | 11 800 | 2 700 | 16 000 | **30 500** | **21 %** | same |
| **CFG-800-MIN** | LITE with `PARA_AES_DIR_MODE` = 1 | 11 000 | 2 700 | 16 000 | **29 700** | **21 %** | same |
| CFG-800, 4 lanes, digit 32 | | 26 000 | 6 100 | 49 100 | 81 200 | 56 % | 19.5 Gb/s AES-128, 14.1 AES-256 |
| 4 lanes, no slot, FIFO 8, encrypt only | | 22 600 | 6 100 | 29 200 | 58 000 | 40 % | same |
| **CFG-800-PERF** | unrolled, composite, split, 1 step, Karatsuba | 51 900 | 6 400 | 25 000 | 83 400 | 58 % | 102 Gb/s |
| PERF, no slot, FIFO 8, encrypt only | | 40 800 | 6 400 | 16 000 | 63 200 | 44 % | same |

LITE keeps GCM (AES-128 and AES-256, encryption and decryption), CTR, ECB, CBC, CFB, OFB and loses suspend, resume and
export. MIN also loses ECB and CBC decryption and keeps GCM encrypt and decrypt and CTR (they use the forward cipher).
The remaining large block of the small profiles is the rest group, about 16 000 um2 (CSR about 1 500 flops, two bundle
crossings about 1 900, two FIFOs about 2 350, sequencer about 1 060).

## 4. Timing: measured depth today

Unit: 2-input levels of the Yosys area-mapped netlist, about 1.5 to 2 levels per mapped cell. Scripts:
`verification/ht_aes_gcm_acc/depth_tools/`.

| Scope | Depth | Note |
|---|---:|---|
| S-box, composite forward / shared / table | 16 / 19 / 14 | 299 / 373 / 2 228 cells |
| Round half A and B, encrypt only | 18 and 5 | already below 20 |
| Round half A and B, both directions | 24 and 13 | 38 in one cone |
| Key-expansion step (stand-alone) | 20 | forward S-box 16 plus 4 |
| GHASH ARCH 0 digit 8 / ARCH 1 Karatsuba | 12 / 23 | |
| **Whole accelerator, AES core** | 31 to 35 | direction decode, key index decode, lane control |
| **Whole accelerator, control logic** | 40 to 66 | 32-bit subtract, add and compare in single cycles; deepest: the two `tot - rem` subtracts of the status bundle (`m_aesgcm_seq.sv:743`) |

**Correction:** the "at most 26 levels" of the first reports was the AES batch core alone, not the whole accelerator.
The ripple form of the arithmetic inflates the control figure in an area-mapped netlist; a timing-driven synthesis maps
adders and compares faster. The paths are real structure all the same, and the proposals below remove it so that the depth
does not depend on the adder the tool picks.

## 5. Proposals (adopted in the spec on 2026-12-04: DEC-050 to DEC-052; RTL pending)

Decision: the designer adopted the proposals; for builds with both directions the round structure is X1 plus X2 (bundle B); T2 stays an alternative (HDS 13.5.7).

### 5.1 Depth below 20: items

| ID | Change | Now | After (estimate) | Price | Applies to |
|---|---|---:|---:|---|---|
| D1 | Register the direction and mode decode per lane | 35 at the round input | about 30, then D2 or D8 | few flops | all |
| D4, D4b | Key step in two clocks (substituted word registered, then XORs); one-hot round-key write index | 31 | about 17 and 6 | about 160 flops; key-change latency about 2L + 2 | all |
| D5 | CTR counter in two 16-bit halves with a registered carry, or precomputed next value | 43 to 47 | about 10 | 33 flops | all |
| D6 | CFB segment and tag masks by decoded one-hot instead of variable shifts | 7-level shifter | about 4 | negligible | all |
| C1 | Status bundle without subtract: `done` counters instead of `tot - rem` | 66 | below 20 | up to 64 flops | all |
| C2 | Byte counters in two parts (7-bit low part, registered borrow and "at least 64 left" flag) | 40 to 56 | about 12 | about 30 flops x 5 counters | all |
| C3 | `blk_cnt * bpb` as a shift; compare only when "at least 64 left" | 40 to 50 | about 10 | none | all |
| C4 | Divide by 3 and entry arithmetic registered at message start | 40 to 52 | 0 in operation | 20 flops | all |
| C5 | Context slot address as one-hot word select | 45 to 53 | about 10 | small | with slots |
| C6, C7 | Key-wait timeout as down-counter flag; GHASH serial control flags | 16-bit compare; 29 to 32 | about 4; about 8 | few flops | all |
| C8 | `common_rtl` Gray FIFO: registered empty and full flags, two-level read mux | 41 to 47 | about 12 | few flops; library module | all |
| D7 | Registered Karatsuba middle term (only if ARCH 1 is wanted) | 23 | about 16 | 128 flops | ARCH 1 |

### 5.2 Builds with both cipher directions (LITE, CFG-800): choose one round structure

Lane depth measured on prototypes (the lane includes the register muxing; controls at level 0): current 27.

| Option | Lane depth | Latency per block (L = 10 or 14) | Extra flops | Lane cells | Verified |
|---|---:|---|---|---:|---|
| X1 cut after the GF inversion (always take) | 23 | unchanged | 0 | +1 % | depth only |
| X2 three phases per round (blocks 11, 13, 12) | about 15 to 17 (block plus about 4) | 3L + 1: 31 and 43 clocks, 3.3 and 2.4 Gb/s at 800 MHz | 64 | +1 % | depth only |
| T2 state in the tower basis, merged linear layers, two clocks | **18** (21 with the key mux in the same clock) | unchanged: 21 and 29 clocks | 128 (transformed key register) | +38 % | FIPS-197 C.1, encrypt and decrypt |
| T1 tower basis, one clock | 24 | L + 1 | 0 | +34 % | same logic as T2 |

Prerequisites for any of them: registered direction and mode flags (D1), registered lane ready and accept flags, a
one-hot or registered round-key index; every lane control signal at 8 levels or less. Details and the generated
prototypes: `report_depth_both_directions.md`.

### 5.3 Area options not taken yet (candidates, not measured)

| ID | Idea | Possible effect | Basis |
|---|---|---|---|
| A1 | Replace the composite S-box by a published compact circuit (Boyar-Peralta forward S-box: 113 gates, depth-16 variant 128 gates) | the forward S-box is 299 area-mapped cells here; a replacement could cut the AES core area noticeably; the shared forward and inverse S-box needs its own circuit | Literature figures, not re-checked; no prototype |
| A2 | Sharing pass or hand factoring of the merged linear layers of T2 | part of the +38 % lane cells | Yosys finds no sharing between the layers |
| A3 | Narrower bundles and fewer CSR copies in the rest group (16 000 um2) | not estimated | RTL change |

### 5.4 Bundles: what to choose

Estimated total after the depth program (items of section 5.1 plus the round structure of 5.2). The depth program costs
area; no item reduces it except the choice of profile.

| Bundle | Profile | Depth target met by | Area um2 (estimate) | Share | AES block rate at 800 MHz |
|---|---|---|---:|---:|---|
| **S, smallest** | CFG-800-MIN (GCM and CTR, AES-128 and AES-256, encrypt and decrypt) | 5.1 items; encrypt-only round already 18 and 5, no round change | 30 300 to 30 600 | 21 % | 4.9 and 3.5 Gb/s |
| **B, balanced** | CFG-800-LITE with X1 and X2 | 5.1 items plus X2 | 31 300 to 31 500 | 22 % | 3.3 and 2.4 Gb/s |
| **R, rate** | CFG-800-LITE with X1 and T2 | 5.1 items plus T2 | 32 100 to 32 400 | 22 to 23 % | 4.9 and 3.5 Gb/s |
| **F, features** (two slots, FIFO 16) | CFG-800 with the round choice of B or R | add C5 | 40 400 to 40 600 for B | 28 % | as B or R |
| **P, performance** | CFG-800-PERF | unrolled lane: round halves 18 and 5 encrypt only; both directions not analysed | not estimated (83 400 base) | 58 % base | 102 Gb/s |

Today's figures are in 3.3; the increments are +600 to +900 (S), +800 to +1 000 (B), +1 600 to +1 900 (R) and
+900 to +1 100 (F over CFG-800). All are estimates from block and lane prototypes and the calibrated factors.

## 6. Defects, verification and corrections

### 6.1 Defect ledger (`verification/ht_aes_gcm_acc/bug_ledger.md`: all closed)

| ID | Where | Defect | Resolution | Evidence |
|---|---|---|---|---|
| BUG-001 | RTL `m_aesgcm_bus_ctl` | with `PARA_AES_DIR_MODE` = 1, ECB or CBC decrypt not rejected with `CFG_ERR` | direction check added (ERR-001) | TC-11 in the `TB_AES_DIR=1` build: 49 / 0 / 5 |
| BUG-002 | RTL `m_aesgcm_unpack` | DMA output request rose before the beats existed when an early output entry (idle flush, DEC-026) held fewer blocks than lanes | DEC-047 block-count FIFO (CDC-008, `dma_out_partial_entry_cdc_analysis.md`) | TC-10 PASS in the failing build; full-lane mutant fails TC-10 and DMA-OUT-11 |
| BUG-003 | RTL AES sub-modules, `filelist.f` | rule-check errors (P21, CMT-05) and lint MODMISSING | fixed | rule check PASS, lint 0 errors on both tops |
| TB-001 | TC-01 | fault 2 (`key_new` does not invalidate the verified context) not detected | good pass before `key_new` | clean PASS, mutant FAIL |
| TB-002 | TC-13 | fault 21 (CORE key store without reset) not detected | probe check TC13-C7 | mutant FAIL, clean PASS |
| TB-003 | TC-10 | no test forced early output entries | census check TC10-C7 | 12 of 12 entries held fewer blocks than lanes, output = model |
| TB-004 | TC-15 | fault 27 (64 idle core clocks before the length block) passed the latency bound | check TC15-C4 on the unrolled lane; on the iterative lane the delay (0.5 to 0.8 us) is inside the PERF-001 budget | unrolled: mutant FAIL; iterative accepted by the designer (DEC-048) |
| EST-001 | area tables | every cell and flop counted twice | redone and calibrated (DEC-049) | CFG-800-PERF 66 % to 58 %, four lanes 42 % to 56 % |

Fault campaign (`fault_results.md`): 24 rows; 21 detected in the 2026-11-28 campaign, the three rows left open (2, 20, 24)
closed by TB-001, TB-002 and TB-004 (row 24 on the unrolled lane only).

### 6.2 Verification of the options (2026-12-04, all checks, final RTL; each run 0 assertion failures, none unexercised)

| Build | Pass / fail / skip |
|---|---|
| Default (4 lanes, asynchronous, table S-box), CFG-800, synchronous + PIPE + Karatsuba, CFG-800 toggle | 49 / 0 / 5 each |
| CFG-MIN with the options; CFG-LINK with the options | 32 / 0 / 22; 33 / 0 / 21 |
| EXPORT; LEGACY (no GCM); AXI 128-bit one lane | 50 / 0 / 4; 10 / 0 / 44; 46 / 0 / 8 |
| Metastability model, seeds 1 to 3 | 49 / 0 / 5 each; CDC evidence check passes |
| **CFG-800-LITE** (APB), seeds 1 to 3; **CFG-800-MIN**, seeds 1 to 3 | 32 / 0 / 22 each |
| CFG-800-PERF (unrolled), seed 1 | 49 / 0 / 5 |

AES-core regression (TEST-038, TEST-039): composite S-box 0 mismatches over 256 inputs; unrolled and iterative lanes,
table and composite S-box, split on and off, key expansion 0 to 13 steps, 1 and 4 lanes, encrypt-only and decrypt-only
builds, all 0 failures. Coverage: line 95.9 % (748 of 780), branch 89.8 % (1 113 of 1 240), toggle 78.7 % (62 865 of
79 868); lowest modules `m_aesgcm_ctx` and `m_aesgcm_dma_ch` at 86 % line.

Not verified: LITE and MIN with the AXI wrapper, lint of the LITE and MIN parameter sets, formal equivalence of the
composite S-box netlist, formal proof of the block-count FIFO, commercial coverage run.

### 6.3 Corrections to earlier statements

1. Area tables of the first reports counted every cell and flop twice; the figures in 3.3 are the corrected ones
   (DEC-049, EST-001).
2. "At most 26 levels" was the AES batch core alone; the whole accelerator is 31 to 35 (AES) and 40 to 66 (control), section 4.

## 7. Open items and decisions

| ID | Item | Owner |
|---|---|---|
| TBD-009 / SIGNOFF-001 | Design Compiler run on CFG-800 and CFG-800-PERF at 800 MHz, same library and constraints: WNS, area, longest paths | Designer |
| **TBD-010** (decided) | Decided 2026-12-04 by DEC-050 to DEC-052: run the depth program; round structure for both directions X1 plus X2 (T2 not chosen); counters behavior-neutral; `reg_failcnt` keeps its 32-bit saturating behavior; `common_rtl` FIFO untouched and registered in the wrappers. RTL in three steps (HDS 13.5.8) pending | Designer |
| A1 | Evaluate a compact S-box circuit (section 5.3) | Designer |
| TBD-001, TBD-004 | Library, corner and SDC values; SDC form of the synchronous clock mode | Integrator |
| ASM-013, ASM-014 | bytes per beat a power of two; CTR increment left to the synthesis adder (D5 would remove the dependence) | Designer |
| DEC-048 | accepted: fault 27 on the iterative lane stays inside the latency budget | Closed |

## 8. Source documents and tools

| Topic | File |
|---|---|
| Specification | `doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACCELERATOR_HDS.md` (sections 8.2, 13, 15, 20: DEC-040 to 049, TBD-009, TBD-010, PPA-004, PPA-005, TEST-043 to 047) |
| Detail of the 220 MHz analysis and area method | `timing_area_analysis_800MHz.md`, `report_timing_and_area_options.md` |
| Depth below 20, all builds | `report_logic_depth_below_20.md` |
| Depth below 20, both directions | `report_depth_both_directions.md` |
| DMA output and CDC (BUG-002) | `dma_out_partial_entry_cdc_analysis.md` |
| Defects, faults, regression | `verification/ht_aes_gcm_acc/bug_ledger.md`, `fault_results.md`, `README.md` |
| Depth and prototype scripts | `verification/ht_aes_gcm_acc/depth_tools/` and `.../both_dir/` |

The four detailed reports above stay as the source of the figures; this report is the one to read and to hand over.
