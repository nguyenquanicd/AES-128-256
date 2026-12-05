# AES-GCM accelerator: timing and area analysis of the 220 MHz synthesis, and the options for 800 MHz and half the area

Date: 2026-12-03. Source: `reports.zip` (117 reports of Synopsys Design Compiler X-2025.06-SP5, design
`m_ftel_aes_wrap`, phases COMPILE, COMPILE_INCR_1, COMPILE_INCR_2, FINAL).

**What is measured and what is not.** Sections 1 to 3 are read from the reports. The area and depth figures of
sections 5 and 6 are **Yosys generic estimates** (2-input gate equivalents, `abc` area mapping), calibrated to the
Design Compiler areas of the AES core, of GHASH and of the rest of the design in the same reports (method in section 5);
they are not library numbers and they do not close timing. **Correction of 2026-12-04:** the tables of the first
version of this report counted every cell and flop twice; sections 4.1, 5 and 6 are redone (DEC-049 of the specification). The sign-off number is a Design Compiler run of the changed RTL with the same library, corner and
constraints (open item TBD-009 of the specification). The functional results of section 7 are simulation results.

## 1. What was synthesised

| Item | Value (from the reports) |
|---|---|
| Wrapper and instance | `m_ftel_aes_wrap`, instance `u_ftel_aesgcm_acc` of `m_ftel_aesgcm_acc_axi_top` (renamed copy of `m_aesgcm_acc_axi_top`) |
| Parameters (from the module names) | 1 AES lane, GCM enabled, GHASH architecture 1 (one parallel multiplier, digit 16, no pipe), 2 context slots, FIFO depth 16, AXI data width 32 |
| Library and corner | GF22FDX 7.5T 116CPP, BASE and HPK, SSG 0.72 V, -40 C |
| Clocks | `i_aes_aclk`, `i_aes_clk`, `i_aes_pclk`, each 4545.45 ps (**220 MHz**), mutually asynchronous, uncertainty 200 ps |
| Result | WNS 0.00 (setup met at 220 MHz; the compile stops optimising at slack 0, so the depths below are not minimal depths) |
| Area | **143 745 um2**: combinational 116 834, sequential 26 762 (18 692 flops) |

## 2. Area by block (COMPILE_INCR_2)

| Block | Area um2 | Share |
|---|---:|---:|
| `m_aes128_256_batch_top` (AES core) | 104 872 | 73.0 % |
| - `m_aes128_256_lane_array` (14 unrolled rounds, forward and inverse cipher, table S-boxes) | 78 929 | 54.9 % |
| - `m_aes128_256_key_expand` (all 15 round keys in one combinational cloud) | 20 903 | 14.5 % |
| - round-key and control registers | about 5 000 | 3.5 % |
| `m_aesgcm_ghash` (ARCH 1, one 128 x 128 multiplier) | 13 844 | 9.6 % |
| Rest: context slots 4 889, sequencer and key select 3 352, crossings and FIFOs 12 518, CSR 3 185, bus 823 | about 25 000 | 17 % |

Target "50 % of the present size": **at most 71 900 um2**.

## 3. Timing: path families against the 800 MHz budget

Budget at 800 MHz: 1250 ps - 200 ps uncertainty - about 95 ps clock-to-Q - about 45 ps setup = **about 900 ps of
logic, roughly 30 mapped cells**.

| # | Path family | Arrival ps | Cells | Root cause | Fix (decision) |
|---|---|---:|---:|---|---|
| 1 | `reg_key` -> `reg_round_keys` | 4327 | 158 | all 40 or 52 key words in one clock, 10 or 14 chained S-box levels | iterative key expansion, `PARA_AES_KEY_EXP_ITER` (DEC-045) |
| 2 | `u_unpack/reg_rem`, Gray synchronisers -> `reg_dma_cond`, `reg_thr` | 3908 | 85 | the DMA condition **divides** by the entry size | divider-free threshold (DEC-046) |
| 3, 4 | `reg_decipher` -> `pipe_lane/reg_stage_data`, `reg_feedback` | 3173 / 2691 | 49 / 43 | one round per stage with two table S-boxes and both mixers selected by `reg_decipher` | composite S-box, round split, one mixer for both directions, direction option (DEC-042, 043, 044) |
| 5, 6 | `u_pack/reg_blk_fill` -> `u_axi_win`, `o_aes_axi_wready` | 2656 | 30 | `o_beat_ready` is a long function of the block fill, the entry counter and the FIFO flag | registered room-for-a-beat flag (DEC-046) |
| 7 | `reg_dat_rem`, `reg_aad_rem` -> status bundle | 2550 | - | 32-bit subtract and compare chains | registered zero flags (DEC-046) |
| 8 | CSR, clock-gate enables | below 2500 | - | long but not critical at 800 MHz | none |

None of these is a false path: the 220 MHz closure hides them.

## 4. Options (all default to today's behaviour; every legal combination gives bit-identical results)

| Parameter | Values | Purpose |
|---|---|---|
| `PARA_AES_ARCH` | 0 unrolled pipeline, 1 iterative lane | iterative: one round of hardware per lane, reused for all rounds |
| `PARA_AES_SBOX_IMPL` | 0 table, 1 composite field GF((2^4)^2) | S-box about 4 times smaller; shared inversion for both directions |
| `PARA_AES_RND_SPLIT` | 0, 1 | round in one or two clocks (stages); two halves of 22 and 13 levels |
| `PARA_AES_KEY_EXP_ITER` | 0 (whole schedule in one clock), 1 to 13 | key-expansion steps per clock |
| `PARA_AES_DIR_MODE` | 0 both, 1 encrypt only, 2 decrypt only | GCM, CTR, CFB, OFB, ECB/CBC encryption need the forward cipher only; the other direction is rejected with `CFG_ERR`; 2 is illegal with GCM |
| `PARA_GHASH_MUL_IMPL` | 0 schoolbook, 1 Karatsuba | parallel GHASH multiplier, bit-identical |

### 4.1 Architecture analysis: which optimisation does what

| Question | Finding |
|---|---|
| Where is the area? | 73 % in the AES core, and inside it about 0.5 M gate equivalents of S-box tables (16 forward and 16 inverse per stage x 14 stages) plus the 40/52-word key cloud |
| Does the composite S-box alone reach 50 %? | No: the unrolled pipeline keeps 128 flops per stage; with the split round it has 28 stages (9 970 flops, 14 300 um2) |
| Why split the round? | A whole round with the composite S-box is 41 levels (iterative) and the table S-box round 28 levels with 49 mapped cells in the reports; half a round is 22 and 13 levels, below the 30-cell budget |
| Why one mixer for both directions? | InvMixColumns = MixColumns after a pre-step (u = 4(a0+a2), v = 4(a1+a3), then a0+u, a1+v, a2+u, a3+v); this removes the second mixer and the direction fan-out of 128 bits per stage |
| Why iterative key expansion? | The combinational expander is 158 cells; one step per clock is one S-box level (26 two-input levels); two steps per clock are 48 levels and do not reach 800 MHz |
| What does the iterative lane cost? | Throughput: one block per lane every 2L + 1 clocks (21 for AES-128, 29 for AES-256) instead of one per clock; 1 lane at 800 MHz gives 4.9 Gb/s (AES-128) against 28.2 Gb/s of the 220 MHz design; 4 lanes give 19.5 Gb/s |
| GHASH rate matching | Iterative lanes make the AES rate N blocks per 21 clocks, so GHASH ARCH 0 with digit 8 (1 lane) or 32 (4 lanes) keeps up and costs 2 700 um2 instead of 13 800 um2 |
| GHASH multiplier | Karatsuba (`m_aesgcm_clmul`, 8-bit schoolbook base) and a closed-form reduction: 30.3 k GE against 66.4 k GE for ARCH 1 (-54 %), 190 k against 331 k for four multipliers; depth 23 against 21 (ARCH 1), 37 against 35 (ARCH 2, too deep for 800 MHz) |

## 5. Estimated area and depth (Yosys, calibrated to the Design Compiler run)

Method. Yosys 0.69 with the yosys-slang front end elaborates the whole accelerator (`rtl/ht_aes_gcm_acc/filelist.f`,
top `m_aesgcm_acc_apb_top` or `m_aesgcm_acc_axi_top`, parameters by `-G`), keeps the hierarchy, `synth`, then
`abc -g AND,NAND,OR,NOR,XOR,XNOR,ANDNOT,ORNOT,MUX`, and the counts are read from the last `stat` block only. Gate
equivalents: AND, OR, ANDNOT, ORNOT 1.5; NAND, NOR 1; XOR, XNOR, MUX 2.5; NOT 0.5. The cells are grouped into the AES core
(`m_aes128_256_*`), GHASH (`m_aesgcm_ghash*`, `m_aesgcm_clmul`, `m_aesgcm_hpow`) and the rest, and each group is
calibrated to the Design Compiler run of the 220 MHz design: AES core 104 872 um2 (0.191 um2 per gate equivalent),
GHASH 13 844 um2 (0.200), rest 25 029 um2 (0.069), 1.43 um2 per flop (26 762 um2 over 18 692 flops). The model counts
18 933 flops for that design (1.3 % from the report). The factor of the rest group comes from a difference, so a total carries about
plus or minus 5 000 um2. The depth (`ltp`) is in 2-input levels of the area-mapped netlist.

AES core, 1 lane unless stated:

| Core options | GE | Flops | Area um2 | Depth |
|---|---:|---:|---:|---:|
| 220 MHz design | 508 k | 5 823 | 104 900 (DC) | 188 |
| Unrolled, composite, split, 1 step, both directions | 200 k | 9 970 | 52 500 | 37 |
| Unrolled, composite, split, 1 step, encrypt only | 143 k | 9 970 | 41 500 | 37 |
| Iterative, composite, split, 1 step, both | 42.8 k | 2 725 | 12 100 | 35 |
| Iterative, composite, split, 1 step, encrypt only | 39.1 k | 2 725 | 11 400 | 36 |
| Iterative, composite, no split, 1 step | 41.5 k | 2 724 | 11 800 | 41 |
| Iterative, composite, split, 2 steps | 46.5 k | 2 725 | 12 800 | 49 |
| Iterative, table S-box, no split, 1 step | 61.9 k | 2 724 | 15 700 | 37 |
| Iterative, composite, split, 1 step, 2 lanes | 64.6 k | 3 119 | 16 800 | 35 |
| Iterative, composite, split, 1 step, 4 lanes | 107.8 k | 3 907 | 26 200 | 38 |

The deepest path of the iterative cores (35 to 36) is the 32-bit CTR counter increment written as `+`: the area-mapped
netlist is a ripple chain, a timing-driven Design Compiler run maps it to a fast adder. The longest paths of the
blocks themselves are 22 (substitution half), 13 (mixing half) and 26 (one key-expansion step).

GHASH (one instance with registers):

| GHASH | GE | Flops | Area um2 | Depth |
|---|---:|---:|---:|---:|
| ARCH 0, digit 8 / 16 / 32 | 8.1 k / 11.9 k / 20.0 k | 780 | 2 700 / 3 500 / 5 100 | 12 |
| ARCH 1 schoolbook (220 MHz design) | 66.4 k | 389 | 13 800 (DC 13 844) | 21 |
| ARCH 1 Karatsuba | 30.3 k | 389 | 6 600 | 23 |
| ARCH 1 Karatsuba, `PARA_GHASH_PIPE` = 1 | 57.7 k | 518 | 12 300 | 29 |
| ARCH 2, 4 multipliers, schoolbook / Karatsuba | 331 k / 190 k | 644 | 67 300 / 38 900 | 35 / 37 |

## 6. Presets, resource-reduction profiles and the estimated result

Whole accelerator, one lane and GHASH ARCH 0 digit 8 unless stated, AXI wrapper unless stated (the APB wrapper is about
100 um2 smaller), share of 143 745 um2:

| Profile | AES core | GHASH | Rest | Total um2 | Share | AES rate at 800 MHz |
|---|---:|---:|---:|---:|---:|---|
| 220 MHz design (DC) | 104 900 | 13 800 | 25 000 | 143 700 | 100 % | 1 block per clock at 220 MHz = 28 Gb/s |
| **CFG-800** (iterative, composite, split, 1 step) | 11 800 | 2 700 | 25 000 | **39 500** | **27 %** | 4.9 Gb/s AES-128, 3.5 AES-256 |
| CFG-800 with GHASH ARCH 1 Karatsuba | 11 800 | 6 400 | 25 000 | 43 200 | 30 % | same |
| **CFG-800-LITE** (no context slot, FIFO depth 8) | 11 800 | 2 700 | 16 000 | **30 500** | **21 %** | same |
| **CFG-800-MIN** (LITE, `PARA_AES_DIR_MODE` = 1) | 11 000 | 2 700 | 16 000 | **29 700** | **21 %** | same |
| CFG-800, 4 lanes, GHASH ARCH 0 digit 32 | 26 000 | 6 100 | 49 100 | 81 200 | 56 % | 19.5 Gb/s AES-128, 14.1 AES-256 |
| CFG-800, 4 lanes, no slot, FIFO depth 8, encrypt only (APB) | 22 600 | 6 100 | 29 200 | 58 000 | 40 % | same |
| **CFG-800-PERF** (unrolled, composite, split, 1 step, GHASH ARCH 1 Karatsuba) | 51 900 | 6 400 | 25 000 | 83 400 | 58 % | 1 block per clock = 102 Gb/s |
| CFG-800-PERF, no slot, FIFO depth 8, encrypt only (APB) | 40 800 | 6 400 | 16 000 | 63 200 | 44 % | same |

Effect of each reduction, measured one at a time on CFG-800 (AXI, both directions, 39 500 um2 as the start):
no context slot (`PARA_GCM_CTX_NUM` = 0) -5 300 um2; FIFO depth 16 to 8 -3 700 um2; encrypt only -800 um2 (iterative lane;
-11 000 um2 in the unrolled lane); AXI to APB, policy C instead of A, synchronous clocks, no round split and GHASH digit
4 each change the total by less than 0.5 %.

**Use case: GCM and CTR with AES-128 and AES-256, encryption and decryption.** GCM encryption and decryption and CTR use
only the forward cipher, so `PARA_AES_DIR_MODE` = 1 keeps all of them for both key sizes; only ECB and CBC decryption
are lost (`CFG_ERR`). CFG-800-MIN is the profile for this use, 29 700 um2, 21 % of the 220 MHz design (-79 %). If ECB or CBC
decryption is needed, CFG-800-LITE costs 800 um2 more. The price of both is the AES rate (one block per 21 clocks for
AES-128, 29 for AES-256 per lane), the loss of suspend and resume, and a FIFO capacity of 8 blocks per direction; a DMA
burst that needs more entries is a `CFG_ERR` at start (DEC-024). No parameter removes the ECB, CBC, CFB and OFB logic.

Reading: the 50 % area goal is met by the one-lane iterative profiles (21 % to 30 %); with four lanes it needs the
reductions (40 %, against 56 %); the unrolled pipeline needs them too (44 %, against 58 %), because it holds 9 970 flops
for 28 stages. The rest group is 25 000 um2 in the DC run and 16 000 um2 with the reductions, and it is the largest block
left in the small profiles (CSR about 1 500 flops, the two bundle crossings about 1 900, the two FIFOs about 2 350, the
sequencer about 1 060). The price of the iterative lane is the AES rate; even four lanes (19.5 Gb/s) stay below the 28 Gb/s of
today's unrolled lane at 220 MHz, so a product that needs that rate keeps CFG-800-PERF.

Estimated timing of CFG-800: key expansion step 26 levels, substitution half 22, mixing half 13, GHASH ARCH 0 12 or
ARCH 1 Karatsuba 23, unpacker, packer and sequencer paths without dividers or long compare chains. All of them are
inside the 30-level budget of section 3 (the budget is in mapped cells, the depth in 2-input levels, so the margin is
larger than it looks); the final number needs the Design Compiler run.

## 7. Verification status (2026-12-03, on the final RTL: rule check clean, lint 0 errors)

| Check | Result |
|---|---|
| Composite S-box, forward and inverse, 256 inputs | 0 mismatches |
| AES-core regression (known-answer vectors, random, latency and throughput checks), rerun on the final RTL: unrolled composite split KSI 1 (B1); iterative composite split KSI 2 (C2) and KSI 1 encrypt only / decrypt only (D1, H8); iterative composite KSI 3, KSI 0 (E3, H7); iterative composite split KSI 13, 4 lanes (E4); iterative table KSI 1, 4 lanes (F5); unrolled composite KSI 0, 4 lanes (K0); unrolled composite KSI 2 decrypt only (D2); 4 lanes unrolled split KSI 2 encrypt only (G6) | all 0 failures; a build that lacks a direction rejects the messages that need it with `CFG_ERR` (the directed protocol checks, which use the forward cipher, are skipped in the decrypt-only build) |
| GCM acceptance regression (TEST-ALL, 54 tests; 55 since FT-050 and the read stage of DEC-053, not re-measured for this build), default build | 49 pass, 0 fail, 5 skip, 0 assertion failures |
| GCM, Karatsuba GHASH | 49 / 0 / 5, 0 assertion failures |
| GCM, CFG-800 options (iterative, composite, split, KSI 1) + Karatsuba | 49 / 0 / 5, 0 assertion failures |
| GCM, unrolled split KSI 2 + Karatsuba | 49 / 0 / 5, 0 assertion failures |
| GCM, CFG-800 options + `PARA_AES_DIR_MODE` = 1 (found a missing check: the wrapper did not reject ECB/CBC decryption with `CFG_ERR`; fixed in `m_aesgcm_bus_ctl`) | 49 / 0 / 5 after the fix, 0 assertion failures |
| GCM, GHASH PIPE 1 + Karatsuba, synchronous clocks, default AES | 49 / 0 / 5, 0 assertion failures |
| GCM, CFG-MIN and CFG-LINK with the iterative options | 32 / 0 / 22 and 33 / 0 / 21, 0 assertion failures |
| GCM, **synchronous clocks with the iterative AES lane** (4 lanes), after DEC-047 | TC-10 PASS; TEST-ALL seeds 1 and 5: 49 / 0 / 5, 0 assertion failures (before DEC-047: TC-10 failed, assertion DMA-OUT-11); see section 7.1 |
| GCM, default build, seeds 1 and 7; asynchronous iterative CFG-800 (seed 1); synchronous PIPE 1 + iterative (seed 1), all after DEC-047 | 49 / 0 / 5, 0 assertion failures, no assertion left unexercised |

### 7.1 Resolved finding: DMA output condition and partial output entries (DEC-047)

Found with the new iterative lane in a build with synchronous clocks (4 lanes, FIFO depth 16, DMA channels, slow
DMA acknowledge). The waveform showed the cause: the first output entry of a 5-block message holds only 2 blocks
(an early entry of the idle flush, DEC-026), but `m_aesgcm_unpack` computed the DMA output condition on the
assumption that "entries before the last one of a message are full" (the comment is in the original RTL too). The
request therefore rose with 16 beats announced while the FIFO held fewer, the DMA read zeros for the missing
beats, and the next request rose with nothing left to move.

This was not caused by the timing options. It was a limitation of the original design that the slower iterative
lane made visible. The designer chose option (b): the output side counts the blocks of every entry. Options
(a) (no early entries: deadlock when software pauses inside a message, breaks DEC-026) and (c) (PIO read waits:
the generated CSR has a fixed PREADY timing) were rejected. The implementation is a block-count FIFO that runs
beside the output data FIFO (`m_aesgcm_fifo_out`, `m_aesgcm_unpack`, DEC-047, CDC-008) and exists only for more
than one lane. The CDC analysis, the rejected alternatives and the proofs are in
`dma_out_partial_entry_cdc_analysis.md`.

Option builds run on 2026-12-03 on the final RTL (CFG-800 options: iterative lane, composite S-box, split, KSI 1,
Karatsuba), TEST-ALL: EXPORT 50 / 0 / 4; LEGACY 10 / 0 / 44; AXI 128-bit, one lane 46 / 0 / 8; asynchronous clocks
with the metastability model, seeds 1, 2 and 3: 49 / 0 / 5 each; all with 0 assertion failures and no assertion left
unexercised. `vlsit_sim_evidence.py cdc` (R-034) passes on the synthesis log and the three metastability logs of the
option build; the model also covers the synchronizers of the block-count FIFO (DEC-047). Code coverage of the new
modules is in `verification/ht_aes_gcm_acc/README.md` (final testbench, 2026-12-04: line 95.9 %, branch 89.8 %, toggle 78.7 %); the options, the defect ledger and the selection guide are summarised in `report_timing_and_area_options.md`.

Not done: Design Compiler sign-off (the designer's run), formal equivalence of the S-box netlist.

## 8. Changes outside the parameters (behaviour unchanged)

| Module | Change |
|---|---|
| `m_aesgcm_unpack` | divider-free DMA threshold (registered bytes per entry, nested ceiling identity); needs the bytes per beat to be a power of two (ASM-013) |
| `m_aesgcm_bus_ctl` | shorter DMA and status conditions |
| `m_aesgcm_pack` | registered room-for-a-beat flag for `o_beat_ready` |
| `m_aesgcm_seq` | registered zero flags for the length counters |
| `m_aes128_256_batch_core` | iterative key-expansion hook, direction check, direction option |
| testbenches | `tb_aes128_256_batch.sv` waits for ready after a key change when the key expansion is iterative and expects `CFG_ERR` for the direction that is not built; `tb_aesgcm_*` take the build defines `TB_GHASH_MUL_IMPL`, `TB_AES_ARCH`, `TB_AES_SBOX`, `TB_AES_DIR`, `TB_AES_SPLIT`, `TB_AES_KSI`; the TC-15 latency bound includes the option terms of spec 13.2 |

Specification: sections 8, 8.3, 13.1 to 13.3, 14.2, 15.2, 19 and 20 (DEC-040 to DEC-046, ASM-013, ASM-014, TBD-009).
