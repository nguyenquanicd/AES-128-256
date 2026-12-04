# AES-GCM accelerator: research on logic depth below 20 levels (proposal, not implemented)

Date: 2026-12-04. Specification version stays 0.1 Draft. Nothing in the RTL was changed for this report.
Goal asked by the designer: every register-to-register path of the accelerator at **fewer than 20 logic levels**
(so that 19 or less), as a further step beyond the 800 MHz options of `report_timing_and_area_options.md`.

## 1. Result in six lines

1. **Correction of an earlier statement.** The figure "every path at most 26 levels" of the first reports was
   measured on the AES batch core alone. On the whole accelerator (CFG-800, APB wrapper, flattened) the same
   flow gives **31 to 35 levels in the AES core** and **40 to 66 levels in the control logic** (section 3).
   The control figure is inflated by ripple-carry chains that a timing-driven synthesis rebuilds, but the paths
   are real structure: 32-bit subtracts, adds and compares in single clock cycles.
2. **AES datapath.** Below 20 is reachable and measured at block level: encrypt-only round halves are
   18 and 5 levels, a forward-only S-box is 16, a key-expansion step is 20 (S-box 16 plus 4). Builds with both
   directions need one more cut (the round halves are 24 and 13, 37 levels in total).
3. **Control logic.** About 40 source lines with wide arithmetic (64 arithmetic cells, section 4) cause every path above 40 levels. They can be removed
   with registered flags, counters that are updated in two small steps, and values computed once at message start.
4. **Cost (estimate, not measured).** About +600 to +1 000 um2 in the iterative profiles (2 to 3 % of 30 000 um2)
   and one clock more per round only in the builds with both cipher directions.
5. **Not done here:** no RTL change, no regression, no Design Compiler run (TBD-009). Every "after" depth in
   section 5 is an estimate; the "before" depths are measured.
6. **Decision needed from the designer:** TBD-010 (section 7).

## 2. Method

* Flow (script `verification/ht_aes_gcm_acc/depth_tools/depth_run.py`): yosys-slang `read_slang -f
  rtl/ht_aes_gcm_acc/filelist.f --top m_aesgcm_acc_apb_top` with the CFG-800 parameters (`PARA_AES_ARCH` 1,
  `PARA_AES_SBOX_IMPL` 1, `PARA_AES_RND_SPLIT` 1, `PARA_AES_KEY_EXP_ITER` 1, `PARA_GHASH_ARCH` 0, digit 8),
  `synth -flatten`, `abc -g AND,NAND,OR,NOR,XOR,XNOR,ANDNOT,ORNOT,MUX`, `write_json`.
* Depth per endpoint (`depth_endpoints.py`): longest topological path in 2-input cells from any flop output or input
  port to every flop input, grouped by register name. Path trace: `depth_trace.py`. Block level: `depth_module.py`.
  Wide arithmetic inventory of the RTL: `depth_arith_sites.py` (cells `$alu`, `$macc`, `$div` of width 8 or more
  with the source line).
* Tried and without effect on the whole-design numbers: ABC with a balancing and rewriting script, and the Kogge-Stone
  adder map of Yosys (`+/choices/kogge-stone.v`): the deepest path stayed at 64 to 66. So the figures are a property
  of the RTL structure, not of the adder choice of one flow.
* Unit: 2-input levels of an area-mapped netlist. One mapped library cell is roughly 1.5 to 2 of these levels (the
  900 ps budget of 800 MHz is about 30 mapped cells, section 2 of the first report). **"Below 20 levels" here is
  therefore stricter than the 800 MHz budget and gives a margin of about 1.5 times;** it is not a timing result.

## 3. Measured depths now (before any change)

### 3.1 Blocks (measured stand-alone, same flow)

| Block | Depth | Cells | Note |
|---|---:|---:|---|
| S-box, table | 14 (both directions), 11 (one direction) | 2 228 / 1 206 | too large (about 6 times the composite) |
| S-box, composite, forward only | 16 | 299 | used by the key expansion (`PARA_AES_SBOX_DIR` = 1) |
| S-box, composite, forward and inverse shared | 19 | 373 | used by the round in builds with both directions |
| Round half A (substitution), both directions | 24 | 6 312 | S-box 19 plus direction selects (ShiftRows, key side) |
| Round half A, encrypt only (`PARA_AES_DIR_MODE` = 1) | 18 | 4 749 | already below 20 |
| Round half B (mixing and key), both directions | 13 | 3 120 | inverse MixColumns |
| Round half B, encrypt only | 5 | 1 390 | |
| Key-expansion step (prototype `proto_key_step.sv`), chain of XORs | 20 | | forward S-box 16 plus 4 |
| Same with the XORs rewritten as prefix XORs | 21 | | no gain: ABC already flattens the XOR chain |
| GHASH multiplier ARCH 0 digit 8 | 12 | | from the first report |
| GHASH multiplier ARCH 1 with Karatsuba | 23 | | from the first report; above 20 |

### 3.2 Inside the whole accelerator (CFG-800, flattened)

| Endpoint group (registers) | Depth | What drives the depth (from the trace) |
|---|---:|---|
| `u_xing_sts.reg_hold` (status bundle to the bus side) | 66 | the context image `i_img_live` contains `reg_aad_tot - reg_aad_rem` and `reg_dat_tot - reg_dat_rem` (`m_aesgcm_seq.sv:743`): two 32-bit subtracts in one cycle, ripple of about 2 levels per bit, followed by a mux |
| `u_seq.reg_aad_nz`, `reg_dat_nz`; `u_ctx` image | 48 to 56 | the same subtract chain and the byte counters `reg_aad_rem`, `reg_dat_rem` (`:905`, `:907`) |
| `u_pack.reg_seg_rem`, `reg_avail`, `reg_room`, `reg_ent*`, `reg_beat*` | 40 to 50 | `reg_seg_rem < w_take` compare and `reg_seg_rem - w_take` (`m_aesgcm_pack.sv:110`, `:227`), 32 bits |
| `u_unpack.reg_rem`, `reg_blk_idx`, `reg_beat_fill`, `reg_need_*` | 40 to 52 | the same pattern (`m_aesgcm_unpack.sv:141`, `:212`) and a divide by 3 (`:342`) |
| `u_bus_dom.o_err_code`, `i_in_active`, `o_err_core`, `i_obeat_*` | 40 to 50 | `fmt_in` and `fmt_out` multiply `blk_cnt * bpb` and compare it with the 32-bit remaining length (`m_aesgcm_fmt_in.sv:63`, `m_aesgcm_fmt_out.sv:61`, `:70`); `bus_ctl` divide by 3 (`m_aesgcm_bus_ctl.sv:381`) |
| FIFO read data and Gray pointers (`u_afifo`) | 41 to 47 | library module `common_rtl`; not traced in this study |
| `batch_core.reg_feedback`, `reg_ctr_exhausted` | 43 to 47 | status bundle bits plus the 33-bit counter add `f_ctr_add` (`m_aes128_256_batch_core.sv:219`) |
| AES `part_a.i_state` (state into the round) | 35 | starts at `reg_mode`: a 5-level control decode (OR, NOR, MUX) selects the direction in front of the S-box, then S-box 19 and the half A logic |
| AES `reg_round_keys`, S-box input of the key step | 31 to 32 | key step 20 plus the decode of the round-key write index (`reg_kidx`, 28) and the key-size select |
| GHASH ARCH 0 `gen_ser.reg_busy`, `reg_sidx`, `reg_scnt` | 29 to 32 | control counters, not the multiplier (12) |

## 4. Wide arithmetic sites that cause the long control paths

`depth_arith_sites.py` lists 64 arithmetic cells of width 8 or more in CFG-800; the distinct sites in the RTL are:

| Site (file:line) | Operation | Width | Proposal (section 5) |
|---|---|---:|---|
| `m_aesgcm_seq.sv:743` (two) | `aad_tot - aad_rem`, `dat_tot - dat_rem` in the status bundle | 32 | C1 |
| `m_aesgcm_seq.sv:905, 907, 946, 948` | remaining-length counters minus bytes, `reg_ctr + count`, `reg_out_rem - bytes` | 32 | C2 |
| `m_aesgcm_seq.sv:880` | `reg_failcnt + 1` | 32 | C2 (the count already saturates, TEST-029; a saturation flag from the low bits removes the 32-bit carry) |
| `m_aesgcm_pack.sv:110, 227` | `reg_seg_rem < take`, `reg_seg_rem - take` | 32 | C2 |
| `m_aesgcm_unpack.sv:141, 212` | `reg_rem < take`, `reg_rem - take` | 32 | C2 |
| `m_aesgcm_unpack.sv:319, 320, 337, 342`; `m_aesgcm_bus_ctl.sv:365 to 407` | burst arithmetic, entries needed, **divide by 3** | 9 to 10 | C4 |
| `m_aesgcm_fmt_in.sv:63`; `m_aesgcm_fmt_out.sv:61, 70` | `blk_cnt * bpb` and compare with the remaining length | 32 | C3 |
| `m_aesgcm_ctx.sv:218, 221, 227` | slot word address `WORD_W * reg_cnt` (constant multiply) | 34 | C5 |
| `m_aesgcm_key_sel.sv:78, 142` | key-wait timeout counter and compare | 16 | C6 |
| `m_aes128_256_batch_core.sv:219` | CTR increment `base + 0..4` | 33 | D5 |
| `m_aes128_256_batch_core.sv:415 to 424`; `m_aesgcm_tag.sv:35` | variable shifts (CFB segment, tag mask) | 8 to 128 | D6 |

## 5. Proposals

Each line says what to change, the measured depth now, the estimated depth after, the price and the risk. "Estimated"
means derived from the block measurements above, not measured on changed RTL.

### 5.1 AES datapath

| ID | Change | Now | After (estimate) | Price | Risk |
|---|---|---:|---:|---|---|
| D1 | Register the direction and mode decode: one flop per lane for "inverse cipher" and one-hot mode flags, loaded when the batch starts, instead of decoding `reg_mode` in front of the S-box every cycle | 35 at `part_a.i_state` | 30 (removes the 5-level decode) | a few flops | low: same behavior, fewer glitches on the select |
| D2 | **Three-phase round** (deepened, with a better cut and a tower-basis alternative, in `report_depth_both_directions.md`) for builds with both directions (`PARA_AES_RND_SPLIT` = 2): cut the round inside the composite S-box between the two halves of the GF(2^4)^2 inversion; phases: select, add key, input map and first half of the inversion / second half, output map and inverse mixing, split by the measured 24 and 13 levels | 24 and 13 (37 in total) | about 14 to 17 per phase (37 divided by 3 is 12.3 plus cut overhead) | latency per block 2L + 1 to 3L + 1 (AES-128 21 to 31 clocks, AES-256 29 to 43); about 200 flops per lane for the cut; 16 bytes times about 12 bits | medium: changes the latency formula of spec 13.2 and the TC-15 tail bound; GHASH digit 8 needs 16 clocks per block and still keeps up |
| D2b | Encrypt-only builds (CFG-800-MIN, GCM and CTR): no new phase; optionally move the input XOR and ShiftRows into half B to balance 18 and 5 | 18 and 5 | 12 and 11 (margin only) | none | low |
| D3 | Alternative to D2: separate forward and inverse S-boxes (no sharing), so half A is the encrypt-only 18 plus one direction mux | 24 | 19 to 20 (borderline) | about 210 more cells per S-box, 16 S-boxes, about +1 000 um2 | low; not recommended alone because it only just reaches 19 |
| D4 | **Key expansion in two clocks per step**: clock 1 registers the substituted word (S-box 16 plus the key-size select) and the old words; clock 2 does the XOR chain and the write. With `PARA_AES_RND_SPLIT` = 1 a round takes 2 clocks, so one step per 2 clocks costs no throughput | 31 | about 17 (clock 1) and about 8 (clock 2) | about 160 flops; batch input closed for about 2L + 2 clocks after a key change instead of L + 2 | medium: changes the key-change latency (spec 13.2 key term) |
| D4b | One-hot or shift-register write index for `reg_round_keys` instead of a decoded counter (`reg_kidx`) | 28 | about 6 | 15 flops | low |
| D5 | CTR counter: add the increment in two 16-bit halves with a registered carry (the iterative lane needs a new counter value only every 21 or 29 clocks), or keep the next value precomputed in a register | 43 to 47 | about 10 | 33 flops | low; the unrolled lane consumes one value per clock and needs the precomputed form |
| D6 | CFB segment mask and tag mask: replace the variable shift by a decoded one-hot and a masked OR (only 8 segment sizes and 5 tag lengths exist) | one 7-level shifter on a 128-bit path | about 4 levels | negligible | low |
| D7 | GHASH ARCH 0 digit 8 stays (12 levels); a build that wants ARCH 1 must use a registered Karatsuba middle term (23 to about 16) | 23 | about 16 | 128 flops | medium; not needed for the iterative profiles |

### 5.2 Control logic

| ID | Change | Now | After (estimate) | Price | Risk |
|---|---|---:|---:|---|---|
| C1 | **Status bundle without subtract:** keep `reg_aad_done` and `reg_dat_done` as counters that increase by the same byte count that `rem` decreases by, so the bundle needs no `tot - rem` | 66 | below 20 (bundle path becomes a plain register-to-register copy) | 64 flops, or 0 if `tot` is dropped from the image and only `done` is kept (needs a look at what software reads) | low; also removes the longest path of the whole design in this flow |
| C2 | **Byte counters in two parts:** a 7-bit low part updated every clock (the take or the decrement is at most 64) with a registered borrow, and the high part updated one clock later; a registered flag "at least 64 left" replaces the 32-bit compare `rem < take` | 40 to 56 | about 12 | about 30 flops per counter, 5 counters | medium: corner cases at the borrow clock; needs a directed test of lengths 63, 64, 65, 2^k plus 1 and a formal check that `hi:lo` equals the reference counter |
| C3 | `fmt_in` and `fmt_out`: replace `blk_cnt * bpb` (3-bit by 5-bit) by a shift selected by `bpb_log2` and compare only when the registered flag "at least 64 left" is set | 40 to 50 | about 10 | none | low |
| C4 | Divide by 3 and the entry arithmetic of `bus_ctl` and `unpack`: the values depend only on static configuration and the burst size, so register `w_in_need`, `w_need_ent` at message start (two cycles of evaluation, checked before the first beat) or use a 64-entry table | 40 to 52 | 0 in operation (register to register) | 20 flops | low |
| C5 | Context slot address: one-hot word select or a shift-register word counter instead of `WORD_W * reg_cnt`; the live-image read (`i_img_live`) registered in one stage. Not needed in profiles without a slot (`PARA_GCM_CTX_NUM` = 0: LITE and MIN) | 45 to 53 | about 10 | about 1 000 flops if the image is registered in full, so use the one-hot select only | medium |
| C6 | Key-wait timeout: a down-counter with a registered zero flag instead of `cnt >= i_keywait` | 16-bit compare | about 4 | 1 flop | low |
| C7 | GHASH serial control (`reg_busy`, `reg_sidx`, `reg_scnt`): one-hot or registered terminal-count flags | 29 to 32 | about 8 | about 10 flops | low |
| C8 | Library `common_rtl` Gray FIFO: registered empty and full flags computed from the next pointers; read-data mux in two levels | 41 to 47 | about 12 | few flops | medium: library module shared by other IP, own regression needed |

### 5.3 What is expected for each profile

| Profile | Needed items | Expected worst path | Cost over the profile |
|---|---|---:|---|
| CFG-800-MIN (encrypt only) | D1, D4, D4b, D5, D6, C1 to C4, C6, C7, C8 | 17 to 19 | +600 to +900 um2 (estimate), latency formula changes only for the key change |
| CFG-800-LITE (both directions) | the same plus D2 | 17 to 19 | +800 to +1 000 um2, one more clock per round |
| CFG-800 (two slots, FIFO 16) | the same plus C5 | 17 to 19 | +900 to +1 100 um2 |
| CFG-800-PERF (unrolled) | D5 (precomputed), C1 to C4, C6 to C8; D2 per stage if both directions; the unrolled lane has one round per stage and needs the three-phase cut in every stage | depends on D2 | the unrolled lane gets a deeper pipeline: latency up by one stage per round |

## 6. Order of work (proposal)

1. **Step 1, no change of the latency formulas:** C1, C3, C4, C6, C7, D1, D6, D4b. Expected worst path about 25 (D4 and D5 still open).
   Run the existing regression of the profiles (bit-identical results required) and the depth tools.
2. **Step 2, counters:** C2, D5, C8. Expected worst path about 20 to 22.
3. **Step 3, two cuts that change latency:** D4 (key step) and, for builds with both directions, D2 (three-phase round);
   update spec 13.2 (latency of key change and per block), TEST-027, TEST-043 and the TC-15 bound.
4. **Gate:** add TEST-046 (depth of every endpoint at most 19 with `depth_endpoints.py`, and `depth_arith_sites.py`
   reports no carry chain wider than 8 bits in a single-cycle path); then the Design Compiler run of TBD-009.

## 7. Open points for the designer (settled on 2026-12-04 by DEC-050 to DEC-052; see HDS 13.5)

* TBD-010: decide to run steps 1 to 3 (the spec is not changed in behavior until you decide; section 13.5 of the
  HDS records the proposal and the measured depths).
* Is the status image read by software as `done` or as `remaining`? C1 depends on what the CSR and the context
  restore need (checked by reading `m_aesgcm_ctx` and the CSR map before any edit).
* `reg_failcnt` (32 bits, saturating per TEST-029): may the saturation limit be lowered to 65 535? That would shorten the carry; otherwise C2 applies to it as to the other counters.
* Accept the longer block time of the three-phase round (31 and 43 clocks) for builds with both directions? The
  encrypt-only profile (GCM and CTR) does not need it.
* Library `common_rtl` (C8): change allowed, or a wrapper in this IP?

## 8. What this study cannot show

* No Design Compiler result: the unit is 2-input levels of an area-mapped netlist (TBD-009).
* "After" depths are estimates from block measurements; the control items are estimated from the structure only.
* The FIFO of `common_rtl` was not traced; only its depth was measured.
* Boyar and Peralta publish a depth-16 forward S-box circuit and Maximov and Ekdahl (IACR TCHES 2019) circuits
  optimised for speed; the project forward composite S-box already measures 16 here, so a replacement was not needed
  for the target (sources: [Boyar and Peralta](https://rd.springer.com/content/pdf/10.1007/978-3-642-30436-1_24.pdf),
  [Maximov and Ekdahl](https://eprint.iacr.org/2019/802)); their depth figures were not checked for this report.
