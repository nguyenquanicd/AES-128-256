# AES-GCM accelerator: final consolidated report (timing, area, logic depth, configurations, verification, defects)

Date: 2026-12-05. Specification `VLSIT_AES_GCM_ACCELERATOR_HDS.md`, version 0.1 Draft. RTL: `rtl/ht_aes_gcm_acc` and
`rtl/ht_aes128_256`. Branch `feature/aes-gcm-acc`, merged into `master` on 2026-12-05 (commit `8694765`).

This one report replaces the reading of five earlier reports (listed in section 12). It keeps every important figure,
says which figures are measured and which are estimates, and states the open decisions. The source reports stay in the
repository as the detailed evidence.

How to read the evidence: **Measured** = result of a run in this repository (simulation, or Yosys on the RTL or on a
prototype). **Estimate** = derived from measurements by a stated rule. **Proposal** = not in the RTL. Every area and depth
figure is a Yosys generic estimate, **not a Design Compiler result** (TBD-009).

---

## 1. The key points (read this first)

1. **Baseline.** The Design Compiler run of the 220 MHz design is 143 745 um2 (GF22FDX, 220 MHz). The goals are 800 MHz
   and at most 50 % of that area (71 900 um2).
2. **Area goal: met (estimate).** One-lane iterative profiles are 21 % (CFG-800-LITE, CFG-800-MIN) to 27 % (CFG-800) of
   the baseline. The price is the AES rate: 4.9 Gb/s (AES-128) and 3.5 Gb/s (AES-256) at 800 MHz against 28 Gb/s at
   220 MHz.
3. **800 MHz options: implemented and verified in simulation; timing closure is not shown.** Closure needs the
   designer's Design Compiler run (TBD-009).
4. **Logic depth below 20 (REQ-PERF-004): not reached yet.** Today the LITE profile measures **26 to 27 levels** (it was
   45 when step 2 started). The deepest group is the AES datapath (key expansion and round, 26 to 27); the deepest control
   cones measure **22** (`o_sts`, `o_err_code`, pack and unpack counter flags, FIFO `rd_gray`, GHASH `reg_last`). Control
   items R3, R3b, R1, the GHASH `reg_last` flop and the flat error priority are done and verified; R2, R4 and the AES cuts
   are the remaining work (section 7). A balanced ABC script (`balance` in the final mapping) gives the same 22, so the
   control depth is real and not a mapping artefact.
5. **Selected configuration (designer, 2026-12-05): variant B with context**: both cipher directions, round of type T2
   (keeps 21 and 29 clocks per block), two context slots, FIFO depth 16. About 41 200 to 41 400 um2 (29 %, estimate, not
   measured), 4.9 and 3.5 Gb/s at 800 MHz. Encryption and decryption of GCM and CTR work in every profile.
6. **Important discrepancy found on 2026-12-05.** The earlier statement that the encrypt-only round keeps halves of 18 and
   5 levels is **not confirmed** on the whole accelerator: with `PARA_AES_DIR_MODE` = 1 the half A measures 29 levels
   (deeper than the 24 to 25 of the both-direction build). So the encrypt-only profile also needs a cut inside the S-box.
7. **Open decisions and conflicts.** Specification item DEC-050 still names the three-phase round (D2) and lists T2 as "not
   chosen"; the designer selected T2. The skid register added in the AES core is beyond spec item C8 and is not yet
   recorded in DEC-052. The T2 round is not in the RTL.
8. **Verification: all regressions pass on the current RTL** (32 / 0 / 22 for the APB builds, 49 / 0 / 5 for the perf
   profile, 0 assertion failures); coverage line 95.9 %, branch 89.8 %, toggle 78.7 %; the defect ledger is closed.

---

## 2. Baseline: the Design Compiler run of the 220 MHz design

GF22FDX 7.5T 116CPP, SSG 0.72 V, -40 C, three asynchronous clocks of 4545 ps (220 MHz), uncertainty 200 ps, WNS 0.00 (the
run stops optimising at slack 0, so its depths are not minimal). Instance: one AES lane, GCM, GHASH ARCH 1 digit 16, two
context slots, FIFO depth 16, AXI 32 bit.

| Block | Area um2 | Share |
|---|---:|---:|
| AES core (14 unrolled rounds with both directions and table S-boxes 78 929; key expansion in one cloud 20 903; registers about 5 000) | 104 872 | 73.0 % |
| GHASH (ARCH 1, one 128 x 128 multiplier) | 13 844 | 9.6 % |
| Rest (context slots 4 889, sequencer 3 352, crossings and FIFOs 12 518, CSR 3 185, bus 823) | about 25 000 | 17 % |
| **Total** (combinational 116 834, sequential 26 762, 18 692 flops) | **143 745** | 100 % |

Budget at 800 MHz: 1250 - 200 (uncertainty) - 95 (clock to Q) - 45 (setup) = about 900 ps of logic, roughly 30 mapped
cells.

## 3. Timing: what blocked 800 MHz and how each path family was resolved

All resolutions below are implemented. None of the eight families was a false path; the 220 MHz closure hid them.

| # | Path family (arrival ps / cells) | Cause | Resolution | Depth after (AES block level) |
|---|---|---|---|---:|
| 1 | `reg_key` to `reg_round_keys` (4327 / 158) | whole key schedule in one clock | `PARA_AES_KEY_EXP_ITER` = 1 (DEC-045) | 26 |
| 2 | unpacker and DMA condition (3908 / 85) | division by the entry size | divider-free threshold (DEC-046, ASM-013) | below 30 |
| 3, 4 | `reg_decipher` to pipe stage data (3173 / 2691) | one round per stage, two table S-boxes, two mixers | composite S-box, round split, one mixer, direction option (DEC-042 to 044) | 22 and 13 |
| 5, 6 | packer fill to AXI window and `wready` (2656 / 30) | long `o_beat_ready` | registered room flag (DEC-046) | below 30 |
| 7 | length counters to status (2550) | 32-bit subtract and compare | registered zero flags (DEC-046) | below 30 |
| 8 | CSR and clock-gate enables | not critical | none | not critical |

### 3.1 Option catalogue (every default keeps the 220 MHz behaviour; every legal combination is bit-identical, REQ-PARAM-003)

| Option | Value | Timing effect | Area effect | Price |
|---|---|---|---|---|
| `PARA_AES_ARCH` | 1 iterative lane | one round of logic reused | AES core to 1/4 to 1/7 | one block per 2L + 1 clocks (21 AES-128, 29 AES-256) |
| `PARA_AES_SBOX_IMPL` | 1 composite field | forward S-box 16, shared 19 levels (table: 11 to 14) | S-box 4 to 6 times smaller | deeper, needs the split |
| `PARA_AES_RND_SPLIT` | 1 two halves per round; 2 three phases | halves 24 and 13 (both directions); with value 2: 11, 13, 12 | none (value 1) | latency 2L + 1; 3L + 1 for value 2 |
| `PARA_AES_KEY_EXP_ITER` | 1 | key step 20 levels; 2 or more about 48 | key cloud removed | batch input closed about L + 2 clocks after a key change |
| `PARA_AES_KEY_EXP_SPLIT` | 1 two clocks per step | substitution path about 17, write path about 8 | about 160 flops | first block after a key change waits about 2L / n + 2 clocks |
| `PARA_AES_DIR_MODE` | 1 encrypt only | removes direction muxes | -800 um2 iterative, -11 000 um2 unrolled | ECB and CBC decrypt give `CFG_ERR`; GCM and CTR unaffected |
| `PARA_GHASH_ARCH`, `PARA_GHASH_DIGIT_W` | ARCH 0 digit 8 (1 lane) or 32 (4 lanes) | multiplier 12 levels | GHASH 2 700 um2 against 13 800 | D / 128 block per clock; keeps up with an iterative AES |
| `PARA_GHASH_MUL_IMPL` | 1 Karatsuba | 23 levels against 21 | multiplier -54 % | none |
| `PARA_GHASH_PIPE` | 1 | shorter accumulator loop (2 to 4 lanes) | N x 128 flops | one more clock |
| `PARA_GCM_CTX_NUM` | 0 no slot | none | -5 300 um2 | no suspend, resume or export |
| `PARA_FIFO_DEPTH` | 8 | none | -3 700 um2 | 8-block DMA burst limit |
| `PARA_GCM_REL_POLICY` | 0 | none | under 0.5 % | policy A fixed |

Not for 800 MHz: GHASH ARCH 2 with four multipliers (35 to 37 levels), key expansion with 2 steps or more per clock (48),
the iterative lane without the split (41). AXI to APB, synchronous clocks, no split and GHASH digit 4 move the area by
under 0.5 %; digit 4 also makes GHASH (32 clocks per block) slower than an iterative AES lane.

## 4. Area: profiles (Yosys, calibrated to the Design Compiler run; plus or minus 5 000 um2 on a total)

Method (DEC-049): yosys-slang on the whole accelerator, last `stat` block only, three groups calibrated to the Design
Compiler areas (0.191, 0.200, 0.069 um2 per gate equivalent, 1.43 um2 per flop); the rest group is found by difference.

| Profile | Parameters | AES | GHASH | Rest | Total um2 | Share | AES rate at 800 MHz |
|---|---|---:|---:|---:|---:|---:|---|
| 220 MHz design (DC) | | 104 900 | 13 800 | 25 000 | 143 700 | 100 % | 28 Gb/s at 220 MHz |
| **CFG-800** | iterative, composite, split, 1 step, GHASH ARCH 0 digit 8, 2 slots, FIFO 16 | 11 800 | 2 700 | 25 000 | **39 500** | **27 %** | 4.9 / 3.5 Gb/s |
| CFG-800 with GHASH Karatsuba ARCH 1 | | 11 800 | 6 400 | 25 000 | 43 200 | 30 % | same |
| **CFG-800-LITE** | no slot, FIFO 8, policy 0 | 11 800 | 2 700 | 16 000 | **30 500** | **21 %** | same |
| **CFG-800-MIN** | LITE with `PARA_AES_DIR_MODE` = 1 | 11 000 | 2 700 | 16 000 | **29 700** | **21 %** | same |
| CFG-800, 4 lanes, digit 32 | | 26 000 | 6 100 | 49 100 | 81 200 | 56 % | 19.5 / 14.1 Gb/s |
| 4 lanes, no slot, FIFO 8, encrypt only | | 22 600 | 6 100 | 29 200 | 58 000 | 40 % | same |
| **CFG-800-PERF** | unrolled, composite, split, 1 step, Karatsuba | 51 900 | 6 400 | 25 000 | 83 400 | 58 % | 102 Gb/s |
| PERF, no slot, FIFO 8, encrypt only | | 40 800 | 6 400 | 16 000 | 63 200 | 44 % | same |

What each reduction costs: LITE keeps GCM (AES-128 and AES-256, encryption and decryption), CTR, ECB, CBC, CFB, OFB and
loses suspend, resume and export. MIN also loses ECB and CBC decryption. The largest block left in the small profiles is
the rest group, about 16 000 um2 (CSR about 1 500 flops, two bundle crossings about 1 900, two FIFOs about 2 350,
sequencer about 1 060). Even four iterative lanes (19.5 Gb/s) stay below the 28 Gb/s of the 220 MHz design; a product that
needs that rate keeps CFG-800-PERF.

### 4.1 Which profile for which product

| Product need | Profile | Why |
|---|---|---|
| GCM and CTR, AES-128 and AES-256, encrypt and decrypt, smallest area | CFG-800-MIN | 29 700 um2, 21 %; 4.9 / 3.5 Gb/s |
| The same plus ECB or CBC decryption | CFG-800-LITE | 30 500 um2, 21 % |
| The same, with suspend and resume or a DMA burst above 8 blocks | CFG-800 | 39 500 um2, 27 % |
| Link of 10 Mb/s class, packets 16 to 280 bytes (ASM-002) | MIN or LITE | 4.9 Gb/s is far above the need |
| Secure-boot image 8 MiB in 100 ms, two passes (PERF-006) | CFG-800 with 4 lanes and the reductions, or PERF | 19.5 Gb/s covers the 6.4 Gb/s read rate |
| Full rate (102 Gb/s) | CFG-800-PERF | 83 400 um2, 58 % |

## 5. Configurations with depth below 20: comparison with the 220 MHz design

One lane, GHASH ARCH 0 digit 8, iterative lane, composite S-box, key expansion one step in two clocks, except in the first
two rows. **GCM and CTR always use the forward cipher only, so GCM encryption, GCM decryption and CTR work in every row; the
block decryption of ECB and CBC needs the inverse cipher and exists only for `PARA_AES_DIR_MODE` = 0.**

| Configuration | Key parameters | Suspend, resume, GCM context | GCM and CTR, encrypt and decrypt | ECB and CBC block decryption | Total um2 | Share | AES rate at 800 MHz (AES-128 / AES-256) | Source |
|---|---|---|---|---|---:|---:|---|---|
| Reference: 220 MHz design | unrolled lane | Yes, 2 slots | Yes, yes | Yes | 143 700 | 100 % | 28 Gb/s at 220 MHz | Design Compiler |
| CFG-800-LITE (before the depth rules) | `DIR_MODE` 0, `CTX_NUM` 0, FIFO 8 | No | Yes, yes | Yes | 30 500 | 21 % | 4.9 / 3.5 Gb/s | estimate |
| CFG-800-MIN-D20 | `DIR_MODE` 1, `CTX_NUM` 0, FIFO 8 | No | Yes, yes | No (`CFG_ERR`) | 30 300 to 30 600 | 21 % | 4.9 / 3.5 Gb/s (first estimate; see section 7.5) | estimate |
| Variant A: LITE-D20 | `DIR_MODE` 0, `RND_SPLIT` 2 (D2), `CTX_NUM` 0, FIFO 8 | No | Yes, yes | Yes | 31 300 to 31 500 | 22 % | 3.3 / 2.4 Gb/s | estimate |
| Variant B: LITE with T2 round | as A, T2 round in place of D2 | No | Yes, yes | Yes | about 32 100 to 32 300 | 22 to 23 % | 4.9 / 3.5 Gb/s | estimate (A plus about 800 um2) |
| Variant A with context: CFG-800-D20 | as A, `CTX_NUM` 2, FIFO 16 | Yes, 2 slots | Yes, yes | Yes | 40 400 to 40 600 | 28 % | 3.3 / 2.4 Gb/s | estimate |
| **Variant B with context (selected)** | as B, `CTX_NUM` 2, FIFO 16 | Yes, 2 slots | Yes, yes | Yes | about 41 200 to 41 400 | 29 % | 4.9 / 3.5 Gb/s | estimate; **not measured** |

- The saving against the reference is 78 % without a context slot and 71 % with two slots.
- The rate drop against the reference is the iterative lane (21 or 29 clocks per block in B, 31 or 43 in A).
- A context slot costs about 900 flops. Two slots with FIFO depth 16 raise the rest group from about 16 000 to about
  25 000 um2. A row with one slot is not tabulated (no estimate). An encrypt-only build with two slots is possible, about
  800 um2 below the CFG-800-D20 row, and is not estimated.
- B differs from A only in the round structure (T2 about +900 um2 per lane, D2 about +100 um2).

## 6. Logic depth below 20: method and today's measurements

### 6.1 Method

Flow (`verification/ht_aes_gcm_acc/depth_tools/`): yosys-slang elaboration of the whole wrapper with the profile
parameters, `synth -flatten`, `abc -g AND,NAND,OR,NOR,XOR,XNOR,ANDNOT,ORNOT,MUX`, longest topological path from any flop
output or input port to every flop input, per register. Unit: 2-input levels of an area-mapped netlist; one mapped cell
is about 1.5 to 2 levels, so 19 levels is stricter than the 900 ps budget. ABC with balancing scripts and the Kogge-Stone
adder map gave no change on the whole design: the figures are a property of the RTL structure. The figure is a
structural gate, not a timing result.

### 6.2 Blocks measured stand-alone

| Block | Depth | Cells |
|---|---:|---:|
| S-box: table (both directions / one) | 14 / 11 | 2 228 / 1 206 |
| S-box: composite forward / shared forward and inverse | 16 / 19 | 299 / 373 |
| Round half A, both directions / encrypt only | 24 / 18 | 6 312 / 4 749 |
| Round half B, both directions / encrypt only | 13 / 5 | 3 120 / 1 390 |
| Key-expansion step (prototype) | 20 | |
| GHASH multiplier ARCH 0 digit 8 / ARCH 1 Karatsuba | 12 / 23 | |

### 6.3 Whole accelerator: progress of the implementation (LITE profile maximum)

| Stage | Maximum depth | What changed |
|---|---:|---|
| First measurement (CFG-800, whole accelerator) | AES core 31 to 35, control 40 to 66 | deepest: two 32-bit `tot - rem` subtracts of the status bundle |
| When step 2 started | 45 | |
| After staged status counters, CFB one-hot segment, group-flag CTR adder | 33, 32 | |
| After the skid register at the AES result slot | 31 | |
| After the one-hot sequencer FSM | 30 | |
| After saturating failcnt, `reg_pay_done`, `reg_bpb` | 28 | |
| After R3 (registered configuration check) | 29 | the +1 is a change in the ABC mapping, not a deeper path; the pack and unpack cones of 23 to 24 left the list |
| After R1 and R3b (registered counter flags, registered length check) | 30 (AES), control 22 | control worst 26 to 22 |
| After the GHASH `reg_last` flop and the flat error priority | 26 to 27 (AES), control 22 | no further change of the control maximum; the chains moved but stayed at 22 |

### 6.4 Where the depth is now (LITE, after R1, R3, R3b, G1, E1, 2026-12-05)

| Group | Depth | Cause |
|---|---:|---|
| AES `reg_round_keys`, key-expansion S-box input, `reg_win_p1` | 26 to 29 (varies with the mapping) | key step 20 plus index decode and key-size select (item D4) |
| AES `part_a.i_state` and composite S-box nets | 24 to 27 | round half A (item D2 or T2) |
| `o_sts`, `o_err_code`, pack `cnt_seg.reg_zr0/zr1`, unpack `cnt_rem.reg_zr0/reg_or1`, FIFO `rd_gray`, GHASH `reg_last` | 22 to 23 | all through `w_in_fire` (R2 and R4 remaining) |
| `i_in_ent`, FIFO `o_rd_data`, `cnt_rem.o_lo` | 21 | same family |

(Figures before R1 and R3b: `o_sts` 26, `cnt_*.reg_pb1` 22 to 25, others 22 to 24.)

**Two root chains explain most of the control depth:**

- **Chain A, byte counters.** `m_aesgcm_cnt_dn` stores a 32-bit down counter in four 8-bit parts with registered borrows
  (`reg_pb1` to `reg_pb3`). The exact value is the stored value minus the pending borrows, so every flag (`o_zero`, `o_big`,
  `o_ge512`, `o_bit8`) is formed combinationally, 8 to 10 levels. After it come the compare `rem_lo <= cap` in `fmt_in`,
  `w_dat_zero`, `w_in_fire` (13 levels) and then the FIFO pop, GHASH busy and `input_closed`.
- **Chain B, configuration check.** `i_cfg_gcm_pass` to `w_cfg_err` (10 levels) to `o_cfg_send` (13) to the packer step
  (about 20) to the pack and unpack counters (23 to 24). **Removed by R3.**

## 7. The remaining work and its effect on performance

### 7.1 Control logic: performance-neutral cuts

| ID | Change | Performance | Status |
|---|---|---|---|
| R3 | Register the start-time configuration check (`reg_cfg_err`, resets to 1) | none | **Done, verified** (r0, r1: 32 / 0 / 22; rpf: 49 / 0 / 5) |
| R3b | Register the length check (`reg_len_err`, resets to 1), same assumption as R3 | none | **Done, verified** (32 / 0 / 22 with R1; perf 49 / 0 / 5) |
| R1 | Flops for the exact counter flags of the next value (`zero`, `big`, `ge512`, `bit8`) in `cnt_dn`; two registered results (next lowest borrow 0 or 1), selected by the flop `reg_pb1` | none (bit-exact, flags computed one clock earlier) | **Done, verified** (co-simulation 3 seeds x 3M cycles, 0 differences; regressions as R3b) |
| G1 | GHASH serial entry: flop `reg_last` holds `reg_sidx + 1 == reg_scnt`, so `o_ready` has no adder and compare | none (invariant, bit-exact) | **Done, verified** (model 2M cycles, 0 differences; regressions 32 / 0 / 22 and 49 / 0 / 5) |
| E1 | `m_aesgcm_seq` error code chosen in one step from six flags (LEN, CTR, KEY, PROTO, CORE, TAG) instead of a chain of compares | none (bit-exact, 512 cases against the old chain, 0 differences) | **Done, verified**. Note: specification section 12 says the lowest error ID wins; the RTL gives CORE (7) over TAG (6) when both occur in one clock. The RTL behaviour was kept; the designer decides which one is right |
| R2 | Compute `bytes` and `done` for every block count (cap = k x bpb) in parallel; `fits` becomes the late select | none | Not started |
| R4 | FIFO wrappers (spec C8): register read data and empty and full flags; pop with prefetch to keep one entry per clock | one more clock at the crossing, throughput unchanged | Not started |

R3 and R3b require that the configuration registers are written at least one clock before the start request. One bus
write happens per clock, and item C4 (`reg_in_need`) already relies on the same assumption.

Tried and removed on 2026-12-05: a second ready output `o_batch_ready_dp` of the AES core (ready without the zeroize and
configuration terms, 0 mismatches in about 16 000 offered batches). It did not lower any measured depth (the chain moved
to the status-counter flags and the cone stayed at 22), so it was reverted and the AES core interface is unchanged.
After G1 and E1 the remaining 22-level cones all pass through `w_in_fire`: about 11 levels of the conditions of
`w_pay_send` (`cnt_dat.o_zero`, input FIFO empty, stop, outstanding count, GHASH ready) before it and about 11 levels of
consumers (FIFO pop, GHASH `w_fire`, event and error registers, counters) after it. R4 (registered FIFO flags) and R2
(`bytes` and `done` per block count) cut these; both change the timing at clock level and need their own analysis.

Done earlier in the same program, all behaviour-neutral: one-hot sequencer FSM with recovery to ABRT (ENM-03); registered
status events; staged 8-bit status counters (no subtract); group-flag CTR adder; CFB one-hot segment; registered
`reg_pay_done` and `reg_bpb`; saturating `reg_failcnt`. **The failed-tag counter now saturates as REQ-SEC-005 and DEC-052
require; the earlier RTL wrapped to zero** (a defect, not yet in the ledger).

### 7.2 Skid register versus C8 flags (open decision)

A skid register (about LANE x 128 + LANE + 2 flops) at the result slot of the AES core cuts the combinational `ready`
chain from the FIFO and unpacker back through the lane. It is **beyond spec item C8** (C8 registers flags only at the FIFO
wrappers) and gave only one level (32 to 31) when added. R4 is needed in any case because it also removes the FIFO read
multiplexer (21 levels) from the core input. Proposal: do R4, measure again, then decide whether the skid stays; if it stays,
record it in DEC-052 as a new item.

### 7.3 AES datapath: round structure for builds with both directions

Lane depth measured on prototypes (including the register muxing; controls at level 0): current 27.

| Option | Lane depth | Latency per block (L = 10 or 14) | Extra flops | Lane cells | Verified |
|---|---:|---|---|---:|---|
| X1 cut after the GF inversion (free) | 23 | unchanged | 0 | +1 % | depth only |
| X2 three phases per round (11, 13, 12) | about 15 to 17 | 3L + 1: 31 and 43 clocks, 3.3 and 2.4 Gb/s | 64 | +1 % | depth only |
| **T2 state in the tower basis, merged linear layers, two clocks** | **18** (21 with the key mux in the same clock) | **unchanged: 21 and 29 clocks** | 128 | **+38 %** (about +900 um2) | FIPS-197 C.1, encrypt and decrypt |
| T1 tower basis, one clock | 24 | L + 1 | 0 | +34 % | same logic as T2 |

**X2 costs one third of the AES rate for builds with both directions; T2 keeps the rate and costs about 900 um2.** The
designer selected T2. The T2 prototype is not in the RTL: it needs a lane-level implementation, a round-by-round check
against a standard AES model for AES-128 and AES-256 (TEST-047), and a check that the lane stays at 18 levels in the whole
design. Prerequisites for any option: registered direction and mode flags (D1), registered lane ready and accept flags,
one-hot round-key index (D4b), every lane control at 8 levels or less.

### 7.4 Key expansion (item D4)

`PARA_AES_KEY_EXP_SPLIT` = 1: two clocks per step; the first registers the substituted word, the second writes the round
key. Depths about 17 and 8. Steady-state AES rate is unchanged (a round takes two clocks, so the schedule stays ahead);
only the first block after a key change waits about 2L / n + 2 clocks. Cost about 160 flops.

### 7.5 Discrepancy for the encrypt-only profile (new, measured 2026-12-05)

With `PARA_AES_DIR_MODE` = 1 the whole-accelerator measurement of round half A (S-box and state-register input) is **29
levels**, against 24 to 25 for the both-direction build; with one direction the cut lies after the whole substitution.
The earlier stand-alone block figure (half A 18, half B 5) and the specification statement "halves of 18 and 5 levels stay"
do not hold in this flow. Consequence: **CFG-800-MIN-D20 also needs D2 or T2 to reach 19 levels, and the rate in its row of
section 5 is unverified.** Open item: measure the isolated S-box and the lane in the same flow to find the difference
(ABC mapping in context, or the logic in front of the S-box).

### 7.6 Other control items of the specification

C5 (context slot word address one-hot, needed with slots, so also for the selected configuration), C6 (key-wait down
counter), C7 (GHASH serial control flags), D5 (CTR counter halves; partly covered by the group-flag adder), D6 (masks),
D7 (registered Karatsuba middle term, only for GHASH ARCH 1). With `PARA_GCM_CTX_NUM` = 1 or more the depth was 37 before the
FSM work and has not been re-measured.

### 7.7 Order of work and gate

1. R2, R4 (control), measure after each step, run the regressions after each group. R1, R3, R3b, G1 and E1 are done.
2. Step 3: D4, T2 round (replaces D2 for the selected configuration), `m_aesgcm_param_check`, `perf001_core` and TC-15,
   TEST-046 to TEST-049.
3. Gate TEST-046: every endpoint at most 19 levels and no carry chain wider than 8 bits in a single-cycle path; then the
   Design Compiler run (TBD-009).
4. Specification text: skid register, one-hot FSM, `reg_pay_done` and `reg_bpb` latency, configuration check register,
   failcnt saturation, T2 round (DEC-050 and section 13.5.7 conflict with the selection), 8-bit rule exceptions.

## 8. Wide arithmetic sites that caused the long control paths (first measurement)

| Site | Operation | Width | Item |
|---|---|---:|---|
| `m_aesgcm_seq` status bundle (two) | `aad_tot - aad_rem`, `dat_tot - dat_rem` | 32 | C1 |
| `m_aesgcm_seq` counters | remaining length minus bytes, `reg_out_rem - bytes`, `reg_failcnt + 1` | 32 | C2 |
| `m_aesgcm_pack`, `m_aesgcm_unpack` | `reg_seg_rem < take`, `reg_seg_rem - take`, `reg_rem - take` | 32 | C2 |
| `unpack`, `bus_ctl` | burst arithmetic, entries needed, divide by 3 | 9 to 10 | C4 |
| `fmt_in`, `fmt_out` | `blk_cnt * bpb` and compare with the remaining length | 32 | C3 |
| `m_aesgcm_ctx` | slot word address `WORD_W * reg_cnt` | 34 | C5 |
| `m_aesgcm_key_sel` | key-wait counter and compare | 16 | C6 |
| `m_aes128_256_batch_core` | CTR increment `base + 0..4` | 33 | D5 |
| `batch_core`, `m_aesgcm_tag` | variable shifts (CFB segment, tag mask) | 8 to 128 | D6 |

## 9. Verification

### 9.1 Regressions (testbench `verification/ht_aes_gcm_acc`, `+TEST=ALL`, each run 0 assertion failures, none unexercised)

| Build | Pass / fail / skip |
|---|---|
| **Current RTL (2026-12-05, after R3, R3b, R1, G1, E1)**: CFG-MIN with the options, seed 1 (w0); the same with `TB_AES_DIR` = 1, seed 2 (w1) | 32 / 0 / 22 each |
| **Current RTL**: unrolled perf profile (wpf) | 49 / 0 / 5 |
| Default (4 lanes, asynchronous, table S-box), CFG-800, synchronous + PIPE + Karatsuba, CFG-800 toggle | 49 / 0 / 5 each |
| CFG-LINK with the options; EXPORT; LEGACY (no GCM); AXI 128-bit one lane | 33 / 0 / 21; 50 / 0 / 4; 10 / 0 / 44; 46 / 0 / 8 |
| Metastability model, seeds 1 to 3 | 49 / 0 / 5 each; CDC evidence check passes |
| CFG-800-LITE and CFG-800-MIN (APB), seeds 1 to 3 | 32 / 0 / 22 each |

Equivalence evidence for the depth changes: `f_ctr_add` over 9 widths with 0 mismatches; counter equivalence over 3 million
cycles, 0 mismatches; co-simulation old against new sequencer for the one-hot FSM in 3 configurations, 0 mismatches;
`reg_failcnt` co-simulation across carry boundaries (the only difference is the intended saturation). **Not covered by a
bit-exact co-simulation: `reg_pay_done` (one clock later), `reg_bpb` (one clock lag) and `reg_cfg_err`; they rely on the
argument above and on the regressions.**

AES-core regression (TEST-038, TEST-039): composite S-box 0 mismatches over 256 inputs; unrolled and iterative lanes, table
and composite S-box, split on and off, key expansion 0 to 13 steps, 1 and 4 lanes, encrypt-only and decrypt-only builds,
all 0 failures. Coverage (Verilator 5.053): line 95.9 % (748 of 780), branch 89.8 % (1 113 of 1 240), toggle 78.7 %
(62 865 of 79 868); lowest modules `m_aesgcm_ctx` and `m_aesgcm_dma_ch` at 86 % line. Rule check PASS and lint 0 errors
on the current RTL (82 lint warnings).

Not verified: LITE and MIN with the AXI wrapper, lint of the LITE and MIN parameter sets, formal equivalence of the
composite S-box netlist, formal proof of the block-count FIFO, commercial coverage run, any T2 RTL, the depth gate TEST-046.

### 9.2 Resolved finding: DMA output condition and partial output entries (DEC-047, BUG-002)

Found with the iterative lane and synchronous clocks (4 lanes, FIFO depth 16, slow DMA acknowledge). The first output entry of
a 5-block message held only 2 blocks (an early entry of the idle flush, DEC-026), but `m_aesgcm_unpack` assumed that entries
before the last are full, so the DMA request rose with 16 beats announced while fewer existed. The slower iterative lane made
a limitation of the original design visible; it was not caused by the timing options. The designer chose a block-count FIFO
beside the output data FIFO (DEC-047, CDC-008, more than one lane only). Alternatives rejected: no early entries (deadlock when
software pauses inside a message, breaks DEC-026) and PIO read waits (fixed PREADY timing of the generated CSR). Analysis and
proofs: `dma_out_partial_entry_cdc_analysis.md`.

## 10. Defect ledger (`verification/ht_aes_gcm_acc/bug_ledger.md`: all closed)

| ID | Where | Defect | Resolution |
|---|---|---|---|
| BUG-001 | `m_aesgcm_bus_ctl` | with `DIR_MODE` = 1, ECB or CBC decrypt not rejected with `CFG_ERR` | direction check added (ERR-001); TC-11 in the `TB_AES_DIR=1` build 49 / 0 / 5 |
| BUG-002 | `m_aesgcm_unpack` | DMA output request before the beats existed with an early partial entry | DEC-047 block-count FIFO; TC-10 passes, full-lane mutant fails |
| BUG-003 | AES sub-modules, `filelist.f` | rule-check errors (P21, CMT-05), lint MODMISSING | fixed |
| TB-001 to TB-004 | testbench | faults 2, 21, 24 and a latency gap not detected | checks TC01-C9, TC13-C7, TC10-C7, TC15-C4 each with a failing mutant; fault 27 on the iterative lane accepted (DEC-048) |
| EST-001 | area tables | every cell and flop counted twice | redone and calibrated (DEC-049): PERF 66 % to 58 %, four lanes 42 % to 56 % |
| (new, not in the ledger) | `reg_failcnt` | wrapped to zero instead of saturating | saturating counter in the staged form |

Fault campaign: 24 rows; 21 detected in the 2026-11-28 campaign, the other three closed by TB-001, TB-002 and TB-004.

## 11. Corrections to earlier statements

1. The area tables of the first reports counted every cell and flop twice; the figures in sections 4 and 5 are corrected
   (DEC-049, EST-001).
2. "At most 26 levels" was the AES batch core alone; the whole accelerator measured 31 to 35 (AES) and 40 to 66 (control).
3. "Encrypt-only round halves of 18 and 5 levels stay" is not confirmed on the whole accelerator (29 measured, section 7.5).

## 12. Open items and decisions

| ID | Item | Owner |
|---|---|---|
| TBD-009 / SIGNOFF-001 | Design Compiler run at 800 MHz, same library and constraints: WNS, area, longest paths | Designer |
| TBD-010 (decided 2026-12-04, partly superseded) | Depth program DEC-050 to DEC-052. The round choice for both directions was X1 plus X2; on 2026-12-05 the designer selected T2 with context. The specification still needs the matching decision and text | Designer |
| New | Skid register versus registered wrapper flags (section 7.2); record in DEC-052 if the skid stays | Designer |
| New | Measure the isolated S-box and lane against the whole accelerator for the encrypt-only profile (section 7.5) | Designer |
| A1 | Evaluate a compact S-box circuit (Boyar-Peralta, Maximov-Ekdahl; figures not checked) | Designer |
| TBD-001, TBD-004 | Library, corner and SDC values; SDC form of the synchronous clock mode | Integrator |
| ASM-013, ASM-014 | bytes per beat a power of two; CTR increment left to the synthesis adder | Designer |

## 13. Source documents

This report merges and supersedes, for reading, the following files in `doc/ht_aes_gcm_acc/`:

| File | Content merged here |
|---|---|
| `report_consolidated_timing_area_defects.md` | status table, baseline, options, defect ledger, bundles |
| `report_timing_and_area_options.md` | path families, option effects, profiles, product guide |
| `timing_area_analysis_800MHz.md` | the Design Compiler read-out, area method, option builds, DEC-047 finding |
| `report_logic_depth_below_20.md` | depth method, block and whole-design measurements, item list C1 to C8, D1 to D7 |
| `report_depth_both_directions.md` | X1, X2, T2, T1 round options for both directions |

Not merged (separate topic): `dma_out_partial_entry_cdc_analysis.md` (CDC analysis of DEC-047). Other sources: the
specification (sections 8.2, 13, 15, 20; DEC-040 to DEC-052, TBD-009, TBD-010, PPA-004, PPA-005, REQ-PERF-004, TEST-043 to
TEST-049; the comparison table is section 13.5.6.1), `verification/ht_aes_gcm_acc/bug_ledger.md`, `fault_results.md`,
`README.md`, and the depth scripts in `verification/ht_aes_gcm_acc/depth_tools/` (prototypes in `.../both_dir/`).
