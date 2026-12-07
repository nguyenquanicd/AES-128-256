# Verification Layout

## English

Verification assets are separated by RTL variant. `single_aes128/`, `ht_aes128/`, `ht_aes128_256/` and [`ht_aes_gcm_acc/`](ht_aes_gcm_acc/README.md) each hold their testbench, vectors or plans, logs and reports. `shared/` holds the independent AES reference model. `legacy_uart_apb/` preserves unrelated UART/APB files and is not part of the AES flows.

`ht_aes_gcm_acc_des/` holds the testbenches of the DES / Triple DES option: `core/` (standalone engine test, Icarus Verilog), `acc/` (integration test through the APB top, Verilator, with the vector generator), `param/` (illegal parameter values) and `tools/` (Windows build script). The commands are in the [root README](../README.md#commands).

## Tiếng Việt

Tài nguyên verification được chia theo RTL variant. `single_aes128/`, `ht_aes128/`, `ht_aes128_256/` và [`ht_aes_gcm_acc/`](ht_aes_gcm_acc/README.md) chứa testbench, vector hoặc kế hoạch, log và báo cáo của từng nhánh. `shared/` chứa mô hình AES tham chiếu độc lập. `legacy_uart_apb/` giữ các tệp UART/APB không liên quan và không thuộc flow AES.

`ht_aes_gcm_acc_des/` chứa testbench của tùy chọn DES / Triple DES: `core/` (test engine độc lập, Icarus Verilog), `acc/` (test tích hợp qua top APB, Verilator, kèm bộ sinh vector), `param/` (giá trị tham số sai) và `tools/` (script build trên Windows). Lệnh chạy nằm trong [README gốc](../README.md#lệnh-chạy).
