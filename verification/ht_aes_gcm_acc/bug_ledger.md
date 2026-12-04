# AES-GCM accelerator: defect ledger (2026-12-03)

This is the list that "all bugs fixed" refers to: every defect found or left open in the work of the 800 MHz and
half-area task, in the RTL, in the testbench and in the fault campaign. Each row names the evidence.

| ID | Where | Defect | Status | Evidence |
|---|---|---|---|---|
| BUG-001 | RTL `m_aesgcm_bus_ctl` | With `PARA_AES_DIR_MODE` = 1 (encrypt only) an ECB or CBC decrypt message was not rejected with `CFG_ERR` (and the same for mode 2) | Fixed (direction check added, ERR-001 updated) | TC-11 recovery records, build with `TB_AES_DIR=1`: 49 / 0 / 5 |
| BUG-002 | RTL `m_aesgcm_unpack` | The DMA output condition assumed that every output entry behind the head holds all lanes; the idle flush of the packer (DEC-026) writes early entries, so the request rose before the beats existed (assertion DMA-OUT-11, wrong data) | Fixed by DEC-047 (block-count FIFO, CDC-008) | TC-10 PASS in the build that failed (sync clocks, iterative lane, 4 lanes); mutant that writes the full lane count for every entry: TC-10 FAIL (C1, C4, C6, assertion DMA-OUT-11 twice) |
| BUG-003 | RTL `m_aes128_256_batch_core`, `key_expand_iter`, GCM `filelist.f` | Rule-check errors (P21 `int`, CMT-05 long comments) and lint MODMISSING for the new AES sub-modules | Fixed | rule check PASS, lint 0 errors on both tops |
| TB-001 | Testbench TC-01 | Fault 2 (`key_new` does not invalidate the verified context) was not detected (fault_results row 2) | Fixed (good pass 1 before `key_new`) | clean RTL TC01-C9 PASS; mutant FAIL @95691927 |
| TB-002 | Testbench TC-13 | Fault 21 (CORE key store without reset) was not detected (row 20) | Fixed (probe check TC13-C7 on `reg_ld` and `reg_key`, probe-bound build) | mutant: TC13-C7 FAIL, every other TC-13 check PASS; clean: PASS |
| TB-003 | Testbench TC-10 | No test forced early output entries; BUG-002 showed only in one build | Fixed (record of 12 blocks, acknowledge delay 15, census of the entries written to the output FIFO, check TC10-C7) | probe-bound builds: default and sync + iterative, 12 of 12 entries of the directed message held fewer blocks than lanes, output = model, 0 assertion failures |
| TB-004 (was LIM-001) | Testbench TC-15 (fault_results row 24) | Fault 27 (64 idle core clocks before the length block) passed the PERF-001 start-to-DONE bound (it has about 128 core clocks of slack at 280 bytes) | Fixed for the unrolled AES lane (`PARA_AES_ARCH` = 0); limitation kept for the iterative lane | New check TC15-C4 measures the tail: time from the last input beat to the rising edge of `o_int`, bound = `perf001_core(key size, 0, 16)` core clocks + 3 X_c crossings (spec 13.2 one-block term, no extra requirement). Clean RTL: PASS in every unrolled build; fault 27 mutant: TC15-C4 FAIL, C1..C3 PASS (build `cfg_f4`, 2026-12-04). For the iterative lane (`PARA_AES_ARCH` = 1) the compute backlog of earlier blocks lies behind the last input beat and exceeds one block time, so the one-block bound does not hold there and C4 is not applied (the start-to-DONE check C1/C2 stays). Measured on the iterative lane (CFG-800 options, 2026-12-04, builds `cfg_f7` mutant and `cfg_f8` clean): the mutant adds 0.50 µs (2.09 to 2.59 µs) to record 1 and 0.83 µs (3.43 to 4.26 µs) to record 2, and both stay inside the PERF-001 bound that spec 13.2 gives for that lane (4.25 and 7.33 µs, mutant), so on the iterative lane fault 27 is a delay that the specified latency budget allows and TC-15 passes, clean and mutant. Detecting it there would need a tighter latency requirement than spec 13.2 states. Designer decision 2026-12-04: accept this scope, no spec or testbench change. |

Status: every defect above is fixed and verified. TB-004 is closed with the scope stated in its row (fault 27 detected on
the unrolled lane; on the iterative lane it stays inside the latency budget of spec 13.2, accepted by the designer on
2026-12-04).

## Sign-off item (not a defect)

| ID | What | Owner | Evidence now |
|---|---|---|---|
| SIGNOFF-001 (was OPEN-001) | Design Compiler timing and area numbers of the 800 MHz and half-area options | Designer, with the DC license | all numbers in `timing_area_analysis_800MHz.md` are Yosys estimates; a DC run is outside the tools of this environment |
