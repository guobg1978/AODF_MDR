# MCU-HAL · HAL-可移植封装（占位骨架·待平移）

- **主名**：**MCU-HAL**（可移植封装·APP/BL 共享库）
- **状态**：**待平移**（票 MCU-DD-01·批次序第 2 位·底座对之一·随用户指令落树）
- **旧册锚**：旧仓 `Cursor/specs/20-模块详细设计/MCU/HAL-可移植封装/2026-09-30_DD_MCU-HAL-可移植封装_v0.1.md`（**文内 v0.19**·@1deaba9 只读）
- **改型面**：`aodf_hal_*.h` 稳定头（不带器件名）／`port/gd32f30x`＋`port/stub`／BL 子集（clk/gpio/tick/wdt/flash/usb(AHP)/spi/ADC/UniqueID·**UART 升包腿裁**）／经 FPGA SPI 7.5 MHz 上限 8 MHz（`P_F_SPI_SCK`）
- **本 README 为占位骨架**——随该卷平移批替换为本仓版；三件套届时同批落树
