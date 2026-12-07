# Research report: DES and Triple DES as an option that shares logic with an AES core

Status: **INCOMPLETE** (evidence thresholds not met, see section 3)
Lookup date: 2026-12-06
Source mode: search for everything (rule R-026, option B). User-supplied documents: 0. Documents found by search and registered: 11 (5 datasheets, 6 papers, of which 3 papers count).
Evidence bundle: `vlsit_source_manifest.csv` and `vlsit_sources/` in this folder.

## 1. Executive summary

**Target.** Version 2 of the AES-GCM accelerator in this repository (`rtl/ht_aes_gcm_acc`, `rtl/ht_aes128_256`), extended with Data Encryption Standard (DES) and Triple DES (3DES, formally Triple Data Encryption Algorithm, TDEA) as an option that reuses logic of the AES core.

**Question.** Which parts of an AES core can be shared with DES and 3DES, what do existing products and papers do, and what does the integration cost?

**Top findings** (confidence is medium at best; the corpus has 5 product families and 3 counted papers):

1. No document in the corpus describes a product in which DES and AES share a round datapath. The one product with both (Texas Instruments MSP432E411Y) documents an AES accelerator and a DES accelerator as two separate modules (datasheet section 6.5.3 and 6.5.4, page 140).
2. The only paper that puts DES and AES on one datapath (Eslami et al., IEEE Transactions on Very Large Scale Integration (VLSI) Systems, 2006) does it with a microcoded processor made of simple arithmetic and logic operations. The authors state that a reconfigurable architecture at the level of the cipher operations is not feasible because few operations are common between the algorithms (page 5, section III).
3. Sharing works well between ciphers that have the same round structure: Rogawski and Gaj (2012) share the S-box fully between AES and Grøstl but must keep ShiftRow and AddRoundKey separate and multiplexed (page 3). DES is a Feistel cipher with 64-bit blocks and 6-to-4-bit S-boxes. That is a different structure, so the same sharing is not expected (inference, not stated by any source).
4. The realistic sharing for version 2 is infrastructure: input and output FIFOs, packing, register file, direct memory access (DMA) or AXI paths, key and context storage, and the mode wrappers (ECB, CBC, CTR). The DES round engine would be a small separate datapath. This is an inference from findings 1 to 3.
5. Standards context: 3-key TDEA encryption is disallowed by the National Institute of Standards and Technology (NIST) after 2023 and 2-key TDEA earlier; decryption stays allowed for legacy data (section 9). A version 2 option should therefore be designed as a legacy-compatibility feature.

**Limits.** Evidence gate `INCOMPLETE`: 5 of 10 datasheet families and 3 of 10 papers. Corpus occurrence rates in section 5 are not market shares.

## 2. Scope and method

- **Target and context.** Applications named by the user: legacy system compatibility (payment, card, personal identification number (PIN)), legacy network and virtual private network (VPN) protocols, legacy stored data. Product generation: parts and cores documented 2005 to 2017.
- **Search date:** 2026-12-06. Catalog: one general web search engine (no scholarly index, no IEEE Xplore, no manufacturer-site search was possible with the tool available). Language: English. No date limit.
- **Exact queries (batch 1):** `AES DES Triple DES crypto accelerator IP core datasheet ASIC`; `unified AES and DES hardware architecture shared datapath IEEE`; `Triple DES 3DES hardware crypto engine datasheet TDEA ECB CBC CTR AES-GCM databook`; `combined AES and DES/3DES reconfigurable cryptographic processor FPGA ASIC area throughput paper`; `"DES" "AES" multi-cipher crypto coprocessor shared S-box resource sharing Feistel SPN unified architecture open access`; `CAST DES 3DES core datasheet; Silex Insight BA412 DES datasheet; Synopsys DesignWare 3DES datasheet; Microchip TDES peripheral datasheet`.
- **Exact queries (batch 2):** `Rambus 3DES-IP-16 3DES ECB CBC accelerator datasheet pdf`; `Silex Insight BA412 DES 3DES accelerator datasheet`; `CAST Inc 3DES TDES encryption core DES datasheet ASIC FPGA`; `STM32 CRYP DES TDES AES reference manual cryptographic processor ECB CBC modes`; `Microchip SAMA5D2 datasheet TDES AES peripheral Triple Data Encryption Standard modes`; `Intron 3DES DES core datasheet; Elliptic Technologies; Synopsys DesignWare 3DES core`; `Triple DES FPGA implementation high throughput pipelined journal article open access full text pdf`; `multi-mode cryptographic processor supporting AES DES 3DES unified architecture IEEE Transactions VLSI`; `AES and SM4 unified hardware shared S-box composite field open access journal; AES Camellia unified datapath hardware paper pdf`; `DES Triple DES hardware architecture legacy compatibility payment smart card low area compact ASIC paper pdf`.
- **Standards query:** `NIST SP 800-67 Rev. 2 TDEA withdrawal; SP 800-131A Rev. 2 three-key TDEA disallowed after December 31, 2023; FIPS 46-3 withdrawn 2005`.
- **Inclusion.** Datasheets and databooks of a manufacturer or intellectual-property (IP) vendor that describe DES or 3DES in a real product or core, one count per product-family key. Papers: full text available without bypassing access control, peer review established, relevant directly (DES/3DES) or indirectly (multi-cipher shared datapath, flagged as indirect). The user approved widening to indirect papers on 2026-12-06.
- **Exclusion.** Product web pages and listings (Rambus 3DES-IP-16, Design-Reuse, OpenCores), a training slide deck (STM32MP13), reference manuals (decision of the user on 2026-12-06: not counted as databooks), patents and standards (separate evidence classes), papers without evidence of peer review.
- **Deduplication.** One record per product-family key or work key; file hashes checked by the script (0 duplicates).
- **Access.** Every retained file was downloaded after batch approval from a directly reachable source. Documents that returned a certificate error, HTTP 403 or an anti-robot page were not retrieved and no access control was bypassed.

## 3. Evidence inventory and quality

Mechanical check on 2026-12-06: `INCOMPLETE: datasheets=5/10 papers=3/10 duplicate_file_hashes=0 missing_datasheets=5 missing_papers=7`.

| ID | Family or work | Document | Date | Counts | Quality (authority, relevance, currency) |
|---|---|---|---|---|---|
| D1 | IP Cores, Inc. DES1 | Datasheet, 4 pages | January 2007 | yes | vendor primary, high relevance, old |
| D2 | Helion DES/Triple-DES for Xilinx | Datasheet, 2 pages | no date (mentions Virtex-5, so 2006 or later) | yes | vendor primary, high relevance |
| D3 | Actel Core3DES | Product summary v5.0, 13 pages (octopart.com mirror of the vendor document) | December 2005 | yes | vendor primary through a mirror, high relevance, old |
| D4 | Texas Instruments MSP432E411Y | Datasheet SLASEK6, 192 pages | October 2017 | yes | manufacturer primary, high relevance (AES and DES in one device) |
| D5 | Secure-IC Securyzr 3DES | Product sheet V4.0, 2 pages | no date | yes | vendor primary, medium (short sheet) |
| P1 | Eslami et al. | IEEE Trans. VLSI Systems 14(1), January 2006, 14 pages | 2006 | yes | peer-reviewed venue shown on the PDF header, high relevance |
| P2 | Liu et al. | IEICE Electronics Express 14(11), 2017, 6 pages | 2017 | yes | peer review shown (received and accepted dates in the PDF), indirect (AES and SM4, no DES) |
| P3 | Rogawski and Gaj | Digital System Design conference 2012, 8 pages | 2012 | yes, conditionally | peer review not stated in the PDF; kept as counted until the proceedings page is checked; indirect (AES and Grøstl) |
| C1 | Rouvroy, Standaert, Quisquater, Legat | DES and Triple-DES on FPGA, 10 pages | about 2003 | no | venue not stated in the PDF; used as technical context |
| C2 | Cheung and Leong | FPGA accelerator for VPN (3DES in CBC), 8 pages | 2002 | no | venue not stated in the PDF; context |
| C3 | Ghosal, Biswas, Biswas | TDES on FPGA, Journal of Telecommunications 1(1), 2010, arXiv copy | 2010 | no | peer review not established; context |

Shortfall: 5 datasheet families and 7 papers. Product documents not found as PDFs: Rambus 3DES-IP-16 (web page only), Silex BA412 (nothing found), CAST (no DES core found), Synopsys DesignWare (nothing found), Microchip SAMA5D2 (no direct PDF), Amphion/Actel CS5010 to CS5040 (no direct PDF link). Papers that could not be retrieved: two server certificate errors (FPGA 2001 comparison of AES finalists and Triple DES; Cryptoraptor, ICCAD 2014), one HTTP 403 (MDPI Electronics 2026), one anti-robot page (PubMed Central, AES and SM4 reconfigurable S-box).

## 4. Feature and function taxonomy

| ID | Normalized feature | Source terminology | Function and user outcome | Evidence status | Confidence |
|---|---|---|---|---|---|
| F1 | Single DES and 3DES in one core, selectable | "DES, double DES, triple DES" mode input (D1 p.1-2); "dynamically selectable single DES/triple DES" (D2 p.1); "single DES or the triple DES" (D4 p.140); "DES, 3DES" (D5 p.1) | One IP serves old single-DES and current 3DES peers | documented | medium |
| F2 | 2-key option (112-bit) | "one, two, or three 56-bit keys" (D1 p.1); key registers for 64, 128 and 192-bit keys (D4 Table 6-11, page 162) | Interoperate with 2-key TDEA peers | documented in 2 families | low to medium |
| F3 | Chaining modes in hardware | "ECB, CBC, OFB, CFB, CTR" in enhanced versions (D1 p.1); "ECB, CBC, CFB" (D4 p.140); "ECB, CBC, CBC-MAC, Retail-MAC, MDC-2" (D5 p.1); ECB only with other modes as example source (D3 p.1); modes "easily implemented" outside the core (D2 p.1) | Moves the chaining logic from software or wrapper into the IP | documented, partly ambiguous | medium |
| F4 | CTR mode for DES | CTR listed only for DES1 enhanced versions (D1 p.1) | Stream-like use of a 64-bit block cipher | documented in 1 family | low |
| F5 | Message authentication modes | CBC-MAC, Retail-MAC, MDC-2 (D5 p.1) | Payment and legacy integrity use cases | documented in 1 family | low |
| F6 | AES and DES in one product | AES accelerator (6.5.3) and DES accelerator (6.5.4) as separate sections (D4 p.140) | One device offers both algorithms | documented in 1 family | medium |
| F7 | Shared round datapath between AES and DES | none in D1 to D5; Eslami p.5 describes sharing of basic operations in a microcoded processor | Area saving versus two engines | not reported by any product document; one paper (microcoded) | medium for "not reported" |
| F8 | Direct-memory-access and bus interfaces | µDMA support (D4 p.140); AMBA AHB or AXI with optional DMA, APB or AXI4-Lite control (D5 p.1); plain pins (D1, D3) | System integration cost | documented | medium |
| F9 | Multi-cipher shared S-box or datapath for SPN ciphers | AES and Grøstl S-box shared (P3 p.3); AES and SM4 shared S-box (P2 abstract) | Shows what sharing techniques work | documented, indirect | medium |

## 5. Corpus occurrence, not market share

Denominators exclude families whose documents cannot answer the question (rule R-011). Rates describe only the 5 selected product families and 3 counted papers; they are not market share, installed base or sales.

| Feature | Product families with explicit evidence / assessable families | Product corpus rate | Papers discussing / eligible papers | Paper corpus rate | Not reported or ambiguous | Limits |
|---|---:|---:|---:|---:|---:|---|
| F1 single DES and 3DES selectable | 4 / 5 | 80 % | 1 / 3 (P1) | 33 % | 1 (Core3DES lists a 168-bit three-key cipher only) | small sample, all vendors target DES specifically |
| F2 2-key option | 2 / 5 | 40 % | 0 / 3 | 0 % | 3 (silent) | silence is not absence |
| F3 hardware chaining modes beyond ECB | 3 / 5 (D1, D4, D5) | 60 % | 0 / 3 | 0 % | 2 (D2 external, D3 example source only) | D1 modes are in "enhanced versions" only |
| F4 CTR for DES | 1 / 5 | 20 % | 0 / 3 | 0 % | 4 | |
| F5 MAC modes | 1 / 5 | 20 % | 0 / 3 | 0 % | 4 | |
| F6 AES and DES in one product | 1 / 5 | 20 % | 1 / 3 (P1) | 33 % | 0 | 4 families are DES-only cores by design |
| F7 shared round datapath AES and DES | 0 / 1 (only D4 offers both) | 0 % documented | 1 / 3 (P1, microcoded) | 33 % | D4 is silent on sharing | the 4 DES-only families are excluded from the denominator |
| F9 shared datapath, other ciphers (indirect) | not assessed | not assessed | 2 / 3 (P2, P3) | 67 % | | indirect papers were chosen on purpose, so this rate is biased upward |

Product availability, research attention and application value are separate judgments: product documents show DES as an available accessory; papers show sharing as a research topic for newer ciphers; the application value comes from section 7 and the user's context.

## 6. System architecture and microarchitecture

**What the sources document**

- A DES or 3DES engine is a small block: DES1 states about 3,000 gates for the base triple-DES core, no external memory, 64-bit blocks and a pin interface with START, READY, E/D and MODE[1:0] (D1 p.1-2). Helion gives one-round-per-clock and two-rounds-per-clock variants; 3DES ECB data rates 172 to 775 Mbit/s on Spartan-3, Virtex-4 and Virtex-5 (D2 p.2). Core3DES takes 48 clock cycles per 64-bit block and offers pause and resume (D3 p.1); its table lists 66.7 to 300 Mbit/s over several Actel families (D3 Table 1, page 4).
- In a system-on-chip, the DES block is a peripheral next to the AES block, sharing the bus and DMA but not documented as sharing logic (D4 p.140, DES with host interrupt or µDMA, a wide-bus interface, key registers for up to 192 bits).
- A 3DES engine is usually the single DES round engine repeated three times in encrypt-decrypt-encrypt order (Eslami pages 3 and 4 and Fig. 3; the Core3DES figure of 48 cycles per block equals 3 times 16 rounds, which is an inference, the summary does not say so).
- The microcoded processor of Eslami runs DES, AES and ECC on shared adders, XOR, shifts and lookup tables, with microcode words of 46 (DES), 150 (AES) and 60 (ECC), 27,874 standard cells, 2.25 mm² in 0.18 µm, 13.56 MHz (pages 5, 11 and 12).
- AES and Grøstl share the S-box, and the MixColumn constant multiplications, but keep ShiftRow and AddRoundKey separate (P3 p.3). AES and SM4 share a composite-field S-box (P2 abstract).

**Inference for version 2** (no source states it; confidence medium to low)

- AES uses a 128-bit block, a byte-oriented S-box (8 bits to 8 bits) and column mixing; DES uses a 64-bit Feistel structure with eight 6-bit-to-4-bit S-boxes and bit permutations. None of D1 to D5, P1 to P3 shows these primitives being merged in a high-speed datapath.
- Sharable infrastructure with the existing design: input and output FIFOs and the packer and unpacker (if the word width parameter allows 64-bit granularity), the register file and context storage, DMA and AXI, interrupts, the key manager, mode wrappers for ECB and CBC and CTR. The GHASH engine is not applicable to a 64-bit block cipher (inference from the definition of Galois/Counter Mode, which is specified for a 128-bit block cipher; this fact is not in the corpus and must be confirmed against NIST SP 800-38D).
- DES-specific logic: initial and final permutations, 16-round Feistel network, key schedule with the 56-bit key halves, 3DES sequencer for the encrypt-decrypt-encrypt sequence.

See `fig_des_tdes_option_blocks.drawio` for the proposed block organization (certainty legend inside the file).

## 7. Integration and physical interface requirements

| Feature or interface | Local block | External peer | Protocol and logical contract | Pad, physical-layer or electrical evidence | Clock, reset, power | Package, board, process | Open integration questions |
|---|---|---|---|---|---|---|---|
| DES and 3DES engine inside the accelerator | new DES block next to the AES core | internal blocks only | pin interface in D1 (D, K1 to K3, START, READY, E/D, MODE[1:0], CEN); AMBA data and APB or AXI4-Lite control in D5; µDMA in D4 | none: all engines are internal blocks in the sources; unknown for any pad | single synchronous clock, reset and enable in D1 p.2; "fully synchronous design" in D4 p.140 | not applicable to internal IP; the process data are only vendor throughput numbers | which clock domain runs the DES engine (core or bus); need for a pad-level security assumption on key loading is unknown |
| Key loading | key registers or key pins | software or key manager | 64, 128 and 192-bit key registers (D4 Table 6-11); three 64-bit key pins K1, K2, K3 (D1 p.1) | unknown | | | reuse of the existing key manager and write-only key rules; parity bits (D3 p.1 mentions parity checking logic for the key) |
| External bus | existing APB and AXI wrappers | host | reuse | no evidence about pads | | | none new if the register map is extended |

## 8. Configuration, registers and software usability

- Sources show these software contracts: a mode field choosing DES, double DES or triple DES and encryption or decryption (D1 p.2, D2 p.1); key registers of 64, 128 and 192 bits (D4 p.162); host interrupt or µDMA driven operation with data and context in and result out (D4 p.140); control registers for key and digest and optional DMA (D5 p.1).
- Backward compatibility with the existing register map is open: the current map carries AES key sizes and GCM context; the DES option needs new mode and key-width fields and a rule for what happens when a DES mode is selected on a build without the option (inference). Error reporting for an unsupported mode should reuse the existing configuration-error path (open).

## 9. Licensing, patent and dependency review

This section is not legal advice. Lookup date 2026-12-06. Databases: a general web search engine only; no official patent office database or standards body portal was queried directly.

**Document rights.** All five datasheets and the three counted papers are retained inside this research folder for internal analysis and are not redistributed. License notices: not stated in the PDFs of D1 to D5; the manifest records `Not stated; review source notice`. The IEICE paper (P2) is hosted on an open-access platform; the paper's own license terms were not checked.

**Implementation licenses.** D1 mentions "Single-DES No License Required (NLR)" as an option name (D1 p.1). The Core3DES summary lists an evaluation, a netlist and a source-code version (D3 p.1). Terms of any license were not available.

**Standards status (NIST, United States).** Source: NIST publications found by search on 2026-12-06 (secondary pages and NIST documents; the primary withdrawal notice of FIPS 46-3 was not retrieved).
- FIPS 46-3 (DES): reported withdrawn in 2005 (secondary source only).
- NIST SP 800-67 Revision 2 (TDEA): NIST announced withdrawal effective 2024-01-01 (reported by search summaries; primary notice not retrieved).
- NIST SP 800-131A Revision 2: 3-key TDEA encryption deprecated through 2023 and disallowed after 2023-12-31 unless other NIST guidance allows it; 2-key TDEA disallowed earlier; decryption of already-protected data stays allowed for legacy use.
- Not checked: ISO/IEC 18033-3, ANSI X9.52 (cited by D3 p.1), payment-network rules, European and Vietnamese regulations, export controls (a search snippet of an older Amphion/Actel DES datasheet says hardware 3DES is governed by export regulations; the document itself was not retrieved).

**Patent evidence.** Titles seen in search results on 2026-12-06 (United States only, claims not read, legal status, owner and expiry not checked): US 7,580,519 "Triple DES gigabit/s performance using single DES engine"; US 7,545,928 "Triple DES critical timing path improvement"; US 7,215,768 "Shared new data and swap signal for an encryption core"; US 8,023,644 "Multimode block cipher architectures"; US 6,708,273 "Apparatus and method for implementing IPSEC transforms within an integrated circuit"; US 7,274,792 and US 7,961,882 on initialization vector processing. Several relate to 3DES engine structure or multi-cipher cores and would need claim review before any shared-datapath design is frozen. No conclusion on freedom to operate can be drawn; absence of a record would not mean the feature is unpatented.

**Third-party dependencies.** No reuse of the vendor cores is assumed. If a DES core is licensed rather than written, the license and the NLR option need review.

## 10. Opportunities for new or improved features

| Proposal | Unmet need and evidence | User and software benefit | Architecture and integration change | PPA, security and compatibility risks | Licensing uncertainty | Validation experiment | Confidence |
|---|---|---|---|---|---|---|---|
| A. DES/3DES block beside the AES core, sharing FIFOs, pack/unpack, register file, key manager, DMA and the mode wrappers | Version 2 must serve legacy payment, network and stored data; no corpus product shares the round datapath (D4), and P1 says few operations are common | one driver, one register map, no second accelerator | new `m_des_core` plus 3DES sequencer; pack and unpack at 64-bit granularity; mode wrappers made block-width aware | area of a DES engine is small (about 3K gates in D1, vendor claim); risks: 64-bit block, birthday-bound limits on data volume (not in corpus), disallowed encryption after 2023 (section 9); compatibility with the AES-GCM latency formulas needs checking | patents of section 9 need review | synthesize the engine alone and the full accelerator with and without the option; measure area and the logic depth with the existing depth tools | medium |
| B. Decrypt-only legacy build of A (parameter) | NIST allows decryption for legacy data after 2023 (section 9) | smaller attack surface; fits stored-data legacy | encrypt path of 3DES removed by a parameter | lower area; cannot generate new 3DES traffic; test and verification cost for two variants | as A | formal or simulation check that encrypt commands are rejected | medium |
| C. Microcoded universal sequencer in the style of P1 | smart-card-class area limit | single small engine for DES, AES | replaces the AES core data path | throughput far below the 800 MHz accelerator goals (P1 runs at 13.56 MHz) | review of patents on microcoded cores | not recommended for this accelerator; compare in an area study only | low |

Novelty of any proposal is a hypothesis; no broad prior-art search was made.

## 11. Trade-offs and recommendation

Recommended: **A**, with **B** as a build parameter, for the following reasons: the evidence shows DES and AES as separate engines in the only product with both, the paper that combines them accepts a large throughput loss, and the infrastructure of the existing accelerator (FIFOs, key manager, DMA, modes) is where reuse is realistic and measurable. Not recommended: sharing the S-box or round datapath between AES and DES (no evidence in the corpus, structures differ, high redesign risk). Decision criteria for the user: required modes (ECB, CBC, CTR, CMAC-3DES), whether 3DES encryption is still required after the NIST cut-off for the target customers, area budget, and whether DES single-key must exist at all (the 2-key and single-key variants are weaker or disallowed).

## 12. Risks, gaps and next research steps

- **Evidence gaps.** 5 datasheet families and 7 papers short. Missing vendors: Rambus, Silex (now Secure-IC), CAST, Synopsys, Microchip SAMA5D2 and NXP, Infineon, Renesas parts with DES.
- **Source conflicts and anomalies.**
  - D4 says its DES module is "compliant with the FIPS 180-3 standard" (page 140), but FIPS 180-3 is the hash standard and D5 and D1 cite FIPS 46-3 for DES. Likely a typographical error in the datasheet; not verified with the manufacturer.
  - D3 Table 1 (page 4) gives 300 Mbit/s at 75 MHz for two families, while the text says 48 clock cycles per 64-bit block, which gives 100 Mbit/s at 75 MHz; all other rows in the table follow the 48-cycle formula. The two rows may use another configuration; unresolved.
  - D2 has no date, D5 has no date; currency cannot be judged.
- **Inaccessible papers.** FPGA 2001, Cryptoraptor, MDPI Electronics 2026, PubMed Central AES and SM4 paper (section 3). If you have authorized copies, register them with `--access-basis user-authorized`.
- **Peer review to confirm.** P3 (proceedings page), C1 to C3.
- **Unreviewed jurisdictions and standards.** All patent and standards findings are United States and NIST only, from a general search engine.
- **Experiments to validate recommendations.** Area and depth of a DES engine in the existing flow; check of the pack and unpack width assumptions; a design review of the mode wrappers for a 64-bit block; legal review of the patents of section 9.
- **Confidence summary.** Product findings: medium (5 families, all vendor claims, no independent measurement). Paper findings: medium for P1, low for P2 and P3 (indirect). Architecture recommendation: medium to low (inference).

## 13. Abbreviations and references

**Abbreviations**

| Term | Meaning |
|---|---|
| AES | Advanced Encryption Standard, a 128-bit block cipher |
| AHB, APB, AXI | Advanced High-performance Bus, Advanced Peripheral Bus, Advanced eXtensible Interface (Arm AMBA buses) |
| ASIC | Application-Specific Integrated Circuit |
| CBC, CFB, CTR, ECB, OFB | Cipher Block Chaining, Cipher Feedback, Counter, Electronic Code Book, Output Feedback modes of operation |
| CBC-MAC, MDC-2, Retail-MAC | message authentication and hash constructions based on a block cipher, used in financial systems |
| DES | Data Encryption Standard, 64-bit block, 56-bit key, Feistel cipher |
| DMA | Direct Memory Access |
| ECC | Elliptic Curve Cryptography |
| FIFO | First In First Out buffer |
| FIPS | Federal Information Processing Standard |
| FPGA | Field-Programmable Gate Array |
| GCM, GHASH | Galois/Counter Mode and its hash function |
| IP | intellectual property (a reusable design block) |
| NIST | National Institute of Standards and Technology |
| PPA | power, performance and area |
| S-box | substitution box (lookup table transformation) |
| SPN | Substitution-Permutation Network (AES structure) |
| TDEA, 3DES | Triple Data Encryption Algorithm, also called Triple DES |
| VLSI | Very Large Scale Integration |

**References** (locators refer to PDF pages; local copies in `vlsit_sources/`, manifest `vlsit_source_manifest.csv`)

- D1: IP Cores, Inc., DES1 Ultra-Compact Data Encryption Standard Core, January 2007. https://www.ipcores.com/images/des1core.pdf
- D2: Helion Technology, DES and Triple-DES cores for Xilinx FPGA (no date). https://www.heliontech.com/downloads/des_xilinx_helioncore.pdf
- D3: Actel Corporation, Core3DES Product Summary v5.0, December 2005 (mirror). https://datasheet.octopart.com/CORE3DES-AR-Actel-datasheet-166619.pdf
- D4: Texas Instruments, MSP432E411Y datasheet SLASEK6, October 2017. https://www.ti.com/lit/ds/symlink/msp432e411y.pdf
- D5: Secure-IC, Securyzr 3DES crypto engine product sheet V4.0. https://secure-ic.com/scz_ip_3des_product_sheet
- P1: Y. Eslami, A. Sheikholeslami, P. G. Gulak, S. Masui, K. Mukaida, An Area-Efficient Universal Cryptography Processor for Smart Cards, IEEE Transactions on VLSI Systems 14(1), January 2006. https://www.eecg.utoronto.ca/~ali/papers/tvlsi2006-01.pdf
- P2: Y. Liu, N. Wu, X. Zhang, F. Zhou, A new compact hardware architecture of S-Box for block ciphers AES and SM4, IEICE Electronics Express 14(11), 2017, DOI 10.1587/elex.14.20170358. https://www.jstage.jst.go.jp/article/elex/14/11/14_14.20170358/_pdf
- P3: M. Rogawski, K. Gaj, A High-Speed Unified Hardware Architecture for AES and the SHA-3 Candidate Grøstl, 2012. https://mason.gmu.edu/~mrogawsk/arch/dsd2012.pdf
- C1: G. Rouvroy, F.-X. Standaert, J.-J. Quisquater, J.-D. Legat, Fast and Compact Results for DES and Triple-DES. https://perso.uclouvain.be/fstandae/PUBLIS/13.pdf
- C2: O. Y. H. Cheung, P. H. W. Leong, Implementation of an FPGA Based Accelerator for Virtual Private Networks, 2002. https://cel.eng.sydney.edu.au/wp-content/uploads/2019/01/vpn_fpt02.pdf
- C3: P. Ghosal, M. Biswas, M. Biswas, Hardware Implementation of TDES Crypto System with On Chip Verification in FPGA, Journal of Telecommunications 1(1), 2010. https://arxiv.org/pdf/1002.4836
- NIST SP 800-131A Revision 2, Transitioning the Use of Cryptographic Algorithms and Key Lengths. https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-131Ar2.pdf (seen through search results on 2026-12-06, full text not retrieved)

Figure: `fig_des_tdes_option_blocks.drawio` (proposal, certainty legend inside).
