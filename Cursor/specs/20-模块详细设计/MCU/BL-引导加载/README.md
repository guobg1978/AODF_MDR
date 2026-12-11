# MCU-BL · BL-引导加载

- **主名**：**MCU-BL**（Bootloader 镜像）
- **状态**：**已落树·v0.1**（票 MCU-DD-01 底座对批·2026-12-11·NA 自办）
- **三件套**：[DD · 引导加载 v0.1](./2026-12-11_DD_MCU-BL-引导加载_v0.1.md)（承旧仓文内 **v0.28**·B-01～B-07 全关·@1deaba9 只读锚）｜[设计 FMEA v0.1](./2026-12-11_DD_MCU-BL-设计FMEA_v0.1.md)（TBL-01～25·逐字承接）｜断言清单 [ABL 族](../../../30-测试/2026-12-11_TEST_MCU-BL-断言清单_v0.1.md)（9 条必做·30-测试 树）
- **改型总账**（DD 文首同款·九条）：RS485 精简升包腿裁〔A-03〕→升级通道＝**USB AHP 单通道**／`MAP_VER` 改钉 **`0x0201`**／FW_RESULT 真源换引 ICD-HOST **v0.7**／**FWDGT 统一参数制**（2000 ms·跳转前喂满＋APP 首行即喂）／**强制 BOOT 硬件锁死＝K1→PC13 `FORCE_MCU_BL` 低有效**·与 BOOT0（U30.60·R87 10K 下拉·仅出厂串口 ISP 救砖）分家·K2→NRST 非 BOOT／GD25Q64E 登记制承接／旧仓开码实据随注（text=14820 本仓重测）／TC 落树路径随注／消费锚换引 SYS v0.31/ICD-HOST v0.7/ICD-MBX v0.14
- **冻结值速查**：BL 32 KiB（0x0800_0000..7FFF）＋元数据页 2 KiB（0x0800_8000·META_MAGIC=BLM1）＋APP 94 KiB（0x0800_8800..FFFF·VTOR 同址）；`P_T_WDT_BL`=2000 ms／`P_T_CHUNK_GAP`=5000／`P_T_COMMIT_WAIT`=30000；SPI2 PB12..PB15 7.5 MHz；GD32F303RCT6 / 256 KiB Flash
