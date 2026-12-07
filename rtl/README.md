# RTL Variants

## English

Each subfolder holds one implementation with its compile-order filelist. Testbenches and generated logs are kept under `verification/`.

| Folder | Content |
|---|---|
| `single_aes128/` | Iterative single-block AES-128 core |
| `ht_aes128/` | High-throughput AES-128 batch core |
| `ht_aes128_256/` | High-throughput AES-128/AES-256 batch core |
| `ht_aes_gcm_acc/` | AES-GCM accelerator that wraps the `ht_aes128_256` core ([notes](ht_aes_gcm_acc/README.md)) |
| `ht_aes_gcm_acc_des/` | DES / Triple DES option of the accelerator: engine, new top modules, DES register block, address decoder and modified copies of some accelerator modules. Its `filelist.f` also compiles files from `ht_aes_gcm_acc/` and uses paths relative to its own folder |

## Tiếng Việt

Mỗi thư mục con chứa một implementation cùng filelist theo thứ tự biên dịch. Testbench và log được lưu trong `verification/`.

| Thư mục | Nội dung |
|---|---|
| `single_aes128/` | Core AES-128 tuần tự một block |
| `ht_aes128/` | Batch core AES-128 throughput cao |
| `ht_aes128_256/` | Batch core AES-128/AES-256 throughput cao |
| `ht_aes_gcm_acc/` | Bộ tăng tốc AES-GCM bao core `ht_aes128_256` ([ghi chú](ht_aes_gcm_acc/README.md)) |
| `ht_aes_gcm_acc_des/` | Tùy chọn DES / Triple DES của bộ tăng tốc: engine, module top mới, khối thanh ghi DES, bộ giải mã địa chỉ và bản sao đã sửa của một số module bộ tăng tốc. `filelist.f` ở đây biên dịch cả file trong `ht_aes_gcm_acc/` và dùng đường dẫn tương đối theo thư mục của nó |
