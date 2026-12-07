# AES-GCM accelerator - acceptance simulation testbench

Specification-based testbench of `m_aesgcm_acc_axi_top` / `m_aesgcm_acc_apb_top`, written from
`doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACCELERATOR_HDS.md` v0.1, the register workbook
`doc/ht_aes_gcm_acc/aesgcm_regs.json`, the WaveJSON figures WF-001..WF-023 and the standards
IHI 0024D (APB4), IHI 0022H.c (AXI4) and SP 800-38D (GCM). No RTL was read while authoring it (rule
R-023); facts the specification leaves open are in `open_questions.md`.

**Status: nothing in this folder has been compiled or simulated yet.** All results, waveforms and
reviews are pending.

## Files

| File | Content |
|---|---|
| `tb_aesgcm_top.sv` | Testbench top: DUT instance (port list of spec 6.2), parameter checker, assertion module, waveform view, test dispatcher, final report |
| `tb_aesgcm_cfg.svh` | Build configurations (`TB_CFG_FULL` default, `TB_CFG_LINK`, `TB_CFG_MIN`, `TB_CFG_EXPORT`, `TB_CFG_LEGACY`) and overrides |
| `tb_aesgcm_regs.svh` | Register offsets and fields from the workbook; expected `aesgcm_cap` |
| `tb_aesgcm_decl.svh` | Shared declarations |
| `tb_aesgcm_probes.svh` | Placeholder macros `TB_PROBE_<NAME>` for internal signals named in the figures (see `probe_list.md`) |
| `tb_apb_requester.svh` | APB4 requester model (wait states by the completer, idle gaps, PPROT, PSLVERR) |
| `tb_axi_manager.svh` | AXI4 manager model (FIXED/INCR/WRAP, AxSIZE, BREADY/RREADY back-pressure, WLAST mismatch) |
| `tb_dma_model.svh` | DMA controller of the four-phase handshake (spec 6.3.4) over the AXI4 window or PIO |
| `tb_keymgr_clk.svh` | Key manager (side-load, spec 6.3.5), clock generators (async or sync ratios), reset sequencer |
| `tb_aesgcm_lib.svh`, `tb_aesgcm_helpers.svh` | Harness: PRNG, check bookkeeping, vector loading, software sequence of spec 11.2, data movement |
| `tb_aesgcm_tests_tc.svh`, `tb_aesgcm_tests_tc2.svh` | Integrated testcases TC-01..TC-15 with R-095 headers |
| `tb_aesgcm_tests_ft.svh` | Focused testcases FT-011..FT-036, FT-050 |
| `tb_aesgcm_wf.svh` | Waveform scenarios WF-001..WF-023 |
| `tb_aesgcm_assert.sv` | 107 clocked assertions (APB4 27, AXI4 34, DMA four-phase 24, spec/cross 22) |
| `tb_wf_view.sv` | Observation module whose ports are the rows of the figures (the dumped scope) |
| `tb_param_check_top.sv` | Elaboration tests TEST-025 / TEST-032 of `m_aesgcm_param_check` |
| `m_aesgcm_param_check.sv` | Existing verification-only parameter checker (unchanged) |
| `tb_files.f` | Testbench file list (paths from the repository root) |
| `gcm_ref.py` | Independent SP 800-38D model on top of `../ht_aes128_256/aes128_256_ref.py`, self-test with GCM test cases 1-4 and 13-16 |
| `gen_tb_vectors.py` | Writes `vectors/<ID>.hex` for every testcase and WF scenario |
| `vlsit_test_plan.md` | Function / requirement / testcase / check matrix, section 15.2 mapping, assertion plan |
| `fault_plan.md` | Fault per integrated testcase and its detecting checker (R-096) |
| `review_ledger.md` | Engineer review ledger, all fields PENDING (R-097) |
| `probe_list.md` | Probe macros, meaning and use |
| `open_questions.md` | Questions for the specification owner |
| `waveforms_sim/waveform_compare.md` | R-033 index, to be filled by the integrator |

## Prerequisites

```
cd verification/ht_aes_gcm_acc
python gcm_ref.py                 # model self-test (must print PASS)
python gen_tb_vectors.py          # writes vectors/*.hex (seed 1; --seed n for another vector set)
mkdir -p logs waveforms_sim waveforms_test
```

## Build with Verilator 5.053

Run from the repository root. The RTL file list `rtl/ht_aes_gcm_acc/filelist.f` already contains
`+define+VLSIT_SYNTHESIS`, so a build with it is the **synthesis branch**. The **metastable branch**
needs a copy of that file list without the `+define+VLSIT_SYNTHESIS` line (for example
`rtl/ht_aes_gcm_acc/filelist_sim.f`); never define `VLSIT_SYNTHESIS` on the command line for it.

```
# (a) main build, synthesis branch
verilator --binary --timing --trace -Wno-fatal -f rtl/ht_aes_gcm_acc/filelist.f \
  -f verification/ht_aes_gcm_acc/tb_files.f --top-module tb_aesgcm_top -Mdir obj_full_syn
# (a) main build, metastable branch
verilator --binary --timing --trace -Wno-fatal -f rtl/ht_aes_gcm_acc/filelist_sim.f \
  -f verification/ht_aes_gcm_acc/tb_files.f --top-module tb_aesgcm_top -Mdir obj_full_ms
# (b) CFG-LINK (APB wrapper)
verilator --binary --timing --trace -Wno-fatal +define+TB_CFG_LINK -f rtl/ht_aes_gcm_acc/filelist.f \
  -f verification/ht_aes_gcm_acc/tb_files.f --top-module tb_aesgcm_top -Mdir obj_link
# optional: +define+TB_CFG_MIN, +define+TB_CFG_EXPORT, +define+TB_CFG_LEGACY,
#           +define+TB_CLK_ASYNC=0 (sync), +define+TB_GHASH_PIPE=1, +define+TB_FIFO_RDREG=0 (no read stage),
#           +define+TB_AXI_DATA_W=128 +define+TB_AES_LANE_NUM=1 (TEST-036 Example 5)
```

If the RTL file list uses paths relative to its own folder, adjust the working directory or the
paths; `tb_files.f` is relative to the repository root. `--trace` is needed for the VCD files. If a
row of the view is missing in a VCD, add `--public-flat-rw`.

Probes: bind the `TB_PROBE_<NAME>` macros of `probe_list.md` with `+define+` and add
`+define+TB_PROBES_BOUND`; until then the probe-based assertions are reported as inapplicable.

## Run

Run the binary from `verification/ht_aes_gcm_acc` (vectors and waveform folders are relative), or pass
`+VEC_DIR=<path>`. Keep one log per run in `logs/`, named with the build, branch and seed.

```
cd verification/ht_aes_gcm_acc
B=../../obj_full_syn/Vtb_aesgcm_top
$B +TEST=ALL +SEED=1                         > logs/full_syn_all_s1.log      # full regression
$B +TEST=TC-01 +SEED=7                       > logs/full_syn_TC-01_s7.log    # one testcase
$B +TEST=TC +SEED=3                          > logs/full_syn_tc_s3.log       # integrated group
$B +TEST=WF-006                              > logs/full_syn_WF-006.log      # writes waveforms_sim/WF-006_axi_write.vcd
$B +TEST=TC-09 +SEED=2 +DUMP                 > logs/full_syn_TC-09_s2.log    # per-test VCD in waveforms_test/
M=../../obj_full_ms/Vtb_aesgcm_top
for n in 1 2 3; do $M +TEST=ALL +SEED=$n +AFIFO_MSYNC_SEED=$n > logs/full_ms_all_s$n.log; done
# synchronous build (+define+TB_CLK_ASYNC=0, -Mdir obj_sync): TEST-023 and WF-016
S=../../obj_sync/Vtb_aesgcm_top
for r in 1_1 3_2 4_1 1_4; do $S +TEST=TC-14 +CLK_RATIO=$r > logs/sync_TC-14_$r.log; done
$S +TEST=WF-016 +CLK_RATIO=3_2 > logs/sync_WF-016.log
```

Useful plusargs: `+APB_GAP=<n>`, `+AXI_WGAP=<n>`, `+AXI_BREADY_DLY=<n>`, `+AXI_RREADY_DLY=<n>`,
`+AXI_RAND_STRB`, `+DMA_ACK_DLY=<n>` (slow acknowledge: 8 or more), `+TBUS_PS=<n>`, `+TCORE_PS=<n>`,
`+TIMEOUT_MS=<n>`. Every random choice derives from `+SEED`; a run is replayed with the same build,
seed, plusargs and vector files.

Each log starts with `SIM-BRANCH: synthesis` or `SIM-BRANCH: metastable seed=<n>` (R-093), prints
`CHECK <id> PASS|FAIL` lines, one `==== RESULT <ID>: PASS|FAIL|SKIP` per testcase, the testcase summary,
the assertion table, and ends with `assertion failures: <n>, assertions never exercised: <m>`. The run
calls `$fatal` (non-zero exit) when a testcase fails, an assertion fails or, for `+TEST=ALL`, an
applicable assertion was never exercised. SKIP lines carry the reason from the specification.

Parameter legality (TEST-025, TEST-032): one lint run per set of `tb_param_check_top.sv`, for example
`verilator --lint-only +define+PC_LANE5 verification/ht_aes_gcm_acc/m_aesgcm_param_check.sv
verification/ht_aes_gcm_acc/tb_param_check_top.sv --top-module tb_param_check_top` must stop with the
checker message; `PC_LEGAL` (no define) must pass.

## Build notes (Windows, Verilator 5.053)

- The testbench tasks are inlined by Verilator into one very large C++ function. To keep the
  compile within memory, build from a copy of this folder in which every `task` header is followed by
  `/*verilator no_inline_task*/`, and add `-Wno-IMPURE --output-split 8000 --output-split-cfuncs 800`.
  The sources in this folder are not modified for that.
- Run the generated binary from this folder. A complete CFG-FULL run takes about 19 minutes.

## Regression results (2026-11-27, seed 1, Verilator 5.053, RTL of DEC-001 to DEC-039)

Every run is `+TEST=ALL`; a run exits with 0 only when no test fails, no assertion fails and no
applicable assertion is left unexercised (R-025). `SKIP` is a test that does not apply to the build.

| Build | Defines | PASS | FAIL | SKIP | Assertion failures | Never exercised |
|---|---|---|---|---|---|---|
| FULL (synthesis branch) | none | 49 | 0 | 5 | 0 | 0 |
| FULL, metastability model, seeds 1, 2, 3 | filelist without `VLSIT_SYNTHESIS`, `+AFIFO_MSYNC_SEED=n` | 49 each | 0 | 5 | 0 | 0 |
| LINK (APB wrapper) | `TB_CFG_LINK` | 33 | 0 | 21 | 0 | 0 |
| MIN | `TB_CFG_MIN` | 32 | 0 | 22 | 0 | 0 |
| LEGACY (no GCM) | `TB_CFG_LEGACY` | 10 | 0 | 44 | 0 | 0 |
| EXPORT (context export) | `TB_CFG_EXPORT` | 50 | 0 | 4 | 0 | 0 |
| AXI 128-bit, one lane | `TB_AXI_DATA_W=128 TB_AES_LANE_NUM=1` | 46 | 0 | 8 | 0 | 0 |
| Synchronous clocks 1:4 | `TB_CLK_ASYNC=0 +CLK_RATIO=1_4` | 49 | 0 | 5 | 0 | 0 |
| Synchronous clocks 3:2 | `TB_CLK_ASYNC=0 +CLK_RATIO=3_2` | 50 | 0 | 4 | 0 | 0 |
| TC-14 alone, ratios 1:1, 3:2, 4:1, 1:4, and WF-016 at 3:2 | `TB_CLK_ASYNC=0` | all PASS | 0 | 0 | 0 | not a full run |

`vlsit_sim_evidence.py cdc` (R-034) passes on the logs of the synthesis branch and of the three
metastability seeds. The simulations ran on a copy of this folder in which `/*verilator no_inline_task*/`
follows every task header (see Build notes); the committed sources are unchanged.

Not done yet: the waveform evidence of R-033 (dumps, WaveJSON and comparison with the specification
figure for every WF scenario: `vlsit_sim_evidence.py check` reports the missing files), the fault
detection run of `fault_plan.md` (R-096), the probe-based assertions (probes not
bound) and the engineer review (`review_ledger.md`, PENDING). Code coverage was measured on 2026-12-03 (next
section).

## Checks added on 2026-12-03 (defect ledger: `bug_ledger.md`)

| Check | What it adds | Build | Clean RTL | Mutant |
|---|---|---|---|---|
| TC01-C9 (first line) | a good pass 1 before `key_new`, then pass 2 must give PROTO_ERR | any GCM build | PASS | key_new term removed from the verified-context clear: FAIL |
| TC10-C7 and the last record of TC-10 | 12-block CTR message with acknowledge delay up to 15 bus clocks; the census counts the output FIFO entries that hold fewer blocks than lanes (12 of 12 observed) | `TB_PROBE_BIND` (+ `TB_PROBE_HAS_CTX`), more than one lane | PASS | count FIFO written with the full lane count: TC-10 FAIL |
| TC13-C7 | CORE key store (`reg_ld`, `reg_key`) is empty after a reset in the payload phase | `TB_PROBE_BIND` | PASS | key store without reset: FAIL (all other TC-13 checks PASS) |
| TC15-C4 (added 2026-12-04) | tail latency (last input beat to `o_int`) <= one-block formula + 3 X_c; unrolled lane only (`PARA_AES_ARCH` = 0) | any GCM build | PASS | fault 27 (64 idle core clocks before the length block): TC15-C4 FAIL, C1..C3 PASS |

The census also needs the build with `TB_PROBE_BIND`; the other builds run the same record (the new vectors move the
random data of the later records, so every build was rerun: default 49 / 0 / 5, CFG-800 async 49 / 0 / 5,
CFG-MIN with the options 32 / 0 / 22, probe-bound default and probe-bound sync + iterative 49 / 0 / 5, all with 0
assertion failures).

## Option builds on the final RTL (2026-12-03)

All with the CFG-800 options (`TB_GHASH_MUL_IMPL=1 TB_AES_ARCH=1 TB_AES_SBOX=1 TB_AES_SPLIT=1 TB_AES_KSI=1`),
`+TEST=ALL +SEED=1`, after DEC-047 (block-count FIFO).
Rerun on 2026-12-04 with the final testbench and vectors (new TC-10 record, TC10-C7, TC13-C7, TC01-C9); same results.
Rerun again at 01:48 on 2026-12-04 on the testbench with TC15-C4 (logs `logs/cfg_g1_1.log` EXPORT, `cfg_g2_1.log`
LEGACY, `cfg_g3_1.log` AXI128, `cfg_g4_1..3.log` metastability seeds 1..3): same numbers, 0 assertion failures.

| Build | Defines added | PASS | FAIL | SKIP | Assertion failures | Never exercised |
|---|---|---|---|---|---|---|
| EXPORT (context export) | `TB_CFG_EXPORT` | 50 | 0 | 4 | 0 | 0 |
| LEGACY (no GCM) | `TB_CFG_LEGACY` | 10 | 0 | 44 | 0 | 0 |
| AXI 128-bit, one lane | `TB_AXI_DATA_W=128 TB_AES_LANE_NUM=1` | 46 | 0 | 8 | 0 | 0 |
| Metastability model, seeds 1, 2, 3 | filelist without `VLSIT_SYNTHESIS`, `+AFIFO_MSYNC_SEED=n` | 49 each | 0 | 5 | 0 | 0 |

`vlsit_sim_evidence.py cdc` passes (synthesis run plus seeds 1, 2, 3). Resource-reduction profiles of 2026-12-04 (`logs/cfg_m0_1..3.log` CFG-800-LITE, `cfg_m1_1..3.log` CFG-800-MIN, both `TB_CFG_MIN` with the CFG-800 options and `TB_AES_DIR=1` for MIN): 32 / 0 / 22 for each of seeds 1, 2, 3, 0 assertion failures, none unexercised; unrolled CFG-800-PERF options (`cfg_pf_1.log`): 49 / 0 / 5. The metastability model also wraps the
synchronizers of the block-count FIFO (`u_afifo_cnt`). Sync + iterative builds (TC-10 included) are listed in
`doc/ht_aes_gcm_acc/timing_area_analysis_800MHz.md`, section 7.

## Logic-depth program (2026-12-05)

Cuts of REQ-PERF-004 in the RTL (registered configuration and length checks, registered counter flags in `cnt_dn`,
the GHASH flop `reg_last`, the flat error priority in `m_aesgcm_seq`) were each checked before the full regression:

| Check | Result |
|---|---|
| `cnt_dn` flags against the exact model (iverilog co-simulation, 3 seeds, 3 M cycles each, with mutants) | 0 differences, mutants caught |
| `reg_last` against `(reg_sidx + 1 == reg_scnt)` (iverilog model, 2 M random cycles) | 0 differences |
| Error priority, old chain against the flat form (exhaustive, 512 input combinations) | 0 differences |

Regressions on the final RTL of that day (`+TEST=ALL`, CFG-800-LITE options, seeds 1 and 2; `logs/cfg_w0_1.log`,
`cfg_w1_1.log`, `cfg_wpf_1.log`):

| Build | PASS | FAIL | SKIP | Assertion failures | Never exercised |
|---|---|---|---|---|---|
| `TB_CFG_MIN` with the options, seed 1 | 32 | 0 | 22 | 0 | 0 |
| the same with `TB_AES_DIR=1`, seed 2 | 32 | 0 | 22 | 0 | 0 |
| unrolled perf options (`TB_AES_ARCH=0`), seed 1 | 49 | 0 | 5 | 0 | 0 |

The depth measurements follow the method of `depth_tools` (Yosys with yosys-slang, ABC area mapping to 2-input gates,
levels counted from flop to flop). A run whose final ABC script adds `balance` gives the same control depth, 22 levels.

## Code coverage (2026-12-03)

Requested target: at least 70 %. Method: Verilator 5.053 `--coverage-line` (line and branch points; the toggle
build adds `--coverage-toggle`), one `+TEST=ALL +SEED=1` run per build, merged with `covsum.py` (a source point is
covered when any instance in any run was hit; only elaborated code is counted, so a branch of a generate block that
a build does not elaborate is not in that build's denominator). Files counted: the RTL of `rtl/ht_aes_gcm_acc` and
`rtl/ht_aes128_256` plus the library FIFO modules they instantiate, including the generated CSR; library cells excluded.

| Builds merged | Line | Branch | Toggle |
|---|---|---|---|
| Default (4 lanes, asynchronous) | 94.9 % (636/670) | 88.4 % (981/1110) | not measured |
| Default + CFG-800 (iterative, composite, split, KSI 1, Karatsuba) | 95.9 % (699/729) | 89.4 % (1055/1180) | not measured |
| Default + CFG-800 + synchronous PIPE 1 + Karatsuba | **95.9 % (748/780)** | **89.6 % (1111/1240)** | not measured |
| CFG-800, toggle build | 95.9 % (632/659) | 89.0 % (993/1116) | **78.9 % (63647/80678)** |

Re-measured on the final testbench (2026-12-04; probe-bound builds, the same three configurations, with TC10-C7,
TC13-C7 and the new TC01-C9 line): line 95.9 % (748/780), branch 89.8 % (1113/1240), 49 / 0 / 5 and 0 assertion
failures in each of the three builds.

Final re-measure after the TC15-C4 edit (2026-12-04, all on the final testbench): default 94.9 % line / 88.6 % branch;
+ CFG-800 95.9 % / 89.6 %; + sync PIPE 1 + Karatsuba **95.9 % (748/780) / 89.8 % (1113/1240)**; toggle build (CFG-800,
probe-bound) line 95.9 %, branch 89.2 %, **toggle 78.7 % (62865/79868, counted per instance)**. Each of the builds gave
49 / 0 / 5 and 0 assertion failures; CFG-MIN 32 / 0 / 22 and CFG-LINK 33 / 0 / 21, also 0 assertion failures. The
fault 27 mutant fails TC15-C4 on this testbench.

Every module is at 86 % line or better (lowest: `m_aesgcm_ctx` 86 %, `m_aesgcm_dma_ch` 86 %). The toggle total
includes the generated CSR (40 %, many write-only configuration bits); `m_aesgcm_xing_bdl` (28 %) and
`m_aesgcm_ctx` (40 %) are the lowest modules. Not covered: unreachable defaults of `case` statements and error
branches of `m_aesgcm_bus_ctl` and `m_aesgcm_seq` listed by `python covsum.py --lines <file> <dat...>`. No waiver was
written. Rebuild: Verilator with `--coverage-line` (`--coverage-toggle`), link `verilated_cov.cpp`, run with
`+verilator+coverage+file+<path>`, then `python covsum.py <dat files>`.

## Probes and waveform evidence

`tb_probe_bind.svh` binds the probe placeholders of `probe_list.md` to the RTL (build with
`+define+TB_PROBE_BIND`, plus `+define+TB_PROBE_HAS_CTX` when the build has the context engine; not for
CFG-LEGACY). Three probes are not exposed by the RTL and read 0: `OUT_FIFO_LEVEL`, `GHASH_PP_VALID`,
`GHASH_EXP_LANE`. With the binding the probe assertions run (INT-01, POL-03, SEC-01, SEC-02, XING-01, XING-02, and the
probe checks of FT-030 and FT-031): the probe-bound FULL run (seed 1) gives 49 PASS, 0 FAIL, 0 assertion
failures and no assertion left unexercised. The first probe-bound run showed 4 failures of INT-01 in TC-13;
they came from the testbench: after a BUS-domain reset the shadow of `aesgcm_irq_en` was cleared only when the
task returned, 128 ns after the DUT register was reset (fixed in `do_reset` and `do_reset_one`).

`+TEST=WF-nnn` writes `waveforms_sim/<figure stem>.vcd` (git-ignored, regenerate it). `wfevidence.py <repo>
<waveforms_sim> <waveform_compare.md>` converts each window to WaveJSON and SVG with the tools of the
skill and screens the order of the first transitions against the figure of the specification; the
rows marked DIFFERENT are the screening result and still need the analysis of rule R-026 by the designer.

## Assertion classes

An assertion failure counts in `assertion failures`. APB-17 (PSLVERR low outside the last cycle of a
transfer) is a rule that IHI0024D 3.4 only recommends; its violations are listed as `REC` in the
assertion table and in `ASSERT RECOMMENDED` lines and are not failures (decision of 2026-11-27).

## Evidence layout

| Folder / file | Content | Owner |
|---|---|---|
| `logs/` | one log per build, branch, testcase group and seed | integrator |
| `waveforms_sim/<figure stem>.vcd` | window of WF-nnn (synthesis branch), plus `.json` and `.svg` rendered with the same stem | integrator |
| `waveforms_sim/waveform_compare.md` | MATCH / DIFFERENT / NOT-SIMULATED per WF row with notes (R-033, R-090) | integrator |
| `waveforms_test/<ID>_seed<n>.vcd` | per-testcase waveform (R-097), `+DUMP` | integrator |
| `review_ledger.md` | reviewer, date, hashes, findings, disposition per testcase and waveform | verification engineer |
| `fault_plan.md` | fault-injection results on a disposable DUT copy (R-096) | integrator |

A failing check or assertion whose cause is not clear is analyzed with the table of section 5 of the
testbench guide (specification text, RTL behavior, test, candidates) and the designer decides before
the RTL or the test is changed (R-026).
