# FSM: DES engine, message view

Initial state: `ENUM_ST_DES_IDLE`

Reset entry: `i_rst_n_core` active-low.

![FSM: DES engine, message view](<aesgcm_des_fsm_msg.svg>)

Sources: [aesgcm_des_fsm_msg.drawio](<aesgcm_des_fsm_msg.drawio>) | [aesgcm_des_fsm_msg.json](<aesgcm_des_fsm_msg.json>) | [aesgcm_des_fsm_msg_layout_report.txt](<aesgcm_des_fsm_msg_layout_report.txt>)

## Transition and global state control mapping

| Kind | Label / effect | Boolean expression |
|---|---|---|
| Transition | cfg with key to precompute | `i_cfg_valid && o_cfg_ready && (PARA_DES_KS_MODE == 1) && !w_rk_valid_same` |
| Transition | cfg, nothing to precompute | `i_cfg_valid && o_cfg_ready && ((PARA_DES_KS_MODE == 0) \|\| w_rk_valid_same)` |
| Transition | round keys done | `w_ks_cnt_last` |
| Transition | entry ready | `w_in_full && !w_out_full` |
