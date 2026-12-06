---
document_type: asic_ip_design_specification
document_id: "AES-GCM-ACC-DES-OPTION-SPEC"
title: "AES-GCM Accelerator DES and Triple DES Option Design Specification"
ip_name: "AES-GCM Accelerator DES and Triple DES Option"
version: "0.1"
status: "Draft"
language: "SystemVerilog IEEE 1800-2017"
rtl_rules: "VLSIT_RTL_Design_Rule.md"
csr_spec: "des_CSR.xlsx"
---

# AES-GCM Accelerator DES and Triple DES Option Design Specification

> **Purpose:** Normative design contract for architecture, RTL, verification, DFT, and physical integration of the Data Encryption Standard (DES) and Triple DES (TDEA) option of the AES-GCM accelerator.
>
> This document is a *delta specification*. It describes only what the option adds or changes. Everything it does not mention (AES core, GCM, FIFOs, packer, DMA, AXI4 window, key side-load, context store, AES CSR) is specified in the base document `VLSIT_AES_GCM_ACCELERATOR_HDS.md` (version 0.1, in this folder), called the *base specification* below, and stays valid. Identifier ranges of this document continue the numbering of the base specification (FEAT from 016, DEC from 054, ASM from 016, TBD from 012, TEST from 051, REQ areas from 101, CDC from 009, IF from 009, ERR from 101), so an identifier never means two things.
>
> Requirement terms: **shall** = mandatory and testable; **should** = recommended; **may** = optional. Every mandatory requirement has a stable REQ-<AREA>-<NNN> identifier and a verification method. Unresolved items are recorded in [Assumptions, dependencies, and decisions](#20-assumptions-dependencies-and-decisions).

## Document map

1. [Purpose, scope, and product context](#1-purpose-scope-and-product-context)
2. [Normative references and precedence](#2-normative-references-and-precedence)
3. [Requirements and traceability](#3-requirements-and-traceability)
4. [Features and configurations](#4-features-and-configurations)
5. [Architecture](#5-architecture)
6. [External interfaces and ports](#6-external-interfaces-and-ports)
7. [Clock, reset, and power](#7-clock-reset-and-power)
8. [Parameters and elaboration configurations](#8-parameters-and-elaboration-configurations)
9. [Data representation and arithmetic](#9-data-representation-and-arithmetic)
10. [Detailed functional behavior](#10-detailed-functional-behavior)
11. [Register and programming model (CSR from workbook)](#11-register-and-programming-model)
12. [Error handling and recovery](#12-error-handling-and-recovery)
13. [Performance, power, and area](#13-performance-power-and-area)
14. [RTL implementation contract](#14-rtl-implementation-contract)
15. [Verification specification](#15-verification-specification)
16. [DFT and testability](#16-dft-and-testability)
17. [Physical design and timing integration](#17-physical-design-and-timing-integration)
18. [Security, safety, and reliability](#18-security-safety-and-reliability)
19. [Requirement-to-verification traceability](#19-requirement-to-verification-traceability)
20. [Assumptions, dependencies, and decisions](#20-assumptions-dependencies-and-decisions)
21. [Glossary](#21-glossary)
22. [References used to shape this template](#22-references-used-to-shape-this-template)

## 1. Purpose, scope, and product context

### 1.1 Purpose and scope

The option adds the single Data Encryption Algorithm (DEA, the DES block cipher of REF-001) and the Triple Data Encryption Algorithm (TDEA, REF-002) as selectable block ciphers beside AES to the AES-GCM accelerator of the base specification. Both are 64-bit block ciphers. They run in the three confidentiality modes ECB, CBC and CTR of SP 800-38A (REF-003) and reuse the data path of the accelerator: input and output FIFOs, packer and unpacker, DMA handshake, AXI4 and APB data window, key registers, key side-load, status bundle and zeroization. Single DES is enabled at elaboration by the parameter `PARA_DES_EN`, Triple DES by `PARA_TDES_EN`; when both are 0 no DES logic exists and the accelerator is the unchanged AES-GCM accelerator.

The option has its own register set (CSR) in its own address window. An Advanced Peripheral Bus (APB) decoder, the DES CSR and a small BUS-domain glue block form a new structural wrapper around the existing accelerator; registers that serve AES and DES alike (start, mode, direction, lengths, key words, IV words, DMA, PIO, error events) stay in the AES CSR of the base specification.

Why an option and not a replacement: DES and TDEA are withdrawn standards (FIPS 46-3 on 2005-05-19, SP 800-67 Revision 2 on 2024-01-01); NIST states that TDEA remains allowed for decryption, key unwrapping and MAC verification of already-protected data (REF-002, withdrawal notice). The option therefore serves legacy interoperability, and a build parameter can restrict it to decryption.

**Included:** single DES and three-key and two-key TDEA in ECB, CBC and CTR; encryption and decryption; DES CSR with capability, cipher selection, keying option, key-check status and interrupt set; APB decoder and wrappers; DES core in the CORE domain; key checks (weak, semi-weak and possibly weak keys, degenerate key bundle, 2^20-block usage limit); parameters for rounds per clock, direction, key schedule structure and key checks; zeroization; an interrupt output for the option.

**Excluded:** GCM, GMAC, CFB and OFB with a 64-bit block cipher (GCM requires a 128-bit block, REF-004 section 5.1; CFB and OFB are not requested, DEC-054); suspend and resume of a DES or TDEA message; key parity checking and rejection of keys (DEC-057); DES-X, DESX, 56-bit key search resistance claims, side-channel countermeasures such as masking (ASM-018); any change of the AES function, the GCM function or the AES CSR; key generation and key management (the key manager of the base specification supplies side-loaded keys).

### 1.2 Deployment assumptions

| Item | Specification |
|---|---|
| Target SoC / product class | The product classes of the base specification (ASM-001) plus legacy-interoperability devices: payment terminal and PIN-pad back end, legacy VPN gateway, legacy storage reader (section 1.4). |
| Technology / library assumptions | Synthesizable SystemVerilog under VLSIT RTL Design Rules v2 (REF-005); no technology-specific cell. Frequency, area and power are goals until measured (section 13). |
| Operating modes and workload | One message at a time on one cipher. The AES core and the DES core never run together. A DES block takes 18 core clocks (one round per clock) and a TDEA block 50. |
| Security / privilege context | Keys are write-only registers or side-loaded exactly as in the base specification. Key checks only flag; they never block a message (DEC-057). |
| External dependencies | The base AES-GCM accelerator RTL (`rtl/ht_aes_gcm_acc`, commit `dcb731b` or later), APB-CSR-Generator for `m_vlsit_csr_des`, APB-DEC-Generator (version 0.3 option set, module `m_vlsit_apbdec`) for the decoder, a system interrupt controller for `o_int_des`. |

### 1.3 Feature summary

| Feature ID | Feature | Required / optional | Configuration condition | Requirements |
|---|---|---|---|---|
| FEAT-016 | Single DES (DEA) encryption and decryption in ECB, CBC and CTR | Optional | `PARA_DES_EN` = 1 | REQ-FUNC-101, REQ-FUNC-107, REQ-FUNC-108, REQ-FUNC-109, REQ-FUNC-110 |
| FEAT-017 | Three-key Triple DES (EDE, keying option 1) in ECB, CBC and CTR | Optional | `PARA_TDES_EN` = 1 | REQ-FUNC-102, REQ-FUNC-104 |
| FEAT-018 | Two-key Triple DES (keying option 2, Key3 equal to Key1) for legacy data | Optional | `PARA_TDES_EN` = 1 and `des_cfg.tdes_ko` = 1 | REQ-FUNC-103 |
| FEAT-019 | DES register set, APB decoder with two address windows, wrappers and the interrupt `o_int_des` | Optional | `PARA_DES_EN` = 1 or `PARA_TDES_EN` = 1 | REQ-IF-101, REQ-IF-102, REQ-IF-103, REQ-REG-101, REQ-INT-101 |
| FEAT-020 | Key checks: weak, semi-weak and possibly weak keys, degenerate Triple DES key bundle, 2^20-block usage limit, with status flags and events | Optional | `PARA_DES_KCHK_EN` = 1 | REQ-SEC-101, REQ-SEC-102, REQ-SEC-103 |
| FEAT-021 | Build-time restriction of the message direction (both, encryption only, decryption only) | Optional | `PARA_DES_DIR_MODE` | REQ-FUNC-115, REQ-PARAM-102 |
| FEAT-022 | One or two DES rounds per core clock | Optional | `PARA_DES_RND_CLK` | REQ-PERF-101, REQ-PERF-102 |
| FEAT-023 | Round keys generated during the rounds or precomputed and stored | Optional | `PARA_DES_KS_MODE` | REQ-FUNC-116, REQ-PARAM-103 |
| FEAT-024 | Reuse of the base data path (FIFOs, packer, DMA, AXI4 and PIO windows, key side-load, zeroize) by DES and TDEA, with AES behavior unchanged | Required when FEAT-016 or FEAT-017 is present | `PARA_DES_EN` = 1 or `PARA_TDES_EN` = 1 | REQ-FUNC-105, REQ-FUNC-106, REQ-FUNC-113, REQ-FUNC-119, REQ-FUNC-120 |

### 1.4 Real-world applications of the features

The three application classes (legacy payment and card systems, legacy network and VPN, legacy storage) come from the user's answers of 2026-12-06 to the feature research. The named products and the numbers below are proposals of the specification author that the user accepted as assumptions for review on 2026-12-06 (ASM-016); they are not measured product requirements. DES and TDEA are withdrawn standards (section 1.1), so every application is a legacy-interoperability use.

| Feature ID | Real-world application (named system, example product) | What the application needs from the feature | Typical values | Consequence if missing or wrong | Requirements | Source |
|---|---|---|---|---|---|---|
| FEAT-016 | Reading of archived configuration and log files that a legacy industrial controller wrote with single DES in CBC mode, by the maintenance gateway of a plant | Decrypt (and re-encrypt for write-back) 64-bit blocks with a 56-bit key in ECB, CBC and CTR | 8-byte blocks, files of 4 KiB to 8 MiB, 100 Mb/s read rate | The archive cannot be read after the controller is retired | REQ-FUNC-101, REQ-FUNC-107 to REQ-FUNC-110 | ASM-016 (proposal) |
| FEAT-017 | PIN-block translation and message authentication back end of a payment terminal host (PIN-pad key hierarchy with 3-key TDEA, 8-byte PIN blocks in ECB) and IPsec ESP with 3DES-CBC in a legacy site-to-site VPN gateway | Three-key EDE with the key order of SP 800-67r2 section 3.1, ECB and CBC, bit-exact with the legacy peer | PIN blocks 5000 per second; ESP tunnel 100 Mb/s (about 1.56 million blocks per second); keys 192 bit | PIN blocks or tunnel packets of the legacy peer cannot be decrypted or verified; the terminal fleet cannot be served | REQ-FUNC-102, REQ-FUNC-104, REQ-PERF-101 | ASM-016 (proposal) |
| FEAT-018 | Decryption of cards and tokens that were personalized with 2-key TDEA (Key3 equal to Key1), for example a transit-card issuer back end | Two-key keying option selected by a register bit, with the same hardware as three-key | 128-bit key bundle, 2000 card records per second | Legacy cards personalized with 2-key bundles are rejected | REQ-FUNC-103 | ASM-016 (proposal) |
| FEAT-019 | SoC integration of the accelerator in a gateway SoC in which the AES software must not change when DES is added | A separate register window and interrupt for DES, the AES register window unchanged at its address | AES window 0x0000 to 0x0FFF, DES window 0x1000 to 0x10FF, one extra interrupt line | The AES driver must be ported and retested because of the DES addition | REQ-IF-101 to REQ-IF-103, REQ-REG-101, REQ-INT-101 | User answer 2026-12-06 (own CSR set and decoder) |
| FEAT-020 | Key loading of a payment terminal host that must warn when a bundle is weak, degenerate or used beyond its limit | Flags and interrupts: weak-key and degenerate-bundle warnings after the first block, the limit warning after the message; no blocking | Weak-key list of 64 keys, limit 2^20 blocks (8 MiB) per 3-key bundle | A weak or overused key bundle protects data without notice (SP 800-67r2 sections 3.3.2 and 3.4) | REQ-SEC-101 to REQ-SEC-103 | User answer 2026-12-06 (flag and optional interrupt); SP 800-67r2 |
| FEAT-021 | Legacy-data reader product that must not be able to encrypt with TDEA (NIST allows only decryption, key unwrapping and MAC verification) | A build in which every encryption request is rejected | Decrypt-only build (`PARA_DES_DIR_MODE` = 2): 0 encrypting messages accepted, every encrypting message gives `CFG_ERR`; ECB and CBC only | A product shipped as decrypt-only can produce new TDEA ciphertext | REQ-FUNC-115, REQ-PARAM-102 | REF-002 withdrawal note; ASM-017 (proposal) |
| FEAT-022 | 3DES-CBC ESP gateway at a core clock of 200 MHz versus a reader at 800 MHz | One round per clock reaches 1 Gb/s TDEA class rates at 800 MHz; two rounds per clock doubles the rate at a lower clock | One round: 18 clocks per DES block, 50 per TDEA block; two rounds: 10 and 26 | A fixed rate wastes area or misses the 100 Mb/s tunnel at low clocks | REQ-PERF-101, REQ-PERF-102 | User answer 2026-12-06 (RND_CLK parameter) |
| FEAT-023 | Smallest legacy reader (key schedule generated during the rounds, 56 flops per engine) versus a reader that changes keys per message and wants a simple round datapath (precomputed keys) | Selectable key schedule structure | Generated: no key storage; precomputed: 768 flops for DES and 2304 flops for TDEA | A fixed structure wastes area or adds key-change latency | REQ-FUNC-116, REQ-PARAM-103 | User answer 2026-12-06 (parameter chooses between two options) |
| FEAT-024 | Existing drone or boot software that uses the AES accelerator and shares the product with the legacy DES function | The AES function, timing and registers do not change when the option is built or selected off | 0 added clocks of AES latency, AES window 0x0000 to 0x0FFF at the same address, 0 changed AES registers | AES regression after adding DES | REQ-FUNC-105, REQ-FUNC-106, REQ-FUNC-113, REQ-FUNC-119, REQ-FUNC-120 | ASM-016, base specification FEAT-001 |

## 2. Normative references and precedence

### 2.1 Normative references

| Ref ID | Document and revision | Applicable clauses | Authority / notes |
|---|---|---|---|
| REF-001 | NIST FIPS PUB 46-3, Data Encryption Standard (DES), reaffirmed 1999-10-25, withdrawn 2005-05-19. Markdown copy: `doc/shared/references/md_doc/nist_fips_46_3_des.md` (skill copy `vlsit_nist_fips46_3_des.md`; source `https://csrc.nist.gov/files/pubs/fips/46-3/final/docs/fips46-3.pdf`, 468,026 bytes, retrieved 2026-12-06) | DEA definition: tables, key schedule, weak keys | DES algorithm authority (withdrawn, historical) |
| REF-002 | NIST SP 800-67 Revision 2, Recommendation for the Triple Data Encryption Algorithm (TDEA) Block Cipher, November 2017, withdrawn 2024-01-01. Markdown copy: `doc/shared/references/md_doc/nist_sp_800_67r2_tdea.md` (skill copy `vlsit_nist_sp800_67r2_tdea.md`; source `https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-67r2.pdf`, 657,961 bytes, retrieved 2026-12-06) | Withdrawal note; 2.1 to 2.3 DEA forward, inverse and function f; 3.1 TDEA cipher operations and keying options; 3.3.2 weak keys; 3.4 usage limit; Appendix A DEA primitive tables | TDEA and DEA authority; the withdrawn document is the only normative text of the DEA tables available in the repository |
| REF-003 | NIST SP 800-38A, Recommendation for Block Cipher Modes of Operation: Methods and Techniques, December 2001, `doc/shared/references/md_doc/nist_sp_800_38a.md` | 5.1 to 5.3 (block size b, plaintext, IV), 6.1 ECB, 6.2 CBC, 6.5 CTR, Appendix B (counter generation) | Authority for the three modes with block size b = 64 |
| REF-004 | NIST SP 800-38D, GCM and GMAC, November 2007, `doc/shared/references/md_doc/nist_sp_800_38d_gcm_gmac.md` (converted 2026-12-06 from the local file `VLSIT_ASIC_CRYPTO_IP/001_AES_Block_Cipher_Modes/SP_800-38D_GCM.pdf`, SHA-256 `d99f3921ccebca049e7522426553aba071dae14ec3d5b6041e8c111a6cb57bba`) | 5.1 block cipher with a 128-bit block | Reason for excluding GCM with DES and TDEA |
| REF-005 | VLSIT RTL Design Rules v2, `VLSIT_RTL_Design_Rule.md` (skill `vlsit-rtl-generator`) | All applicable rules | Mandatory RTL coding, hierarchy, reset, CDC, and naming baseline |
| REF-006 | IEEE 1800-2017 SystemVerilog | Synthesizable subset | Subject to REF-005 |
| REF-007 | VLSIT CSR workbook of the option, `des_CSR.xlsx` (JSON source `des_regs.json`, same folder) | Sheet `CSR` | Sole authority for the DES register interface (section 11) |
| REF-008 | Base specification `VLSIT_AES_GCM_ACCELERATOR_HDS.md` v0.1 and AES CSR `aesgcm_CSR.xlsx` | Sections 5, 6, 7, 10, 11, 12 and 14 | Behavior that this option does not change |
| REF-009 | Arm AMBA APB Protocol Specification, IHI 0024D (APB4), `vlsit_apb_amba_apb_ihi0024d.md` | APB4 signals, PSLVERR | Authority for the decoder and CSR interface |
| REF-010 | APB-DEC-Generator design specification `APB-DEC-Generator/docs/APB_DEC_Design_Specification.md`, version 0.3 | Windows, rebase, unmapped response | Decoder behavior |
| REF-011 | APB-CSR-Generator (embedded VLSIT copy, same version as the base specification REF-010) | Generator behavior (section 11.4) | Register RTL generator |

### 2.2 Source-of-truth and conflict handling

1. REF-001 and REF-002 define the DEA and TDEA functions bit for bit; REF-003 defines ECB, CBC and CTR for a block size b; this document only chooses the counter layout that REF-003 Appendix B leaves open (DEC-055).
2. The base specification (REF-008) defines every behavior this option does not change; where this document changes a base item (section 14.2, list of modified modules) the change is explicit.
3. Approved product decisions of section 20 define behavior that no standard defines (register window, key mapping, key check flags).
4. REF-005 is the mandatory RTL coding, hierarchy, reset, CDC, and naming baseline; no local RTL exception is created.
5. REF-007 is the only place where option registers are specified. This document names registers and fields only by their workbook names.
6. Conflicts are resolved by an explicit product decision in section 20.

**Naming rule:** the default naming rule of vlsit-rtl-generator, section 2 of `VLSIT_RTL_Design_Rule.md` v2, path `C:\Users\PC\.claude\skills\vlsit-asic-ip-microspec\reference\templates\VLSIT_RTL_Design_Rule.md`, version 2 (rule R-026, chosen by the user on 2026-12-06). The CSR register-name keyword (prefix) is `des` (user answer 2026-12-06).

### 2.3 Compliance declaration

| Standard | Revision / profile | Role implemented | Options | Deviations |
|---|---|---|---|---|
| FIPS PUB 46-3 and SP 800-67r2 sections 2.1 to 2.3, Appendix A | As withdrawn | DEA forward and inverse transformation (DES encryption and decryption) | Parity bits of keys ignored | Parity is not checked (DEC-057; the standard marks parity bits as check bits that the algorithm does not use) |
| NIST SP 800-67r2 section 3 | Revision 2 | TDEA forward and inverse cipher operation | Keying option 1 (three keys) and keying option 2 (two keys, legacy) | None; the checks of the standard (distinct keys, weak keys, 2^20 blocks) flag but do not reject (DEC-057) |
| NIST SP 800-38A | December 2001 | ECB, CBC, CTR with b = 64 | CTR increments the low 32 bits of the counter block | CFB and OFB are not provided for the 64-bit ciphers (DEC-054) |
| AMBA APB | IHI 0024D, APB4 | Completer on the decoder requester port and on the DES CSR | As the base specification | None |

## 3. Requirements and traceability

IDs continue the base ranges (section header note). Verification method names: `Sim` simulation with the independent model of section 15.1, `Directed` directed test, `Formal` formal property, `Inspection` review of RTL or generated files, `Lint`, `Synth` synthesis structural check.

| ID | Requirement using shall/should/may | Source | Applies to | Verification method |
|---|---|---|---|---|
| REQ-FUNC-101 | With `PARA_DES_EN` = 1 and `des_cfg.cipher` = 0x1 the accelerator shall transform each 64-bit block with the DEA forward transformation (encryption) or the inverse transformation (decryption) of REF-002 sections 2.1 and 2.2 using a 64-bit key whose parity bits are ignored. | REF-001; REF-002 2.1 to 2.3, Appendix A | CFG-DES, CFG-TDES-DES | Sim (TEST-051, TEST-052) |
| REQ-FUNC-102 | With `PARA_TDES_EN` = 1 and `des_cfg.cipher` = 0x2 the accelerator shall compute the TDEA forward cipher operation O = FKey3(IKey2(FKey1(d))) for encryption and the inverse operation O = IKey1(FKey2(IKey3(d))) for decryption, with Key1, Key2 and Key3 equal to key bytes 0 to 7, 8 to 15 and 16 to 23 when `des_cfg.tdes_ko` = 0. | REF-002 3.1 | CFG-TDES, CFG-TDES-DES | Sim (TEST-053, TEST-054) |
| REQ-FUNC-103 | With `des_cfg.tdes_ko` = 1 (two-key option) Key3 shall equal Key1 and only key bytes 0 to 15 shall be used. | REF-002 3.1 | CFG-TDES, CFG-TDES-DES | Sim (TEST-055) |
| REQ-FUNC-104 | `PARA_TDES_EN` = 1 shall elaborate the single DES engine even when `PARA_DES_EN` = 0; the selection `des_cfg.cipher` = 0x1 shall then give `CFG_ERR`. | DEC-056 | CFG-TDES | Directed (TEST-056) |
| REQ-FUNC-105 | With `PARA_DES_EN` = 0 and `PARA_TDES_EN` = 0 the option shall add no logic, no DES CSR and no decoder, and the accelerator shall behave bit for bit like the base specification (outputs of every port in every clock). | DEC-053 base, DEC-056 | CFG-AES-ONLY | Sim (TEST-057: base regression), Inspection |
| REQ-FUNC-106 | With either parameter 1 and `des_cfg.cipher` = 0x0 (AES) the AES function, results and latency shall equal the base specification, with no added clock. | DEC-056 | All DES configurations | Sim (TEST-058) |
| REQ-FUNC-107 | DES and TDEA shall accept `aesgcm_cfg.mode` of 0 (ECB), 1 (CBC) and 4 (CTR); mode 2, 3, 5, 6 and 7 shall give `CFG_ERR`. | DEC-054; REF-003 6.1, 6.2, 6.5; REF-004 5.1 | All DES configurations | Directed (TEST-059) |
| REQ-FUNC-108 | CBC shall use the 64-bit IV formed by IV bytes 0 to 7 (`aesgcm_iv_0`, `aesgcm_iv_1`): encryption C(i) = E(P(i) xor C(i-1)), decryption P(i) = D(C(i)) xor C(i-1), with C(0) equal to the IV. | REF-003 6.2 | All DES configurations | Sim (TEST-060) |
| REQ-FUNC-109 | CTR shall use the 64-bit counter block formed by IV bytes 0 to 7 for the first block and shall add 1 modulo 2^32 to bits [31:0] of the counter block for each following block, leaving bits [63:32] unchanged; the output block is the data block xor the forward cipher of the counter block; a carry out of bit 31 before the last block of the message shall raise `CTR_EXHAUST`. | REF-003 6.5, Appendix B; DEC-055 | All DES configurations | Sim (TEST-061, TEST-062) |
| REQ-FUNC-110 | Stream bytes 8j to 8j+7 shall form 64-bit block j with byte 8j as the leftmost byte (bits [63:56]); each 128-bit lane shall carry two blocks, block 2k in bits [127:64] and block 2k+1 in bits [63:0], and blocks shall be processed and returned in stream order. | REF-002 2.1 (bit numbering); base 9.1 | All DES configurations | Sim (TEST-051) |
| REQ-FUNC-111 | When the last 128-bit block of the payload carries 8 payload bytes or fewer, only its upper 64-bit half shall be processed and the DES core shall not read or use the lower half (input `i_batch_half_last`). | DEC-058 | All DES configurations | Sim (TEST-063) |
| REQ-FUNC-112 | For ECB and CBC a payload length of 0 or not a multiple of 8 shall give `LEN_ERR`; for CTR a payload length of 0 shall give `LEN_ERR` and the last block shall be truncated to the payload length; an AAD length other than 0 shall give `CFG_ERR`. | Base ERR-001, ERR-002 | All DES configurations | Directed (TEST-064) |
| REQ-FUNC-113 | The key shall be taken from the base key store (APB words or side-load): DES key bytes 0 to 7, TDEA keys as REQ-FUNC-102; `aesgcm_cfg.key_size` and the size input of the side-load port shall be ignored for DES and TDEA; bits of the key beyond the bytes used shall be ignored. | DEC-056 | All DES configurations | Directed (TEST-065) |
| REQ-FUNC-114 | The eight parity bits (the least significant bit of every key byte) shall not influence the result and shall not be checked. | DEC-057; REF-002 2.1 | All DES configurations | Sim (TEST-066) |
| REQ-FUNC-115 | `PARA_DES_DIR_MODE` = 1 shall reject decrypting ECB and CBC messages and `PARA_DES_DIR_MODE` = 2 shall reject every message except decrypting ECB and CBC, each with `CFG_ERR` at start; with CTR the cipher is applied in the forward direction. | DEC-059; REF-002 withdrawal note | All DES configurations | Directed (TEST-067) |
| REQ-FUNC-116 | With `PARA_DES_KS_MODE` = 1 the round keys of every key of the message shall be computed and stored during the state `ENUM_ST_DES_KS`, 16 clocks per key; with 0 they shall be generated one per round while the rounds run; the result shall be bit-identical. | DEC-060 | All DES configurations | Sim (TEST-068) |
| REQ-FUNC-117 | One input entry (up to `PARA_AES_LANE_NUM` lanes) shall be accepted when the input entry buffer is free; its blocks shall be processed one at a time into the output entry buffer, and the processing of an entry shall start only when the output entry buffer is free (the consumer has taken the previous result). | Section 10.4 | All DES configurations | Sim (TEST-069) |
| REQ-FUNC-118 | A `suspend` or `resume` command during a DES or TDEA message shall be handled as for a legacy AES mode message in the base specification; no DES state is saved. | DEC-054 | All DES configurations | Directed (TEST-070) |
| REQ-FUNC-119 | `abort`, `zeroize` and a fatal error shall clear the DES key copy, the stored round keys, the chain, counter and round registers within 4 core clocks and shall report `o_zeroize_done`; the sequencer clean-up limit of 64 clocks of the base specification shall hold. | Base specification (zeroization requirement) | All DES configurations | Sim (TEST-071) |
| REQ-FUNC-120 | `des_cfg.cipher` and `des_cfg.tdes_ko` shall be captured at `aesgcm_ctrl.start` in the same bundle snapshot as the AES fields (CDC-001); a later change shall not affect the running message. | Base CDC-001 | All DES configurations | Sim (TEST-072) |
| REQ-IF-101 | The new wrappers shall contain an APB decoder with the window of the AES CSR at 0x0000 to 0x0FFF and the window of the DES CSR at 0x1000 to 0x10FF, with address rebase on, so that the DES CSR sees offsets 0x00 to 0xFF. | DEC-061; REF-010 | CFG-TDES, CFG-DES, CFG-TDES-DES | Sim (TEST-073) |
| REQ-IF-102 | An APB access to an address outside both windows shall complete in the first access cycle without reaching either CSR, with `PSLVERR` equal to `i_slverr_en`. | REF-010 (unmapped-address response); DEC-061 | CFG-TDES, CFG-DES, CFG-TDES-DES | Sim (TEST-073) |
| REQ-IF-103 | The new wrappers shall provide the interrupt output `o_int_des`, the level OR of the masked causes of `des_irq_sts`, registered in the BUS clock, and shall leave `o_int_aesgcm` unchanged. | DEC-062 | CFG-TDES, CFG-DES, CFG-TDES-DES | Sim (TEST-074) |
| REQ-IF-104 | The modified base wrappers shall provide the DES sideband ports of section 6.2 with a static port list; with both parameters 0 the inputs shall be ignored and the outputs shall be 0. | DEC-056; base PRT-03 | All | Inspection, Lint |
| REQ-CLK-101 | The two DES configuration bits shall cross from the BUS to the CORE domain only inside the configuration bundle (CDC-001), and the five key-check flags shall cross from the CORE to the BUS domain only inside the status bundle (CDC-002) and, for the four flags known after the first block, the early bundle (CDC-011); no other signal shall cross between the BUS-domain DES logic and the DES core. | Base CDC-001, CDC-002 | All DES configurations | CDC tool, Inspection |
| REQ-CLK-102 | The DES CSR, the decoder and `m_aesgcm_des_bus` shall use only `i_clk_bus`; the DES core shall use only `i_clk_core`. | Section 7 | All DES configurations | Inspection |
| REQ-RESET-101 | The reset of the DES CSR and of `m_aesgcm_des_bus` shall be `i_rst_n_bus` after the base reset synchronizer and the reset of the DES core shall be `i_rst_n_core` after the base reset synchronizer; both shall return every register to its reset value. | Base RST-BUS, RST-CORE | All DES configurations | Reset test (TEST-075) |
| REQ-REG-101 | The software-visible registers of the option shall be only those of `des_CSR.xlsx`, with the register `des_version` at offset 0x0, prefix `des`, and shall not change any register of `aesgcm_CSR.xlsx`. | REF-007; R-016, R-067 | All DES configurations | `vlsit_csr_tool.py validate`, Inspection |
| REQ-INT-101 | The event KEY_WEAK shall set `des_irq_raw.kwk` once per message, when the early key-check flags arrive in the BUS domain (end of the first block, REQ-SEC-105) with `wk_k1`, `wk_k2` or `wk_k3` set; the event KEY_DEGEN shall set `des_irq_raw.kdg` once per message at the same arrival when `kdeg` is set; the event KEY_LIMIT shall set `des_irq_raw.klim` once at every message end at which `klim` is set; and the three shall be injectable by `des_irq_inj`. | DEC-062, DEC-072 | All DES configurations | Sim (TEST-076, TEST-088) |
| REQ-ERR-101 | A start that selects a cipher not built, a mode not valid for DES and TDEA, a direction not built or an AAD length other than 0 shall be rejected at start with `CFG_ERR` and no message shall start. | Base ERR-001 | All DES configurations | Directed (TEST-059, TEST-056) |
| REQ-ERR-102 | A lane write beyond the payload length, a length mismatch and a counter wrap shall give `PROTO_ERR`, `LEN_ERR` and `CTR_EXHAUST` as the base specification defines for the AES legacy modes. | Base ERR-002, ERR-003, ERR-005 | All DES configurations | Directed (TEST-064, TEST-062) |
| REQ-PARAM-101 | An illegal parameter value or combination of section 8.3 shall be reported by the verification module `m_aesgcm_param_check` (extended). | Base specification (illegal-parameter check) | All | Lint, Directed (TEST-077) |
| REQ-PARAM-102 | `PARA_DES_DIR_MODE` shall be 0, 1 or 2, `PARA_DES_RND_CLK` 1 or 2, `PARA_DES_KS_MODE` 0 or 1, `PARA_DES_KCHK_EN` 0 or 1, `PARA_DES_EN` and `PARA_TDES_EN` 0 or 1. | Section 8 | All | Directed (TEST-077) |
| REQ-PARAM-103 | The capability register `des_cap` shall report the values of the six parameters of section 8. | DEC-063 | All DES configurations | Directed (TEST-078) |
| REQ-PERF-101 | With one round per clock a DES block shall take 18 core clocks and a TDEA block 50 core clocks from the load to the stored result; with two rounds per clock 10 and 26. | DEC-064; section 10.3 | All DES configurations | Sim (TEST-079) |
| REQ-PERF-102 | With `PARA_DES_RND_CLK` = 1 every register-to-register path of the DES logic shall have at most 19 two-input logic levels; the two-round value is exempt (section 13.2, DP-104). | User answer 2026-12-06; base specification (logic depth requirement) | CFG-DES-800 | Synth (depth tools), TEST-080 |
| REQ-PERF-103 | Added latency of the AES path shall be 0 clocks (REQ-FUNC-106). | DEC-056 | All DES configurations | Sim (TEST-058) |
| REQ-SEC-101 | With `PARA_DES_KCHK_EN` = 1 the accelerator shall set `des_sts.wk_k1`, `wk_k2` and `wk_k3` when Key1, Key2 or Key3 of the message equals, on its 56 non-parity bits, one of the 64 weak, semi-weak or possibly weak keys of REF-002 3.3.2. | REF-002 3.3.2; DEC-057 | CFG-KCHK | Sim (TEST-081) |
| REQ-SEC-102 | With `PARA_DES_KCHK_EN` = 1 and `des_cfg.cipher` = 0x2 the accelerator shall set `des_sts.kdeg` when two of Key1, Key2, Key3 of a three-key bundle are equal, or Key1 equals Key2 in a two-key bundle, comparing the 56 non-parity bits. | REF-002 3.1 | CFG-KCHK | Sim (TEST-082) |
| REQ-SEC-103 | With `PARA_DES_KCHK_EN` = 1 the accelerator shall count the 64-bit blocks of messages that apply protection (`aesgcm_cfg.decipher` = 0) with Triple DES and the current key bundle (the count is cleared by `key_new`, by a side-load capture, by a change of the key bundle between messages and by zeroize) and shall set `des_sts.klim` when the count reaches 2^20 for a three-key bundle, and at the first such block for a two-key bundle; processing shall continue. Single DES messages are not counted and never set `klim`. | REF-002 3.4, 3.1; DEC-057 | CFG-KCHK | Sim (TEST-083) |
| REQ-SEC-104 | The DES key copy, the stored round keys, the chain and counter registers shall be zero after reset and after zeroize, and no register of the option shall make the key readable. | Base specification (zeroization requirement) | All DES configurations | Sim (TEST-071), Inspection |
| REQ-SEC-105 | With `PARA_DES_KCHK_EN` = 1 the DES core shall raise `o_sts_early_vld` for one CORE clock in the clock after the first block of every message that has at least one block, with `o_sts_flags` bits 3:0 (`wk_k1`, `wk_k2`, `wk_k3`, `kdeg`) final; the sequencer shall send these four bits through the crossing `u_xing_des_early` (CDC-011), shall not send the end-of-message status bundle before that crossing is idle, and the BUS domain shall update `o_des_flags` bits 3:0 and pulse `o_des_early_vld` when the early bundle arrives. A message without a block raises no early pulse and leaves the four flags 0. | DEC-071 | CFG-KCHK | Sim (TEST-088) |
| REQ-RTL-101 | The RTL of the option shall follow REF-005 and the module list of section 14.2. | REF-005 | All | Rule check, Lint |
| REQ-VER-101 | The reference model of the DES function shall be independent of the RTL and derived from REF-001, REF-002 and REF-003 (section 15.1). | R-023 style | All | Inspection |
| REQ-DFT-101 | The DES logic shall have no scan-unfriendly construct: no latch, no gated clock, and the stored round keys shall be scannable flops. | Section 16 | All DES configurations | Lint, DFT check |

## 4. Features and configurations

| Configuration ID | Enabled features | Disabled features | Interfaces / widths | Intended use | Verification target |
|---|---|---|---|---|---|
| CFG-AES-ONLY | FEAT-001 to FEAT-015 of the base | FEAT-016 to FEAT-023 | Base wrappers, or the new wrappers that bypass the decoder | AES only, smallest area | TEST-057 |
| CFG-DES | FEAT-016, 019, 020, 024 | FEAT-017, 018 | New wrappers; `PARA_DES_EN` = 1, `PARA_TDES_EN` = 0 | Single DES legacy reader | TEST-051 to TEST-054, TEST-060 to TEST-083 |
| CFG-TDES | FEAT-017, 018, 019, 020, 024 | FEAT-016 selection (the engine exists, cipher 0x1 rejected) | New wrappers; `PARA_DES_EN` = 0, `PARA_TDES_EN` = 1 | Triple DES only, smallest TDEA area | TEST-053 to TEST-056 |
| CFG-TDES-DES | FEAT-016 to FEAT-020, 024 | None | New wrappers; both parameters 1 | Both ciphers | All DES tests |
| CFG-DES-800 | CFG-TDES-DES with `PARA_DES_RND_CLK` = 1, `PARA_DES_KS_MODE` = 0, `PARA_DES_KCHK_EN` = 1 | None | New wrappers | Frequency goal of 800 MHz, depth 19 levels | TEST-079, TEST-080 |
| CFG-DES-DEC | CFG-TDES-DES with `PARA_DES_DIR_MODE` = 2 | Encryption, CTR | New wrappers | Decrypt-only legacy reader | TEST-067 |
| CFG-DES-FAST | CFG-TDES-DES with `PARA_DES_RND_CLK` = 2 | 19-level goal (DP-104) | New wrappers | Higher rate at a core clock of about 400 MHz or less | TEST-079 |
| CFG-DES-PRE | CFG-TDES-DES with `PARA_DES_KS_MODE` = 1 | None | New wrappers | Simple round datapath, key change latency | TEST-068 |

Each optional DES feature is either removed from the RTL (parameter 0: the logic is not elaborated) or present and selected by the DES CSR at run time. The base wrappers keep a static port list that includes the DES sideband ports (REQ-IF-104). Illegal combinations (section 8.3) stop elaboration through the verification module.

## 5. Architecture

### 5.1 Overview and block responsibilities

The option is built from three parts that sit around the unchanged accelerator of the base specification.

1. **Two new structural wrappers**, `m_aesgcm_des_acc_apb_top` and `m_aesgcm_des_acc_axi_top`. Each one instantiates the matching base wrapper (`u_aes_acc`, which is `m_aesgcm_acc_apb_top` or `m_aesgcm_acc_axi_top`), the generated APB decoder `m_vlsit_apbdec` (`u_apb_dec`), the generated DES CSR `m_vlsit_csr_des` (`u_csr_des`) and the BUS-domain glue block `m_aesgcm_des_bus` (`u_des_bus`). The decoder splits the APB address space in two windows: the AES CSR window (0x0000 to 0x0FFF) goes to `u_aes_acc` and the DES CSR window (0x1000 to 0x10FF) goes to `u_csr_des`. With `PARA_DES_EN` = 0 and `PARA_TDES_EN` = 0 the decoder, the DES CSR and the glue block are not elaborated, the APB signals connect straight to `u_aes_acc` and `o_int_des` is 0 (DEC-056).
2. **A DES engine in the CORE domain**, the module `m_aesgcm_des_core`, elaborated inside `m_aesgcm_core_dom` as `u_des_core` when `PARA_DES_EN` = 1 or `PARA_TDES_EN` = 1. It has the same batch interface as the AES core `m_aes128_256_batch_top` (section 6.2.3) and replaces it for messages whose `des_cfg.cipher` is not 0. The sequencer `m_aesgcm_seq` runs the legacy path IDLE, KEY, PY_CFG, PAY, FIN with the DES engine instead of the AES core. GHASH, the tag, the context store and policy A or C do not take part.
3. **Small changes in the base modules** (section 14.2, list of modified modules): two new bits of selection and one keying bit in the configuration bundle, five flag bits in the status bundle, the legality check of the new cipher codes, the 192-bit key copy for the DES engine, and the DES sideband ports of the base wrappers.

The DES CSR and the AES CSR are separate. Registers that are common to AES and DES (start, mode, direction, lengths, key words, IV words, DMA set-up, data window, PIO and error events) stay in the AES CSR and are the same registers as before: `aesgcm_cfg.mode` selects ECB (0), CBC (1) or CTR (4); `aesgcm_cfg.decipher` selects the direction; `aesgcm_datalen` is the payload length in bytes; `aesgcm_key_0` to `aesgcm_key_5` hold the keys (bytes 0 to 23); `aesgcm_iv_0` and `aesgcm_iv_1` hold the IV or the initial counter block.

| Block | Responsibility | Inputs / outputs | Clock/reset domain | State or storage |
|---|---|---|---|---|
| `m_aesgcm_des_acc_apb_top`, `m_aesgcm_des_acc_axi_top` (new, structural) | Wrap the base wrapper with the decoder, the DES CSR and the glue block; create `o_int_des`; with both option parameters 0 bypass everything | Section 6.2.1 | BUS and CORE | None |
| `m_vlsit_apbdec` (generated, new) | Decode the two APB windows, rebase the address, answer an unmapped address; no flop (option Register Inputs and Register Outputs both off, DEC-065) | APB requester side, two completer-side groups `aes` and `des`, `i_unmapped_err_en` | BUS (no clock port) | None |
| `m_vlsit_csr_des` (generated, new) | APB4 completer of the registers of `des_CSR.xlsx` (REF-007); no register-event sideband | APB signals, field control outputs, status inputs, hardware-load ports | BUS | Register flops of the workbook |
| `m_aesgcm_des_bus` (new) | Hold nothing of the message; build the hardware-load pulses of `des_irq_raw` from the flags and the injection edges; form the masked status `des_irq_sts`; register `o_int_des`; forward `des_cfg.cipher` and `des_cfg.tdes_ko` to the base wrapper | CSR ports, `o_des_early_vld`, `o_des_sts_vld`, `o_des_flags` | BUS | Three injection history flops, one interrupt flop |
| `m_aesgcm_bus_ctl` (modified) | Check cipher, mode, direction and AAD length at start; add the three DES bits to the configuration snapshot; hold the five key-check flags (bits 3:0 replaced when the early bundle arrives, bit 4 and a repeat of bits 3:0 when the status bundle arrives) and raise `o_des_early_vld` and `o_des_sts_vld` for the two arrivals; clear the flags at zeroize | CSR fields, `i_des_cipher`, `i_des_tdes_ko`, early bundle, status bundle | BUS | 5 flag flops, 2 pulse flops |
| `m_aesgcm_xing_bdl` instances `u_xing_cfg`, `u_xing_sts` (modified width) and `u_xing_des_early` (new instance in `m_aesgcm_xing`) | Carry the three configuration bits, the five status flag bits and the four early flag bits with the existing four-phase bundle crossing | Bundles | BUS and CORE | Holding and capture registers, 3 and 5 bits wider, plus one 4-bit bundle |
| `m_aesgcm_seq` (modified) | In the legacy path select the DES engine when the cipher is not 0; configure it at PY_CFG; stream entries; collect the key-check flags at FIN; start and finish the zeroize of the engine | Bundle, FIFO core side, DES core interface | CORE | A cipher select flop, no other state |
| `m_aesgcm_key_sel` (modified) | Provide the key store of 256 bit as before; the sequencer takes bytes 0 to 23 for the DES engine; the side-load size input is ignored for DES (REQ-FUNC-113) | Bundle key, `i_key_side` | CORE | Unchanged key store |
| `m_aesgcm_des_core` (new, structural) | Top of the DES engine in the core domain; instantiates the five blocks below and connects them to the batch, configuration, error and zeroize ports of section 6.2.3 | Section 6.2.3 | CORE | None |
| `m_aesgcm_des_eng` (new) | Engine control: the FSM `des` (section 10.1), the stepping through the blocks of an entry and through the two halves of a lane, the round and stage counters, the batch handshake, the error report and the clean-up on zeroize | Batch handshake, configuration, zeroize, status of the other four blocks | CORE | FSM state, round counter (5 bit), stage counter (2 bit), block index within the entry |
| `m_aesgcm_des_mode` (new) | Mode datapath: ECB, CBC and CTR; the initial value, the previous ciphertext block (chain) and the 64-bit counter with its 32-bit incrementer; the input and output exclusive-or; the input entry buffer and the output entry buffer | Entry data, round result, key-stream block | CORE | Input entry buffer and output entry buffer, N x 128 bit each, 64-bit chain, 64-bit counter |
| `m_aesgcm_des_rnd` (new) | Round datapath: initial permutation, one or two Feistel rounds per clock (expansion, XOR with the round key, eight S-boxes, permutation, XOR), the exchange of the halves between stages and the final permutation | 64-bit input, 48-bit round key or two round keys | CORE | 64-bit state register (L and R) |
| `m_aesgcm_des_sbox` (new leaf, 8 instances per round) | The S-box of index 1 to 8 of REF-002 Appendix A as a case table (six input bits, four output bits); the index is a parameter | 6 bit in, 4 bit out | CORE | None (combinational) |
| `m_aesgcm_des_ks` (new) | Copy of the key bundle (64 bit for DES, 192 bit for Triple DES); the round key of every round of every stage, generated from 28-bit C and D registers while the rounds run (`PARA_DES_KS_MODE` = 0) or computed once per key and stored (`PARA_DES_KS_MODE` = 1); the inverse order for decryption; zeroize of the copy | Key store, stage, round, direction | CORE | Key copy, C and D (56 flops) or stored round keys (16 x 48 x k flops), valid flag |
| `m_aesgcm_des_kchk` (new, elaborated when `PARA_DES_KCHK_EN` = 1) | Key checks: weak-key comparison of one key per clock against the 64-entry list of REF-002 section 3.3.2, degenerate-bundle comparison, block counter against the 2^20 limit | Selected key, key index, block-finished pulse | CORE | 3 + 2 flag flops, 21-bit counter, bundle-changed flag |

### 5.2 Block diagram

The first diagram shows the new structure of the accelerator: the two new wrappers (the figure shows the APB wrapper), the decoder, the two CSRs, the glue block, the base accelerator and the interrupt of the option. The second diagram shows the inside of the DES engine `m_aesgcm_des_core`, which sits in the core domain of the base accelerator. The third diagram, the finite-state machine `des`, is in section 10.1. The tables of each diagram (blocks, interfaces, legend) are the second page of its draw.io source file.

![Block diagram of the AES-GCM accelerator with the DES option (m_aesgcm_des_acc_apb_top)](figures/aesgcm_des_acc_block_diagram.svg)

```json
{
  "page_name": "BLOCK_DIAGRAM",
  "out_name": "aesgcm_des_acc_block_diagram.drawio",
  "table_suffix": "",
  "layout": {
    "gap_h": 130,
    "gap_v": 110,
    "margin": 40,
    "block_h": 80
  },
  "top": {
    "frame_label": [
      "AES-GCM WITH DES OPTION",
      "(m_aesgcm_des_acc_apb_top)"
    ],
    "block_label": [
      "AES-GCM WITH DES OPTION",
      "(m_aesgcm_des_acc_apb_top)"
    ],
    "block_row": [
      "AES-GCM WITH DES OPTION (m_aesgcm_des_acc_apb_top)",
      "Structural top of the accelerator with the DES and Triple DES option and the APB profile.",
      "Section 14.2"
    ]
  },
  "frame_row": [
    "AES-GCM WITH DES OPTION (m_aesgcm_des_acc_apb_top) frame",
    "Structural top that places an address decoder in front of the existing accelerator and of the register block of the DES option. The AXI profile of the same top only adds the data window ports to the existing accelerator.",
    "Section 14.2"
  ],
  "frame_interfaces": [
    "APB",
    "STAT",
    "DMA",
    "INT",
    "INTD",
    "KEY",
    "SEC",
    "DFT",
    "CRCLK"
  ],
  "blocks": [
    {
      "key": "D",
      "label": [
        "u_apb_dec",
        "(m_vlsit_apbdec)"
      ],
      "width": 220,
      "row": 1,
      "col": 0,
      "row_name": "u_apb_dec (m_vlsit_apbdec)",
      "function": "Address decoder generated by the decoder generator. It splits the single register access port into two address windows, one for the existing accelerator and one for the register block of the DES option, and answers an access outside both windows itself, with an error or without one as selected by a static option. It holds no state.",
      "source": "Section 11.1, 14.2"
    },
    {
      "key": "A",
      "label": [
        "u_aes_acc",
        "(m_aesgcm_acc_apb_top)"
      ],
      "width": 240,
      "row": 1,
      "col": 1,
      "row_name": "u_aes_acc (m_aesgcm_acc_apb_top)",
      "function": "Existing authenticated-encryption accelerator. It keeps its own register block, bus-domain control, clock-domain crossings, sequencer and AES core, and elaborates the DES core in its core domain when the option is built. It receives the cipher selection of the next message from the option control and returns the key check results.",
      "source": "Section 5.1, 14.2"
    },
    {
      "key": "C",
      "label": [
        "u_csr_des",
        "(m_vlsit_csr_des)"
      ],
      "width": 220,
      "row": 0,
      "col": 0,
      "row_name": "u_csr_des (m_vlsit_csr_des)",
      "function": "Generated register block of the DES option. It holds the capability report, the cipher selection, the Triple DES keying option, the key check status and the interrupt registers of the option.",
      "source": "Section 11.1"
    },
    {
      "key": "B",
      "label": [
        "u_des_bus",
        "(m_aesgcm_des_bus)"
      ],
      "width": 240,
      "row": 0,
      "col": 1,
      "row_name": "u_des_bus (m_aesgcm_des_bus)",
      "function": "Bus-domain glue of the option. It passes the cipher selection and the keying option from the register block to the accelerator, turns the key check flags and the injection bits into raw interrupt event loads, forms the masked status and drives the interrupt of the option.",
      "source": "Section 5.1, 14.2"
    }
  ],
  "connectors": [
    {
      "id": "APBA",
      "src": "D",
      "src_side": "R",
      "dst": "A",
      "dst_side": "L"
    },
    {
      "id": "APBD",
      "src": "D",
      "src_side": "T",
      "dst": "C",
      "dst_side": "B"
    },
    {
      "id": "DCFG",
      "src": "C",
      "src_side": "R",
      "dst": "B",
      "dst_side": "L"
    },
    {
      "id": "DSTS",
      "src": "B",
      "src_side": "L",
      "dst": "C",
      "dst_side": "R"
    },
    {
      "id": "DSEL",
      "src": "B",
      "src_side": "B",
      "dst": "A",
      "dst_side": "T"
    },
    {
      "id": "DRES",
      "src": "A",
      "src_side": "R",
      "dst": "B",
      "dst_side": "R"
    }
  ],
  "externals": [
    {
      "id": "APB",
      "block": "D",
      "side": "L",
      "dir": "in",
      "pos": 0,
      "text": [
        "APB",
        "i_apb_*, o_apb_*"
      ]
    },
    {
      "id": "STAT",
      "block": "D",
      "side": "B",
      "dir": "in",
      "pos": 0,
      "text": [
        "STAT",
        "i_protect_en, i_slverr_en"
      ]
    },
    {
      "id": "DMA",
      "block": "A",
      "side": "B",
      "dir": "out",
      "pos": -1,
      "text": [
        "DMA",
        "o_dma_*, i_dma_*"
      ]
    },
    {
      "id": "INT",
      "block": "A",
      "side": "B",
      "dir": "out",
      "pos": 0,
      "text": [
        "INT",
        "o_int_aesgcm"
      ]
    },
    {
      "id": "KEY",
      "block": "A",
      "side": "R",
      "dir": "in",
      "pos": -1,
      "text": [
        "KEY",
        "i_key_side*"
      ]
    },
    {
      "id": "SEC",
      "block": "A",
      "side": "R",
      "dir": "in",
      "pos": 1,
      "text": [
        "SEC",
        "i_gcm_secure_only"
      ]
    },
    {
      "id": "DFT",
      "block": "A",
      "side": "B",
      "dir": "in",
      "pos": 1,
      "text": [
        "DFT",
        "i_dft_*"
      ]
    },
    {
      "id": "INTD",
      "block": "B",
      "side": "R",
      "dir": "out",
      "pos": 0,
      "text": [
        "INTD",
        "o_int_des"
      ]
    },
    {
      "id": "CRCLK",
      "block": "C",
      "side": "L",
      "dir": "in",
      "pos": 0,
      "text": [
        "CRCLK",
        "i_clk_*, i_rst_n_*"
      ]
    }
  ],
  "nets": [],
  "interfaces": [
    {
      "id": "APB",
      "name": "Register access port of the top (CLK-BUS)",
      "category": "standard protocol (APB4)",
      "active": "external requester -> top",
      "signals": "external requester -> top: i_apb_psel, i_apb_penable, i_apb_pwrite, i_apb_paddr, i_apb_pwdata, i_apb_pstrb, i_apb_pprot; top -> external requester: o_apb_pready, o_apb_prdata, o_apb_pslverr"
    },
    {
      "id": "STAT",
      "name": "Static register access options (CLK-BUS)",
      "category": "static control",
      "active": "integrator -> u_apb_dec and u_csr_des",
      "signals": "integrator -> u_apb_dec and u_csr_des: i_protect_en, i_slverr_en"
    },
    {
      "id": "DMA",
      "name": "Four-phase data movement handshake of both channels (CLK-BUS)",
      "category": "custom handshake",
      "active": "u_aes_acc -> external DMA controller",
      "signals": "u_aes_acc -> external DMA controller: o_dma_in_req, o_dma_out_req; external DMA controller -> u_aes_acc: i_dma_in_ack, i_dma_out_ack"
    },
    {
      "id": "INT",
      "name": "Interrupt of the existing accelerator (CLK-BUS)",
      "category": "interrupt",
      "active": "u_aes_acc -> external interrupt controller",
      "signals": "u_aes_acc -> external interrupt controller: o_int_aesgcm"
    },
    {
      "id": "INTD",
      "name": "Interrupt of the DES option (CLK-BUS)",
      "category": "interrupt",
      "active": "u_des_bus -> external interrupt controller",
      "signals": "u_des_bus -> external interrupt controller: o_int_des"
    },
    {
      "id": "KEY",
      "name": "Key side-load from a key manager (CLK-CORE)",
      "category": "custom handshake",
      "active": "external key manager -> u_aes_acc",
      "signals": "external key manager -> u_aes_acc: i_key_side_valid, i_key_side_size, i_key_side; u_aes_acc -> external key manager: o_key_side_ack"
    },
    {
      "id": "SEC",
      "name": "Secure-only static control",
      "category": "static control",
      "active": "integrator -> u_aes_acc",
      "signals": "integrator -> u_aes_acc: i_gcm_secure_only"
    },
    {
      "id": "DFT",
      "name": "Test mode and test reset",
      "category": "DFT",
      "active": "test controller -> u_aes_acc",
      "signals": "test controller -> u_aes_acc: i_dft_scan_mode, i_dft_scan_rst_n"
    },
    {
      "id": "CRCLK",
      "name": "Clocks and resets of both domains",
      "category": "clock and reset",
      "active": "clock and reset controller -> u_aes_acc, u_csr_des and u_des_bus",
      "signals": "clock and reset controller -> u_aes_acc, u_csr_des and u_des_bus: i_clk_bus, i_rst_n_bus, i_clk_core, i_rst_n_core (u_aes_acc only for the core domain pair)"
    },
    {
      "id": "APBA",
      "name": "Register access port of the existing accelerator (window 0x0000 to 0x0FFF)",
      "category": "standard protocol (APB4)",
      "active": "u_apb_dec -> u_aes_acc",
      "signals": "u_apb_dec -> u_aes_acc: i_apb_psel, i_apb_penable, i_apb_pwrite, i_apb_paddr, i_apb_pwdata, i_apb_pstrb, i_apb_pprot; u_aes_acc -> u_apb_dec: o_apb_pready, o_apb_prdata, o_apb_pslverr"
    },
    {
      "id": "APBD",
      "name": "Register access port of the DES option (window 0x1000 to 0x10FF)",
      "category": "standard protocol (APB4)",
      "active": "u_apb_dec -> u_csr_des",
      "signals": "u_apb_dec -> u_csr_des: i_apb_psel, i_apb_penable, i_apb_pwrite, i_apb_paddr, i_apb_pwdata, i_apb_pstrb, i_apb_pprot; u_csr_des -> u_apb_dec: o_apb_pready, o_apb_prdata, o_apb_pslverr"
    },
    {
      "id": "DCFG",
      "name": "Configuration fields of the DES option",
      "category": "custom",
      "active": "u_csr_des -> u_des_bus",
      "signals": "u_csr_des -> u_des_bus: o_des_cfg_cipher, o_des_cfg_tdes_ko, o_des_irq_raw_kwk, o_des_irq_raw_kdg, o_des_irq_raw_klim, o_des_irq_en_kwk, o_des_irq_en_kdg, o_des_irq_en_klim, o_des_irq_inj_kwk, o_des_irq_inj_kdg, o_des_irq_inj_klim"
    },
    {
      "id": "DSTS",
      "name": "Status and event loads of the DES option",
      "category": "custom",
      "active": "u_des_bus -> u_csr_des",
      "signals": "u_des_bus -> u_csr_des: i_des_sts_wk_k1, i_des_sts_wk_k2, i_des_sts_wk_k3, i_des_sts_kdeg, i_des_sts_klim, i_des_irq_sts_kwk, i_des_irq_sts_kdg, i_des_irq_sts_klim, i_hw_wdata_des_irq_raw_kwk, i_hw_we_des_irq_raw_kwk, i_hw_wdata_des_irq_raw_kdg, i_hw_we_des_irq_raw_kdg, i_hw_wdata_des_irq_raw_klim, i_hw_we_des_irq_raw_klim"
    },
    {
      "id": "DSEL",
      "name": "Cipher selection of the next message",
      "category": "custom",
      "active": "u_des_bus -> u_aes_acc",
      "signals": "u_des_bus -> u_aes_acc: i_des_cipher, i_des_tdes_ko"
    },
    {
      "id": "DRES",
      "name": "Key check results and event pulses",
      "category": "custom",
      "active": "u_aes_acc -> u_des_bus",
      "signals": "u_aes_acc -> u_des_bus: o_des_early_vld, o_des_sts_vld, o_des_flags"
    }
  ],
  "legend_note": "The enclosing frame is the top module; blocks inside are its instances. The AXI profile top m_aesgcm_des_acc_axi_top differs only by the data window ports of u_aes_acc. The static options STAT and the clock and reset group CRCLK fan out to the blocks named in their interface rows and are drawn as one boundary arrow each.",
  "library_sha256": "15DFB183E267D2A94F8CAB316E01EB3D2E9D2F9C006DC816790A394F4123506C"
}
```

*Figure 5-1. Block diagram of the AES-GCM accelerator with the DES option (m_aesgcm_des_acc_apb_top). Source: `figures/aesgcm_des_acc_block_diagram.drawio` (draw.io, VLSIT library, drawn by `vlsit_spec_diagram.py`).*

![Block diagram of the DES engine m_aesgcm_des_core](figures/aesgcm_des_core_block_diagram.svg)

```json
{
  "page_name": "BLOCK_DIAGRAM",
  "out_name": "aesgcm_des_core_block_diagram.drawio",
  "table_suffix": "",
  "layout": {
    "gap_h": 130,
    "gap_v": 110,
    "margin": 40,
    "block_h": 80
  },
  "top": {
    "frame_label": [
      "DES CORE",
      "(m_aesgcm_des_core)"
    ],
    "block_label": [
      "DES CORE",
      "(m_aesgcm_des_core)"
    ],
    "block_row": [
      "DES CORE (m_aesgcm_des_core)",
      "Structural top of the DES and Triple DES engine of the core domain.",
      "Section 14.2"
    ]
  },
  "frame_row": [
    "DES CORE (m_aesgcm_des_core) frame",
    "Structural top of the DES and Triple DES engine. It sits in the core domain beside the AES core and uses the same configuration, batch, error and zeroize interface shape as the AES core.",
    "Section 14.2"
  ],
  "frame_interfaces": [
    "CFGI",
    "BATI",
    "BATO",
    "ERR",
    "ZERO",
    "STS"
  ],
  "blocks": [
    {
      "key": "E",
      "label": [
        "u_des_eng",
        "(m_aesgcm_des_eng)"
      ],
      "width": 240,
      "row": 1,
      "col": 1,
      "row_name": "u_des_eng (m_aesgcm_des_eng)",
      "function": "Engine control. It holds the control state machine, steps through the blocks of an entry and through the two halves of a lane, counts rounds and passes, handles the batch handshake, reports an error and clears all key-dependent state on a zeroize request.",
      "source": "Section 10.1, 14.2"
    },
    {
      "key": "M",
      "label": [
        "u_des_mode",
        "(m_aesgcm_des_mode)"
      ],
      "width": 240,
      "row": 0,
      "col": 0,
      "row_name": "u_des_mode (m_aesgcm_des_mode)",
      "function": "Mode datapath. It implements electronic codebook, cipher block chaining and counter chaining, holds the initial value and the previous ciphertext block, increments the 32-bit counter, performs the input and output exclusive-or and holds the input and output entry buffers.",
      "source": "Section 9.3, 10.2"
    },
    {
      "key": "R",
      "label": [
        "u_des_rnd",
        "(m_aesgcm_des_rnd)"
      ],
      "width": 240,
      "row": 0,
      "col": 1,
      "row_name": "u_des_rnd (m_aesgcm_des_rnd)",
      "function": "Round datapath. It applies the initial permutation, then the expansion, the key mixing, the eight substitution boxes, the permutation and the Feistel exchange for one or two rounds per clock, and applies the final permutation to the result.",
      "source": "Section 9.3, 10.2"
    },
    {
      "key": "K",
      "label": [
        "u_des_ks",
        "(m_aesgcm_des_ks)"
      ],
      "width": 240,
      "row": 0,
      "col": 2,
      "row_name": "u_des_ks (m_aesgcm_des_ks)",
      "function": "Key schedule. It holds a copy of the key bundle and delivers the round key of every round of every pass, either generated while the rounds run or precomputed once at configuration and stored, as selected at elaboration. It reverses the order for decryption.",
      "source": "Section 10.2, 10.5"
    },
    {
      "key": "Q",
      "label": [
        "u_des_kchk",
        "(m_aesgcm_des_kchk)"
      ],
      "width": 240,
      "row": 1,
      "col": 2,
      "row_name": "u_des_kchk (m_aesgcm_des_kchk)",
      "function": "Key checks. It tests each key of the bundle against the weak, semi-weak and possibly weak keys, tests the Triple DES bundle for equal keys and counts the blocks processed with the bundle against the limit of 2^20 blocks. It examines one key per clock.",
      "source": "Section 10.2, 18"
    }
  ],
  "connectors": [
    {
      "id": "MCTL",
      "src": "E",
      "src_side": "L",
      "dst": "M",
      "dst_side": "B"
    },
    {
      "id": "RCTL",
      "src": "E",
      "src_side": "T",
      "dst": "R",
      "dst_side": "B"
    },
    {
      "id": "RDON",
      "src": "R",
      "src_side": "B",
      "dst": "E",
      "dst_side": "T"
    },
    {
      "id": "KCTL",
      "src": "E",
      "src_side": "R",
      "dst": "K",
      "dst_side": "L"
    },
    {
      "id": "SKEY",
      "src": "K",
      "src_side": "L",
      "dst": "R",
      "dst_side": "R"
    },
    {
      "id": "BLK",
      "src": "M",
      "src_side": "R",
      "dst": "R",
      "dst_side": "L"
    },
    {
      "id": "RES",
      "src": "R",
      "src_side": "L",
      "dst": "M",
      "dst_side": "R"
    },
    {
      "id": "CHK",
      "src": "E",
      "src_side": "R",
      "dst": "Q",
      "dst_side": "L"
    },
    {
      "id": "FLAG",
      "src": "Q",
      "src_side": "L",
      "dst": "E",
      "dst_side": "R"
    },
    {
      "id": "KEYS",
      "src": "K",
      "src_side": "B",
      "dst": "Q",
      "dst_side": "T"
    }
  ],
  "externals": [
    {
      "id": "CFGI",
      "block": "E",
      "side": "B",
      "dir": "in",
      "pos": -80,
      "text": [
        "CFGI",
        "i_cfg_*, o_cfg_ready"
      ]
    },
    {
      "id": "BATI",
      "block": "M",
      "side": "L",
      "dir": "in",
      "pos": -20,
      "text": [
        "BATI",
        "i_batch_*, o_batch_ready"
      ]
    },
    {
      "id": "BATO",
      "block": "M",
      "side": "L",
      "dir": "out",
      "pos": 20,
      "text": [
        "BATO",
        "o_batch_*, i_batch_ready"
      ]
    },
    {
      "id": "ERR",
      "block": "E",
      "side": "B",
      "dir": "out",
      "pos": 0,
      "text": [
        "ERR",
        "o_err_*, i_err_ready"
      ]
    },
    {
      "id": "ZERO",
      "block": "E",
      "side": "B",
      "dir": "in",
      "pos": 80,
      "text": [
        "ZERO",
        "i_zeroize_req, o_zeroize_done"
      ]
    },
    {
      "id": "STS",
      "block": "Q",
      "side": "R",
      "dir": "out",
      "pos": 0,
      "text": [
        "STS",
        "o_sts_flags"
      ]
    }
  ],
  "nets": [],
  "interfaces": [
    {
      "id": "CFGI",
      "name": "Configuration handshake from the sequencer",
      "category": "custom handshake",
      "active": "sequencer -> u_des_eng",
      "signals": "sequencer -> u_des_eng: i_cfg_valid, i_cfg_cipher, i_cfg_ko, i_cfg_mode, i_cfg_decipher, i_cfg_key, i_cfg_iv; u_des_eng -> sequencer: o_cfg_ready"
    },
    {
      "id": "BATI",
      "name": "Batch input entry",
      "category": "custom handshake",
      "active": "sequencer -> u_des_mode",
      "signals": "sequencer -> u_des_mode: i_batch_valid, i_batch_data, i_batch_lane_valid, i_batch_last, i_batch_half_last; u_des_mode -> sequencer: o_batch_ready"
    },
    {
      "id": "BATO",
      "name": "Batch output entry",
      "category": "custom handshake",
      "active": "u_des_mode -> sequencer",
      "signals": "u_des_mode -> sequencer: o_batch_valid, o_batch_data, o_batch_lane_valid, o_batch_last; sequencer -> u_des_mode: i_batch_ready"
    },
    {
      "id": "ERR",
      "name": "Error report",
      "category": "custom handshake",
      "active": "u_des_eng -> sequencer",
      "signals": "u_des_eng -> sequencer: o_err_valid, o_err_code; sequencer -> u_des_eng: i_err_ready"
    },
    {
      "id": "ZERO",
      "name": "Zeroize request and completion",
      "category": "custom handshake",
      "active": "sequencer -> u_des_eng",
      "signals": "sequencer -> u_des_eng: i_zeroize_req; u_des_eng -> sequencer: o_zeroize_done"
    },
    {
      "id": "STS",
      "name": "Key check flags for the status bundle",
      "category": "custom",
      "active": "u_des_kchk -> sequencer",
      "signals": "u_des_kchk -> sequencer: o_sts_flags, o_sts_early_vld"
    },
    {
      "id": "MCTL",
      "name": "Mode control",
      "category": "custom",
      "active": "u_des_eng -> u_des_mode",
      "signals": "u_des_eng -> u_des_mode: load, store, step and chain controls; u_des_mode -> u_des_eng: entry status and counter wrap indication"
    },
    {
      "id": "RCTL",
      "name": "Round control",
      "category": "custom",
      "active": "u_des_eng -> u_des_rnd",
      "signals": "u_des_eng -> u_des_rnd: start, pass direction, round count; "
    },
    {
      "id": "RDON",
      "name": "Pass completion",
      "category": "custom",
      "active": "u_des_rnd -> u_des_eng",
      "signals": "u_des_rnd -> u_des_eng: pass done"
    },
    {
      "id": "KCTL",
      "name": "Key schedule control",
      "category": "custom",
      "active": "u_des_eng -> u_des_ks",
      "signals": "u_des_eng -> u_des_ks: key select, load, step, direction, precompute start; u_des_ks -> u_des_eng: precompute done"
    },
    {
      "id": "SKEY",
      "name": "Round key",
      "category": "custom",
      "active": "u_des_ks -> u_des_rnd",
      "signals": "u_des_ks -> u_des_rnd: 48-bit round key"
    },
    {
      "id": "BLK",
      "name": "Block to process",
      "category": "custom",
      "active": "u_des_mode -> u_des_rnd",
      "signals": "u_des_mode -> u_des_rnd: 64-bit block"
    },
    {
      "id": "RES",
      "name": "Processed block",
      "category": "custom",
      "active": "u_des_rnd -> u_des_mode",
      "signals": "u_des_rnd -> u_des_mode: 64-bit block"
    },
    {
      "id": "CHK",
      "name": "Key check start",
      "category": "custom",
      "active": "u_des_eng -> u_des_kchk",
      "signals": "u_des_eng -> u_des_kchk: check start, block count increment"
    },
    {
      "id": "FLAG",
      "name": "Key check result",
      "category": "custom",
      "active": "u_des_kchk -> u_des_eng",
      "signals": "u_des_kchk -> u_des_eng: check done, flags"
    },
    {
      "id": "KEYS",
      "name": "Keys of the bundle",
      "category": "custom",
      "active": "u_des_ks -> u_des_kchk",
      "signals": "u_des_ks -> u_des_kchk: 64-bit key, one key per clock"
    }
  ],
  "legend_note": "The enclosing frame is the top module; blocks inside are its instances. The interfaces on the frame boundary connect to the sequencer of the core domain of the accelerator.",
  "library_sha256": "15DFB183E267D2A94F8CAB316E01EB3D2E9D2F9C006DC816790A394F4123506C"
}
```

*Figure 5-1. Block diagram of the DES engine m_aesgcm_des_core. Source: `figures/aesgcm_des_core_block_diagram.drawio` (draw.io, VLSIT library, drawn by `vlsit_spec_diagram.py`).*

### 5.3 Transaction and dataflow

**Message start (all three ciphers).** Software writes the key words, the IV words, `aesgcm_datalen`, `aesgcm_cfg` (`mode` = 0, 1 or 4, `decipher`, `dat_src`, DMA fields) and `des_cfg` (`cipher` = 1 or 2, `tdes_ko`), then writes `aesgcm_ctrl.start` = 1. `m_aesgcm_bus_ctl` checks the configuration (section 12), snapshots the cipher bits with the other fields and delivers the bundle through `u_xing_cfg`. When `des_cfg.cipher` = 0 nothing in this document applies and the message is an ordinary AES message.

**Per-block processing.** The 128-bit lane carries two 64-bit blocks (REQ-FUNC-110). For every block j the engine does the following.

1. *Pre-whitening of the chain.* ECB: none. CBC encryption: the plaintext block is XORed with the chain register (C(j-1), at the start the IV). CBC decryption: the chain register keeps the ciphertext of the previous block. CTR: the counter block replaces the data block as the cipher input.
2. *Initial permutation and rounds.* The 64-bit input goes through IP, then 16 rounds per DES stage (REF-002 section 2.1 and Appendix A): the round function is f(R, K) = P(S(E(R) xor K)). For single DES one stage is run. For Triple DES three stages are run in the order of REF-002 section 3.1 (encryption: Key1 forward, Key2 inverse, Key3 forward; decryption: Key3 inverse, Key2 forward, Key1 inverse); the final permutation of one stage and the initial permutation of the next stage cancel each other, so only the exchange of the two halves is done between stages (the DES output of a stage is the swapped pair, R16 and L16).
3. *Final permutation and post-processing.* After the last stage the swapped pair goes through the final permutation. ECB: the result is the output block. CBC encryption: the result is the output and the new chain. CBC decryption: the result is XORed with the chain, the output is that value and the chain becomes the ciphertext block. CTR: the result is XORed with the data block, the counter low 32 bits are incremented.
4. *Write back.* The output block replaces the input block in the entry buffer (in place).

When all blocks of the entry have been processed the entry leaves through the batch output and is written to the output FIFO by the sequencer exactly as an AES entry. The last block of the payload is truncated by `m_aesgcm_fmt_out` as before.

**Key check and message end.** When `PARA_DES_KCHK_EN` = 1, `m_aesgcm_des_kchk` tests one key per clock, the key that the current stage of the first block selects (so all keys of the bundle are tested during the first block, with no extra state and no extra clock), tests the degenerate bundle continuously on the key copy, and counts the blocks of an encrypting message as they finish. At the end of the first block the four flags `wk_k1`, `wk_k2`, `wk_k3` and `kdeg` are final; `m_aesgcm_des_kchk` raises `o_sts_early_vld` for one clock, the sequencer sends the four bits through `u_xing_des_early` to the BUS domain (CDC-011), `m_aesgcm_bus_ctl` stores them in `des_sts` and raises `o_des_early_vld`, and `m_aesgcm_des_bus` turns them into the events KEY_WEAK and KEY_DEGEN. At the message end all five flags travel in the status bundle (CDC-010); `m_aesgcm_bus_ctl` stores them, raises `o_des_sts_vld`, and `m_aesgcm_des_bus` turns `klim` into the event KEY_LIMIT. The sequencer does not send the status bundle before `u_xing_des_early` is idle, so the early flags always arrive first and the status bundle repeats bits 3:0 with the same values (no second KEY_WEAK or KEY_DEGEN event).

**Completion.** The sequencer reports the status bundle. The DES engine clears the data-dependent registers (both entry buffers, the chain, the counter). The key copy and the stored round keys stay, exactly as the key store of `m_aesgcm_key_sel` keeps an APB key across messages, until abort, zeroize or reset; this lets the next message with the same key skip the precomputation of `PARA_DES_KS_MODE` = 1. The block count of the usage limit is kept with the key copy (REQ-SEC-103).

### 5.4 Invariants

1. At most one message is active on either engine and the AES core and the DES engine are never active together; `u_des_core` receives no data while `des_cfg.cipher` captured for the message is 0.
2. The DES engine outputs a block only after all its rounds are done; an output entry holds blocks of one message in stream order.
3. The key never appears on a readable path: the DES key copy and the stored round keys are cleared at abort, zeroize, fatal error and reset (they live no longer than the key store of the base), and no register of `des_CSR.xlsx` returns key data.
4. A byte of the input stream belongs to exactly one 64-bit block; blocks are never split across two entries and never reordered.
5. The counter block of CTR changes only in bits [31:0]; the chain register of CBC holds the ciphertext of the last processed block.
6. `o_int_des` is the OR of the masked causes of `des_irq_sts`; a raw cause is never cleared by hardware.
7. With both option parameters 0 every port of the new wrappers that exists in the base wrapper behaves exactly as in the base specification (REQ-FUNC-105).
8. The flags `wk_k1`, `wk_k2`, `wk_k3` and `kdeg` of `des_sts` describe the current message from the end of its first block and the last finished message before that; `klim` describes the last finished message. Bits 3:0 are replaced when the early bundle of the next message arrives, bit 4 at the end of the next message; zeroize clears all (REQ-SEC-101 to REQ-SEC-105).

## 6. External interfaces and ports

### 6.1 Interface inventory

| Interface ID | Type and revision | Role | Direction at IP boundary | Clock domain | Required / optional | Configurations |
|---|---|---|---|---|---|---|
| IF-001 (base) | AMBA APB4 (REF-009) | Completer of the decoder; one address space with two windows (AES 0x0000 to 0x0FFF, DES 0x1000 to 0x10FF) | Input requests, output responses | CLK-BUS | Required | All (with both parameters 0 the whole space belongs to the AES CSR) |
| IF-009 | Project-defined interrupt | Level interrupt `o_int_des` of the option to an interrupt controller | Output | CLK-BUS | Optional | `PARA_DES_EN` = 1 or `PARA_TDES_EN` = 1 |
| IF-010 | Project-defined internal sideband (BUS) | `i_des_cipher`, `i_des_tdes_ko`, `o_des_early_vld`, `o_des_sts_vld`, `o_des_flags` between the base wrapper and `m_aesgcm_des_bus`; not a boundary of the new wrappers | Inputs and outputs of the base wrapper | CLK-BUS | Always present in the base wrapper | All |
| IF-011 | Project-defined batch interface (CORE) | Same interface as the AES core batch interface (REF-008) with one added input `i_batch_half_last`; internal to `m_aesgcm_core_dom` | Internal | CLK-CORE | Optional | `PARA_DES_EN` = 1 or `PARA_TDES_EN` = 1 |
| IF-002 to IF-008 (base) | As the base specification | Unchanged | As the base specification | As the base specification | As the base specification | All |

### 6.2 Complete port list

#### 6.2.1 Boundary ports of the new wrappers

`m_aesgcm_des_acc_apb_top` and `m_aesgcm_des_acc_axi_top` have every port of `m_aesgcm_acc_apb_top` and `m_aesgcm_acc_axi_top` (section 6.2 of the base specification, same names, widths, meanings, domains and signal types) and one added port. The APB address port `i_apb_paddr` keeps its width of 16 bits. The behavior of the APB ports changes only in what the decoder adds: an access in the DES window reaches `u_csr_des` and an access outside both windows is answered by the decoder (section 6.3.1).

| Port | Direction | Width | Meaning (function) | Clock domain | Signal type | Reset / idle value | Timing / sampling | Configurations |
|---|---|---:|---|---|---|---|---|---|
| o_int_des | Output | 1 | Interrupt of the DES option: OR of the masked causes of `des_irq_sts` | CLK-BUS | level | 0 | Registered, BUS clock; 0 when both option parameters are 0 | All (static port) |

All other ports of the new wrappers are those of the base specification. `i_slverr_en` also drives the decoder pin `i_unmapped_err_en` (DEC-065); `i_protect_en` and `i_slverr_en` reach both CSRs.

#### 6.2.2 DES sideband ports of the base wrappers (internal to the new wrappers)

The base wrappers `m_aesgcm_acc_apb_top` and `m_aesgcm_acc_axi_top` get these ports (REQ-IF-104). An integrator who instantiates a base wrapper directly ties `i_des_cipher` and `i_des_tdes_ko` to 0 and leaves the outputs open; the accelerator then behaves as in the base specification.

| Port | Direction | Width | Meaning (function) | Clock domain | Signal type | Reset / idle value | Timing / sampling | Configurations |
|---|---|---:|---|---|---|---|---|---|
| i_des_cipher | Input | 2 | Cipher selected by the next message (`des_cfg.cipher`): 0 AES, 1 DES, 2 Triple DES, 3 reserved | CLK-BUS | level (stable from before `aesgcm_ctrl.start` until the message end) | none | Sampled by `m_aesgcm_bus_ctl` at start | All |
| i_des_tdes_ko | Input | 1 | Triple DES keying option (`des_cfg.tdes_ko`): 0 three-key, 1 two-key | CLK-BUS | level (as `i_des_cipher`) | none | Sampled at start | All |
| o_des_sts_vld | Output | 1 | The status bundle of a finished DES or Triple DES message was accepted; `o_des_flags` has been updated | CLK-BUS | pulse (1 BUS clock) | 0 | Registered in the BUS clock, one clock after the update of `o_des_flags` | All |
| o_des_early_vld | Output | 1 | The early bundle of the current DES or Triple DES message was accepted; `o_des_flags` bits 3:0 have been updated | CLK-BUS | pulse (1 BUS clock) | 0 | Registered in the BUS clock, one clock after the update of `o_des_flags` bits 3:0 | `PARA_DES_KCHK_EN` = 1; tied to 0 otherwise |
| o_des_flags | Output | 5 | Key-check flags: bit 0 `wk_k1`, bit 1 `wk_k2`, bit 2 `wk_k3`, bit 3 `kdeg`, bit 4 `klim`; bits 3:0 describe the current message after `o_des_early_vld` and bit 4 the last finished message | CLK-BUS | level (bits 3:0 held until the next `o_des_early_vld` pulse, bit 4 until the next `o_des_sts_vld` pulse, all cleared by zeroize) | 0 | Updated with the status bundle; cleared by zeroize | All |

#### 6.2.3 Ports of the DES engine `m_aesgcm_des_core`

The engine is internal. The ports are the contract between `m_aesgcm_core_dom` and `m_aesgcm_des_core`; they mirror the AES core batch interface so that the sequencer drives either engine with the same handshake. `LPARA_DES_BATCH_W` = 128 x `PARA_AES_LANE_NUM`.

| Port | Direction | Width | Meaning (function) | Clock domain | Signal type | Reset / idle value | Timing / sampling | Configurations |
|---|---|---:|---|---|---|---|---|---|
| i_clk_core | Input | 1 | Core clock | CLK-CORE | clock | none | Rising edge | All DES |
| i_rst_n_core | Input | 1 | Active-low core reset | CLK-CORE | reset | none | Release synchronized by `m_aesgcm_rst_sync` | All DES |
| i_cfg_valid | Input | 1 | Configuration of a message offered | CLK-CORE | level (held until `o_cfg_ready`) | none | Handshake with `o_cfg_ready` | All DES |
| o_cfg_ready | Output | 1 | The engine accepts the configuration (idle, previous message ended) | CLK-CORE | level | 0 | Valid when the engine is in `ENUM_ST_DES_IDLE` | All DES |
| i_cfg_cipher | Input | 1 | Cipher of the message: 0 single DES, 1 Triple DES | CLK-CORE | data (valid with `i_cfg_valid`) | none | Stable while valid | Both parameters 1 |
| i_cfg_tdes_ko | Input | 1 | Keying option for Triple DES | CLK-CORE | data (valid with `i_cfg_valid`) | none | Stable while valid | `PARA_TDES_EN` = 1 |
| i_cfg_key | Input | 256 | Key store as in the AES core: Key1 at [255:192], Key2 at [191:128], Key3 at [127:64]; the other bits are ignored | CLK-CORE | data (valid with `i_cfg_valid`) | none | Stable while valid | All DES |
| i_cfg_mode | Input | 3 | Mode: 0 ECB, 1 CBC, 4 CTR (other codes never reach the engine, section 12) | CLK-CORE | data (valid with `i_cfg_valid`) | none | Stable while valid | All DES |
| i_cfg_decipher | Input | 1 | Direction: 0 encrypt, 1 decrypt (ignored for CTR) | CLK-CORE | data (valid with `i_cfg_valid`) | none | Stable while valid | All DES |
| i_cfg_iv | Input | 128 | IV or initial counter block in bits [127:64]; bits [63:0] are ignored | CLK-CORE | data (valid with `i_cfg_valid`) | none | Stable while valid | All DES |
| i_cfg_key_new | Input | 1 | The key bundle is new (`key_new`) or the key came from a side-load capture: clears the block count of the usage limit | CLK-CORE | data (valid with `i_cfg_valid`) | none | Stable while valid | `PARA_DES_KCHK_EN` = 1 |
| i_batch_valid | Input | 1 | An input entry is offered | CLK-CORE | level | none | Handshake with `o_batch_ready` | All DES |
| o_batch_ready | Output | 1 | The engine accepts an entry (entry buffer free) | CLK-CORE | level | 0 | Low while an entry is processed or waits to leave | All DES |
| i_batch_data | Input | LPARA_DES_BATCH_W | Entry data: lane l holds blocks 2l (bits [127:64] of the lane) and 2l+1 (bits [63:0]) | CLK-CORE | data (valid with `i_batch_valid`) | none | Stable while valid | All DES |
| i_batch_lane_valid | Input | PARA_AES_LANE_NUM | Prefix mask of the valid lanes | CLK-CORE | data (valid with `i_batch_valid`) | none | Stable while valid | All DES |
| i_batch_half_last | Input | 1 | The last valid lane of the last entry of the message carries only its upper block; the lower block shall not be processed or counted | CLK-CORE | data (valid with `i_batch_valid`) | none | Stable while valid; 0 for every entry that is not the last | All DES |
| i_batch_last | Input | 1 | The entry is the last of the message | CLK-CORE | data (valid with `i_batch_valid`) | none | Stable while valid | All DES |
| o_batch_valid | Output | 1 | A result entry is offered | CLK-CORE | level (held until `i_batch_ready`) | 0 | Handshake with `i_batch_ready` | All DES |
| i_batch_ready | Input | 1 | The consumer takes the result entry | CLK-CORE | level | none | Sampled | All DES |
| o_batch_data | Output | LPARA_DES_BATCH_W | Result entry, same layout as the input | CLK-CORE | data (valid with `o_batch_valid`) | 0 | Stable while valid | All DES |
| o_batch_lane_valid | Output | PARA_AES_LANE_NUM | Prefix mask of the valid lanes (equal to the input mask) | CLK-CORE | data (valid with `o_batch_valid`) | 0 | Stable while valid | All DES |
| o_batch_last | Output | 1 | The result entry is the last of the message | CLK-CORE | data (valid with `o_batch_valid`) | 0 | Stable while valid | All DES |
| o_err_valid | Output | 1 | The engine reports an error | CLK-CORE | level (held until `i_err_ready`) | 0 | Handshake with `i_err_ready` | All DES |
| i_err_ready | Input | 1 | The consumer took the error | CLK-CORE | level | none | Sampled | All DES |
| o_err_code | Output | 4 | Error code: 3 counter exhausted (maps to `CTR_EXHAUST`); other codes are not used | CLK-CORE | data (valid with `o_err_valid`) | 0 | Stable while valid | All DES |
| o_sts_flags | Output | 5 | Key-check flags of the message in the order of `o_des_flags` | CLK-CORE | level (bits 3:0 valid from `o_sts_early_vld`, bit 4 after the `o_batch_last` result was offered; held until the next configuration) | 0 | Bits 3:0 read by the sequencer at `o_sts_early_vld`, all five at FIN | `PARA_DES_KCHK_EN` = 1; tied to 0 otherwise |
| o_sts_early_vld | Output | 1 | Bits 3:0 of `o_sts_flags` are final for the current message (end of its first block); the sequencer sends them through CDC-011 | CLK-CORE | pulse (1 CORE clock) | 0 | One clock after FIN of the first block | `PARA_DES_KCHK_EN` = 1; tied to 0 otherwise |
| i_zeroize_req | Input | 1 | Abort, zeroize or fatal error: clear the key copy, stored keys, chain, counter and entry buffer | CLK-CORE | level (held until `o_zeroize_done`) | none | As the AES core | All DES |
| o_zeroize_done | Output | 1 | Clean-up finished | CLK-CORE | pulse (1 clock) | 0 | At most 4 core clocks after the request (REQ-FUNC-119) | All DES |

### 6.3 Protocol behavior

#### 6.3.1 APB decoder and the two CSRs

The decoder `m_vlsit_apbdec` is generated by APB-DEC-Generator version 0.3 from a workbook of two slaves (REF-010) with option Address Rebase on and the options Register Inputs and Register Outputs off.

| Case | Legal behavior | Illegal / unsupported case | IP response | Requirement IDs |
|---|---|---|---|---|
| Access to 0x0000 to 0x0FFF | `u_aes_acc` sees address 0x000 to 0xFFF (zero-extended to 16 bit), select, enable, write data, strobes, protection | None | Response of the AES CSR passes unchanged | REQ-IF-101 |
| Access to 0x1000 to 0x10FF | `u_csr_des` sees offset 0x00 to 0xFF (rebase) | None | Response of the DES CSR passes unchanged (full-word access, section 11.4) | REQ-IF-101 |
| Access to any other address (0x1100 to 0xFFFF) | None | Unmapped | The decoder answers in the first access cycle with ready high, read data 0 and `PSLVERR` = `i_slverr_en`; no CSR sees a select | REQ-IF-102 |
| Access to an unused offset inside the DES window (0x20 to 0xFF) | None | Unmapped inside the window | The DES CSR answers as the generated CSR does for an unmapped offset (section 11.4) | REQ-IF-101 |
| Both option parameters 0 | The whole address space belongs to `u_aes_acc`; no decoder | Access to 0x1000 or higher | Behavior of the base specification | REQ-FUNC-105 |

#### 6.3.2 DES engine batch interface

| Case | Legal behavior | Illegal / unsupported case | IP response | Requirement IDs |
|---|---|---|---|---|
| Configuration | `i_cfg_valid` with all `i_cfg_*` stable; the engine raises `o_cfg_ready` only in `ENUM_ST_DES_IDLE`; the configuration is captured on `i_cfg_valid` and `o_cfg_ready` high | `i_cfg_valid` while a message is active | `o_cfg_ready` stays low; the sequencer waits | REQ-FUNC-117 |
| Entry transfer | `i_batch_valid` and `o_batch_ready` high in one clock transfers one entry; the entry buffer is free only after the previous result entry was taken | An entry offered before the configuration | `o_batch_ready` low | REQ-FUNC-117 |
| Result transfer | `o_batch_valid` high until `i_batch_ready`; data, mask and last stay stable | None | Backpressure holds the engine in `ENUM_ST_DES_EMIT` | REQ-FUNC-117 |
| Last entry with a half lane | `i_batch_half_last` = 1 on the last entry | `i_batch_half_last` = 1 on an entry that is not last | The flag is ignored unless `i_batch_last` = 1 | REQ-FUNC-111 |
| Counter exhaustion | CTR block count within 2^32 blocks from the initial counter | Counter would wrap with one more block to process | `o_err_valid` with `o_err_code` = 3, the message is aborted by the sequencer | REQ-FUNC-109, REQ-ERR-102 |
| Zeroize | `i_zeroize_req` held until `o_zeroize_done` | None | The engine returns to `ENUM_ST_DES_IDLE` with all key-derived registers 0 | REQ-FUNC-119 |

### 6.4 Interrupts and events

| Signal/event | Polarity | Assert condition | Clear/deassert condition | Mask/priority | Crossing | Reset state |
|---|---|---|---|---|---|---|
| `o_int_des` | Active high level | OR over the fields of `des_irq_sts` | All enabled raw causes cleared by software (write 1 to `des_irq_raw`) | Per-cause enable in `des_irq_en`; no priority | CORE flags cross by CDC-010 and CDC-011 into BUS before the raw register | 0 |
| KEY_WEAK (`des_irq_raw.kwk`) | Event | When the early bundle of a DES or Triple DES message arrives (`o_des_early_vld`) with `wk_k1`, `wk_k2` or `wk_k3` set, or by a rising edge of `des_irq_inj.kwk` | Software clears raw | `des_irq_en.kwk` | CORE to BUS | 0 |
| KEY_DEGEN (`des_irq_raw.kdg`) | Event | When the early bundle arrives with `kdeg` set, or by a rising edge of `des_irq_inj.kdg` | Software clears raw | `des_irq_en.kdg` | CORE to BUS | 0 |
| KEY_LIMIT (`des_irq_raw.klim`) | Event | When the status bundle of a message arrives (`o_des_sts_vld`) with `klim` set, or by a rising edge of `des_irq_inj.klim` | Software clears raw | `des_irq_en.klim` | CORE to BUS | 0 |
| DONE, CFG_ERR, LEN_ERR, CTR_EXHAUST, KEY_ERR, PROTO_ERR | Events of the AES CSR | As the base specification; the DES messages use the same events (section 12) | As the base specification | `aesgcm_irq_en` | As the base specification | 0 |

`o_int_aesgcm` is unchanged. The system interrupt controller handles `o_int_des` as a separate source (DEC-062).

## 7. Clock, reset, and power

### 7.1 Clock domains

Unchanged: CLK-BUS (`i_clk_bus`) and CLK-CORE (`i_clk_core`) of the base specification. The DES CSR, the decoder and `m_aesgcm_des_bus` are in CLK-BUS; `m_aesgcm_des_core` and its submodules are in CLK-CORE (REQ-CLK-102). The frequency goals of the base specification stay (BUS 10 to 200 MHz, CORE up to 800 MHz for the 800 MHz configurations of the base). There is no gated clock.

### 7.2 CDC and RDC

The option adds one small instance of the existing bundle crossing structure (`u_xing_des_early`, CDC-011) and widens two existing bundles (CDC-009, CDC-010); the three new CDC identifiers keep the crossing list unique.

| Crossing ID | From → to | Signals | Structure | Reset handling | Constraints / verification |
|---|---|---|---|---|---|
| CDC-009 | BUS → CORE | Added fields of the configuration bundle CDC-001: `des_cipher` (2 bits), `des_tdes_ko` (1 bit); the bundle widens from 611 to 614 bits (width of the base commit `dcb731b`, to be confirmed against `LPARA_CFG_W`) | The existing `u_xing_cfg` (holding register, four-phase request and acknowledge; asynchronous: two-flop synchronizers; synchronous: registered handshake) | As CDC-001 | As CDC-001; the three bits are stable from request to acknowledge because they are part of the same bundle snapshot (REQ-FUNC-120) |
| CDC-010 | CORE → BUS | Added fields of the status bundle CDC-002: five key-check flags (`wk_k1`, `wk_k2`, `wk_k3`, `kdeg`, `klim`); the bundle widens from 322 to 327 bits (to be confirmed against `LPARA_STS_W`) | The existing `u_xing_sts` | As CDC-002 | As CDC-002 |
| CDC-011 | CORE → BUS | Early key-check flags `wk_k1`, `wk_k2`, `wk_k3`, `kdeg` (4 bits), sent once per message at the end of its first block | New instance `u_xing_des_early` of `m_aesgcm_xing_bdl` in `m_aesgcm_xing` (`PARA_DATA_W` = 4; four-phase request and acknowledge; asynchronous: two-flop synchronizers; synchronous: registered handshake) | As CDC-002 | As CDC-002; the source holds the four bits stable from `i_send` to `o_done`; the sequencer sends the status bundle only when `o_idle` of this instance is 1 (REQ-SEC-105), so no message can start a second early send before the first one finished |
| (base) | All other crossings | Unchanged | Unchanged | Unchanged | The DES engine uses the existing FIFO entries (CDC-003, CDC-004), command bundle (CDC-005) and key side-load (CORE, no crossing) |

No signal of `m_aesgcm_des_core` crosses between domains outside these bundles (REQ-CLK-101). The decoder pin `i_unmapped_err_en` is driven by `i_slverr_en`, a static BUS-domain input, so it needs no crossing (REF-010, requirement on the stability of the pin).

### 7.3 Reset domains and sequencing

| Reset ID | Port | Polarity / assertion | Sync or async | Scope | Deassertion | Reset value |
|---|---|---|---|---|---|---|
| RST-BUS | `i_rst_n_bus` | Active-low | Async assertion / synchronized release | Adds: DES CSR, `m_aesgcm_des_bus` (injection history, interrupt flop), the five flag flops and the pulse flop of `m_aesgcm_bus_ctl` | `m_aesgcm_rst_sync` (unchanged) | Registers per `des_CSR.xlsx`; flags 0; `o_int_des` 0 |
| RST-CORE | `i_rst_n_core` | Active-low | Async assertion / synchronized release | Adds: `m_aesgcm_des_core` (entry buffer, chain, counter, key copy, stored round keys, C and D, block count, flags, FSM) | `m_aesgcm_rst_sync` (unchanged) | All state 0 and `ENUM_ST_DES_IDLE` |

The rules of the base specification for single-domain resets apply: software issues `aesgcm_ctrl.zeroize` after any single-domain reset (ASM-007). The reset of the DES engine clears the block count of the usage limit as well, so a core reset restarts the count of the current key bundle (this is the only case other than zeroize, key change and `key_new`). During reset `o_int_des` is 0. Test mode: `i_dft_scan_mode` = 1 replaces both functional resets as in the base specification.

### 7.4 Power intent (if applicable)

N/A: single power domain, no retention, isolation or low-power state; the base statement (ASM-008) holds.

## 8. Parameters and elaboration configurations

The new parameters follow the naming and declaration rules of the base specification (`parameter logic [31:0]`, prefix `PARA_`, derived values `LPARA_`). They belong to the new wrappers and are passed down to `u_aes_acc` and `m_aesgcm_des_core`; the base wrappers receive the two enable values through their existing parameter lists as the internal parameters `PARA_DES_EN` and `PARA_TDES_EN` (not overridable by the integrator when the base wrapper is used inside the new wrapper).

### 8.1 Parameter list

| Parameter | Purpose | Default | Legal values / range | Dependencies / invalid combinations | Effect |
|---|---|---|---|---|---|
| PARA_DES_EN | 1 builds single-DES selection (`des_cfg.cipher` = 1 accepted) | 0 | 0, 1 | With `PARA_TDES_EN` = 1 the engine exists even when this is 0 (DEC-056) | Area; with both enables 0 no DES logic, no decoder, no DES CSR |
| PARA_TDES_EN | 1 builds Triple DES selection (`des_cfg.cipher` = 2 accepted) and the three-stage sequence | 0 | 0, 1 | Needs the engine; also includes the single-DES engine | Area; three-stage control, 192-bit key copy instead of 64 bit |
| PARA_DES_RND_CLK | DES rounds per core clock | 1 | 1, 2 | Values 1 and 2 only | 2: block time 10 (DES) and 26 (TDEA) clocks instead of 18 and 50; logic depth about 2 rounds (exceeds the 19-level goal, DP-104) |
| PARA_DES_DIR_MODE | Cipher direction built (as `PARA_AES_DIR_MODE`) | 0 | 0 both, 1 encrypt only, 2 decrypt only | None | 1: ECB and CBC decryption rejected with `CFG_ERR`; 2: every message except ECB and CBC decryption rejected; the saving is small (key schedule order, DEC-059); the main use is a legal restriction |
| PARA_DES_KS_MODE | Key schedule structure | 0 | 0 generate during the rounds, 1 compute once per key and store | None | 0: 56 flops of C and D per engine; 1: 16 x 48 x k flops (768 for DES, 2304 for Triple DES) and 16 x k precompute clocks per key change (section 10.3) |
| PARA_DES_KCHK_EN | 1 builds the key checks (weak, degenerate, 2^20 limit) | 1 | 0, 1 | None | `m_aesgcm_des_kchk` present; flags are 0 and `des_cap.kchk_en` reads 0 when 0 |
| LPARA_DES_BATCH_W | Width of the batch data (derived) | 128 x `PARA_AES_LANE_NUM` | Derived | Not overridable | Width of `i_batch_data` and `o_batch_data` |
| LPARA_DES_ENG_EN | 1 when the engine is built (derived) | `PARA_DES_EN` or `PARA_TDES_EN` | Derived | Not overridable | Generate condition of `u_des_core`, the decoder and the DES CSR |

### 8.2 Configurations

| Configuration | Parameter overrides | Features/interfaces | Expected hierarchy | Elaboration/lint/synthesis target |
|---|---|---|---|---|
| CFG-AES-ONLY | `PARA_DES_EN` = 0, `PARA_TDES_EN` = 0 (any base configuration) | Base features only; `o_int_des` tied 0 | New wrapper with the APB bypass, or the base wrapper | Bit-exact with the base (TEST-057) |
| CFG-DES | `PARA_DES_EN` = 1, `PARA_TDES_EN` = 0, rest default | FEAT-016, 019, 020, 024 | `m_aesgcm_des_acc_apb_top` or `_axi_top` | Lint; Yosys area and depth |
| CFG-TDES | `PARA_DES_EN` = 0, `PARA_TDES_EN` = 1 | FEAT-017, 018, 019, 020, 024 | Same | Same |
| CFG-TDES-DES | Both enables 1 | All FEAT-016 to FEAT-020, 024 | Same | Same |
| CFG-DES-800 | CFG-TDES-DES, `PARA_DES_RND_CLK` = 1, `PARA_DES_KS_MODE` = 0, `PARA_DES_KCHK_EN` = 1, a base 800 MHz configuration (CFG-800-D20) | Rounds at 19 levels or less | Same | Depth by the depth flow (TEST-080); DC sign-off by the integrator |
| CFG-DES-DEC | CFG-TDES-DES, `PARA_DES_DIR_MODE` = 2 | Decrypt-only legacy reader | Same | TEST-067 |
| CFG-DES-FAST | CFG-TDES-DES, `PARA_DES_RND_CLK` = 2 | Higher rate at a lower clock | Same | TEST-079 |
| CFG-DES-PRE | CFG-TDES-DES, `PARA_DES_KS_MODE` = 1 | Stored round keys | Same | TEST-068 |

### 8.3 Illegal configurations

An illegal parameter value or combination stops elaboration through the verification module `m_aesgcm_param_check` (extended, REQ-PARAM-101), as in the base specification (rule P14 keeps elaboration system tasks out of the design RTL). Illegal: `PARA_DES_EN` or `PARA_TDES_EN` greater than 1; `PARA_DES_RND_CLK` not 1 or 2; `PARA_DES_DIR_MODE` greater than 2; `PARA_DES_KS_MODE` greater than 1; `PARA_DES_KCHK_EN` greater than 1. A combination of a DES parameter with a base parameter is legal in every case; the option has no dependency on `PARA_AES_GCM_EN`, `PARA_AES_ARCH` or the other AES parameters. `PARA_AES_DIR_MODE` and `PARA_DES_DIR_MODE` are independent: a message with `des_cfg.cipher` = 0 follows the AES parameter and a DES message follows the DES parameter. With `PARA_AES_GCM_EN` = 0 the legacy path is still present (the legacy path is built whenever the sequencer exists), so the option is legal with a base configuration that has no GCM.

## 9. Data representation and arithmetic

### 9.1 Bit and byte numbering

All byte streams are numbered from byte 0 as in the base specification. A 64-bit *block* is a 64-bit unsigned vector with stream byte 8j at bits [63:56] (the leftmost byte) and byte 8j+7 at bits [7:0]; bit [63] is bit 1 (the leftmost bit) of REF-001 and REF-002, and bit [0] is bit 64. The 16-byte lane keeps the base convention: stream byte 0 at bits [127:120]; therefore the upper half [127:64] holds the earlier block.

| Item | Mapping |
|---|---|
| Single DES key | Key bytes 0 to 7 of the key store (`aesgcm_key_0`, `aesgcm_key_1`) form the 64-bit key with byte 0 at bits [63:56]; bit [63] is bit 1 of the key in REF-001 (the parity bit of byte 0 is bit [56]) |
| Triple DES keys | Key1 = key bytes 0 to 7, Key2 = bytes 8 to 15, Key3 = bytes 16 to 23 (`aesgcm_key_0` to `aesgcm_key_5`); two-key option: Key3 = Key1, bytes 16 to 23 ignored |
| Parity bits | The least significant bit of every key byte is a parity bit; it is ignored by the cipher and by the key checks (DEC-057) |
| IV (CBC) and initial counter block (CTR) | IV bytes 0 to 7 (`aesgcm_iv_0`, `aesgcm_iv_1`) with byte 0 at bits [63:56]; bytes 8 to 15 are ignored |
| AXI beat and PIO word | As the base specification |
| Round keys | 48-bit values K1 to K16 of one key, numbered as REF-002 section 2.1 |

### 9.2 Stream format

The input stream carries only the payload segment (AAD length 0, REQ-FUNC-112) padded with ignored bytes to a whole beat. Every 8 payload bytes are one block. For ECB and CBC the payload length is a multiple of 8 bytes, at least 8. For CTR the payload may have any length of 1 or more bytes; the last block is processed in full and truncated to the remaining bytes by `m_aesgcm_fmt_out`. The output stream is the payload of the same length followed by zero padding to a whole beat. A last lane that holds 8 bytes or fewer carries only its upper block (`i_batch_half_last`, DEC-058). Example: ECB with `aesgcm_datalen` = 24 on a 128-bit lane gives two lanes: lane 0 holds blocks 0 and 1, lane 1 holds block 2 in its upper half with `i_batch_half_last` = 1; the engine processes three blocks.

### 9.3 Arithmetic and encodings

The DEA is bit-exact REF-002 section 2.1 with the tables of Appendix A; the key schedule is the schedule of the same section (PC-1, the shift counts 1, 1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1, PC-2). Inverse transformation: the same function with the round keys in the order K16 to K1. Triple DES is composed from the DEA as REF-002 section 3.1.

CTR counter arithmetic: the counter block $T_j$ of block $j$ (counted from 0 within the message) satisfies $T_j[63:32] = T_0[63:32]$ and $T_j[31:0] = (T_0[31:0] + j)$ computed as an unsigned 33-bit sum whose bit 32 shall be 0 for every block that exists; the bounded implementation is a 32-bit incrementer with a carry flag (no remainder operator, rule ARI-05). A message of n blocks therefore needs $T_0[31:0] + (n - 1) \le 2^{32} - 1$; otherwise the first block whose index would carry raises `CTR_EXHAUST` (the carry out of bit 31 happens before block n-1 only in this case).

| Quantity | Width | Encoding / range | Extension / truncation | Overflow / invalid behavior |
|---|---:|---|---|---|
| `des_cfg.cipher` | 2 | 0 AES, 1 DES, 2 Triple DES, 3 reserved | none | 3, or 1 without `PARA_DES_EN`, or 2 without `PARA_TDES_EN`: `CFG_ERR` |
| `des_cfg.tdes_ko` | 1 | 0 three-key, 1 two-key | none | Ignored unless cipher is 2 |
| `aesgcm_cfg.mode` for DES | 3 | 0 ECB, 1 CBC, 4 CTR | none | 2, 3, 5, 6, 7: `CFG_ERR` |
| Payload length | 32 | ECB, CBC: multiple of 8, at least 8; CTR: at least 1 | Blocks = ceil(length / 8), evaluated with a 3-bit shift and a carry (no division) | ECB, CBC length not a multiple of 8, or 0: `LEN_ERR` |
| Block counter of the usage limit | 21 | 0 to 2^20; saturates at 2^20 | Counts blocks of encrypting messages of one key bundle | Reaching 2^20 sets `klim`; no error |
| Key-check flags | 5 | Bit order of `o_des_flags` | none | none |
| Event cause bits `des_irq_raw` | 3 | Bit 0 `kwk`, bit 1 `kdg`, bit 2 `klim` | none | none |

## 10. Detailed functional behavior

### 10.1 Modes and state transitions

The option adds one finite-state machine, `des`, in `m_aesgcm_des_eng`. The sequencer `m_aesgcm_seq` of the base specification keeps its FSM and its figures (`seq_setup`, `seq_data`, `seq_exc`); only the legacy path changes (table at the end of this section). The inventory of all FSMs of the accelerator is unchanged except for the new `des`.

**FSM `des` (module `m_aesgcm_des_eng`, clock `i_clk_core`, reset `i_rst_n_core`).** It controls the DES engine for one message: it takes the configuration, optionally precomputes round keys, takes entries, steps through their blocks, runs the rounds, offers the result entry and cleans up. A block takes LOAD (1 clock), RND (16 rounds per stage divided by `PARA_DES_RND_CLK`, times the number of stages) and FIN (1 clock).

The FSM is drawn in three linked views: the message view (`FSM_DES_MSG`: IDLE, KS, WAIT, LOAD), the block view (`FSM_DES_BLK`: LOAD, RND, FIN, EMIT, ERR, entered from LOAD of the message view) and the completion and clean-up view (`FSM_DES_CLR`: EMIT, WAIT, IDLE, ZERO, entered from EMIT of the block view). The table of states and the table of transitions below give the complete union. The global rule G1 (`i_zeroize_req` = 1 forces `ENUM_ST_DES_ZERO` from any state except ZERO, with priority over every other transition) is drawn in the clean-up view because ZERO is shown there; it applies to every state of the other two views.

<!-- FSM-DIAGRAM:DES engine, message view -->
![FSM state diagram of DES engine, message view](figures/aesgcm_des_fsm_msg.svg)

```json
{
  "page_name": "FSM_DES_MSG",
  "out_name": "aesgcm_des_fsm_msg.drawio",
  "function": "DES engine, message view",
  "initial": "ENUM_ST_DES_IDLE",
  "reset": {
    "signal": "i_rst_n_core",
    "active_level": "low"
  },
  "states": [
    {
      "name": "ENUM_ST_DES_IDLE",
      "conditional_exit": true,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_KS",
      "conditional_exit": true,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_WAIT",
      "conditional_exit": true,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_LOAD",
      "conditional_exit": false,
      "hold_conditions": []
    }
  ],
  "transitions": [
    {
      "src": "ENUM_ST_DES_IDLE",
      "dst": "ENUM_ST_DES_IDLE",
      "label": "",
      "route_side": "right"
    },
    {
      "src": "ENUM_ST_DES_KS",
      "dst": "ENUM_ST_DES_KS",
      "label": "",
      "route_side": "left"
    },
    {
      "src": "ENUM_ST_DES_WAIT",
      "dst": "ENUM_ST_DES_WAIT",
      "label": "",
      "route_side": "left"
    },
    {
      "src": "ENUM_ST_DES_IDLE",
      "dst": "ENUM_ST_DES_KS",
      "label": "cfg with key to precompute"
    },
    {
      "src": "ENUM_ST_DES_IDLE",
      "dst": "ENUM_ST_DES_WAIT",
      "label": "cfg, nothing to precompute"
    },
    {
      "src": "ENUM_ST_DES_KS",
      "dst": "ENUM_ST_DES_WAIT",
      "label": "round keys done"
    },
    {
      "src": "ENUM_ST_DES_WAIT",
      "dst": "ENUM_ST_DES_LOAD",
      "label": "entry ready"
    }
  ],
  "condition_aliases": [
    {
      "label": "cfg with key to precompute",
      "expression": "i_cfg_valid && o_cfg_ready && (PARA_DES_KS_MODE == 1) && !w_rk_valid_same"
    },
    {
      "label": "cfg, nothing to precompute",
      "expression": "i_cfg_valid && o_cfg_ready && ((PARA_DES_KS_MODE == 0) || w_rk_valid_same)"
    },
    {
      "label": "round keys done",
      "expression": "w_ks_cnt_last"
    },
    {
      "label": "entry ready",
      "expression": "w_in_full && !w_out_full"
    }
  ],
  "global_overrides": [],
  "layout": {
    "margin": 160,
    "positions": {
      "ENUM_ST_DES_IDLE": [
        1720,
        460
      ],
      "ENUM_ST_DES_KS": [
        680,
        460
      ],
      "ENUM_ST_DES_WAIT": [
        680,
        760
      ],
      "ENUM_ST_DES_LOAD": [
        160,
        760
      ]
    }
  }
}
```

*Figure 10-1. FSM state diagram of DES engine, message view. Source: `figures/aesgcm_des_fsm_msg.drawio` (draw.io, VLSIT library, generated by `vlsit_fsm_diagram.py`).*
<!-- /FSM-DIAGRAM:DES engine, message view -->

<!-- FSM-DIAGRAM:DES engine, block view -->
![FSM state diagram of DES engine, block view](figures/aesgcm_des_fsm_blk.svg)

```json
{
  "page_name": "FSM_DES_BLK",
  "out_name": "aesgcm_des_fsm_blk.drawio",
  "function": "DES engine, block view",
  "initial": "ENUM_ST_DES_LOAD",
  "states": [
    {
      "name": "ENUM_ST_DES_LOAD",
      "conditional_exit": false,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_RND",
      "conditional_exit": true,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_FIN",
      "conditional_exit": false,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_EMIT",
      "conditional_exit": false,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_ERR",
      "conditional_exit": true,
      "hold_conditions": []
    }
  ],
  "transitions": [
    {
      "src": "ENUM_ST_DES_RND",
      "dst": "ENUM_ST_DES_RND",
      "label": "",
      "route_side": "right"
    },
    {
      "src": "ENUM_ST_DES_ERR",
      "dst": "ENUM_ST_DES_ERR",
      "label": "",
      "route_side": "right"
    },
    {
      "src": "ENUM_ST_DES_LOAD",
      "dst": "ENUM_ST_DES_RND",
      "label": "load done"
    },
    {
      "src": "ENUM_ST_DES_LOAD",
      "dst": "ENUM_ST_DES_ERR",
      "label": "counter wrap"
    },
    {
      "src": "ENUM_ST_DES_RND",
      "dst": "ENUM_ST_DES_FIN",
      "label": "rounds done"
    },
    {
      "src": "ENUM_ST_DES_FIN",
      "dst": "ENUM_ST_DES_LOAD",
      "label": "more blocks"
    },
    {
      "src": "ENUM_ST_DES_FIN",
      "dst": "ENUM_ST_DES_EMIT",
      "label": "entry done"
    }
  ],
  "condition_aliases": [
    {
      "label": "load done",
      "expression": "!w_ctr_wrap"
    },
    {
      "label": "counter wrap",
      "expression": "w_ctr_wrap"
    },
    {
      "label": "rounds done",
      "expression": "w_rnd_last && w_stage_last"
    },
    {
      "label": "more blocks",
      "expression": "!w_blk_last"
    },
    {
      "label": "entry done",
      "expression": "w_blk_last"
    }
  ],
  "global_overrides": [],
  "layout": {
    "margin": 160,
    "positions": {
      "ENUM_ST_DES_LOAD": [
        1200,
        160
      ],
      "ENUM_ST_DES_RND": [
        1720,
        460
      ],
      "ENUM_ST_DES_FIN": [
        680,
        460
      ],
      "ENUM_ST_DES_EMIT": [
        680,
        760
      ],
      "ENUM_ST_DES_ERR": [
        160,
        460
      ]
    }
  },
  "continuation": {
    "entries": [
      {
        "from_view": "FSM_DES_MSG",
        "entry": "ENUM_ST_DES_LOAD",
        "side": "left"
      }
    ]
  }
}
```

*Figure 10-2. FSM state diagram of DES engine, block view. Source: `figures/aesgcm_des_fsm_blk.drawio` (draw.io, VLSIT library, generated by `vlsit_fsm_diagram.py`).*
<!-- /FSM-DIAGRAM:DES engine, block view -->

<!-- FSM-DIAGRAM:DES engine, completion and clean-up view -->
![FSM state diagram of DES engine, completion and clean-up view](figures/aesgcm_des_fsm_clr.svg)

```json
{
  "page_name": "FSM_DES_CLR",
  "out_name": "aesgcm_des_fsm_clr.drawio",
  "function": "DES engine, completion and clean-up view",
  "initial": "ENUM_ST_DES_EMIT",
  "states": [
    {
      "name": "ENUM_ST_DES_EMIT",
      "conditional_exit": true,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_WAIT",
      "conditional_exit": false,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_IDLE",
      "conditional_exit": false,
      "hold_conditions": []
    },
    {
      "name": "ENUM_ST_DES_ZERO",
      "conditional_exit": false,
      "hold_conditions": []
    }
  ],
  "transitions": [
    {
      "src": "ENUM_ST_DES_EMIT",
      "dst": "ENUM_ST_DES_EMIT",
      "label": "",
      "route_side": "right"
    },
    {
      "src": "ENUM_ST_DES_ZERO",
      "dst": "ENUM_ST_DES_IDLE",
      "label": "clean"
    },
    {
      "src": "ENUM_ST_DES_EMIT",
      "dst": "ENUM_ST_DES_WAIT",
      "label": "result taken"
    },
    {
      "src": "ENUM_ST_DES_EMIT",
      "dst": "ENUM_ST_DES_IDLE",
      "label": "message end"
    }
  ],
  "condition_aliases": [
    {
      "label": "result taken",
      "expression": "i_batch_ready && !w_msg_last"
    },
    {
      "label": "message end",
      "expression": "i_batch_ready && w_msg_last"
    },
    {
      "label": "clean",
      "expression": "1'b1"
    }
  ],
  "global_overrides": [
    {
      "id": "G1",
      "source": "ANY STATE except ZERO",
      "destination": "ENUM_ST_DES_ZERO",
      "expression": "i_zeroize_req",
      "note": "Zeroize forces the clean-up state; it has priority over every other transition."
    }
  ],
  "layout": {
    "margin": 160,
    "positions": {
      "ENUM_ST_DES_EMIT": [
        680,
        460
      ],
      "ENUM_ST_DES_WAIT": [
        160,
        160
      ],
      "ENUM_ST_DES_IDLE": [
        2240,
        460
      ],
      "ENUM_ST_DES_ZERO": [
        1200,
        460
      ]
    }
  },
  "continuation": {
    "entries": [
      {
        "from_view": "FSM_DES_BLK",
        "entry": "ENUM_ST_DES_EMIT",
        "side": "left"
      }
    ]
  }
}
```

*Figure 10-3. FSM state diagram of DES engine, completion and clean-up view. Source: `figures/aesgcm_des_fsm_clr.drawio` (draw.io, VLSIT library, generated by `vlsit_fsm_diagram.py`).*
<!-- /FSM-DIAGRAM:DES engine, completion and clean-up view -->

| State | Role | Outputs and actions |
|---|---|---|
| `ENUM_ST_DES_IDLE` | Reset state; waits for a configuration | `o_cfg_ready` = 1; `o_batch_ready` = 0; data-dependent registers are 0 |
| `ENUM_ST_DES_KS` | Computes and stores the round keys of the distinct keys of the bundle, one round key per clock (only `PARA_DES_KS_MODE` = 1) | Writes the stored round keys; `o_batch_ready` = 0 |
| `ENUM_ST_DES_WAIT` | Configured; waits until an input entry is in the input buffer and the output buffer is free | `o_batch_ready` = 1 while the input buffer is free |
| `ENUM_ST_DES_LOAD` | Takes the next block of the entry; applies the initial permutation and the chain or counter whitening; loads the round state | One clock; the block index selects the half-lane |
| `ENUM_ST_DES_RND` | Runs the rounds of the current stage; at the last round of a stage the stage counter advances (Triple DES) and the halves are exchanged | Round counter and stage counter increment; the key-check unit examines the key of the stage during the first block |
| `ENUM_ST_DES_FIN` | Final permutation, post exclusive-or, chain or counter update, write of the output block, count of the block for the usage limit | One clock |
| `ENUM_ST_DES_EMIT` | Offers the output entry until the consumer takes it | `o_batch_valid` = 1 |
| `ENUM_ST_DES_ERR` | Holds the counter-exhaustion error until the sequencer requests the clean-up | `o_err_valid` = 1, `o_err_code` = 3 |
| `ENUM_ST_DES_ZERO` | Clears the key copy, the stored round keys and all data-dependent registers | One clock; `o_zeroize_done` pulse when the request caused it |

| From | To | Transition event | Condition mapping |
|---|---|---|---|
| IDLE | KS | cfg_fire and a key to precompute | `i_cfg_valid` = 1, `o_cfg_ready` = 1, `PARA_DES_KS_MODE` = 1, and the key bundle differs from the stored one or the stored keys are not valid |
| IDLE | WAIT | cfg_fire, nothing to precompute | `i_cfg_valid` = 1, `o_cfg_ready` = 1, and (`PARA_DES_KS_MODE` = 0, or the stored round keys are valid for the same key bundle) |
| KS | WAIT | ks_done | The round-key counter reached 16 x k - 1 (k = number of distinct keys: 1 for DES, 2 for two-key and 3 for three-key Triple DES) |
| WAIT | LOAD | start of an entry | Input buffer full and output buffer free |
| LOAD | ERR | ctr_wrap | CTR mode and the counter would carry out of bit 31 for a block that exists |
| LOAD | RND | load done | Not ctr_wrap |
| RND | RND | next round | Not the last round of the last stage |
| RND | FIN | rounds done | The last round of the last stage executed |
| FIN | LOAD | more_blocks | The block index is less than the number of blocks of the entry minus 1 (the half-lane rule of `i_batch_half_last` counts the last block) |
| FIN | EMIT | entry_done | The last block of the entry finished |
| EMIT | WAIT | result_taken | `i_batch_ready` = 1 and the entry was not the last of the message |
| EMIT | IDLE | message_end | `i_batch_ready` = 1 and the entry was the last of the message |
| any except ZERO | ZERO | zeroize | `i_zeroize_req` = 1 |
| ZERO | IDLE | clean | Always, after one clock |

**Modes of the engine.** The mode is data, not a state: `i_cfg_mode` and `i_cfg_decipher` select the pre- and post-processing of 5.3 inside `m_aesgcm_des_mode`, and `i_cfg_cipher` with `i_cfg_tdes_ko` selects the number of stages (1 or 3) and the key order inside `m_aesgcm_des_ks`.

**Changes to the sequencer `m_aesgcm_seq` (legacy path).**

| Sequencer state | Base behavior | Behavior with `des_cipher` not 0 |
|---|---|---|
| IDLE | Waits for a configuration bundle | Unchanged; latches the cipher bits of the bundle |
| KEY | Selects the key (APB or side-load) | Unchanged; the key size field is ignored |
| PY_CFG | Configures the AES core and waits for `o_cfg_ready` | Configures `u_des_core` with the same handshake (`i_cfg_cipher` = 0 for single DES and 1 for Triple DES); the AES core stays idle |
| PAY | Streams entries to the AES core and collects its output entries | The same with `u_des_core`; sets `i_batch_half_last` on the last entry when the remaining payload fits in the upper block of the last lane |
| FIN | Reports the status bundle | Adds the five key-check flags (`o_sts_flags`) to the bundle; waits for `u_xing_des_early` to be idle before sending it (REQ-SEC-105) |
| ABRT, zeroize paths | Raise `i_zeroize_req` to the AES core | Raise it to `u_des_core` as well and wait for `o_zeroize_done` |

### 10.2 Operations

| Operation | Trigger | Preconditions | Steps | Result | Errors |
|---|---|---|---|---|---|
| OP-101 DES message | `aesgcm_ctrl.start` with `des_cfg.cipher` = 1 | `PARA_DES_EN` = 1; mode 0, 1 or 4; AAD length 0; payload length valid (9.2); direction built | Section 5.3 with one stage | Output stream of the same length; `DONE` | `CFG_ERR`, `LEN_ERR`, `CTR_EXHAUST`, `PROTO_ERR` |
| OP-102 Triple DES message | `start` with `des_cfg.cipher` = 2 | `PARA_TDES_EN` = 1; as OP-101; keying option set | Section 5.3 with three stages in the order of REF-002 3.1 | As OP-101; key-check flags | As OP-101 |
| OP-103 Key check | Automatic in every DES or Triple DES message | `PARA_DES_KCHK_EN` = 1 | Weak-key test of the key of each stage during the first block, degenerate test of the bundle, early report at the end of the first block, block count and report at the message end | `des_sts` flags, events KEY_WEAK and KEY_LIMIT | None (flags only) |
| OP-104 Abort and zeroize | `aesgcm_ctrl.abort` or `zeroize`; fatal error | Any time | `i_zeroize_req` to the engine; state ZERO | Key copy, stored round keys, buffers 0; `o_zeroize_done` | None |
| OP-105 Event injection | Software writes `des_irq_inj` | None | Rising edge raises the raw event | `des_irq_raw` bit set | None |

### 10.3 Cycle-level behavior

**Waveform plan (rule R-024).** The list below is proposed for confirmation by the user. Nothing is drawn before the user's answer.

| Waveform ID | Function / operation | Scenario (success / error / corner) | Signals shown | Figure | Confirmed by user |
|---|---|---|---|---|---|
| WF-101 | OP-101: single DES ECB encrypt, one block | Success: configuration, entry, 18 clocks, result entry | `i_clk_core`, `i_cfg_valid`, `o_cfg_ready`, FSM state, `i_batch_valid`, `o_batch_ready`, round counter, `o_batch_valid`, `i_batch_ready` | figures/WF-101_des_ecb.svg | 2026-12-06 |
| WF-102 | OP-102: Triple DES CBC encrypt, two blocks of one lane | Success: stage changes, chain update, 100 clocks | FSM state, stage counter, round counter, chain, `o_batch_valid` | figures/WF-102_tdes_cbc.svg | 2026-12-06 |
| WF-103 | OP-101: CTR with a 12-byte payload | Corner: two blocks in one lane (8 and 4 bytes), counter increment, truncation by the formatter | State, counter, `i_batch_half_last`, `o_batch_data` | figures/WF-103_ctr_12byte.svg | 2026-12-06 |
| WF-104 | OP-101: CTR counter exhaustion | Error: ERR state, `CTR_EXHAUST`, zeroize request | Counter low word, `o_err_valid`, `o_err_code`, `i_zeroize_req`, `o_zeroize_done` | figures/WF-104_ctr_exhaust.svg | 2026-12-06 |
| WF-105 | OP-103: weak key message | Success with warning: early flags after the first block (CDC-011), `o_des_early_vld`, raw event, `o_int_des`, then the status bundle without a second event | `o_sts_flags`, `o_sts_early_vld`, early bundle, `o_des_early_vld`, `o_des_flags`, `des_irq_raw.kwk`, `o_int_des`, status bundle, `o_des_sts_vld` | figures/WF-105_weak_key.svg | 2026-12-06 |
| WF-106 | OP-104: abort during the rounds | Corner: ZERO state, key copy cleared within 4 clocks | `i_zeroize_req`, state, key-valid flag, `o_zeroize_done` | figures/WF-106_abort_rounds.svg | 2026-12-06 |
| WF-107 | OP-101: backpressure on the result entry | Corner: EMIT held, next entry waits | `o_batch_valid`, `i_batch_ready`, `o_batch_ready`, state | figures/WF-107_backpressure.svg | 2026-12-06 |
| WF-108 | IF-001: APB decoder windows | Success and error: access in the AES window, in the DES window, unmapped access with `i_slverr_en` 1 and 0 | `i_apb_psel`, `i_apb_penable`, `i_apb_paddr`, `o_apb_pready`, `o_apb_pslverr`, window selects | figures/WF-108_apb_decoder.svg | 2026-12-06 |
| WF-109 | OP-102: `PARA_DES_KS_MODE` = 1 | Corner: precompute of two keys, then a second message with the same key skipping the precompute | State, round-key counter, key-valid flag | figures/WF-109_ks_stored.svg | 2026-12-06 |
| WF-110 | OP-105: interrupt flow | Success and corner: injected KEY_LIMIT, enable, `o_int_des`, write-1-to-clear, simultaneous set and clear | `des_irq_inj`, `des_irq_raw`, `des_irq_en`, `o_int_des` | figures/WF-110_interrupt.svg | 2026-12-06 |
| WF-111 | OP-104: reset of the core domain only, then zeroize | Error and recovery: `busy` stays 1 after a single-domain reset (ASM-007), zeroize clears the key copy | `i_rst_n_core`, FSM state, key-valid flag, `aesgcm_sts.busy`, `i_zeroize_req`, `o_zeroize_done` | figures/WF-111_reset_recover.svg | 2026-12-06 |
| WF-112 | OP-102: two messages with the same key back to back | Corner: the block count of the key bundle is kept across messages, no key change | `i_cfg_valid`, key-changed flag, FSM state, block count | figures/WF-112_same_key.svg | 2026-12-06 |
| WF-113 | OP-101: four-lane entry of 7 blocks, last lane half | Corner: `i_batch_half_last`, lower block of lane 3 never loaded | `i_batch_lane_valid`, `i_batch_half_last`, FSM state, lane, half, block index, `o_batch_valid` | figures/WF-113_four_lane_half.svg | 2026-12-06 |

The user confirmed this list with extra corner cases (option C of the waveform question) on 2026-12-06; WF-111 to WF-113 are the added corner cases (TBD-017 closed).

**Block and message timing (clocks of `i_clk_core`).** R is `PARA_DES_RND_CLK`; S is the number of stages (1 for DES, 3 for Triple DES, also for two-key); k is the number of distinct keys (1, 2 or 3).

| Step | Clocks | Note |
|---|---:|---|
| Configuration accepted, IDLE to WAIT or KS | 1 | The handshake clock |
| Precompute of round keys (`PARA_DES_KS_MODE` = 1, key changed or not valid) | 16 x k | One round key per clock; none when the stored keys are valid for the same bundle |
| WAIT to LOAD | 1 | When an entry is present and the output buffer is free |
| LOAD | 1 | |
| RND | 16 x S / R | Rounds of all stages |
| FIN | 1 | |
| Block time T = 2 + 16 x S / R | 18, 50 (R = 1); 10, 26 (R = 2) | REQ-PERF-101 |
| Entry of m blocks | m x T + 1 (EMIT, no backpressure) | m is 2 x `PARA_AES_LANE_NUM` at most |
| Message of n blocks | 1 + (precompute) + n x T + number of entries (WAIT and EMIT overhead) | The sequencer overhead of the base specification adds to this |

Example 1: three-key Triple DES, `PARA_DES_RND_CLK` = 1, `PARA_DES_KS_MODE` = 0, a lane of two blocks in one entry: 1 + (1 + 2 x 50 + 1) = 103 clocks from the configuration to the result entry (the waiting clock WAIT to LOAD counts once for the first block). Example 2: single DES with `PARA_DES_KS_MODE` = 1 and a new key: 1 + 16 + (1 + 18) = 36 clocks for one block; a second message with the same key needs 1 + (1 + 18) = 20 clocks.

**Added latency of the AES path:** 0 clocks (REQ-PERF-103). **Added latency of the APB path:** 0 clocks (the decoder is combinational, DEC-065).

#### 10.3.1 Waveforms of the plan

Each figure is rendered from the WaveJSON source beside it (`figures/WF-nnn_` plus the short name, extension `.json`); the fenced `wavedrom` block after each image repeats the displayed data. Signal names follow the naming rule of section 2; FSM state values use the `ENUM_ST_DES_` names without the prefix.

![WF-101 Single DES ECB encryption of one block (core clock)](figures/WF-101_des_ecb.svg)

```wavedrom
{
 "head": {
  "text": "WF-101 Single DES ECB encryption of one block (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p......................."
  },
  {
   "name": "i_cfg_valid",
   "wave": "010000000000000000000000"
  },
  {
   "name": "o_cfg_ready",
   "wave": "110000000000000000000001"
  },
  {
   "name": "state des",
   "wave": "=.=.==...............===",
   "data": [
    "IDLE",
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE"
   ]
  },
  {
   "name": "i_batch_valid",
   "wave": "001000000000000000000000"
  },
  {
   "name": "o_batch_ready",
   "wave": "001000000000000000000000"
  },
  {
   "name": "round counter",
   "wave": "x....=...............x..",
   "data": [
    "0 to 15"
   ]
  },
  {
   "name": "o_batch_valid",
   "wave": "000000000000000000000010"
  },
  {
   "name": "i_batch_ready",
   "wave": "000000000000000000000010"
  }
 ],
 "foot": {
  "text": "One block takes LOAD, 16 rounds and FIN: 18 clocks (REQ-PERF-101). The entry is taken in the clock after o_batch_ready."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-101. WF-101 Single DES ECB encryption of one block (core clock). Source: `figures/WF-101_des_ecb.json`.*

![WF-102 Triple DES CBC encryption of two blocks of one lane (core clock)](figures/WF-102_tdes_cbc.svg)

```wavedrom
{
 "head": {
  "text": "WF-102 Triple DES CBC encryption of two blocks of one lane (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p......|..|..|.....|..."
  },
  {
   "name": "i_cfg_valid",
   "wave": "0100000|00|00|00000|000"
  },
  {
   "name": "i_batch_valid",
   "wave": "0010000|00|00|00000|000"
  },
  {
   "name": "state des",
   "wave": "=.=.==.|..|..|===..|===",
   "data": [
    "IDLE",
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE"
   ]
  },
  {
   "name": "stage counter",
   "wave": "x....=.|=.|=.|x.=..|x..",
   "data": [
    "0",
    "1",
    "2",
    "0 to 2"
   ]
  },
  {
   "name": "block index",
   "wave": "x...=..|..|..|=....|x..",
   "data": [
    "0",
    "1"
   ]
  },
  {
   "name": "chain",
   "wave": "=......|..|..|.=...|.=.",
   "data": [
    "IV",
    "C0",
    "C1"
   ]
  },
  {
   "name": "o_batch_valid",
   "wave": "0000000|00|00|00000|010"
  }
 ],
 "foot": {
  "text": "Each gap hides rounds of a stage that are not drawn (16 clocks per stage, 50 clocks per block). The chain register takes the block result at FIN and is the pre-whitening input of the next block (REQ-FUNC-108)."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-102. WF-102 Triple DES CBC encryption of two blocks of one lane (core clock). Source: `figures/WF-102_tdes_cbc.json`.*

![WF-103 Single DES CTR with a payload of 12 bytes (core clock)](figures/WF-103_ctr_12byte.svg)

```wavedrom
{
 "head": {
  "text": "WF-103 Single DES CTR with a payload of 12 bytes (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p.......|............."
  },
  {
   "name": "i_batch_valid",
   "wave": "10000000|0000000000000"
  },
  {
   "name": "i_batch_last",
   "wave": "10000000|0000000000000"
  },
  {
   "name": "i_batch_half_last",
   "wave": "00000000|0000000000000"
  },
  {
   "name": "state des",
   "wave": "=.==....|===....===...",
   "data": [
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE"
   ]
  },
  {
   "name": "counter low word",
   "wave": "=.......|..=.....=....",
   "data": [
    "T0",
    "T0+1",
    "T0+2"
   ]
  },
  {
   "name": "block index",
   "wave": "x.=.....|..=......x...",
   "data": [
    "0",
    "1"
   ]
  },
  {
   "name": "o_batch_valid",
   "wave": "00000000|0000000000100"
  },
  {
   "name": "o_batch_data",
   "wave": "x.......|..........=.x",
   "data": [
    "D xor KS"
   ]
  }
 ],
 "foot": {
  "text": "Two blocks in one lane (8 bytes and 4 bytes): the counter low word increments once per block after the block is loaded; the formatter drops the last 4 bytes of the second block."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-103. WF-103 Single DES CTR with a payload of 12 bytes (core clock). Source: `figures/WF-103_ctr_12byte.json`.*

![WF-104 CTR counter exhaustion with the counter low word at 0xFFFFFFFF (core clock)](figures/WF-104_ctr_exhaust.svg)

```wavedrom
{
 "head": {
  "text": "WF-104 CTR counter exhaustion with the counter low word at 0xFFFFFFFF (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p..|........."
  },
  {
   "name": "state des",
   "wave": "===|..===..==",
   "data": [
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "ERR",
    "ZERO",
    "IDLE"
   ]
  },
  {
   "name": "counter low word",
   "wave": "=..|....=....",
   "data": [
    "FFFFFFFF",
    "wrap"
   ]
  },
  {
   "name": "ctr_wrap",
   "wave": "000|000100000"
  },
  {
   "name": "o_err_valid",
   "wave": "000|000011000"
  },
  {
   "name": "o_err_code",
   "wave": "x..|....=.x..",
   "data": [
    "3"
   ]
  },
  {
   "name": "i_err_ready",
   "wave": "000|000001000"
  },
  {
   "name": "i_zeroize_req",
   "wave": "000|000000111"
  },
  {
   "name": "o_zeroize_done",
   "wave": "000|000000001"
  }
 ],
 "foot": {
  "text": "The first block uses counter value 0xFFFFFFFF and is legal; the second block would carry out of bit 31, so the engine reports error code 3 (CTR_EXHAUST) and waits in ERR until the sequencer requests the clean-up."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-104. WF-104 CTR counter exhaustion with the counter low word at 0xFFFFFFFF (core clock). Source: `figures/WF-104_ctr_exhaust.json`.*

![WF-105 Weak key message: early flags after the first block, KEY_WEAK interrupt and status bundle (CORE clock, then BUS clock)](figures/WF-105_weak_key.svg)

```wavedrom
{
 "head": {
  "text": "WF-105 Weak key message: early flags after the first block, KEY_WEAK interrupt and status bundle (CORE clock, then BUS clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p..................."
  },
  {
   "name": "state des",
   "wave": "=...===....===......",
   "data": [
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE"
   ]
  },
  {
   "name": "o_sts_flags[0] (wk_k1)",
   "wave": "00000111111111111111"
  },
  {
   "name": "o_sts_early_vld",
   "wave": "00000100000000000000"
  },
  {
   "name": "early bundle req",
   "wave": "00000011110000000000"
  },
  {
   "name": "early bundle ack",
   "wave": "00000000111000000000"
  },
  {
   "name": "o_des_early_vld",
   "wave": "00000000000100000000"
  },
  {
   "name": "o_des_flags[0]",
   "wave": "00000000000111111111"
  },
  {
   "name": "des_irq_raw.kwk",
   "wave": "00000000000011110000"
  },
  {
   "name": "des_irq_sts.kwk",
   "wave": "00000000000011110000"
  },
  {
   "name": "o_int_des",
   "wave": "00000000000001111000"
  },
  {
   "name": "apb write 1 to raw.kwk",
   "wave": "00000000000000010000"
  },
  {
   "name": "status bundle req",
   "wave": "00000000000000111100"
  },
  {
   "name": "status bundle ack",
   "wave": "00000000000000001110"
  },
  {
   "name": "o_des_sts_vld",
   "wave": "00000000000000000001"
  }
 ],
 "foot": {
  "text": "Key1 is weak: the flag is final at the end of the first block and travels in the early bundle (CDC-011), so KEY_WEAK is raised while the message still runs. The status bundle at the message end repeats the flag and raises no second KEY_WEAK event; the software clear in the drawn window stays cleared. des_irq_en.kwk is 1; clocks are drawn related (1:1) and the rounds compressed."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-105. WF-105 Weak key message: early flags after the first block, KEY_WEAK interrupt and status bundle (CORE clock, then BUS clock). Source: `figures/WF-105_weak_key.json`.*

![WF-106 Abort during the rounds: clean-up within 4 clocks (core clock)](figures/WF-106_abort_rounds.svg)

```wavedrom
{
 "head": {
  "text": "WF-106 Abort during the rounds: clean-up within 4 clocks (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p.|......"
  },
  {
   "name": "state des",
   "wave": "=.|.==...",
   "data": [
    "RND",
    "ZERO",
    "IDLE"
   ]
  },
  {
   "name": "i_zeroize_req",
   "wave": "00|111000"
  },
  {
   "name": "key copy valid",
   "wave": "11|110000"
  },
  {
   "name": "stored keys valid",
   "wave": "11|110000"
  },
  {
   "name": "buffers valid",
   "wave": "11|110000"
  },
  {
   "name": "o_zeroize_done",
   "wave": "00|001000"
  }
 ],
 "foot": {
  "text": "i_zeroize_req is held until o_zeroize_done; the engine passes ZERO for one clock; all key-derived registers and buffers read 0 afterwards (REQ-FUNC-119)."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-106. WF-106 Abort during the rounds: clean-up within 4 clocks (core clock). Source: `figures/WF-106_abort_rounds.json`.*

![WF-107 Backpressure on the result entry (core clock)](figures/WF-107_backpressure.svg)

```wavedrom
{
 "head": {
  "text": "WF-107 Backpressure on the result entry (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p..........."
  },
  {
   "name": "state des",
   "wave": "=....===....",
   "data": [
    "EMIT",
    "WAIT",
    "LOAD",
    "RND"
   ]
  },
  {
   "name": "o_batch_valid",
   "wave": "111110000000"
  },
  {
   "name": "i_batch_ready",
   "wave": "000010000000"
  },
  {
   "name": "input buffer full",
   "wave": "111111100000"
  },
  {
   "name": "o_batch_ready",
   "wave": "000000011111"
  },
  {
   "name": "output buffer full",
   "wave": "111110000000"
  }
 ],
 "foot": {
  "text": "Entry A waits in the output buffer until the consumer takes it; entry B is already in the input buffer (accepted while A was processed) and starts the clock after the output buffer is free."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-107. WF-107 Backpressure on the result entry (core clock). Source: `figures/WF-107_backpressure.json`.*

![WF-108 APB decoder: AES window, DES window and an unmapped address (BUS clock)](figures/WF-108_apb_decoder.svg)

```wavedrom
{
 "head": {
  "text": "WF-108 APB decoder: AES window, DES window and an unmapped address (BUS clock)"
 },
 "signal": [
  {
   "name": "i_clk_bus",
   "wave": "p.........."
  },
  {
   "name": "i_apb_psel",
   "wave": "01111111100"
  },
  {
   "name": "i_apb_penable",
   "wave": "00110110100"
  },
  {
   "name": "i_apb_paddr",
   "wave": "x=..=..=.x.",
   "data": [
    "0x0040",
    "0x1008",
    "0x2000"
   ]
  },
  {
   "name": "psel to AES CSR",
   "wave": "01110000000"
  },
  {
   "name": "psel to DES CSR",
   "wave": "00001110000"
  },
  {
   "name": "o_apb_pready",
   "wave": "00010010100"
  },
  {
   "name": "o_apb_pslverr",
   "wave": "00000000100"
  },
  {
   "name": "i_slverr_en",
   "wave": "11111111111"
  }
 ],
 "foot": {
  "text": "The CSRs answer after one wait state; the unmapped access is answered by the decoder in the first access cycle with PSLVERR (i_slverr_en = 1, DEC-065). The DES CSR sees the rebased offset 0x008."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-108. WF-108 APB decoder: AES window, DES window and an unmapped address (BUS clock). Source: `figures/WF-108_apb_decoder.json`.*

![WF-109 Stored round keys: precompute for a new key, none for the same key (core clock)](figures/WF-109_ks_stored.svg)

```wavedrom
{
 "head": {
  "text": "WF-109 Stored round keys: precompute for a new key, none for the same key (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p...|.....|........"
  },
  {
   "name": "i_cfg_valid",
   "wave": "0100|00000|00001000"
  },
  {
   "name": "key changed",
   "wave": "0100|00000|00000000"
  },
  {
   "name": "state des",
   "wave": "=.=.|.=.==|.===.=.=",
   "data": [
    "IDLE",
    "KS",
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE",
    "WAIT",
    "LOAD"
   ]
  },
  {
   "name": "round key counter",
   "wave": "x.=.|.x...|........",
   "data": [
    "0 to 15"
   ]
  },
  {
   "name": "stored keys valid",
   "wave": "0000|01111|11111111"
  }
 ],
 "foot": {
  "text": "Single DES, one key: 16 clocks of precompute after a changed key. The second message uses the same key, so the engine goes from IDLE to WAIT at once (DEC-067)."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-109. WF-109 Stored round keys: precompute for a new key, none for the same key (core clock). Source: `figures/WF-109_ks_stored.json`.*

![WF-110 Interrupt flow of KEY_LIMIT: injection, enable, write-1-to-clear, simultaneous set and clear (BUS clock)](figures/WF-110_interrupt.svg)

```wavedrom
{
 "head": {
  "text": "WF-110 Interrupt flow of KEY_LIMIT: injection, enable, write-1-to-clear, simultaneous set and clear (BUS clock)"
 },
 "signal": [
  {
   "name": "i_clk_bus",
   "wave": "p.................."
  },
  {
   "name": "des_irq_en.klim",
   "wave": "0011111111111111111"
  },
  {
   "name": "des_irq_inj.klim",
   "wave": "0000111111001111111"
  },
  {
   "name": "injection edge",
   "wave": "0000100000001000000"
  },
  {
   "name": "apb write 1 to raw.klim",
   "wave": "0000000010001001000"
  },
  {
   "name": "des_irq_raw.klim",
   "wave": "0000011110000111000"
  },
  {
   "name": "des_irq_sts.klim",
   "wave": "0000011110000111000"
  },
  {
   "name": "o_int_des",
   "wave": "0000001111000011100"
  }
 ],
 "foot": {
  "text": "A rising edge of the injection bit loads the raw event; the interrupt follows one clock later. At clock 12 the injection edge and the software clear coincide and the event is kept (hardware wins)."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-110. WF-110 Interrupt flow of KEY_LIMIT: injection, enable, write-1-to-clear, simultaneous set and clear (BUS clock). Source: `figures/WF-110_interrupt.json`.*

![WF-111 Reset of the core domain only during a message, then zeroize recovery (core clock)](figures/WF-111_reset_recover.svg)

```wavedrom
{
 "head": {
  "text": "WF-111 Reset of the core domain only during a message, then zeroize recovery (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p.|....|......"
  },
  {
   "name": "i_rst_n_core",
   "wave": "11|0001|111111"
  },
  {
   "name": "state des",
   "wave": "=.|=...|...==.",
   "data": [
    "RND",
    "IDLE",
    "ZERO",
    "IDLE"
   ]
  },
  {
   "name": "key copy valid",
   "wave": "11|0000|000000"
  },
  {
   "name": "aesgcm_sts.busy (BUS)",
   "wave": "11|1111|111100"
  },
  {
   "name": "zeroize command",
   "wave": "00|0001|100000"
  },
  {
   "name": "i_zeroize_req",
   "wave": "00|0000|011100"
  },
  {
   "name": "o_zeroize_done",
   "wave": "00|0000|000100"
  }
 ],
 "foot": {
  "text": "After a single-domain reset the busy flag of the BUS domain stays 1; software issues zeroize (ASM-007) and the acknowledge report clears busy."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-111. WF-111 Reset of the core domain only during a message, then zeroize recovery (core clock). Source: `figures/WF-111_reset_recover.json`.*

![WF-112 Two messages with the same key back to back: key bundle count and no key change (core clock)](figures/WF-112_same_key.svg)

```wavedrom
{
 "head": {
  "text": "WF-112 Two messages with the same key back to back: key bundle count and no key change (core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p.....|.......|..."
  },
  {
   "name": "i_cfg_valid",
   "wave": "010000|0010000|000"
  },
  {
   "name": "key changed",
   "wave": "010000|0000000|000"
  },
  {
   "name": "state des",
   "wave": "=.=.==.====.==.===",
   "data": [
    "IDLE",
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE",
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE"
   ]
  },
  {
   "name": "block count (TDES encrypt)",
   "wave": "=.....|.=.....|.=.",
   "data": [
    "0",
    "1",
    "2"
   ]
  }
 ],
 "foot": {
  "text": "Triple DES encryption of one block per message. The block count of the key bundle is kept across messages and cleared only by key_new, a key change, zeroize or reset (REQ-SEC-103)."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-112. WF-112 Two messages with the same key back to back: key bundle count and no key change (core clock). Source: `figures/WF-112_same_key.json`.*

![WF-113 Four-lane entry of 7 blocks, last lane half (ECB, core clock)](figures/WF-113_four_lane_half.svg)

```wavedrom
{
 "head": {
  "text": "WF-113 Four-lane entry of 7 blocks, last lane half (ECB, core clock)"
 },
 "signal": [
  {
   "name": "i_clk_core",
   "wave": "p.............................."
  },
  {
   "name": "i_batch_lane_valid[3:0] = 1111",
   "wave": "1000000000000000000000000000000"
  },
  {
   "name": "i_batch_half_last",
   "wave": "1000000000000000000000000000000"
  },
  {
   "name": "state des",
   "wave": "===.===.===.===.===.===.===.===",
   "data": [
    "WAIT",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "LOAD",
    "RND",
    "FIN",
    "EMIT",
    "IDLE"
   ]
  },
  {
   "name": "lane",
   "wave": "x=...=...=...=...=...=...=...x.",
   "data": [
    "0",
    "0",
    "1",
    "1",
    "2",
    "2",
    "3"
   ]
  },
  {
   "name": "half of lane",
   "wave": "x=...=...=...=...=...=...=...x.",
   "data": [
    "upper",
    "lower",
    "upper",
    "lower",
    "upper",
    "lower",
    "upper"
   ]
  },
  {
   "name": "block index",
   "wave": "x=...=...=...=...=...=...=...x.",
   "data": [
    "0",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6"
   ]
  },
  {
   "name": "o_batch_valid",
   "wave": "0000000000000000000000000000010"
  }
 ],
 "foot": {
  "text": "Payload of 56 bytes on four lanes: lane 3 holds only its upper block, so seven blocks are processed and the lower block of lane 3 is never loaded (REQ-FUNC-111). The rounds of every block are drawn compressed."
 },
 "config": {
  "hscale": 1
 }
}
```

*Figure WF-113. WF-113 Four-lane entry of 7 blocks, last lane half (ECB, core clock). Source: `figures/WF-113_four_lane_half.json`.*

### 10.4 Arbitration, buffering, and throughput

1. *Entry buffers.* `m_aesgcm_des_mode` holds an input entry buffer and an output entry buffer of N x 128 bit (N = `PARA_AES_LANE_NUM`). The input buffer takes an entry when it is free (`o_batch_ready`); processing of that entry starts when the output buffer is free; the output buffer collects the blocks and offers them as one result entry, so the transfer of the next entry overlaps the rounds of the current one.
2. *Backpressure.* A full output FIFO holds the result entry in EMIT; the engine stalls and the sequencer stalls with it. Data is never dropped.
3. *Arbitration.* One active message; AES core and DES engine are never active together; commands have the priority of the base specification (abort and zeroize first).
4. *Throughput.* The rate is one 64-bit block per T clocks: at 800 MHz, single DES 64 x 800 / 18 = 2844 Mb/s (3200 Mb/s ideal without the two overhead clocks), Triple DES 64 x 800 / 50 = 1024 Mb/s (1067 Mb/s ideal); with `PARA_DES_RND_CLK` = 2 the rates per clock rise by 1.8 and 1.9 times, but the logic depth doubles (DP-104) so the clock must drop. The bus side (32 to 128 bit per BUS clock) and the entry size set a second limit; for the entry sizes of the base specification the engine is the bottleneck.
5. *Key change.* With `PARA_DES_KS_MODE` = 0 a key change costs no clock; with 1 it costs 16 x k clocks once per bundle.

### 10.5 Memories and storage

All storage is registers; no SRAM macro (ASM-010).

| Storage ID | Kind | Depth × width | Ports | Read latency | Write mask | Reset/init | ECC/parity | Implementation |
|---|---|---|---|---|---|---|---|---|
| MEM-007 | DES key copy | 1 × 64 (single DES only) or 1 × 192 (`PARA_TDES_EN` = 1) | Capture at configuration | 0 | none | Zero; cleared by zeroize | None | Registers, scannable |
| MEM-008 | C and D registers (`PARA_DES_KS_MODE` = 0) | 1 × 56 | Rotated or loaded each round | 0 | none | Zero | None | Registers |
| MEM-009 | Stored round keys (`PARA_DES_KS_MODE` = 1) | 16 × 48 (DES) or 48 × 48 (Triple DES) | One write per clock in KS, one read per round | 0 (selected by a multiplexer) | none | Zero; cleared by zeroize | None | Registers: 768 and 2304 flops (the two-key option stores 32 round keys, the other registers are unused) |
| MEM-010 | Input and output entry buffers | 2 × N × 128 plus mask | Entry write, block read; block write, entry read | 0 | Lane mask | Zero | None | Registers |
| MEM-011 | Chain, counter, round state | 64 + 64 + 64 | Mode and round datapath | 0 | none | Zero | None | Registers |
| MEM-012 | Key-check flags and count | 5 + 21 + 1 | Key-check unit | 0 | none | Zero | None | Registers; the count is the only datum kept across messages |

Reset clears every register that holds key-derived data. A block is readable from the output buffer only after the engine wrote it.

## 11. Register and programming model

### 11.1 CSR specification source

The registers of the option are defined only in the VLSIT CSR Specification Template workbook (REF-007), filled as `des_CSR.xlsx` from the description `des_regs.json` by `vlsit_csr_tool.py fill` and checked by `vlsit_csr_tool.py validate` with the option `--auto-reserved` (PASS). This document does not declare or restate the register map, fields, offsets, access types, or reset values.

| Item | Specification |
|---|---|
| CSR workbook file | `des_CSR.xlsx` (same folder as this specification; JSON source `des_regs.json`) |
| Sheet used for this IP | `CSR` (synchronous, `Asynchronous` = 0) |
| Workbook revision / date | 1.0 / 2026-12-06 |
| CSR generator | APB-CSR-Generator, embedded VLSIT copy, same version as the AES CSR (REF-011); the exact version or commit is recorded by the RTL flow |
| CSR module name | `m_vlsit_csr_des` |
| Register prefix | `des` (user answer 2026-12-06) |
| IP version | 1.0 (`des_version`, offset 0x0) |
| Asynchronous | 0: `i_clk_apb` and `i_clk_reg` are both driven by `i_clk_bus` |
| APB clock and register clock | `i_clk_apb` = `i_clk_reg` = `i_clk_bus` |
| Source of `i_protect_en` and `i_slverr_en` | Ports of the new wrappers of the same name; static after reset |
| Register-event sideband | Disabled (`event_sideband` = 0): the DES registers have no data window |
| Address window | 0x1000 to 0x10FF in the system map; the CSR sees offsets 0x00 to 0xFF (DEC-061) |

Workbook requirements: the register-map sheet contains `Table - Configuration` and `Table - Register Definition`, set by the template; every software-visible register and field is declared in the workbook; the first register is the 32-bit read-only `des_version` at offset 0x0 with `major` in [31:16] and `minor` in [15:0] (rule R-067); names and descriptions follow R-032 to R-034 and R-037 (registers start with `des_`, fields have at most 20 characters, the event fields use the four-letter codes `kwk` and `klim`). Registers common to AES and DES stay in `aesgcm_CSR.xlsx` (user decision 2026-12-06) and are not repeated.

Register behavior that the generator cannot express is recorded in section 20: the protection of `des_cfg` against writes while a message runs (DEC-066: the value is a snapshot at `start`, so a later write does not affect the message, as for the AES fields); the key-check status that changes at a message end (the status flags are loaded by the BUS-domain glue, not by hardware-load ports of `des_sts`, see 11.3).

### 11.2 Software sequences

Register and field names are exactly those of the workbooks `des_CSR.xlsx` and `aesgcm_CSR.xlsx`. Software writes full words only (section 11.4). The AES registers are accessed in the window 0x0000 to 0x0FFF and the DES registers in the window 0x1000 to 0x10FF (offsets as in the workbooks). The steps below that write `aesgcm_*` registers use the base sequence of the base specification section 11.2 unchanged, with the additions stated here.

```mermaid
flowchart TD
    S01["S01 [M] Read des_version and des_cap"]
    S02["S02 [M] Enable accelerator and interrupts"]
    S03["S03 [O] Zeroize previous key material"]
    S04["S04 [M] Load DES or Triple DES key bytes"]
    S05["S05 [M] Select cipher and keying option"]
    S06["S06 [M] Program message configuration"]
    S07["S07 [O] Program DMA channels"]
    S08["S08 [M] Start the message"]
    S09["S09 [M] Move payload, drain output"]
    S10["S10 [M] Wait for DONE or error"]
    S11["S11 [O] Read key check flags"]
    S12["S12 [M] Clear events"]
    S13["S13 [O] Zeroize key after the last message"]
    S01 --> S02 --> S03
    S03 -->|new key material needed| S04
    S02 --> S04
    S04 --> S05 --> S06 --> S07 --> S08 --> S09 --> S10
    S10 -->|des_cap.kchk_en = 1| S11 --> S12
    S10 --> S12 --> S13
```

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| S01 | Read `des_version` and `des_cap` | M | APB read in the DES window | `des_version.major`, `.minor`; `des_cap.des_en`, `.tdes_en`, `.rnd2`, `.dir_mode`, `.ks_mode`, `.kchk_en` | Lets the driver confirm the option revision and which ciphers, direction restriction, key schedule and key checks the instance has, before it selects a cipher. A read of the DES window of an instance built without the option returns an unmapped response (section 6.3.1). |
| S02 | Enable accelerator and interrupts | M | APB write | `aesgcm_ctrl.en` = 1; `aesgcm_irq_en` bits for DONE and the error causes = 1; `des_irq_en.kwk`, `.kdg` and `.klim` = 1 for the wanted key-check events | Allows the sequencer to accept messages and routes the chosen causes to `o_int_aesgcm` and `o_int_des`. |
| S03 | Zeroize previous key material | O (after a change of owner or a single-domain reset) | APB write, poll | `aesgcm_ctrl.zeroize` = 1; poll `aesgcm_sts.zeroized` = 1 | Clears the key store, the DES key copy and stored round keys, and the key-check flags (REQ-FUNC-119, REQ-SEC-104). |
| S04 | Load DES or Triple DES key bytes | M | APB write | Single DES: `aesgcm_key_0`, `aesgcm_key_1` (key bytes 0 to 7). Three-key Triple DES: `aesgcm_key_0` to `aesgcm_key_5` (Key1, Key2, Key3). Two-key: `aesgcm_key_0` to `aesgcm_key_3`. Then `aesgcm_ctrl.key_new` = 1, or `aesgcm_cfg.key_src` = 1 for a side-loaded key | Supplies the key without readback; `key_new` restarts the usage count of the key bundle (REQ-SEC-103). The parity bit of each byte can have any value. |
| S05 | Select cipher and keying option | M | APB write in the DES window | `des_cfg.cipher` = 0x1 (DES) or 0x2 (Triple DES); `des_cfg.tdes_ko` = 0 (three-key) or 1 (two-key) | Selects the engine for the next message; captured at `start`. Needs `des_cap.des_en` or `des_cap.tdes_en` = 1, otherwise `CFG_ERR`. |
| S06 | Program message configuration | M | APB write | `aesgcm_cfg.mode` = 0 (ECB), 1 (CBC) or 4 (CTR); `.decipher`; `.dat_src`; `aesgcm_iv_0`, `aesgcm_iv_1` (IV or initial counter block, byte 0 first); `aesgcm_aadlen.len` = 0; `aesgcm_datalen.len` (multiple of 8 for ECB and CBC) | Describes the message. For CTR the IV must be unique for the key; the low 32 bits of the block are the initial counter (DEC-055). |
| S07 | Program DMA channels | O (when a DMA controller moves the data) | APB write | `aesgcm_dmacfg.in_en`, `.out_en`, `.in_burst`, `.out_burst` | Enables the four-phase handshake of base section 6.3.4. |
| S08 | Start the message | M | APB write | `aesgcm_ctrl.start` = 1 | Triggers the transfer of the configuration bundle, which includes the DES bits (CDC-009); hardware clears the bit when accepted. |
| S09 | Move payload, drain output | M | AXI4 write and read burst, or APB `aesgcm_pio_din.data` and `aesgcm_pio_dout.data`, or DMA four-phase | `aesgcm_fifosts.in_full`, `.out_empty` polled for PIO | Streams the payload (no AAD) and empties the output stream (section 9.2). |
| S10 | Wait for DONE or error | M | APB read or interrupt | `aesgcm_irq_sts.done`, `.cerr`, `.lerr`, `.cexh`, `.kerr`, `.perr`; `aesgcm_err_code.code` | Detects completion or the cause of failure. |
| S11 | Read key check flags | O (when `des_cap.kchk_en` = 1) | APB read in the DES window, or interrupt `o_int_des` | `des_sts.wk_k1`, `.wk_k2`, `.wk_k3`, `.kdeg`, `.klim`; `des_irq_sts.kwk`, `.kdg`, `.klim` | Shows whether a key of the bundle was weak, whether the bundle was degenerate, and whether the usage limit was reached, so that the driver can replace the bundle (REQ-SEC-101 to REQ-SEC-103). |
| S12 | Clear events | M | APB write | `aesgcm_irq_raw` = 1 for each handled bit; `des_irq_raw.kwk`, `.kdg` and `.klim` = 1 for each handled bit | Clears the sticky causes so that `o_int_aesgcm` and `o_int_des` deassert. |
| S13 | Zeroize key after the last message | O (security policy) | APB write, poll | `aesgcm_ctrl.zeroize` = 1; `aesgcm_sts.zeroized` | Removes the key copy and stored round keys when the accelerator changes owner. |

Updates while active: `des_cfg` shall not be written while `aesgcm_sts.busy` = 1; the cipher bits are a snapshot taken at `start`. `des_irq_en`, `des_irq_inj` and `des_irq_raw` may be written at any time.

#### 11.2.1 Initialization

**Scope and prerequisites:** The accelerator after reset, both clocks running, APB access to both windows. Applies to every configuration with `PARA_DES_EN` = 1 or `PARA_TDES_EN` = 1.

**Limitations:** `des_cfg` resets to AES (`cipher` = 0), so a driver that does not know the option keeps the AES behavior. A single-domain reset requires a zeroize before the next message (ASM-007).

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| I01 | Release both resets | M | Pins `i_rst_n_bus`, `i_rst_n_core` | N/A: reset is a pin; the registers take their workbook reset values | Brings the accelerator and the option to a defined state; the DES engine is in `ENUM_ST_DES_IDLE`. |
| I02 | Read the version and the capability | M | APB read | `des_version.major`, `.minor`; `des_cap.*` | Checks the revision and the built features (S01). |
| I03 | Enable the accelerator | M | APB write | `aesgcm_ctrl.en` = 1 | Allows messages. |
| I04 | Enable interrupts | O | APB write | `aesgcm_irq_en.*`, `des_irq_en.kwk`, `.kdg`, `.klim` | Routes causes to the interrupt outputs. |
| I05 | Zeroize | O (after a single-domain reset) | APB write, poll | `aesgcm_ctrl.zeroize` = 1; `aesgcm_sts.zeroized` | Clears key-derived state in both domains. |

#### 11.2.2 Interrupt service

**Scope and prerequisites:** `o_int_des` connected to an interrupt controller of the SoC (its register documentation is not part of this specification). Causes: KEY_WEAK, KEY_DEGEN and KEY_LIMIT; the AES causes use `o_int_aesgcm`.

**Limitations:** KEY_WEAK and KEY_DEGEN are raised at the end of the first block of a message and KEY_LIMIT at its end; the causes are sticky and not cleared by hardware; the interrupt follows `des_irq_sts` with one BUS clock of delay.

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| N01 | Enable the causes | M | APB write | `des_irq_en.kwk` = 1, `.kdg` = 1, `.klim` = 1 | Lets the raw events reach `o_int_des`. |
| N02 | Interrupt controller routes `o_int_des` | M | External interrupt controller (owner: SoC; documentation of the SoC) | N/A: the line is a pin | The controller wakes the processor. |
| N03 | Find the cause | M | APB read | `des_irq_sts.kwk`, `.kdg`, `.klim` (masked), `des_irq_raw` (unmasked) | Identifies the event. |
| N04 | Service | M | APB read | `des_sts.wk_k1`, `.wk_k2`, `.wk_k3`, `.kdeg`, `.klim` | Decides which key to replace (weak key, equal keys, count of 2^20 blocks reached). |
| N05 | Acknowledge | M | APB write | `des_irq_raw.kwk` = 1, `.kdg` = 1 or `.klim` = 1 | Clears the sticky raw event; a new event in the same cycle is kept. |
| N06 | Test path | O | APB write | `des_irq_inj.kwk` = 0 then 1 (or `.kdg`, `.klim`) | Rising edge raises the raw event without a message (for driver tests). |

#### 11.2.3 DMA

**Scope and prerequisites:** An external DMA controller moves the payload through the data window or the PIO registers with the four-phase handshake of the base specification (base 6.3.4). The option adds no DMA channel and no DMA register.

**Limitations:** Burst sizes and FIFO depth follow the base rules (DEC-024); a DES entry holds up to `PARA_AES_LANE_NUM` lanes of two blocks, so the engine consumes an entry in up to 2 x `PARA_AES_LANE_NUM` x 18 clocks (single DES, one round per clock); a DMA burst waits in the FIFO meanwhile. The DMA controller registers are those of the SoC DMA controller (owner and documentation: SoC).

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| D01 | Select cipher and message | M | APB write | S04 to S06 of 11.2 | Same as a CPU-driven message. |
| D02 | Enable the channels | M | APB write | `aesgcm_dmacfg.in_en` = 1, `.out_en` = 1, `.in_burst`, `.out_burst` | The accelerator raises `o_dma_in_req` and `o_dma_out_req` when it can take or give a burst. |
| D03 | Program the DMA controller | M | External DMA controller registers (owner: SoC DMA controller) | N/A: not a register of this IP | Sets source, destination, byte count of the payload (a multiple of 8 for ECB and CBC). |
| D04 | Start the message | M | APB write | `aesgcm_ctrl.start` = 1 | The DMA transfers run under the handshake. |
| D05 | Completion | M | Interrupt or APB poll | `aesgcm_irq_sts.done` | The output stream is complete. |
| D06 | Error handling | O (on `PROTO_ERR`, `LEN_ERR`, `CFG_ERR`) | APB write | `aesgcm_ctrl.abort` = 1; `aesgcm_irq_raw` = 1 for the cause | Stops the message and flushes the FIFOs; the DMA controller is reset by its own driver. |

#### 11.2.4 Mode: single DES, ECB and CBC

**Scope and prerequisites:** `PARA_DES_EN` = 1; key of 8 bytes; payload length a multiple of 8 bytes.

**Limitations:** ECB leaks block equality (legacy use only). CBC needs an unpredictable IV for encryption. Decryption needs `PARA_DES_DIR_MODE` of 0 or 2; encryption 0 or 1.

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| E01 | Load the key | M | APB write | `aesgcm_key_0`, `aesgcm_key_1`; `aesgcm_ctrl.key_new` = 1 | Key bytes 0 to 7. |
| E02 | Select DES | M | APB write | `des_cfg.cipher` = 0x1 | Selects the single DES engine. |
| E03 | Select the mode and direction | M | APB write | `aesgcm_cfg.mode` = 0 (ECB) or 1 (CBC); `.decipher` | Mode and direction. |
| E04 | IV (CBC only) | O (CBC) | APB write | `aesgcm_iv_0`, `aesgcm_iv_1` | C(0) of REQ-FUNC-108. |
| E05 | Lengths | M | APB write | `aesgcm_aadlen.len` = 0; `aesgcm_datalen.len` | Payload bytes. |
| E06 | Start and stream | M | APB write, data window | `aesgcm_ctrl.start` = 1 | Message runs at 18 clocks per block. |
| E07 | Completion | M | APB read | `aesgcm_irq_sts.done` | Output stream read from the window. |

#### 11.2.5 Mode: three-key Triple DES, CBC (legacy VPN and file decryption)

**Scope and prerequisites:** `PARA_TDES_EN` = 1; 24 key bytes; CBC mode.

**Limitations:** Encrypting with Triple DES beyond 2^20 blocks per bundle is flagged (`klim`, reported at the message end); the specification of NIST allows only decryption for new protected data (section 1.1).

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| T01 | Load three keys | M | APB write | `aesgcm_key_0` to `aesgcm_key_5`; `aesgcm_ctrl.key_new` = 1 | Key1, Key2, Key3. |
| T02 | Select Triple DES, three keys | M | APB write | `des_cfg.cipher` = 0x2, `.tdes_ko` = 0 | EDE with three stages. |
| T03 | Mode and IV | M | APB write | `aesgcm_cfg.mode` = 1, `.decipher`; `aesgcm_iv_0`, `aesgcm_iv_1` | CBC chain. |
| T04 | Lengths | M | APB write | `aesgcm_datalen.len` (multiple of 8) | Payload bytes. |
| T05 | Start and stream | M | APB write, data window or DMA | `aesgcm_ctrl.start` = 1 | 50 clocks per block. |
| T06 | Check the key flags | O | APB read | `des_sts.*` | Weak key or degenerate bundle warning. |

#### 11.2.6 Mode: two-key Triple DES for legacy data

**Scope and prerequisites:** `PARA_TDES_EN` = 1; 16 key bytes; decryption of legacy data.

**Limitations:** Encryption with two keys is flagged at its first block (`klim`, reported at the message end, REF-002 3.4); Key1 equal to Key2 sets `kdeg`.

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| K01 | Load two keys | M | APB write | `aesgcm_key_0` to `aesgcm_key_3`; `aesgcm_ctrl.key_new` = 1 | Key1 and Key2; Key3 equals Key1. |
| K02 | Select the two-key option | M | APB write | `des_cfg.cipher` = 0x2, `.tdes_ko` = 1 | Key3 = Key1. |
| K03 | Mode, IV, lengths, start | M | APB write | As T03 to T05 | Message runs as a three-stage Triple DES. |
| K04 | Read the flags | O | APB read | `des_sts.kdeg`, `.klim`, `.wk_k1`, `.wk_k2` | `wk_k3` is not evaluated. |

#### 11.2.7 Mode: CTR (DES or Triple DES)

**Scope and prerequisites:** Either cipher built; any payload length of 1 byte or more.

**Limitations:** The counter wraps only in the low 32 bits; a message that would need more blocks than remain before the wrap is rejected at the block that would wrap (`CTR_EXHAUST`). The IV (counter block) shall be unique for the key.

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| C01 | Key and cipher | M | APB write | S04, S05 | As above. |
| C02 | Mode and counter block | M | APB write | `aesgcm_cfg.mode` = 4; `aesgcm_iv_0`, `aesgcm_iv_1` (counter block, low 32 bits = initial counter) | Encryption and decryption use the same forward cipher; `.decipher` is ignored. |
| C03 | Length | M | APB write | `aesgcm_datalen.len` (any length at least 1) | The last block is truncated. |
| C04 | Start and stream | M | APB write, data window | `aesgcm_ctrl.start` = 1 | Message runs. |
| C05 | Error case | O (on exhaustion) | APB read, write | `aesgcm_irq_sts.cexh`, `aesgcm_err_code.code` = 3; then restart with a new counter block | Recovery of REQ-ERR-102. |

#### 11.2.8 Mode: AES (unchanged)

**Scope and prerequisites:** `des_cfg.cipher` = 0.

**Limitations:** None added by the option; all base sequences of the base specification apply. This subsection shows that the option does not change the AES sequences.

| No. | Step | Option (M/O) | Interface | CSR | Description |
|---|---|---|---|---|---|
| A01 | Keep the AES selection | M | APB write (or nothing after reset) | `des_cfg.cipher` = 0 | AES core and GCM behave as before (REQ-FUNC-106). |
| A02 | Run any AES sequence | M | As the base specification | Base section 11.2 | No change. |

### 11.3 CSR connection to the design

Event names map to field names: KEY_WEAK `kwk`; KEY_DEGEN `kdg`; KEY_LIMIT `klim`. Registers `des_irq_raw`, `des_irq_en`, `des_irq_inj` and `des_irq_sts` have the same three fields at bits 0, 1 and 2 (rule R-040).

| Workbook register.field | Direction at the CSR | Design signal | Clock domain of the signal | Behavior notes |
|---|---|---|---|---|
| `des_version.*` | Status in (`i_des_version_major`, `i_des_version_minor`) | Constants 1 and 0 | BUS | Static |
| `des_cap.des_en`, `.tdes_en`, `.rnd2`, `.dir_mode`, `.ks_mode`, `.kchk_en` | Status in | Constants from `PARA_DES_EN`, `PARA_TDES_EN`, `PARA_DES_RND_CLK` = 2, `PARA_DES_DIR_MODE`, `PARA_DES_KS_MODE`, `PARA_DES_KCHK_EN` | BUS | Static |
| `des_cfg.cipher`, `.tdes_ko` | `rw` control out (`o_des_cfg_cipher`, `o_des_cfg_tdes_ko`) | `i_des_cipher`, `i_des_tdes_ko` of the base wrapper through `m_aesgcm_des_bus` | BUS (snapshot crosses by CDC-009) | Sampled once at `start` |
| `des_sts.wk_k1`, `.wk_k2`, `.wk_k3`, `.kdeg`, `.klim` | Status in | `o_des_flags` of the base wrapper | BUS (crossed by CDC-010 and, for bits 3:0, CDC-011) | Bits 3:0 stable from the end of the first block, bit 4 after DONE; cleared by zeroize |
| `des_irq_raw.kwk` | `w1c`: hardware load (`i_hw_wdata_des_irq_raw_kwk` = 1, `i_hw_we_des_irq_raw_kwk`) | Load enable = (`o_des_early_vld` and (`wk_k1` or `wk_k2` or `wk_k3`)) or rising edge of `o_des_irq_inj_kwk` | BUS | Hardware load wins over a software clear in the same cycle |
| `des_irq_raw.kdg` | `w1c`: hardware load | Load enable = (`o_des_early_vld` and `kdeg`) or rising edge of `o_des_irq_inj_kdg` | BUS | As above |
| `des_irq_raw.klim` | `w1c`: hardware load | Load enable = (`o_des_sts_vld` and `klim`) or rising edge of `o_des_irq_inj_klim` | BUS | As above |
| `des_irq_en.*`, `des_irq_inj.*` | `rw` control out | Mask and injection of `m_aesgcm_des_bus` | BUS | Injection acts on the rising edge |
| `des_irq_sts.*` | Status in | `des_irq_raw` AND `des_irq_en` formed in `m_aesgcm_des_bus` | BUS | Drives the register of `o_int_des` |

The status flags cross from CORE to BUS in the early bundle (CDC-011) and the status bundle (CDC-010), so the inputs of the CSR are in the register clock domain as the generator requires.

### 11.4 APB access behavior of the CSR

Behavior is that of the generated module `m_vlsit_csr_des` for `Asynchronous` = 0, the same generator version as the AES CSR; the table of the base specification section 11.4 applies to the DES window unchanged (one wait state for a normal access, `PSLVERR` rules with `i_slverr_en` and `i_protect_en`, unmapped aligned offset reads 0, reserved bits read 0). The decoder in front adds no wait state (REQ-IF-101). The `des_cfg` fields are not write-protected while a message runs (DEC-066).

## 12. Error handling and recovery

Errors of DES and Triple DES messages use the events, the error-code register and the recovery rules of base section 12 (`aesgcm_err_code`, first error kept, command errors never start a message, message errors end through the abort path and flush the input FIFO). The table lists the cases that the option adds or changes. The option has no event of its own for errors: it adds only the two key-check events of section 6.4, which are warnings and never end a message.

| Error ID | Detection condition | Observable response/status | Interrupt | Clear/recovery | Reset behavior |
|---|---|---|---|---|---|
| ERR-101 | At start: `des_cfg.cipher` = 3; `cipher` = 1 without `PARA_DES_EN`; `cipher` = 2 without `PARA_TDES_EN`; `aesgcm_cfg.mode` 2, 3, 5, 6 or 7 with `cipher` not 0; `aesgcm_aadlen` not 0 with `cipher` not 0; with `PARA_DES_DIR_MODE` = 1 ECB or CBC decryption; with `PARA_DES_DIR_MODE` = 2 any message except ECB or CBC decryption | Message not started; `aesgcm_err_code.code` = 1 | CFG_ERR (`cerr`) | Software corrects registers and writes start again | Cleared |
| ERR-102 | Payload length 0 (any DES mode); ECB or CBC payload length not a multiple of 8; stream longer or shorter than the length | Message ended; code 2 | LEN_ERR (`lerr`) | Abort, then restart | Cleared |
| ERR-103 | CTR counter would carry out of bit 31 for a block that exists (REQ-FUNC-109) | `o_err_valid` of the engine, code 3; the sequencer ends the message through the abort path; the engine goes to `ENUM_ST_DES_ERR` and then to ZERO | CTR_EXHAUST (`cexh`) | Restart with a new counter block | Cleared |
| ERR-104 | Side-load requested and no key within `aesgcm_keywait.clks`; same behavior as the base for DES | Code 4 | KEY_ERR (`kerr`) | Retry | Cleared |
| ERR-105 | PIO and AXI misuse, command in a wrong phase, invalid engine state encoding | Command ignored or the engine returns to `ENUM_ST_DES_IDLE` through ZERO; code 5 | PROTO_ERR (`perr`) | Software retries correctly | Cleared |
| ERR-106 | Access to the DES window of an instance built without the option (both parameters 0) or to an address outside both windows | Unmapped response of the decoder (section 6.3.1) or, without decoder, the behavior of the base | None (bus response only) | Software uses a legal address | Cleared |
| WRN-101 | A weak, semi-weak or possibly weak key, a degenerate Triple DES bundle, or the usage limit (REQ-SEC-101 to REQ-SEC-103) | The message completes normally; `des_sts` flags set (bits 3:0 from the end of the first block) | KEY_WEAK (`kwk`), KEY_DEGEN (`kdg`) or KEY_LIMIT (`klim`) | Software replaces the key bundle and clears the raw event | Cleared with zeroize |

Simultaneous errors: the lowest ID among simultaneous causes sets `aesgcm_err_code.code`, as in the base specification; the key-check warnings are not errors and do not take part in that order. `abort` and `zeroize` override error handling.

## 13. Performance, power, and area

All figures of this section are estimates by structure and counting, not measurements, because the option has no RTL yet (section 20, TBD-014). Hard requirements are marked Hard; estimates and goals are marked Goal.

| Metric ID | Metric | Target / limit | Conditions | Measurement method | Hard / goal |
|---|---|---|---|---|---|
| PPA-101 | Maximum frequency of `m_aesgcm_des_core` | 800 MHz, depth at most 19 two-input levels per stage with `PARA_DES_RND_CLK` = 1 | CFG-DES-800 | Depth flow of the base specification 13.5 (yosys-slang and abc), then STA of the integrator | Goal (user answer 2026-12-06) |
| PPA-102 | Area of the DES engine, single DES, `PARA_AES_LANE_NUM` = 1, `PARA_DES_KS_MODE` = 0, key checks on | About 10 thousand gate equivalents (round about 1.1 k, key schedule about 0.6 k, mode datapath and chain about 1.5 k, key copy 64 bit about 0.4 k, buffers 256 flops about 1.6 k, key check bank about 3.5 k, control about 0.5 k, rest decode) | Estimate by counting; library gate equivalent of a 2-input NAND | Cell area of the synthesis flow | Goal |
| PPA-103 | Added area for Triple DES | Key copy 192 bit instead of 64 bit (+0.8 k), stage counter and key selection (+0.4 k); with `PARA_DES_KS_MODE` = 1 stored round keys 2304 instead of 768 flops (+9 k) | As PPA-102 | As PPA-102 | Goal |
| PPA-104 | Area saved by `PARA_DES_KCHK_EN` = 0 | About 3.5 k to 4 k gate equivalents (the weak-key comparison bank is the largest single item) | As PPA-102 | As PPA-102 | Goal |
| PPA-105 | Dynamic and leakage power | Not estimated; the engine is active only during a DES message and its clock follows the core clock | Not applicable at specification stage (no RTL) | Power analysis by the integrator | Goal (TBD-014) |
| PERF-101 | Block time | 18 and 50 clocks (one round per clock); 10 and 26 (two rounds per clock) | Section 10.3 | Simulation (TEST-079) | Hard |
| PERF-102 | Throughput at 800 MHz | Single DES 2.84 Gb/s, Triple DES 1.02 Gb/s (one round per clock); the AES rates of the base specification are not changed | Per message, without bus and FIFO limits | Analysis, simulation | Goal |
| PERF-103 | Key change cost | 0 clocks (`PARA_DES_KS_MODE` = 0) or 16 x k clocks (1) | k = 1, 2 or 3 | Simulation (TEST-068) | Hard |

### 13.1 Frequency and combinational logic depth targets

| Target ID | Clock domain | Target frequency (period) | Hard / goal | Usable logic time per stage | Maximum combinational depth per register-to-register stage | Input and output logic budget | Technology basis | Source |
|---|---|---|---|---|---|---|---|---|
| FREQ-101 | CLK-CORE | 800 MHz (1.25 ns) for `m_aesgcm_des_core` with `PARA_DES_RND_CLK` = 1 | Goal | Period minus clock-to-Q, setup and uncertainty (library dependent, not fixed here) | 19 levels of two-input gates (the project metric of the base specification 13.5, counted after yosys-slang and abc mapping) | Inputs and outputs of the engine go to registers (entry buffers, FSM); no logic budget is taken from the neighbors | Technology-independent level count; the conversion to FO4 or to nanoseconds of a named library is TBD-014 | User answer 2026-12-06 ("like the AES core: 800 MHz, not more than 19 levels") |
| FREQ-102 | CLK-BUS | 200 MHz goal of the base specification; the DES CSR, the glue block and the combinational decoder stay within the base depth target (19 levels) | Goal | As base | 19 levels of two-input gates | The decoder path from `i_apb_paddr` to the select and from the slave response to `o_apb_pready` is combinational; it shares the BUS period with the CSR (base APB path) | As FREQ-101 | Base specification 13.5, DEC-065 |

### 13.2 Deep combinational paths and architecture decisions

| Path ID | Block / function | Start register -> end register | Estimated depth (method) | Target | Decision | Latency or interface impact | Requirement |
|---|---|---|---|---|---|---|---|
| DP-101 | `m_aesgcm_des_rnd` one round | state register (L and R) -> state register: key XOR (1), S-box of 6 inputs (up to about 8), XOR with L (1), load and hold multiplexer (2) | About 12 to 13 (structure count) | FREQ-101 | Meets target | None | REQ-PERF-102 |
| DP-102 | `m_aesgcm_des_ks` generated key (`PARA_DES_KS_MODE` = 0) | C and D register -> rotation select (shift of 0, 1 or 2, direction) -> PC-2 -> DP-101 key XOR | About 15 to 17 with the rotation select (3 levels) in front of DP-101 (structure count) | FREQ-101 | Meets target; if the depth flow measures more than 19, register the round key one clock ahead (+48 flops, no latency change, because the next round key is known one round early) | None | REQ-PERF-102 |
| DP-103 | `m_aesgcm_des_ks` stored key read (`PARA_DES_KS_MODE` = 1, Triple DES) | stored key array (48 round keys) -> 48:1 multiplexer (about 6 levels) -> DP-101 key XOR | About 18 to 19 (structure count) | FREQ-101 | Prefetch register: the selected round key is read one clock ahead into a 48-bit register; +48 flops, no latency change | None | REQ-PERF-102 |
| DP-104 | `m_aesgcm_des_rnd` two rounds per clock | state register -> two chained rounds | About 24 to 26 (structure count) | FREQ-101 | Exceeds the target; accepted only for CFG-DES-FAST at a lower core clock (about half); not offered as an 800 MHz configuration | Block time 10 and 26 clocks (section 10.3) | REQ-PERF-102 |
| DP-105 | `m_aesgcm_des_kchk` weak-key bank | stage-selected key (3:1, 2 levels) -> literal AND tree of 56 inputs (6 levels) -> OR of 64 (6 levels) -> flag (1 to 2) | About 15 to 16 (structure count) | FREQ-101 | Meets target | None | REQ-SEC-101 |
| DP-106 | `m_aesgcm_des_kchk` degenerate compare | key copy -> 56-bit equality (XOR 1, OR tree 6) -> pair OR (2) -> flag | About 9 | FREQ-101 | Meets target | None | REQ-SEC-102 |
| DP-107 | `m_aesgcm_des_mode` counter | counter register -> 32-bit incrementer with carry flag (about 6) -> wrap detect (2) -> multiplexer (1) | About 9 | FREQ-101 | Meets target | None | REQ-FUNC-109 |
| DP-108 | `m_aesgcm_des_mode` block select and chaining | entry buffer -> block select (up to 8:1 for N = 4, 3 levels) -> XOR with chain (1) -> state load multiplexer (2) | About 6 | FREQ-101 | Meets target | None | REQ-FUNC-108 |
| DP-109 | `m_aesgcm_des_kchk` block count | 21-bit count -> incrementer (about 5) -> limit compare (2) | About 8 | FREQ-101 | Meets target | None | REQ-SEC-103 |
| DP-110 | `m_vlsit_apbdec` | `i_apb_paddr` -> window compare (about 4) -> select gating (1) -> response multiplexer (2) | About 8 (combinational, BUS domain) | FREQ-102 | Meets target; the generator options Register Inputs and Register Outputs stay off (DEC-065) | None | REQ-IF-101 |

The depth of every path in this table is an estimate by counting levels of the structure; none is a synthesis result. TEST-080 and TBD-014 replace the estimates by the depth flow of the base specification. Do not claim timing closure from RTL synthesis alone; the SDC and analysis flow are those of section 17.

## 14. RTL implementation contract

### 14.1 Required coding baseline

The VLSIT RTL Design Rules v2 (REF-005) are the mandatory RTL coding authority for the option, with the same baseline summary as base section 14.1. No local exception is created. The module names are at most 30 characters (rule NAM) and all new modules use the prefix `m_aesgcm_des_` except the two generated modules (`m_vlsit_csr_des`, `m_vlsit_apbdec`).

### 14.2 RTL hierarchy

New modules:

| Module | Responsibility | Parent / instance | Clock/reset domains | Interface |
|---|---|---|---|---|
| m_aesgcm_des_acc_apb_top | Structural wrapper without AXI4 ports: base wrapper, decoder, DES CSR and glue block | Top | BUS, CORE | Section 6.2.1 |
| m_aesgcm_des_acc_axi_top | Structural wrapper with AXI4 ports | Top | BUS, CORE | Section 6.2.1 (AXI4 profile as the base) |
| m_vlsit_apbdec | Generated APB decoder with the windows `aes` and `des` | `u_apb_dec` | BUS | Section 6.3.1 |
| m_vlsit_csr_des | Generated DES CSR | `u_csr_des` | BUS | APB, register ports (11.3) |
| m_aesgcm_des_bus | BUS-domain glue (interrupt events, masked status, `o_int_des`, cipher forwarding) | `u_des_bus` | BUS | CSR ports, sideband of 6.2.2 |
| m_aesgcm_des_core | Structural top of the DES engine | `u_des_core` in `m_aesgcm_core_dom` (generate-enabled by `LPARA_DES_ENG_EN`) | CORE | Section 6.2.3 |
| m_aesgcm_des_eng | Engine control FSM `des` | `u_des_core/u_des_eng` | CORE | Handshakes, control of the other blocks |
| m_aesgcm_des_mode | ECB, CBC and CTR datapath, entry buffers | `u_des_core/u_des_mode` | CORE | Entry data, round result |
| m_aesgcm_des_rnd | Round datapath | `u_des_core/u_des_rnd` | CORE | State, round key |
| m_aesgcm_des_sbox | S-box (8 per round, indexed by parameter) | `u_des_core/u_des_rnd/u_sbox_*` | CORE | 6 bit in, 4 bit out |
| m_aesgcm_des_ks | Key copy and round keys | `u_des_core/u_des_ks` | CORE | Key, stage, round, direction |
| m_aesgcm_des_kchk | Key checks | `u_des_core/u_des_kchk` (generate-enabled by `PARA_DES_KCHK_EN`) | CORE | Key, index, pulse, flags |

Modified base modules (the change is the only change; the AES function is untouched, REQ-FUNC-105 and REQ-FUNC-106):

| Module | Change |
|---|---|
| m_aesgcm_acc_apb_top, m_aesgcm_acc_axi_top | The ports of 6.2.2; the internal parameters `PARA_DES_EN`, `PARA_TDES_EN`, `PARA_DES_RND_CLK`, `PARA_DES_DIR_MODE`, `PARA_DES_KS_MODE`, `PARA_DES_KCHK_EN` passed down |
| m_aesgcm_bus_dom, m_aesgcm_bus_ctl | Cipher legality check (ERR-101), snapshot of the cipher bits, five flag flops and the pulse flop, flag clear at zeroize |
| m_aesgcm_xing_bdl (instances `u_xing_cfg`, `u_xing_sts`) | Width +3 and +5 through `LPARA_CFG_W` and `LPARA_STS_W` |
| m_aesgcm_xing (new instance `u_xing_des_early`) | One more `m_aesgcm_xing_bdl` of 4 bits, generated by `LPARA_DES_ENG_EN` and `PARA_DES_KCHK_EN` |
| m_aesgcm_core_dom | Generate of `u_des_core`; multiplexing of the entry and error paths between the AES core and the DES engine by the captured cipher |
| m_aesgcm_seq | Legacy path of 10.1: selects the engine, sets `i_batch_half_last`, collects the flags, zeroize of the engine |
| m_aesgcm_key_sel | Output of key bytes 0 to 23 to the sequencer for the engine (the 256-bit key store itself is unchanged) |
| m_aesgcm_param_check (verification) | The five new parameters (REQ-PARAM-101) |

Library cells (synchronizer flops) are instantiated only in the existing dedicated wrapper modules. The option adds no crossing cell.

### 14.3 Synthesis assumptions

| Item | Value / source |
|---|---|
| Top / source file list | `m_aesgcm_des_acc_apb_top` or `m_aesgcm_des_acc_axi_top`; the filelist is generated with `vlsit_lint_rtl.py filelist` |
| Frontend version and options | As base 14.3 (IEEE 1800-2017, Verilator 5.x, Yosys with the slang frontend); TBD-002 of the base for the sign-off frontend |
| Parameters/configuration | Section 8.2 |
| Libraries/corners | TBD-001 of the base |
| Memory flow | No macros; register arrays (ASM-010) |
| Lint rule configuration | `vlsit_lint_rtl.py` default plus the project waiver list |
| S-box and key tables | Case tables and constants generated from REF-002 Appendix A and section 3.3.2 by a checked script; the RTL contains no copy of other code (R-012) |

## 15. Verification specification

### 15.1 Scope and strategy

Levels: block simulation of `m_aesgcm_des_core` against an independent model, integration simulation of the new wrappers with the base testbench, protocol checks of the decoder and the DES CSR, formal properties for the FSM and the counters, CDC and reset checks, lint and rule check, synthesis depth and area check. Configurations: CFG-AES-ONLY, CFG-DES, CFG-TDES, CFG-TDES-DES, CFG-DES-800, CFG-DES-DEC, CFG-DES-FAST, CFG-DES-PRE, each with `PARA_AES_LANE_NUM` 1 and 4 and both `PARA_CLK_ASYNC` values.

**Reference model (REQ-VER-101).** An independent model written from REF-001, REF-002 and REF-003 only (not from the RTL), in Python, with the DEA tables typed from REF-001 and REF-002 Appendix A (`doc/des_tdes_research/cavp/des_model.py`; a table error shows as a mismatch against the NIST vectors); it provides single DES, Triple DES (three-key and two-key), ECB, CBC and CTR on byte streams with the stream mapping of 9.1, the weak-key list parsed from REF-002 section 3.3.2, and a byte-level model of the engine interface. The known-answer, multi-block and ECB Monte Carlo vectors of NIST CAVP (DEP-104, TBD-012 closed) are run against the model (`des_model.py`: 1010 records, 0 mismatches), so a table error would have shown as a mismatch; CTR has no CAVP vectors and is cross-checked. The earlier plan, kept as a second line, is that the model is cross-checked against a second independent implementation (a standard cryptographic library installed by the user, on approval) and against DES self-consistency properties (encrypt then decrypt, complementation property, weak-key involution). Seeds: every random test prints its seed; a run is reproducible from it.

### 15.2 Requirement-based test plan

| Test ID | Requirements | Scenario / stimulus | Expected result | Test type | Configuration |
|---|---|---|---|---|---|
| TEST-051 | REQ-FUNC-101, REQ-FUNC-110 | Single DES ECB encryption of random streams (8 to 4096 bytes), all lengths 8 to 64 | Output equals the model; block order and byte mapping as 9.1 | Directed and random | CFG-DES, CFG-TDES-DES |
| TEST-052 | REQ-FUNC-101 | Single DES ECB decryption; encrypt-then-decrypt round trip | Output equals the model and the plaintext | Directed and random | CFG-DES |
| TEST-053 | REQ-FUNC-102 | Three-key Triple DES encryption ECB, CBC, CTR | Equals the model (stage order of REF-002 3.1) | Directed and random | CFG-TDES, CFG-TDES-DES |
| TEST-054 | REQ-FUNC-102 | Triple DES decryption | Equals the model | Directed and random | CFG-TDES |
| TEST-055 | REQ-FUNC-103 | Two-key option; equivalence with a three-key bundle whose Key3 equals Key1 | Same output | Directed | CFG-TDES |
| TEST-056 | REQ-FUNC-104, REQ-ERR-101 | `PARA_DES_EN` = 0 and `PARA_TDES_EN` = 1: select cipher 1 | `CFG_ERR`, no message; cipher 2 works | Directed | CFG-TDES |
| TEST-057 | REQ-FUNC-105 | Both parameters 0: the full base regression and a cycle-by-cycle comparison of all outputs against the base wrapper | Bit-exact outputs in every clock | Regression and equivalence | CFG-AES-ONLY |
| TEST-058 | REQ-FUNC-106, REQ-PERF-103 | Option built, `des_cfg.cipher` = 0: base regression, latency of AES messages | Same results and latency as the base | Regression | CFG-TDES-DES |
| TEST-059 | REQ-FUNC-107, REQ-ERR-101 | Every illegal selection of ERR-101 (cipher 3, mode 2, 3, 5, 6, 7, AAD not 0) | `CFG_ERR`, `aesgcm_err_code.code` = 1, no start | Directed | All |
| TEST-060 | REQ-FUNC-108 | CBC encryption and decryption, chains across entries, IV bytes 0 to 7 only | Equals the model; bytes 8 to 15 of the IV do not matter | Directed and random | All |
| TEST-061 | REQ-FUNC-109 | CTR for lengths 1 to 33 bytes, initial counters including low word 0xFFFFFFF0 | Equals the model, last block truncated | Directed and random | All |
| TEST-062 | REQ-FUNC-109, REQ-ERR-102 | CTR with the counter low word at 0xFFFFFFFF and 1 block (legal) and 2 blocks (error) | One block passes; two blocks give `CTR_EXHAUST` | Directed | All |
| TEST-063 | REQ-FUNC-111 | Payload lengths 8, 24, 40, 56 bytes (ECB, CBC) and 1 to 8 bytes (CTR) with N = 1, 2, 4 | The lower block of the last lane is not processed or counted; outputs equal the model | Directed | All |
| TEST-064 | REQ-FUNC-112, REQ-ERR-102 | Lengths 0, 7, 9; stream too long and too short; AAD length not 0 | `LEN_ERR` and `CFG_ERR` as ERR-101 and ERR-102 | Directed | All |
| TEST-065 | REQ-FUNC-113 | Keys by APB words and by side-load; `key_size` and the side-load size set to every value; key bytes beyond those used set to random | Same output; ignored bits do not matter | Directed | CFG-TDES-DES |
| TEST-066 | REQ-FUNC-114 | Flip the 8 parity bits of every key | Output unchanged; no flag changes | Directed and random | All |
| TEST-067 | REQ-FUNC-115 | `PARA_DES_DIR_MODE` 1 and 2 with every mode and direction | Accepted and rejected combinations as ERR-101 | Directed | CFG-DES-DEC |
| TEST-068 | REQ-FUNC-116, REQ-PERF-101 | `PARA_DES_KS_MODE` 0 and 1 on the same messages; second message with the same key; changed key | Bit-identical outputs; precompute skipped for the same key; 16 x k clocks for a changed key | Directed and random | CFG-DES-PRE |
| TEST-069 | REQ-FUNC-117 | Back-to-back entries, backpressure on the output, an entry offered while the previous result waits | No loss, no reorder; the input buffer takes an entry while the previous one is processed | Directed and random | All |
| TEST-070 | REQ-FUNC-118 | `suspend` and `resume` during a DES message | Same handling as a legacy AES message of the base; no DES state saved | Directed | CFG-TDES-DES |
| TEST-071 | REQ-FUNC-119, REQ-SEC-104 | Abort and zeroize in every state of the FSM `des`; reset | Key copy, stored keys and buffers 0 within 4 clocks; `o_zeroize_done`; no key readable | Directed, formal | All |
| TEST-072 | REQ-FUNC-120 | Change `des_cfg` during a message | The running message is unaffected | Directed | All |
| TEST-073 | REQ-IF-101, REQ-IF-102 | APB access at the first and last address of both windows, the address just outside, rebased offsets, `i_slverr_en` 0 and 1 | Per 6.3.1; the DES CSR sees offsets 0x00 to 0xFF; unmapped response in the first access cycle | Directed, protocol checker | CFG-TDES-DES |
| TEST-074 | REQ-IF-103 | `o_int_des` assertion, deassertion, one BUS clock delay, `o_int_aesgcm` unchanged | Per 6.4 | Directed | CFG-TDES-DES |
| TEST-075 | REQ-RESET-101 | Reset of both domains; single-domain resets followed by zeroize | Reset values of `des_CSR.xlsx`; engine idle | Directed | All |
| TEST-076 | REQ-INT-101 | Weak key, degenerate bundle and limit reached; injection edges of the three fields; set and clear in the same cycle | KEY_WEAK and KEY_DEGEN once per message at the early arrival, KEY_LIMIT once per message end; hardware wins | Directed | CFG-DES-800 |
| TEST-077 | REQ-PARAM-101, REQ-PARAM-102 | Each illegal parameter value of 8.3 | `m_aesgcm_param_check` reports | Directed (lint flow) | All |
| TEST-078 | REQ-PARAM-103 | Read `des_cap` for every configuration | Values of the parameters | Directed | All |
| TEST-079 | REQ-PERF-101 | Block time for DES and Triple DES, `PARA_DES_RND_CLK` 1 and 2 | 18, 50, 10 and 26 clocks | Directed (cycle count) | CFG-DES-800, CFG-DES-FAST |
| TEST-080 | REQ-PERF-102 | Depth flow on the synthesized engine | At most 19 levels with `PARA_DES_RND_CLK` = 1 | Synthesis check | CFG-DES-800 |
| TEST-081 | REQ-SEC-101 | Each of the 64 listed keys with random parity bits in each key position; random keys that are not listed | Flag set exactly for the listed keys, per position | Directed and random | CFG-DES-800 |
| TEST-082 | REQ-SEC-102 | Bundles with equal keys (all pairs), two-key bundles with Key1 equal to Key2 | `kdeg` set; unequal bundles clear it | Directed | CFG-DES-800 |
| TEST-083 | REQ-SEC-103 | Count of encrypting blocks to 2^20 with the count preloaded by a verification-only deposit near the limit; clear by `key_new`, key change, zeroize; two-key bundle; decryption messages and single DES not counted | `klim` at the limit; count rules as REQ-SEC-103; formal proof of the counter | Directed, formal | CFG-DES-800 |
| TEST-084 | REQ-CLK-101, REQ-CLK-102 | CDC check of the widened bundles and of CDC-011; simulation with clock ratios 1:1, 3:2, 4:1, 1:4 and asynchronous | No crossing other than CDC-009, CDC-010 and CDC-011; correct data | CDC tool, simulation | CFG-TDES-DES |
| TEST-085 | REQ-REG-101 | `vlsit_csr_tool.py validate`; read and write of every register; version register at 0x0 | PASS; per workbook | Tool, directed | All |
| TEST-086 | REQ-RTL-101, REQ-IF-104, REQ-DFT-101 | `vlsit_rtl_check.py`, lint, scan-friendliness check; port list against 6.2 | No error; no latch or gated clock | Rule check, lint | All |
| TEST-087 | REQ-VER-101 | Review of the reference model for independence from the RTL | Model sources cite only REF-001 to REF-003 | Inspection | All |
| TEST-088 | REQ-SEC-105 | Early report: weak Key2 in a three-block message (event before the message ends), one-block message (early pulse and status bundle in a row), zero-block message (no pulse), clock ratios 1:1, 3:2, 4:1, 1:4 and asynchronous; sequencer interlock with a slow BUS clock | `o_des_early_vld` once per message with bits 3:0 final; no second KEY_WEAK or KEY_DEGEN at the message end; status bundle never overtakes the early bundle | Directed, simulation | CFG-DES-800 |

Coverage of the base: the base tests of the base specification section 15.2 stay in the regression for CFG-AES-ONLY and with the option built.

### 15.3 Assertions and coverage

| Property / coverage ID | Intent | Requirements | Checker / source set | Acceptance criterion |
|---|---|---|---|---|
| SVA-101 | The FSM `des` is in one legal state; `o_batch_valid` only in EMIT, `o_cfg_ready` only in IDLE; `o_err_valid` only in ERR | REQ-FUNC-117 | Verification module | Holds in every run; formal |
| SVA-102 | After `i_zeroize_req` the key copy and stored keys are 0 within 4 clocks and `o_zeroize_done` pulses once | REQ-FUNC-119 | Verification module | Holds; formal |
| SVA-103 | The block time in RND is 16 x S / R clocks; LOAD and FIN take one clock | REQ-PERF-101 | Verification module | Holds |
| SVA-104 | The counter bits [63:32] never change in a CTR message; bits [31:0] increase by one per block | REQ-FUNC-109 | Verification module | Holds; formal |
| SVA-105 | The block count never exceeds 2^20 and `klim` is set exactly when it equals 2^20 (three-key) | REQ-SEC-103 | Verification module | Holds; formal |
| SVA-106 | No output bit of `m_aesgcm_des_core` depends on the lower block of a half lane when `i_batch_half_last` | REQ-FUNC-111 | Verification module | Holds |
| SVA-107 | Decoder: at most one select; `o_pslverr` only with ready; unmapped answer in the first access cycle | REQ-IF-101, REQ-IF-102 | Verification module and the decoder testbench of the generator | Holds |
| SVA-108 | With both parameters 0 every port of the new wrapper equals the base wrapper | REQ-FUNC-105 | Equivalence run | Holds |
| SVA-109 | `o_sts_early_vld` pulses at most once per message and never before the first block finished; the status bundle is not sent while `u_xing_des_early` is busy | REQ-SEC-105 | Verification module | Holds; formal |
| COV-101 | Cross of cipher (DES, TDES three-key, TDES two-key), mode (ECB, CBC, CTR), direction, `PARA_AES_LANE_NUM`, last-lane half; all weak-key positions; limit reached; every FSM state and transition; every error of section 12 | All | Verification | All bins hit; waivers recorded |

Reset-less payload registers (entry buffers) are validity-guarded by the batch handshake; X on a payload register outside a valid transfer is not an error.

### 15.4 Formal, CDC, and RDC

| Analysis | Scope | Assumptions / constraints | Evaluation method |
|---|---|---|---|
| Formal | FSM `des`, counters, zeroize, key-check flags (SVA-101, 102, 104, 105) | Inputs obey the batch handshake | Formal tool of the base flow |
| Equivalence | CFG-AES-ONLY against the base wrapper | Same parameters | Equivalence check (SVA-108) |
| CDC / RDC | CDC-009 and CDC-010 inside the existing bundle crossings, CDC-011 as a new instance of the same structure; reset of the DES logic in each domain | Base constraints | CDC tool (REQ-CLK-101) |

## 16. DFT and testability

| Topic | Requirement / decision |
|---|---|
| Scan architecture and scan eligibility | All flops of the option are scannable, including key copy, stored round keys, C and D registers and the entry buffers (REQ-DFT-101) |
| Scan/test clocks, controls, reset behavior | As the base: `i_dft_scan_mode` replaces both functional resets by `i_dft_scan_rst_n`; no new test port |
| Test-mode entry/exit and safe state | As the base; in test mode the key-bearing registers are scanned like all others (the same exposure as the base key store; ASM-007 of the integrator) |
| MBIST, memory repair, LBIST | N/A: no memory macro (ASM-010) |
| Test access, wrappers, test points | None added; the S-box and key-check tables are combinational and scan-testable |
| Clock-gating test enable | N/A: no clock gating |
| ATPG constraints and exclusions | None; the 64-entry weak-key bank and the S-boxes are constants and give no untestable faults other than redundant ones that the tool reports |
| DFT insertion architecture and generated test artifacts | As the base |

## 17. Physical design and timing integration

### 17.1 Timing constraints and budgets

The option adds no clock, no I/O delay group and no crossing exception. The constraints of the base specification section 17.1 apply to the new wrappers; the additions are listed below.

#### 17.1.1 Clock and analysis scenarios

| Clock ID | Port / source object | Primary/generated and master | Period, waveform, phase / ratio | Latency / uncertainty / transition | Clock group / mode | Constraint source |
|---|---|---|---|---|---|---|
| CLK-BUS | `i_clk_bus` | Primary | As the base | As the base | As the base | Base SDC |
| CLK-CORE | `i_clk_core` | Primary | 800 MHz goal for `m_aesgcm_des_core` with `PARA_DES_RND_CLK` = 1 (FREQ-101); other configurations as the base | As the base | As the base | Base SDC; the 800 MHz goal needs a base 800 MHz configuration |

#### 17.1.2 Interface timing budgets

| Interface / port group | Direction | Reference clock | External min / max delay | Input transition / output load | IP timing budget | Mode / condition | Constraint source |
|---|---|---|---|---|---|---|---|
| APB ports (decoder in the path) | Input and output | CLK-BUS | As the base APB budget | As the base | The combinational decoder (about 8 levels, DP-110) is taken from the APB input and output budget of the base; with a tight APB budget the integrator may switch on the generator options Register Inputs and Register Outputs (one more wait state, DEC-065) | All | Integrator |
| `o_int_des` | Output | CLK-BUS | As `o_int_aesgcm` | As the base | Registered output | All | Integrator |

#### 17.1.3 Timing exception inventory

No exception is added by the option (EXC-101: none). The static inputs `i_protect_en` and `i_slverr_en` keep the quasi-static constraint of the base; `i_slverr_en` also feeds the decoder pin `i_unmapped_err_en`, which the generator specification requires to be stable while `i_psel` is high (REF-010, requirement on the stability of the pin).

### 17.2 Physical assumptions

| Topic | Requirement / assumption |
|---|---|
| Hard/memory macros and views | None |
| Floorplan, placement region, pin placement | The decoder sits near the APB input pins; the DES engine is placed with the AES core of the core domain |
| Utilization/congestion target | As the base; the S-boxes of the round are the densest logic (about 1 k gate equivalents per round) |
| Power intent, clock/reset trees | As the base; no new domain |
| High-fanout controls, physical-only cells | The round counter and the FSM state fan out to the round datapath; the integrator buffers them |
| ECO/spare cells | As the base |
| Extraction and timing-analysis corners | As the base |
| Delivery form: RTL/netlist/hardened layout | RTL |

## 18. Security, safety, and reliability

| Topic | Requirement / rationale | Verification method / expected behavior |
|---|---|---|
| Security boundary and threat assumptions | DES (56-bit effective key) and TDEA are withdrawn and the option is for legacy interoperability (section 1.1); single DES must not protect new data (the key can be searched exhaustively); the accelerator and the key manager are inside the trust boundary as in the base; side-channel attackers are out of scope (ASM-018) | Review |
| Access control / privilege | `i_protect_en` applies to the DES CSR like the AES CSR; key registers stay write-only in the AES CSR; no DES register returns key data (REQ-SEC-104) | TEST-085, TEST-071 |
| Secure clearing / zeroization | Abort, zeroize, fatal error and reset clear the DES key copy, stored round keys, buffers, chain and counter within 4 clocks (REQ-FUNC-119); the key copy lives no longer than the key store of the base (DEC-067) | TEST-071 |
| Key checks and usage limit | Weak, semi-weak and possibly weak keys, equal keys of a bundle and use beyond 2^20 blocks are reported by flags and events and never block a message (DEC-057): a driver that must refuse such keys reads `des_sts` and decides; the standard also requires that a bundle is not three identical keys, which is `kdeg` | TEST-081 to TEST-083 |
| Two-key Triple DES | Allowed only for decrypting legacy data (REF-002 3.1, 3.4); `klim` is set at the first encrypted block of a two-key bundle | TEST-083 |
| Information leakage / side channels | No masking; the S-box tables and the key schedule are not protected against power or timing attacks; DES keys are small and the engine is not a high-assurance design | Review (TBD-007 of the base for a masking option) |
| ECC/parity and fault detection | No parity or ECC on the engine registers; key parity bits are not checked (DEC-057); invalid FSM encodings return the engine to idle through ZERO with `PROTO_ERR` | TEST-071, SVA-101 |
| Safety goal / integrity level | None claimed (TBD-005 of the base) | Review |
| Diagnostics, fail-safe state, recovery | `des_sts`, `des_irq_*` and the base error set; fail-safe state is idle with the key retained until zeroize; recovery by abort, zeroize, reset | TEST-071, TEST-076 |

## 19. Requirement-to-verification traceability

| Requirement ID | RTL module/location | Test/property | Verification method / analysis | Configuration |
|---|---|---|---|---|
| REQ-FUNC-101 | m_aesgcm_des_rnd, m_aesgcm_des_sbox, m_aesgcm_des_ks | TEST-051, TEST-052 | Directed and random simulation against the independent model (section 15.1), TEST-051, TEST-052 | All DES configurations |
| REQ-FUNC-102 | m_aesgcm_des_eng, m_aesgcm_des_ks, m_aesgcm_des_rnd | TEST-053, TEST-054 | Directed and random simulation against the independent model (section 15.1), TEST-053, TEST-054 | All DES configurations |
| REQ-FUNC-103 | m_aesgcm_des_ks, m_aesgcm_des_eng | TEST-055 | Directed and random simulation against the independent model (section 15.1), TEST-055 | All DES configurations |
| REQ-FUNC-104 | m_aesgcm_bus_ctl, m_aesgcm_core_dom | TEST-056 | Directed and random simulation against the independent model (section 15.1), TEST-056 | All DES configurations |
| REQ-FUNC-105 | m_aesgcm_des_acc_apb_top, m_aesgcm_des_acc_axi_top | TEST-057 | Cycle-by-cycle equivalence and base regression | CFG-AES-ONLY |
| REQ-FUNC-106 | m_aesgcm_core_dom, m_aesgcm_seq | TEST-058 | Directed and random simulation against the independent model (section 15.1), TEST-058 | All DES configurations |
| REQ-FUNC-107 | m_aesgcm_bus_ctl | TEST-059 | Directed and random simulation against the independent model (section 15.1), TEST-059 | All DES configurations |
| REQ-FUNC-108 | m_aesgcm_des_mode | TEST-060 | Directed and random simulation against the independent model (section 15.1), TEST-060 | All DES configurations |
| REQ-FUNC-109 | m_aesgcm_des_mode, m_aesgcm_des_eng | TEST-061, TEST-062 | Directed and random simulation against the independent model (section 15.1), TEST-061, TEST-062 | All DES configurations |
| REQ-FUNC-110 | m_aesgcm_des_mode | TEST-051 | Directed and random simulation against the independent model (section 15.1), TEST-051 | All DES configurations |
| REQ-FUNC-111 | m_aesgcm_seq, m_aesgcm_des_eng, m_aesgcm_des_mode | TEST-063 | Directed and random simulation against the independent model (section 15.1), TEST-063 | All DES configurations |
| REQ-FUNC-112 | m_aesgcm_bus_ctl, m_aesgcm_seq | TEST-064 | Directed and random simulation against the independent model (section 15.1), TEST-064 | All DES configurations |
| REQ-FUNC-113 | m_aesgcm_key_sel, m_aesgcm_des_ks | TEST-065 | Directed and random simulation against the independent model (section 15.1), TEST-065 | All DES configurations |
| REQ-FUNC-114 | m_aesgcm_des_ks | TEST-066 | Directed and random simulation against the independent model (section 15.1), TEST-066 | All DES configurations |
| REQ-FUNC-115 | m_aesgcm_bus_ctl, m_aesgcm_des_ks | TEST-067 | Directed and random simulation against the independent model (section 15.1), TEST-067 | All DES configurations |
| REQ-FUNC-116 | m_aesgcm_des_ks | TEST-068 | Directed and random simulation against the independent model (section 15.1), TEST-068 | All DES configurations |
| REQ-FUNC-117 | m_aesgcm_des_eng, m_aesgcm_des_mode | TEST-069 | Directed and random simulation against the independent model (section 15.1), TEST-069 | All DES configurations |
| REQ-FUNC-118 | m_aesgcm_seq, m_aesgcm_bus_ctl | TEST-070 | Directed and random simulation against the independent model (section 15.1), TEST-070 | All DES configurations |
| REQ-FUNC-119 | m_aesgcm_des_eng, m_aesgcm_des_ks, m_aesgcm_des_mode | TEST-071 | Directed and formal | All DES configurations |
| REQ-FUNC-120 | m_aesgcm_bus_ctl, m_aesgcm_xing_bdl | TEST-072 | Directed and random simulation against the independent model (section 15.1), TEST-072 | All DES configurations |
| REQ-IF-101 | m_vlsit_apbdec, m_aesgcm_des_acc_apb_top | TEST-073 | Directed and random simulation against the independent model (section 15.1), TEST-073 | All DES configurations |
| REQ-IF-102 | m_vlsit_apbdec | TEST-073 | Directed and random simulation against the independent model (section 15.1), TEST-073 | All DES configurations |
| REQ-IF-103 | m_aesgcm_des_bus | TEST-074 | Directed and random simulation against the independent model (section 15.1), TEST-074 | All DES configurations |
| REQ-IF-104 | m_aesgcm_acc_apb_top, m_aesgcm_acc_axi_top | TEST-086 | Inspection, lint | All |
| REQ-CLK-101 | m_aesgcm_xing_bdl, m_aesgcm_des_core | TEST-084 | CDC tool and simulation | All DES configurations |
| REQ-CLK-102 | m_aesgcm_des_bus, m_aesgcm_des_core | TEST-084 | Directed and random simulation against the independent model (section 15.1), TEST-084 | All DES configurations |
| REQ-RESET-101 | m_aesgcm_des_bus, m_aesgcm_des_core, m_aesgcm_rst_sync | TEST-075 | Directed and random simulation against the independent model (section 15.1), TEST-075 | All DES configurations |
| REQ-REG-101 | m_vlsit_csr_des | TEST-085 | CSR tool validation and register test | All DES configurations |
| REQ-INT-101 | m_aesgcm_des_bus, m_aesgcm_bus_ctl | TEST-076, TEST-088 | Directed and random simulation against the independent model (section 15.1), TEST-076, TEST-088 | CFG-DES-800 |
| REQ-ERR-101 | m_aesgcm_bus_ctl | TEST-056, TEST-059 | Directed and random simulation against the independent model (section 15.1), TEST-056, TEST-059 | All DES configurations |
| REQ-ERR-102 | m_aesgcm_des_eng, m_aesgcm_bus_ctl | TEST-062, TEST-064 | Directed and random simulation against the independent model (section 15.1), TEST-062, TEST-064 | All DES configurations |
| REQ-PARAM-101 | m_aesgcm_param_check | TEST-077 | Directed and random simulation against the independent model (section 15.1), TEST-077 | All |
| REQ-PARAM-102 | m_aesgcm_param_check | TEST-077 | Directed and random simulation against the independent model (section 15.1), TEST-077 | All |
| REQ-PARAM-103 | m_vlsit_csr_des, m_aesgcm_des_acc_apb_top | TEST-078 | Directed and random simulation against the independent model (section 15.1), TEST-078 | All DES configurations |
| REQ-PERF-101 | m_aesgcm_des_eng, m_aesgcm_des_rnd | TEST-079 | Directed and random simulation against the independent model (section 15.1), TEST-079 | All DES configurations |
| REQ-PERF-102 | m_aesgcm_des_core and submodules | TEST-080 | Depth flow on synthesized engine | CFG-DES-800 |
| REQ-PERF-103 | m_aesgcm_core_dom, m_aesgcm_seq | TEST-058 | Directed and random simulation against the independent model (section 15.1), TEST-058 | All DES configurations |
| REQ-SEC-101 | m_aesgcm_des_kchk | TEST-081 | Directed and random simulation against the independent model (section 15.1), TEST-081 | CFG-DES-800 |
| REQ-SEC-102 | m_aesgcm_des_kchk | TEST-082 | Directed and random simulation against the independent model (section 15.1), TEST-082 | CFG-DES-800 |
| REQ-SEC-103 | m_aesgcm_des_kchk | TEST-083 | Directed with verification-only count deposit, formal | CFG-DES-800 |
| REQ-SEC-104 | m_aesgcm_des_ks, m_aesgcm_des_mode, m_aesgcm_des_eng | TEST-071 | Directed and random simulation against the independent model (section 15.1), TEST-071 | All DES configurations |
| REQ-SEC-105 | m_aesgcm_des_kchk, m_aesgcm_seq, m_aesgcm_xing, m_aesgcm_bus_ctl | TEST-088 | Directed simulation with clock ratios and the sequencer interlock, TEST-088 | CFG-DES-800 |
| REQ-RTL-101 | All new modules | TEST-086 | Rule check and lint | All |
| REQ-VER-101 | Verification model (outside RTL) | TEST-087 | Inspection | All |
| REQ-DFT-101 | All new modules | TEST-086 | Lint and DFT check | All DES configurations |

## 20. Assumptions, dependencies, and decisions

Decisions marked *user* were taken by the user in the questions of 2026-12-06 (four rounds). The other items are proposals of the specification author that have not yet been reviewed by the user, except ASM-016, which the user accepted ("as you proposed, with a configuration parameter"). A *delta* record continues the numbering of the base specification (its last DEC is 053).

| ID | Type | Assumption / dependency / unresolved decision | Technical impact / version / configuration | Resolution / status |
|---|---|---|---|---|
| ASM-016 | Assumption (user accepted) | The application classes of section 1.4 (legacy industrial archive, payment and VPN back ends, legacy cards) and their typical values are proposals of the author, not product requirements | Sections 1.4, 8 | Accepted for review by the user 2026-12-06 |
| ASM-017 | Assumption (author) | NIST allows TDEA only for decryption, key unwrapping and MAC verification of already protected data (REF-002 withdrawal note); `PARA_DES_DIR_MODE` = 2 serves that policy. Single DES is withdrawn without an allowed use | Sections 1.1, 8.1 | Closed 2026-12-06 (confirmed by the user; the parameter semantics are DEC-059) |
| ASM-018 | Assumption (author) | No side-channel countermeasure is part of the option; DES and Triple DES are not suitable for new designs | Sections 1.1, 18 | Closed 2026-12-06 (confirmed by the user) |
| ASM-019 | Assumption (author) | The accelerator never has to run an AES message and a DES message at the same time | Section 5.4 | Closed 2026-12-06 (confirmed by the user) |
| ASM-020 | Assumption (author) | Software writes the DES window only with full words, as the base | Section 11.4 | Closed 2026-12-06 (confirmed by the user) |
| DEC-054 | Decision (user) | Ciphers: single DES and Triple DES (the TDEA keying options 1 and 2); modes ECB, CBC and CTR in both directions; GCM is excluded because it needs a 128-bit block (REF-004 5.1); CFB, OFB and suspend or resume are not provided | Sections 1.1, 4, REQ-FUNC-107, REQ-FUNC-118 | Closed |
| DEC-055 | Decision (user) | CTR increments the low 32 bits of the 64-bit counter block, as the AES core (REF-003 Appendix B leaves the layout open); wrap before the last block is `CTR_EXHAUST` | Section 9.3, REQ-FUNC-109 | Closed |
| DEC-056 | Decision (user) | One enable parameter for each cipher; 3DES uses the single DES engine; with both 0 no DES logic, decoder or CSR exists and the accelerator is bit-exact with the base; the AES registers stay in the AES CSR; a new structural wrapper builds the option and the base wrappers only gain the sideband ports of 6.2.2 | Sections 4, 5.1, 8, REQ-FUNC-104, 105, 106, REQ-IF-104 | Closed |
| DEC-057 | Decision (user) | Key parity bits are ignored; weak, semi-weak and possibly weak keys, degenerate bundles and the 2^20 limit give flags and events and never block a message | Sections 9.1, 18, REQ-FUNC-114, REQ-SEC-101 to 103 | Closed (flag names and the mapping of `kdeg` to KEY_WEAK are author choices, see TBD-016) |
| DEC-058 | Decision (author) | A lane carries two 64-bit blocks; the sequencer marks a last lane with one block by `i_batch_half_last`, so a counter value and a block count are not spent on padding | Sections 6.2.3, 9.2, REQ-FUNC-111 | Closed 2026-12-06 (confirmed by the user) |
| DEC-059 | Decision (user chose the parameter; semantics author) | `PARA_DES_DIR_MODE` has the meaning of `PARA_AES_DIR_MODE` (0 both, 1 encrypt only, 2 decrypt only; CTR uses the forward cipher). The area saved is small (the key schedule order only) because forward and inverse DES share one datapath; the main use is a legal restriction | Sections 8.1, 13, REQ-FUNC-115 | Confirmed 2026-12-06 (TBD-013 closed) |
| DEC-060 | Decision (user) | `PARA_DES_KS_MODE` selects generated round keys or stored round keys; both are bit-identical | Sections 8.1, 10.3, 10.5, REQ-FUNC-116 | Closed |
| DEC-061 | Decision (user) | Address map: AES window 0x0000 to 0x0FFF, DES window 0x1000 to 0x10FF, rebased; unmapped answered by the decoder | Sections 6.3.1, REQ-IF-101, 102 | Closed |
| DEC-062 | Decision (user) | A separate interrupt `o_int_des`; events KEY_WEAK, KEY_DEGEN and KEY_LIMIT | Sections 6.4, REQ-IF-103, REQ-INT-101 | Closed (event set chosen in DEC-072) |
| DEC-063 | Decision (author) | The capability register `des_cap` reports the six parameters | Section 11, REQ-PARAM-103 | Closed 2026-12-06 (confirmed by the user) |
| DEC-064 | Decision (author) | Cycle model: one block takes LOAD + rounds + FIN, with the final and initial permutations of consecutive TDEA stages cancelled | Section 10.3, REQ-PERF-101 | Closed 2026-12-06 (confirmed by the user) |
| DEC-065 | Decision (author) | The decoder is combinational (generator options Register Inputs and Register Outputs off, no wait state, no clock port); its unmapped-response pin is driven by `i_slverr_en` | Sections 6.3.1, 13.2 DP-110, 17.1.2 | Closed 2026-12-06 (confirmed by the user) |
| DEC-066 | Decision (author) | `des_cfg` is a snapshot at `start` and is not write-protected while busy (as the AES fields) | Section 11.1, REQ-FUNC-120 | Closed 2026-12-06 (confirmed by the user) |
| DEC-067 | Decision (author) | The key copy and the stored round keys stay across messages until abort, zeroize or reset (like the key store of the base); the usage count lives with the copy; a message with the same key skips the precompute | Sections 5.3, 10.5, 18 | Closed 2026-12-06 (confirmed by the user) |
| DEC-068 | Decision (author) | The weak-key bank is shared: one key per clock, the key of the current stage of the first block; the degenerate compare runs on the key copy | Sections 5.3, 13.2 DP-105, REQ-SEC-101, 102 | Closed 2026-12-06 (confirmed by the user) |
| DEC-069 | Decision (author) | The engine has an input and an output entry buffer so that the transfer of the next entry overlaps the rounds | Sections 10.4, REQ-FUNC-117 | Closed 2026-12-06 (confirmed by the user) |
| DEC-070 | Decision (author) | The five key-check flags travel in the existing status bundle (CDC-010) and are held in `m_aesgcm_bus_ctl`; the three configuration bits travel in the existing configuration bundle (CDC-009); the four flags known after the first block also travel in the early bundle CDC-011 (DEC-071) | Section 7.2 | Closed 2026-12-06 (confirmed by the user; amended by DEC-071) |
| DEC-071 | Decision (user) | The weak-key and degenerate-bundle result is reported at the end of the first block through an additional early bundle (CDC-011, new instance `u_xing_des_early`, 4 bits) and the new port pair `o_sts_early_vld` (core) and `o_des_early_vld` (BUS); the status bundle at the message end stays and carries all five flags | Sections 5.3, 6.2, 7.2, REQ-SEC-105 | Closed 2026-12-06 |
| DEC-072 | Decision (user) | Three key-check events and fields: KEY_WEAK `kwk` (any of `wk_k1`, `wk_k2`, `wk_k3`), KEY_DEGEN `kdg` (`kdeg`), KEY_LIMIT `klim`; KEY_WEAK and KEY_DEGEN at the early arrival, KEY_LIMIT at the message end | Sections 6.4, 11, REQ-INT-101 | Closed 2026-12-06 |
| DEC-073 | Decision (author) | Details of the early path: a message without a block raises no early pulse; the sequencer sends the status bundle only when `u_xing_des_early` is idle, so the early bundle never arrives after the status bundle; the status bundle repeats bits 3:0 without raising a second KEY_WEAK or KEY_DEGEN event; `o_des_flags` bits 3:0 are replaced at the early arrival and bit 4 at the status arrival | Sections 5.3, 7.2, REQ-SEC-105 | Closed 2026-12-06 (confirmed by the user) |
| TBD-012 | Closed | Known-answer test vectors of NIST are not in the repository; downloading them needs the approval of the user. | Sections 15.1, 15.2 | Closed 2026-12-06: the user approved the download; `KAT_TDES.zip` (118218 bytes), `tdesmmt.zip` (61614 bytes) and `tdesmct.zip` (954447 bytes) from csrc.nist.gov were stored in `doc/des_tdes_research/cavp/zips` (SHA-256 in DEP-104) and unpacked beside them. The independent Python model `des_model.py` (tables from REF-001) matched 1010 records (ECB and CBC known-answer and multi-block tests, ECB Monte Carlo for the first 5 records of each keying option) with 0 mismatches. Not covered by NIST vectors: CTR (no CAVP file), CBC Monte Carlo chaining, the rest of the Monte Carlo records |
| TBD-013 | Closed | Decrypt-only build: should it also accept CTR messages (decryption in CTR uses the forward cipher)? Present semantics follow the AES base (CTR rejected when `PARA_DES_DIR_MODE` = 2). Alternative: define the parameter as the direction of the message. Decision needed: the user | Sections 8.1, REQ-FUNC-115 | Closed 2026-12-06: the user chose to keep the AES semantics (CTR rejected when `PARA_DES_DIR_MODE` = 2, DEC-059) |
| TBD-014 | TBD | The depth and area figures of section 13 are estimates by structure and counting; measure with the depth flow of the base specification (yosys-slang and abc) when RTL exists, and convert the level count to FO4 or to nanoseconds for a named library. Decision needed: the integrator | Sections 13.1, 13.2, TEST-080 | Open |
| TBD-015 | Closed | The status flags describe the last finished message and are updated at its end; a driver that wants the weak-key warning before the message ends cannot get it. Alternative: an event at the end of the first block. | Sections 6.2.2, 6.4 | Closed 2026-12-06: the user chose the event at the end of the first block (DEC-071) |
| TBD-016 | Closed | The key-check event set and the field names are proposals; confirm or change | Sections 6.4, 11 | Closed 2026-12-06: the user chose three bits kwk, kdg, klim (DEC-072) |
| TBD-017 | Closed | The waveform plan WF-101 to WF-110 of 10.3 awaits the confirmation of the user (rule R-024) | Section 10.3 | Closed 2026-12-06: the user confirmed the plan with extra corner cases (WF-101 to WF-113) |
| DEP-101 | Dependency | Base RTL at commit `dcb731b` or later (`rtl/ht_aes_gcm_acc`, `rtl/ht_aes128_256`), the base specification v0.1 and `aesgcm_CSR.xlsx` | Whole document | Frozen at that commit |
| DEP-102 | Dependency | APB-DEC-Generator version 0.3 for `m_vlsit_apbdec` and APB-CSR-Generator (embedded VLSIT copy, same version as the base) for `m_vlsit_csr_des` | Sections 6.3.1, 11 | To be recorded by the RTL flow |
| DEP-103 | Dependency | Markdown copies of REF-001, REF-002 and REF-004 in `doc/shared/references/md_doc/` made on 2026-12-06 with `vlsit_pdf_to_md.py` from the sources named in section 2.1 | Section 2 | Done |
| DEP-104 | Dependency | NIST CAVP Triple DES vectors in `doc/des_tdes_research/cavp/zips`: `KAT_TDES.zip` SHA-256 `19d8841f84ae3415350b069a4768bd416c05a0533ee43e905ab099adb8ccb374`, `tdesmmt.zip` `04db93728ebf994330b0ba4555d397f8f03c29fd8547d9d586219fabe00e8c78`, `tdesmct.zip` `c7d13bd6a2fefed4dbfff802eb178807c4f4d2a71ebdffffc805280c97cc4534`; model `doc/des_tdes_research/cavp/des_model.py` | Sections 15.1, 15.2 | Done 2026-12-06 |

## 21. Glossary

| Term / acronym | Definition |
|---|---|
| 2TDEA / 3TDEA | Triple DES with two or three different keys (keying option 2 or 1 of REF-002) |
| Block | 64 bits (8 bytes) for DES and Triple DES |
| Chain | The previous ciphertext block (CBC) held between blocks |
| DEA | Data Encryption Algorithm, the cipher of FIPS 46-3 (single DES) |
| EDE | Encrypt, decrypt, encrypt: the Triple DES sequence with Key1, Key2 and Key3 |
| Feistel round | One of the 16 rounds of DES that combine the right half with a round key through the function f |
| Key bundle | The set of keys Key1, Key2 and Key3 of one Triple DES message |
| Lane | 128 bits of the batch interface, here two 64-bit blocks |
| Parity bit | The least significant bit of each key byte; ignored here |
| PC-1, PC-2, IP, FP, E, P | Permuted choices, initial and final permutation, expansion and permutation of REF-002 Appendix A |
| Round key | The 48-bit key of one round, produced by the key schedule |
| S-box | One of the eight 6-bit to 4-bit substitution tables of DES |
| Semi-weak key | A key whose schedule is the schedule of another key in reverse (REF-002 3.3.2) |
| TDEA | Triple Data Encryption Algorithm (REF-002) |
| Weak key | A key whose 16 round keys are all the same, so that encryption equals decryption |

## 22. References used to shape this template

These sources informed the structure of this document; the technical references are in section 2.1.

1. The VLSIT ASIC IP design specification template and its rules R-001 to R-080 (skill `vlsit-asic-ip-microspec`).
2. The base specification `VLSIT_AES_GCM_ACCELERATOR_HDS.md` v0.1, whose section order, identifier style and configuration tables this delta specification follows.
3. NIST FIPS 46-3, SP 800-67 Revision 2, SP 800-38A and SP 800-38D (section 2.1).
4. The APB-DEC-Generator design specification v0.3 and the APB-CSR-Generator documentation.
5. The research bundle `doc/des_tdes_research/` of the repository, which collected the features of DES and Triple DES implementations that the options of section 4 follow.
