# Design Documentation

## English

Design documents are grouped by RTL implementation. `single_aes128/` documents the iterative legacy core; `ht_aes128/` and `ht_aes128_256/` each contain the specification and collateral for one batch core. `ht_aes_gcm_acc/` holds the draft specification of the AES-GCM accelerator that wraps the `ht_aes128_256` core, and the [DES / Triple DES option specification](ht_aes_gcm_acc/VLSIT_AES_GCM_ACC_DES_OPTION_HDS.md), a draft delta to it. `des_tdes_research/` holds the [study of DES / Triple DES with the AES core](des_tdes_research/report_des_tdes_shared_aes_core.md), the NIST test vectors with a reference model, and the manifest of its sources (the downloaded files are not in the repository). Standards shared by the specifications are under `shared/references/`.

## Tiếng Việt

Tài liệu được chia theo từng cách cài đặt RTL. `single_aes128/` mô tả core tuần tự cũ; `ht_aes128/` và `ht_aes128_256/` chứa đặc tả và tài liệu của từng batch core. `ht_aes_gcm_acc/` chứa bản nháp đặc tả bộ tăng tốc AES-GCM bao quanh core `ht_aes128_256`, cùng [đặc tả tùy chọn DES / Triple DES](ht_aes_gcm_acc/VLSIT_AES_GCM_ACC_DES_OPTION_HDS.md) (bản nháp bổ sung cho đặc tả đó). `des_tdes_research/` chứa [báo cáo khảo sát DES / Triple DES với core AES](des_tdes_research/report_des_tdes_shared_aes_core.md), vector kiểm thử NIST kèm mô hình tham chiếu, và danh mục nguồn (các file đã tải không nằm trong repository). Tiêu chuẩn dùng chung nằm trong `shared/references/`.
