# AES RTL Project

## English

This repository contains four AES RTL implementations and an optional [DES / Triple DES extension](#des--triple-des-option) of the AES-GCM accelerator. Each implementation has its own RTL, specification or design notes, and verification assets. The high-throughput designs use independent golden models and keep testbench code outside the RTL filelists.

| Design | RTL | Description | Specification / notes | Verification |
|---|---|---|---|---|
| Single-block AES-128 | `rtl/single_aes128/` | Iterative AES-128 core with ECB, CBC, CFB, OFB and CTR | [Design notes](doc/single_aes128/README.md) | [Single AES-128 verification](verification/single_aes128/README.md) |
| High-throughput AES-128 | `rtl/ht_aes128/` | Pipelined, parameterized batch core for AES-128 | [AES-128 specification](doc/ht_aes128/AES128_ECB_CBC_CFB_OFB_CTR_Design_Specification.md) | [HT AES-128 verification](verification/ht_aes128/README.md) |
| High-throughput AES-128/AES-256 | `rtl/ht_aes128_256/` | Pipelined batch core with run-time AES-128/AES-256 selection | [AES-128/AES-256 specification](doc/ht_aes128_256/AES128_AES256_ECB_CBC_CFB_OFB_CTR_Design_Specification.md) | [Dual-key verification](verification/ht_aes128_256/README.md) |
| AES-GCM accelerator | `rtl/ht_aes_gcm_acc/` | APB4 / AXI4 / DMA accelerator that wraps the dual-key core and adds AES-GCM and GMAC, enabled by `PARA_AES_GCM_EN` (all six legacy modes stay available) | [AES-GCM specification](doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACCELERATOR_HDS.md), [RTL notes](rtl/ht_aes_gcm_acc/README.md) | [AES-GCM verification](verification/ht_aes_gcm_acc/README.md) |
| DES / Triple DES option of the accelerator | `rtl/ht_aes_gcm_acc_des/` | Adds single DES and Triple DES (ECB, CBC, CTR) beside AES, behind new top modules; for legacy data | [DES option specification](doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACC_DES_OPTION_HDS.md) (draft 0.1, delta to the AES-GCM specification) | [`verification/ht_aes_gcm_acc_des/`](verification/ht_aes_gcm_acc_des/) |

The AES-GCM accelerator was developed on the branch `feature/aes-gcm-acc` and is merged into `master`. Its status (2026-12-05): specification check PASS; RTL rule check and Verilator lint PASS; the specification-based testbench (107 assertions plus the functional testcases and waveform scenarios) passes in the builds LINK, MIN, LEGACY, EXPORT, FULL, AXI 128-bit with one lane, synchronous clocks (ratios 1:1, 3:2, 4:1, 1:4), the resource profiles CFG-800-LITE and CFG-800-MIN and, with the metastability model, FULL with three seeds, with 0 failed checks, 0 assertion failures and no assertion left unexercised. The fault-detection run detected 21 of 24 injected faults, the simulated waveforms are compared with the specification figures, and code coverage is 95.9 % line, 89.8 % branch and 78.7 % toggle. The defects found are recorded in `verification/ht_aes_gcm_acc/bug_ledger.md` (all closed) and as decisions in specification section 20 (DEC-025 to DEC-052). 800 MHz and area-reduction options are implemented and verified in simulation; timing closure is not shown (it needs the Design Compiler run, TBD-009). The logic-depth program (REQ-PERF-004, at most 19 levels) is in progress: control cones measure 22 levels and the AES datapath 26 to 27, so the target is not reached yet. Not done: the engineer review (PENDING), the remaining depth cuts and the Design Compiler run. Start with the [final report](doc/ht_aes_gcm_acc/report_aes_gcm_accelerator_final.md); details: [verification README](verification/ht_aes_gcm_acc/README.md).

### AES-GCM accelerator top level

The accelerator has two top modules in `rtl/ht_aes_gcm_acc/`. Both are structural, take the same parameters and differ only in the data window.

| Top | Interfaces | Use |
|---|---|---|
| `m_aesgcm_acc_apb_top` | APB4 completer (CSR and 32-bit programmed-I/O data port), DMA request/acknowledge handshake (input and output), one interrupt, key side-load, secure-only pin, DFT pins | Small MCU: all data goes through the APB port or the external DMA |
| `m_aesgcm_acc_axi_top` | Everything above plus an AXI4 subordinate data window (32, 64 or 128-bit data) | SoC subsystem: bulk data through AXI4 bursts |

Two clock domains: BUS (`i_clk_bus`, APB, AXI, DMA handshake, CSR) and CORE (`i_clk_core`, AES core and GCM datapath). `PARA_CLK_ASYNC` = 1 builds asynchronous crossings (Gray-code FIFOs, four-phase handshakes, reset synchronizers); 0 builds the cheaper related-clock crossings. Each domain has its own reset input.

```text
APB4 / AXI4 / DMA / IRQ / key side-load                    (BUS clock)
        |
  generated CSR (25 registers)  --  m_aesgcm_bus_dom: bus control, PIO path, 2 DMA channels, AXI window
        |
  m_aesgcm_xing: 5 bundle crossings (configuration, command, status, word request, word response)
                 + input and output data FIFOs                (clock-domain crossing)
        |
  m_aesgcm_core_dom                                           (CORE clock)
        sequencer, key select, input/output formatters, GHASH (+ H powers), tag unit,
        context slots / export  --  wraps the unchanged m_aes128_256_batch_top
```

| Parameter | Values (default) | Meaning |
|---|---|---|
| `PARA_AES_GCM_EN` | 0 or 1 (1) | 1 builds the GCM logic (GHASH, tag, J0, policies); 0 leaves a plain ECB/CBC/CFB/OFB/CTR accelerator |
| `PARA_AES_LANE_NUM` | 1 to 4 (1) | 128-bit AES block lanes processed in parallel |
| `PARA_GCM_REL_POLICY` | 0, 1 or 2 (0) | Plaintext release policy: 0 = A (verify the tag first in pass 1, release plaintext in pass 2), 1 = C (release as produced, tag checked at the end), 2 = both, selected per message |
| `PARA_GHASH_ARCH`, `PARA_GHASH_DIGIT_W`, `PARA_GHASH_PIPE` | 0 to 2 (1), 4 to 64 (16), 0 or 1 (0) | GHASH multiplier area/speed trade-off: digit-serial, single parallel or aggregated, digit width, feed-forward pipeline stage |
| `PARA_GCM_CTX_MODE`, `PARA_GCM_CTX_NUM` | 0 or 1 (0), 0 to 4 (2) | Suspend/resume context storage: internal slots, or export and import through the CSR |
| `PARA_KEY_SIDE_EN` | 0 or 1 (0) | Builds the key side-load port that lets an external key manager supply the key |
| `PARA_CLK_ASYNC` | 0 or 1 (1) | Asynchronous or related BUS and CORE clocks |
| `PARA_FIFO_DEPTH` | 8 to 256 (16) | Entries of each data FIFO |
| `PARA_AXI_DATA_W`, `PARA_AXI_ID_W`, `PARA_AXI_ADDR_W` | 32/64/128 (32), 1 to 8 (4), 12 to 32 (16) | AXI window widths (AXI top only) |

AES-128 or AES-256 is selected at run time through the registers. GCM supports 96-bit IVs and tags of 96 to 128 bits; the IV is supplied by software and the other authenticated modes (CCM, XTS, CMAC) are outside the scope. Illegal parameter values are reported by the verification-only checker `verification/ht_aes_gcm_acc/m_aesgcm_param_check.sv`. Details: the [specification](doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACCELERATOR_HDS.md) and the [RTL notes](rtl/ht_aes_gcm_acc/README.md).

## DES / Triple DES option

DES and Triple DES (TDEA) are **withdrawn standards** (FIPS 46-3 in 2005, SP 800-67 Rev. 2 in 2024). The option exists to read and interoperate with legacy payment, network and storage data. NIST still allows TDEA for decryption, key unwrapping and MAC verification of already protected data; a decrypt-only build (`PARA_DES_DIR_MODE` = 2) rejects every encryption request. Do not use it to protect new data.

The option has its own top modules, `m_aesgcm_des_acc_apb_top` and `m_aesgcm_des_acc_axi_top`, in `rtl/ht_aes_gcm_acc_des/`. Each wraps the matching accelerator top and adds an APB decoder, a DES register window and a second interrupt `o_int_des`. The AES registers stay at 0x0000-0x0FFF; the DES registers are at 0x1000-0x10FF. The folder also holds modified copies of some accelerator modules, so `rtl/ht_aes_gcm_acc/` is unchanged. Both enables default to 0, which leaves a plain AES accelerator with no DES logic.

| Parameter | Values (default) | Meaning |
|---|---|---|
| `PARA_DES_EN` | 0 or 1 (0) | Builds single DES selection |
| `PARA_TDES_EN` | 0 or 1 (0) | Builds Triple DES selection (three-key and two-key) |
| `PARA_DES_DIR_MODE` | 0, 1 or 2 (0) | 0 encrypt and decrypt, 1 encrypt only, 2 decrypt only |
| `PARA_DES_RND_CLK` | 1 or 2 (1) | DES rounds per core clock |
| `PARA_DES_KS_MODE` | 0 or 1 (0) | Key schedule generated during the rounds, or stored |
| `PARA_DES_KCHK_EN` | 0 or 1 (1) | Key checks: weak keys, degenerate key bundle, 2^20-block usage limit (flags and interrupt; processing continues) |

Status (2026-12-07): RTL rule check PASS and parameter elaboration check clean; Verilator `-Wall` lint reports only unused-signal, empty-pin and name-hiding warnings. The standalone core testbench passes in 10 configurations and the integration testbench (APB top, expected values from independent DES and AES models) passes in 8 configurations. With both enables 0 the accelerator testbench gives logs identical to the unmodified accelerator RTL in the CFG-FULL and CFG-LINK builds. **Not done:** the engineer review, CDC analysis of the added crossing, synthesis, logic depth and area, code coverage, simulation of the AXI DES top, and the metastability model. The usage limit is tested by presetting the block counter, not by running 2^20 blocks.

## Repository layout

```text
doc/
  single_aes128/       Single-block AES-128 design notes and legacy documents
  ht_aes128/           AES-128 batch specification, figures, waveforms, research
  ht_aes128_256/       Dual-key specification, figures, waveforms, research
  ht_aes_gcm_acc/      AES-GCM accelerator and DES option specifications, CSR workbooks, FSM figures, waveforms
  des_tdes_research/   DES / Triple DES study report, NIST test vectors, reference model, source manifest
  shared/references/   Local copies of the NIST standards
rtl/
  single_aes128/       Iterative AES-128 RTL
  ht_aes128/           High-throughput AES-128 RTL
  ht_aes128_256/       High-throughput AES-128/AES-256 RTL
  ht_aes_gcm_acc/      AES-GCM accelerator RTL (27 modules, generated CSR, filelist)
  ht_aes_gcm_acc_des/  DES option RTL: engine, wrappers, modified accelerator modules, CSR, decoder, filelist
verification/
  single_aes128/       Legacy core tests, formal harnesses and simulation scripts
  ht_aes128/           Batch testbench, vectors, logs and waveform evidence
  ht_aes128_256/       Dual-key testbench, vectors, logs, waveforms and synthesis
  ht_aes_gcm_acc/      AES-GCM testbench, vectors, test and fault plans (regression results in its README)
  ht_aes_gcm_acc_des/  DES option testbenches: core, accelerator integration, parameter check
  shared/              Independent AES reference model used by the flows
  legacy_uart_apb/     Preserved UART/APB files unrelated to the AES designs
Makefile              Main entry point for the AES-128 flows
```

## Commands

Run commands from the repository root. GNU Make and the listed tools must be available.

```sh
make quick                    # Single-block AES-128 simulation suite
make regress                  # Single-block AES-128 full regression
make formal                   # Single-block AES-128 formal checks
make vlsit-verification       # High-throughput AES-128 simulation and waveform checks
make aes128-256-regression    # Dual-key simulation, 1 and 4 lanes
make aes128-256-synth         # Dual-key generic synthesis, 1 and 4 lanes
make aes128-256-verification  # Dual-key regression, waveforms and synthesis
```

The root `Makefile` is the entry point for the three AES core designs. The AES-GCM accelerator has no Make target yet: its Verilator build and run commands are in [`verification/ht_aes_gcm_acc/README.md`](verification/ht_aes_gcm_acc/README.md). Generic synthesis statistics are not ASIC area, timing or power results; a target library, corner and timing constraints are required for those measurements.

The DES option has no Make target either. Standalone core test with Icarus Verilog (arguments: lanes, Triple DES, rounds per clock, key-schedule mode, output stall):

```sh
sh verification/ht_aes_gcm_acc_des/core/run.sh 1 1 1 0 0
```

Integration test with Verilator, run from `rtl/ht_aes_gcm_acc_des/` because its filelist uses paths relative to that folder; select a configuration with `-G`, for example `-GTDES_EN=0`:

```sh
cd rtl/ht_aes_gcm_acc_des
verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style --top-module tb_des_acc -Mdir /tmp/obj_des \
  -f filelist.f -I../../verification/ht_aes_gcm_acc_des/acc ../../verification/ht_aes_gcm_acc_des/acc/tb_des_acc.sv
/tmp/obj_des/Vtb_des_acc
```

`verification/ht_aes_gcm_acc_des/tools/vbuild.sh` is the same build with the Windows tool paths of the author's machine; edit them before use.

## Tiếng Việt

Repository này có bốn cách cài đặt AES RTL và một [tùy chọn DES / Triple DES](#tùy-chọn-des--triple-des) cho bộ tăng tốc AES-GCM. Mỗi design có RTL, đặc tả hoặc tài liệu mô tả và tài nguyên verification riêng. Các design throughput cao dùng mô hình tham chiếu độc lập; testbench không nằm trong filelist RTL.

| Design | RTL | Mô tả | Đặc tả / tài liệu | Verification |
|---|---|---|---|---|
| AES-128 một block | `rtl/single_aes128/` | Core AES-128 tuần tự, hỗ trợ ECB, CBC, CFB, OFB và CTR | [Tài liệu design](doc/single_aes128/README.md) | [Verification AES-128 đơn](verification/single_aes128/README.md) |
| AES-128 throughput cao | `rtl/ht_aes128/` | Batch core AES-128 có pipeline và số lane cấu hình được | [Đặc tả AES-128](doc/ht_aes128/AES128_ECB_CBC_CFB_OFB_CTR_Design_Specification.md) | [Verification HT AES-128](verification/ht_aes128/README.md) |
| AES-128/AES-256 throughput cao | `rtl/ht_aes128_256/` | Batch core pipeline, chọn AES-128 hoặc AES-256 khi chạy | [Đặc tả AES-128/AES-256](doc/ht_aes128_256/AES128_AES256_ECB_CBC_CFB_OFB_CTR_Design_Specification.md) | [Verification hai kích thước khóa](verification/ht_aes128_256/README.md) |
| Bộ tăng tốc AES-GCM | `rtl/ht_aes_gcm_acc/` | Bộ tăng tốc APB4 / AXI4 / DMA bao core hai key size, thêm AES-GCM và GMAC, bật bằng `PARA_AES_GCM_EN` (sáu mode cũ vẫn dùng được) | [Đặc tả AES-GCM](doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACCELERATOR_HDS.md), [Ghi chú RTL](rtl/ht_aes_gcm_acc/README.md) | [Verification AES-GCM](verification/ht_aes_gcm_acc/README.md) |
| Tùy chọn DES / Triple DES của bộ tăng tốc | `rtl/ht_aes_gcm_acc_des/` | Thêm DES đơn và Triple DES (ECB, CBC, CTR) bên cạnh AES, qua các module top mới; dùng cho dữ liệu cũ | [Đặc tả tùy chọn DES](doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACC_DES_OPTION_HDS.md) (bản nháp 0.1, phần bổ sung cho đặc tả AES-GCM) | [`verification/ht_aes_gcm_acc_des/`](verification/ht_aes_gcm_acc_des/) |

Bộ tăng tốc AES-GCM được phát triển trên nhánh `feature/aes-gcm-acc` và đã merge vào `master`. Trạng thái (2026-12-05): kiểm tra đặc tả PASS; rule check RTL và lint Verilator PASS; testbench theo đặc tả (107 assertion cùng các testcase chức năng và kịch bản waveform) PASS ở các bản build LINK, MIN, LEGACY, EXPORT, FULL, AXI 128 bit một lane, clock đồng bộ (tỷ lệ 1:1, 3:2, 4:1, 1:4), các profile tài nguyên CFG-800-LITE và CFG-800-MIN và, với mô hình metastable, FULL ba seed, với 0 check lỗi, 0 assertion fail và không còn assertion nào chưa được kích hoạt. Lần chạy phát hiện lỗi giả bắt được 21 trên 24 lỗi được chèn, waveform mô phỏng đã được đối chiếu với hình trong đặc tả, và coverage mã là 95,9 % line, 89,8 % branch, 78,7 % toggle. Các lỗi tìm được ghi trong `verification/ht_aes_gcm_acc/bug_ledger.md` (đều đã đóng) và thành các quyết định ở mục 20 của đặc tả (DEC-025 đến DEC-052). Các option 800 MHz và giảm diện tích đã cài và kiểm chứng bằng mô phỏng; chưa chứng minh đóng timing (cần lần chạy Design Compiler, TBD-009). Chương trình giảm độ sâu logic (REQ-PERF-004, tối đa 19 mức) đang thực hiện: cone control đo được 22 mức và datapath AES 26 đến 27, nên chưa đạt mục tiêu. Chưa làm: duyệt của kỹ sư (PENDING), các cắt độ sâu còn lại và lần chạy Design Compiler. Bắt đầu từ [báo cáo cuối](doc/ht_aes_gcm_acc/report_aes_gcm_accelerator_final.md); chi tiết: [README verification](verification/ht_aes_gcm_acc/README.md).

### Top level của bộ tăng tốc AES-GCM

Bộ tăng tốc có hai module top trong `rtl/ht_aes_gcm_acc/`. Cả hai đều là module cấu trúc, cùng tham số và chỉ khác nhau ở cửa sổ dữ liệu.

| Top | Giao diện | Dùng cho |
|---|---|---|
| `m_aesgcm_acc_apb_top` | APB4 completer (CSR và cổng dữ liệu PIO 32 bit), handshake yêu cầu/xác nhận DMA (vào và ra), một ngắt, nạp key side-load, chân secure-only, chân DFT | MCU nhỏ: mọi dữ liệu đi qua cổng APB hoặc DMA ngoài |
| `m_aesgcm_acc_axi_top` | Toàn bộ phần trên cộng cửa sổ dữ liệu AXI4 subordinate (dữ liệu 32, 64 hoặc 128 bit) | Subsystem SoC: dữ liệu khối lớn qua burst AXI4 |

Hai miền clock: BUS (`i_clk_bus`, APB, AXI, handshake DMA, CSR) và CORE (`i_clk_core`, core AES và datapath GCM). `PARA_CLK_ASYNC` = 1 dựng các đường qua miền bất đồng bộ (FIFO mã Gray, handshake bốn pha, bộ đồng bộ reset); 0 dựng đường qua miền clock liên quan, rẻ hơn. Mỗi miền có chân reset riêng.

```text
APB4 / AXI4 / DMA / IRQ / key side-load                    (clock BUS)
        |
  CSR sinh tự động (25 thanh ghi)  --  m_aesgcm_bus_dom: điều khiển bus, đường PIO, 2 kênh DMA, cửa sổ AXI
        |
  m_aesgcm_xing: 5 đường qua miền (cấu hình, lệnh, trạng thái, yêu cầu word, đáp ứng word)
                 + FIFO dữ liệu vào và ra                     (qua miền clock)
        |
  m_aesgcm_core_dom                                           (clock CORE)
        sequencer, chọn key, bộ định dạng vào/ra, GHASH (+ lũy thừa H), khối tag,
        slot context / export  --  bao m_aes128_256_batch_top không sửa
```

| Tham số | Giá trị (mặc định) | Ý nghĩa |
|---|---|---|
| `PARA_AES_GCM_EN` | 0 hoặc 1 (1) | 1 dựng logic GCM (GHASH, tag, J0, policy); 0 chỉ còn bộ tăng tốc ECB/CBC/CFB/OFB/CTR |
| `PARA_AES_LANE_NUM` | 1 đến 4 (1) | Số lane AES 128 bit xử lý song song |
| `PARA_GCM_REL_POLICY` | 0, 1 hoặc 2 (0) | Chính sách nhả plaintext: 0 = A (pass 1 kiểm tag trước, pass 2 mới nhả plaintext), 1 = C (nhả ngay khi tạo ra, kiểm tag ở cuối), 2 = cả hai, chọn theo từng message |
| `PARA_GHASH_ARCH`, `PARA_GHASH_DIGIT_W`, `PARA_GHASH_PIPE` | 0 đến 2 (1), 4 đến 64 (16), 0 hoặc 1 (0) | Đánh đổi diện tích/tốc độ của bộ nhân GHASH: digit-serial, một bộ nhân song song hoặc gộp, độ rộng digit, tầng pipeline feed-forward |
| `PARA_GCM_CTX_MODE`, `PARA_GCM_CTX_NUM` | 0 hoặc 1 (0), 0 đến 4 (2) | Lưu context cho suspend/resume: slot nội bộ, hoặc export và import qua CSR |
| `PARA_KEY_SIDE_EN` | 0 hoặc 1 (0) | Dựng cổng key side-load để bộ quản lý key bên ngoài cấp key |
| `PARA_CLK_ASYNC` | 0 hoặc 1 (1) | Clock BUS và CORE bất đồng bộ hoặc liên quan |
| `PARA_FIFO_DEPTH` | 8 đến 256 (16) | Số entry của mỗi FIFO dữ liệu |
| `PARA_AXI_DATA_W`, `PARA_AXI_ID_W`, `PARA_AXI_ADDR_W` | 32/64/128 (32), 1 đến 8 (4), 12 đến 32 (16) | Độ rộng cửa sổ AXI (chỉ top AXI) |

AES-128 hoặc AES-256 được chọn khi chạy qua thanh ghi. GCM hỗ trợ IV 96 bit và tag 96 đến 128 bit; IV do phần mềm cấp, các chế độ xác thực khác (CCM, XTS, CMAC) nằm ngoài phạm vi. Giá trị tham số sai được báo bởi checker chỉ dùng cho verification `verification/ht_aes_gcm_acc/m_aesgcm_param_check.sv`. Chi tiết: [đặc tả](doc/ht_aes_gcm_acc/VLSIT_AES_GCM_ACCELERATOR_HDS.md) và [ghi chú RTL](rtl/ht_aes_gcm_acc/README.md).

## Tùy chọn DES / Triple DES

DES và Triple DES (TDEA) là **các chuẩn đã bị rút** (FIPS 46-3 năm 2005, SP 800-67 Rev. 2 năm 2024). Tùy chọn này dùng để đọc và liên thông với dữ liệu thanh toán, mạng và lưu trữ cũ. NIST vẫn cho phép TDEA để giải mã, mở bọc khóa và kiểm tra MAC của dữ liệu đã được bảo vệ trước đó; bản build chỉ giải mã (`PARA_DES_DIR_MODE` = 2) từ chối mọi yêu cầu mã hóa. Không dùng nó để bảo vệ dữ liệu mới.

Tùy chọn này có module top riêng, `m_aesgcm_des_acc_apb_top` và `m_aesgcm_des_acc_axi_top`, trong `rtl/ht_aes_gcm_acc_des/`. Mỗi top bao top tương ứng của bộ tăng tốc và thêm bộ giải mã APB, một cửa sổ thanh ghi DES và ngắt thứ hai `o_int_des`. Thanh ghi AES giữ nguyên ở 0x0000-0x0FFF; thanh ghi DES ở 0x1000-0x10FF. Thư mục cũng chứa bản sao đã sửa của một số module bộ tăng tốc, nên `rtl/ht_aes_gcm_acc/` không đổi. Hai tham số bật đều mặc định 0, khi đó chỉ còn bộ tăng tốc AES, không có logic DES.

| Tham số | Giá trị (mặc định) | Ý nghĩa |
|---|---|---|
| `PARA_DES_EN` | 0 hoặc 1 (0) | Dựng lựa chọn DES đơn |
| `PARA_TDES_EN` | 0 hoặc 1 (0) | Dựng lựa chọn Triple DES (ba khóa và hai khóa) |
| `PARA_DES_DIR_MODE` | 0, 1 hoặc 2 (0) | 0 mã hóa và giải mã, 1 chỉ mã hóa, 2 chỉ giải mã |
| `PARA_DES_RND_CLK` | 1 hoặc 2 (1) | Số vòng DES mỗi clock core |
| `PARA_DES_KS_MODE` | 0 hoặc 1 (0) | Key schedule sinh trong lúc chạy vòng, hoặc lưu sẵn |
| `PARA_DES_KCHK_EN` | 0 hoặc 1 (1) | Kiểm tra khóa: khóa yếu, bộ khóa suy biến, giới hạn sử dụng 2^20 khối (cờ và ngắt; vẫn xử lý tiếp) |

Trạng thái (2026-12-07): rule check RTL PASS và kiểm tra elaboration theo tham số không có phát hiện; lint Verilator `-Wall` chỉ còn cảnh báo tín hiệu không dùng, chân để trống và trùng tên che khuất. Testbench core độc lập PASS ở 10 cấu hình và testbench tích hợp (top APB, giá trị kỳ vọng từ mô hình DES và AES độc lập) PASS ở 8 cấu hình. Khi hai tham số bật bằng 0, testbench của bộ tăng tốc cho log giống hệt RTL bộ tăng tốc chưa sửa ở hai bản build CFG-FULL và CFG-LINK. **Chưa làm:** duyệt của kỹ sư, phân tích CDC cho đường qua miền mới thêm, tổng hợp, độ sâu logic và diện tích, coverage mã, mô phỏng top DES dùng AXI và mô hình metastable. Giới hạn sử dụng được kiểm bằng cách đặt sẵn bộ đếm khối, không chạy đủ 2^20 khối.

## Cấu trúc repository

```text
doc/
  single_aes128/       Tài liệu AES-128 một block và tài liệu cũ
  ht_aes128/           Đặc tả, hình, waveform và nghiên cứu cho batch AES-128
  ht_aes128_256/       Đặc tả, hình, waveform và nghiên cứu cho batch AES-128/AES-256
  ht_aes_gcm_acc/      Đặc tả bộ tăng tốc AES-GCM và tùy chọn DES, workbook CSR, hình FSM, waveform
  des_tdes_research/   Báo cáo khảo sát DES / Triple DES, vector kiểm thử NIST, mô hình tham chiếu, danh mục nguồn
  shared/references/   Bản sao các chuẩn NIST lưu trong dự án
rtl/
  single_aes128/       RTL AES-128 tuần tự
  ht_aes128/           RTL AES-128 throughput cao
  ht_aes128_256/       RTL AES-128/AES-256 throughput cao
  ht_aes_gcm_acc/      RTL bộ tăng tốc AES-GCM (27 module, CSR sinh tự động, filelist)
  ht_aes_gcm_acc_des/  RTL tùy chọn DES: engine, wrapper, module bộ tăng tốc đã sửa, CSR, bộ giải mã, filelist
verification/
  single_aes128/       Test, formal harness và script mô phỏng core cũ
  ht_aes128/           Testbench batch, vector, log và waveform
  ht_aes128_256/       Testbench hai key size, vector, log, waveform và synthesis
  ht_aes_gcm_acc/      Testbench AES-GCM, vector, kế hoạch test và fault (kết quả regression trong README của nó)
  ht_aes_gcm_acc_des/  Testbench tùy chọn DES: core, tích hợp bộ tăng tốc, kiểm tra tham số
  shared/              Mô hình AES tham chiếu độc lập dùng chung
  legacy_uart_apb/     Tệp UART/APB cũ, không thuộc các AES design
Makefile              Điểm chạy chính cho các flow AES-128
```

## Lệnh chạy

Chạy lệnh từ thư mục gốc repository. Cần GNU Make và các tool tương ứng.

```sh
make quick                    # Bộ simulation AES-128 tuần tự
make regress                  # Regression đầy đủ AES-128 tuần tự
make formal                   # Formal check AES-128 tuần tự
make vlsit-verification       # Simulation và waveform check AES-128 throughput cao
make aes128-256-regression    # Simulation dual-key, 1 và 4 lane
make aes128-256-synth         # Yosys generic synthesis, 1 và 4 lane
make aes128-256-verification  # Regression, waveform và synthesis dual-key
```

Root `Makefile` là điểm chạy lệnh cho ba design lõi AES. Bộ tăng tốc AES-GCM chưa có target Make: lệnh build và chạy Verilator nằm trong [`verification/ht_aes_gcm_acc/README.md`](verification/ht_aes_gcm_acc/README.md). Số liệu synthesis generic không phải diện tích, timing hay công suất ASIC; cần thư viện cell, corner và ràng buộc timing cho các phép đo đó.

Tùy chọn DES cũng chưa có target Make. Test core độc lập bằng Icarus Verilog (tham số theo thứ tự: số lane, Triple DES, số vòng mỗi clock, kiểu key schedule, có chặn đầu ra):

```sh
sh verification/ht_aes_gcm_acc_des/core/run.sh 1 1 1 0 0
```

Test tích hợp bằng Verilator, chạy từ `rtl/ht_aes_gcm_acc_des/` vì filelist dùng đường dẫn tương đối theo thư mục đó; chọn cấu hình bằng `-G`, ví dụ `-GTDES_EN=0`:

```sh
cd rtl/ht_aes_gcm_acc_des
verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style --top-module tb_des_acc -Mdir /tmp/obj_des \
  -f filelist.f -I../../verification/ht_aes_gcm_acc_des/acc ../../verification/ht_aes_gcm_acc_des/acc/tb_des_acc.sv
/tmp/obj_des/Vtb_des_acc
```

`verification/ht_aes_gcm_acc_des/tools/vbuild.sh` là cùng lệnh build nhưng mang đường dẫn tool trên máy Windows của tác giả; cần sửa trước khi dùng.
