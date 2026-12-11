# MCU-HAL · HAL-可移植封装

- **主名**：**MCU-HAL**（可移植封装·APP/BL 共享库）
- **状态**：**已落树·v0.1**（票 MCU-DD-01 底座对批·2026-12-11·NA 自办）
- **三件套**：[DD · 可移植封装 v0.1](./2026-12-11_DD_MCU-HAL-可移植封装_v0.1.md)（承旧仓文内 **v0.20**·H-01～H-05 全关·@1deaba9 只读锚）｜[设计 FMEA v0.1](./2026-12-11_DD_MCU-HAL-设计FMEA_v0.1.md)（THAL-01～10 薄表·逐字承接）｜断言清单 [AHL 族](../../../30-测试/2026-12-11_TEST_MCU-HAL-断言清单_v0.1.md)（5 条必做·30-测试 树）
- **改型总账**（DD 文首同款·六条）：RS485 主机口裁〔A-03〕·**uart 能力保留＝APP 工厂调试串口腿**（SYS-69）·BL 升包 uart 腿裁／BL/APP 子集矩阵 uart 行改读／HW-11＝旧仓锚·本仓 11 册随 hw-dd 平移批回填（回填前网名以 ICD-MBX v0.14 为准）／SPI 7.5 MHz 上限 8 MHz·**SPI2**（PB12..PB15·GD32F303 port 预分频 8·APB1 60 MHz）定谳承接／消费锚换引 SYS v0.31/总体册 v0.2／落树路径随注
- **冻结值速查**：`aodf_hal_*.h` 稳定头（不带器件名）／`port/gd32f30x`＋`port/stub` 双端同头／BL 子集＝clk/gpio/tick/wdt/flash/usb(AHP)/spi/ADC/UniqueID（无 uart）／APP 子集＝BL 面＋uart（调试串口）＋全量业务面
