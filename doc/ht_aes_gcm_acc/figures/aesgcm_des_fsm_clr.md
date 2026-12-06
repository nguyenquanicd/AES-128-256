# FSM: DES engine, completion and clean-up view

Initial state: `ENUM_ST_DES_EMIT`

Continuation entry: `FSM_DES_BLK -> ENUM_ST_DES_EMIT`.

![FSM: DES engine, completion and clean-up view](<aesgcm_des_fsm_clr.svg>)

Sources: [aesgcm_des_fsm_clr.drawio](<aesgcm_des_fsm_clr.drawio>) | [aesgcm_des_fsm_clr.json](<aesgcm_des_fsm_clr.json>) | [aesgcm_des_fsm_clr_layout_report.txt](<aesgcm_des_fsm_clr_layout_report.txt>)

## Global next-state overrides

- `G1`: `ANY STATE except ZERO -> ENUM_ST_DES_ZERO`; guard: `i_zeroize_req`
  Zeroize forces the clean-up state; it has priority over every other transition.

## Transition and global state control mapping

| Kind | Label / effect | Boolean expression |
|---|---|---|
| Transition | result taken | `i_batch_ready && !w_msg_last` |
| Transition | message end | `i_batch_ready && w_msg_last` |
| Transition | clean | `1'b1` |
| Global control | G1: ANY STATE except ZERO -> ENUM_ST_DES_ZERO | `i_zeroize_req` |
