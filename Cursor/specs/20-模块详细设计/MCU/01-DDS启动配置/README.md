# MCU-DCFG · 01-DDS启动配置（**已取消**）

- **栈**：MCU
- **状态**：**已取消**（旧仓 2026-10-01 REV 结论·本仓 MCU-DD-01 结构批**废止登记照抄**·2026-12-11）——**不得**再开篇、不得开码、不得再列为一期 APP 领域服务
- **取消原因**：AD9910 上电/重配生命周期与 SPI_BOOT 冻结字已在 **FPGA** 侧（本仓 **FPGA-DD 01 册 `fpga_dds_spi_boot`**·与旧仓 FPGA-DDS `spi_cfg`/`cfg_fsm` 同构）；调试读写经 **MCU-MBX**；〔MDR 改型注〕USER_IMAGE 面**裁除**（无点列兼容义务）——补偿阵 boot 装载＝**FPGA 自主**（`fpga_arr_load`·拍板⑳）、持久化腿＝**MCU-ARR 借道回写**（ICD-STOR v0.7 §6 主真源）。独立 DCFG 夹无剩余主责，保留只会制造双真源风险
- **若日后需要「请 FPGA 重跑配置」**：在 **MCU-MBX / MCU-HOST** 开控制命令开口，**不**恢复本夹为活模块
- **纪要**（旧仓锚·只读）：`reviews/30-MCU/2026-10-01_REV_MCU-DCFG-取消独立模块.md` 与 `…边界对账…` @1deaba9
- **目录**：夹名保留仅作历史排序占位；本 README 为唯一允许文件意图（勿再新增 `DD_MCU-DCFG-*`）
