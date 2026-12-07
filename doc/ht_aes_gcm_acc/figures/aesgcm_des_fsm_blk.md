# FSM: DES engine, block view

Initial state: `ENUM_ST_DES_LOAD`

Continuation entry: `FSM_DES_MSG -> ENUM_ST_DES_LOAD`.

![FSM: DES engine, block view](<aesgcm_des_fsm_blk.svg>)

Sources: [aesgcm_des_fsm_blk.drawio](<aesgcm_des_fsm_blk.drawio>) | [aesgcm_des_fsm_blk.json](<aesgcm_des_fsm_blk.json>) | [aesgcm_des_fsm_blk_layout_report.txt](<aesgcm_des_fsm_blk_layout_report.txt>)

## Transition and global state control mapping

| Kind | Label / effect | Boolean expression |
|---|---|---|
| Transition | load done | `!w_ctr_wrap` |
| Transition | counter wrap | `w_ctr_wrap` |
| Transition | rounds done | `w_rnd_last && w_stage_last` |
| Transition | more blocks | `!w_blk_last` |
| Transition | entry done | `w_blk_last` |
