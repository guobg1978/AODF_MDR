# MCU-MBX · 04-FPGA邮箱与命令（占位骨架·待平移）

- **主名**：**MCU-MBX**
- **状态**：**待平移**（票 MCU-DD-01·批次序第 4 位·随用户指令落树）
- **旧册锚**：旧仓 `Cursor/specs/20-模块详细设计/MCU/04-FPGA邮箱与命令/2026-10-01_DD_MCU-MBX-邮箱与命令_v0.1.md`（**文内 v0.10**·@1deaba9 只读）＋同夹设计 FMEA v0.1
- **改型面**：三向传输底层 **100% 复用**（SPI **7.5 MHz** 上限 8 MHz·`MBX_VER=0x0100`）＋**MDR 页 0x0100..0x013F** 命令族＋**BOOT §4a**（INIT 观测/就绪位→`MCU_STAT_1`/GOLDEN_MAINT）＋**Golden 轻量邮箱禁混读**（0x0004 同址不同义）＋**借道 `DF_REQ` FSM**（不可达窗 ≤~0.5 s）＋`ARR_CRC`/`ARR_VER` 只读观测；字节真源＝ICD-MBX v0.14
- **本 README 为占位骨架**——随该卷平移批替换为本仓版；三件套届时同批落树
