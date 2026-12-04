# DMA output condition with partial output entries: problem, options and CDC analysis (DEC-047)

Date: 2026-12-03. Scope: `m_aesgcm_fifo_out`, `m_aesgcm_unpack` (`PARA_AES_LANE_NUM` > 1).

## 1. Problem

The DMA output channel raises its request when the output FIFO already holds the bytes of one burst (or of
all the remaining bytes), so that the bus never reads a beat that is not there. The unpacker reads only the
head entry of the FIFO. For the entries behind the head it assumed that every entry holds N blocks
(N = `PARA_AES_LANE_NUM`), except the last one of a message.

That assumption is false. The bus-side packer writes an early entry when the beat stream has been idle for
16 BUS clocks while completed blocks wait (DEC-026, needed so that a message that pauses is not held in the
packer and for the suspend rule). The core then writes an output entry with the same number of blocks. So the
output FIFO can hold entries of 1, 2 or 3 blocks in the middle of a message.

Observed (Verilator, 4 lanes, synchronous clocks, iterative AES lane, DMA input with acknowledge delays): the
first output entry of a 5-block message held 2 blocks, the unpacker counted 4, the request for a 16-beat burst
rose with 32 bytes present, the DMA read zeros for the missing beats, and the next request rose with nothing
left (assertion DMA-OUT-11 and wrong output bytes). It passes in the other builds only because their early
entries do not fall at the same moment; it is a limitation of the original design.

## 2. Options

| Option | What it does | CDC | Cost | Verdict |
|---|---|---|---|---|
| A. No early entries | Packer writes an entry only when it is full or the segment ends | None | None | Rejected: deadlock when software pauses inside a message and waits for output; breaks DEC-026 and the suspend rule |
| B1. Block-count FIFO (chosen) | A second library FIFO carries the block count of every entry; the unpacker keeps the exact count | One more FIFO crossing of the same kind as CDC-004 (library, already checked) | 3-bit FIFO of the same depth, only for N > 1 | Chosen |
| B2. Cumulative block counter through a handshake bundle | Core counter, snapshot sent by `m_aesgcm_xing_bdl` | Handshake crossing | Counter and bundle | Rejected: the snapshot lags, and a flush or load needs a marker to restart the counter on both sides |
| B3. Cumulative block counter in Gray code | Counter crosses by two-flop synchronizers | Needs single-bit changes | Counter | Rejected: the counter jumps by up to 4 per entry, which is not a Gray sequence, so it is not CDC-safe |
| B4. Read-ahead buffer | Unpacker reads entries ahead into its own buffer and counts them | None | One burst of flops (256 bytes) | Rejected: area, against the 50 % goal |
| B5. Pointer exposure of the library FIFO | Unpacker reads the write pointer and a per-entry count array | Library FIFO changes | Library change | Rejected: shared library, changes a checked module |
| C. PIO read waits for the beat | PREADY low while the beat is not ready | None | CSR change | Rejected: the generated CSR has a fixed PREADY timing and pops at the read event; needs a generator feature |

## 3. Chosen design

```
CORE domain                                  BUS domain
 entry write ---------------------------->  data FIFO (CDC-004) ---- head entry ----> unpacker
 count = highest set bit of mask + 1 ----->  count FIFO (CDC-008) -- count, 2 regs --> reg_known
```

* `m_aesgcm_fifo_out` writes the count (3 bits) into a second library FIFO, in the same clock as the data
  entry and only when the data FIFO accepts it (`i_wr_en & ~o_full`). Same depth, same software reset
  (`~i_flush_core`), same kind of FIFO (`m_vlsit_afifo_top` or `m_vlsit_sfifo_top`) as the data FIFO.
* `m_aesgcm_unpack` reads the count FIFO as soon as it is not empty, passes the count through two BUS-clock
  registers and adds it to `reg_known`; it subtracts the block count of the head entry when the entry is
  popped. The bytes held are `(reg_known << log2(bpb)) - bytes of the head entry already moved`, plus the beat
  buffer. The condition rises when the bytes needed are all present.
* One lane: every entry has one block, so the old occupancy method is exact and is kept (no count FIFO).

## 4. CDC argument

1. **Same structure as the data FIFO.** The count FIFO is the library FIFO with the same pointers, the same
   two-flop synchronizers and the same Gray coding. No new crossing circuit exists; the data-before-pointer
   rule of the library holds for the count the same way it holds for the entry.
2. **Visibility order.** The two FIFOs have separate pointer synchronizers, so the count of an entry and the
   entry itself can become visible in the BUS domain one BUS clock apart, in either order. The two registers
   in front of the adder make the count count after the entry is visible, never before (the difference is at
   most one clock, the delay is two). An over-estimate would again let the request rise early.
3. **A pop before its count.** If the entry is popped before its count is added, `reg_known` is negative
   (most significant bit set). The held bytes are then taken as zero, so the condition is only later.
4. **No overflow of the count FIFO.** The writer stops when the count FIFO reaches `PARA_FIFO_DEPTH - 2`
   entries (`o_full_thr`), so the entries of the clocks in flight always fit. The unpacker reads the count FIFO
   whenever it is not empty, so its occupancy returns to zero; no deadlock is possible from this stop.
5. **Software reset (flush).** Both FIFOs use `~i_flush_core`, and `o_flush_busy` is the OR of both busy
   flags. The unpacker clears `reg_known` on its own flush. In addition `reg_known` is set to zero whenever the
   data FIFO is empty, the count FIFO is empty and no count is in the two registers: then no block is held, so
   a drift (counts of entries removed by the core-side reset after the bus-side flush, or a stale entry left
   by software) disappears by itself.
6. **Synchronous clocks.** The synchronous FIFO is used for both FIFOs; the same argument applies with its
   registered pointer transfer.
7. **Constraints.** Same as CDC-004: asynchronous clock groups (EXC-001) for `PARA_CLK_ASYNC` = 1 and the
   related-clock constraints of TBD-004 for 0. The count FIFO adds its own pointers and synchronizers to the
   crossing list of the CDC tool; the library cells are the dont-touch cells of CDC-004.

## 5. Cost

For N > 1: one FIFO of 3 bits and `PARA_FIFO_DEPTH` entries (two pointers, two synchronizers of the pointer
width, the array), the two count registers, a 9-bit adder and a few comparators in the unpacker, and one less
divider-free threshold path (the occupancy threshold is not used when N > 1). For N = 1 nothing is added.

## 6. Verification

| Check | Result |
|---|---|
| TC-10 (DMA output, several bursts and acknowledge delays) with synchronous clocks and the iterative lane, which failed before | PASS; TEST-ALL seeds 1 and 5 in the same build: 49 / 0 / 5, 0 assertion failures (2026-12-03, final RTL) |
| Default build seeds 1 and 7; async iterative CFG-800; sync PIPE 1 + iterative | 49 / 0 / 5, 0 assertion failures, none unexercised |
| Line coverage of the new count path (`m_aesgcm_unpack` 93 %, `m_aesgcm_fifo_out` 100 %) | measured with the Verilator line and branch coverage runs of the same date |

Not covered yet: an SDC/CDC tool run with the added crossing, formal proof of `reg_known` against the sum of
the FIFO contents, coverage of the negative `reg_known` path.
