# MCU 详设册集总索引（MDR 流模式线）

定位：**MCU-DD-01 票**（MCU-DD 起草·**NA 自办**〔拍板㉗ 三栈 DD 执笔制·impl 只开码〕·DD 平行轨非波次门禁·出口门禁 **G4-MCU＝MCU-DD 冻结**·冻结不闭票沿 G4 惯例）的分册结构真源。分册制＝**参考旧仓布局·改型平移·模块主名沿旧 `MCU-缩写`（不用数字号）·旧号保留＋裁撤登记**（旧仓 `E:\Project\Laser\AODF\Cursor\specs\20-模块详细设计\MCU\` @1deaba9 只读锚）。裁/复/新面＝ARCH v0.9 §11/§13（G2 冻结）＋ICD-MBX v0.14/ICD-STOR v0.7（流程编排主真源）/ICD-HOST v0.7。批次序＝根级先行→BL/HAL→BRD→MBX→MON→ARR→HOST→UPG（逐卷随用户指令·每卷落树治理册 §6 登记一行）。

## 册集表（旧号保留·裁撤/更名登记）

| 目录 | 主名 | 处置 | 旧册锚（旧仓·文内版本） | 承载面（ARCH §11 口径＋MDR 增量） |
| --- | --- | --- | --- | --- |
| 根 | （总体册） | **改型平移**〔根级先行·本批 v0.1 落树〕 | BL 与 FW 软件架构与总体设计 **v1.3.18** | 双镜像/BL-APP 职责切分/A-01~A-07 交权/HAL 分层/身份 HW_REV/板级硬线交权＋**MDR 增量七项**（MCU_STAT_1 直驱/阵装载两腿/FUSE 采集/PART_CFG 回装/T_MERGE/E-5/UPG 容器解析） |
| `BL-引导加载/` | **MCU-BL** | **已落树·v0.1**〔底座对·本批 2026-12-11〕 | MCU-BL 引导加载 **v0.28**（1047 行·B-01～B-07 全关） | 引导决策/IAP 写盘/USB AHP 精简升包会话（A-03 RS485 腿裁）/FPGA-APP FORCE+SEL 写槽编排（A-01 方案甲）/Golden 门闩 B-05；**MAP_VER 改钉 0x0201/FWDGT 统一参数制/K1-PC13 锁** |
| `HAL-可移植封装/` | **MCU-HAL** | **已落树·v0.1**〔底座对·本批 2026-12-11〕 | MCU-HAL 可移植封装 **v0.20**（480 行·H-01～H-05 全关） | `aodf_hal_*.h` 稳定头/`port/gd32f30x`＋`port/stub`/BL 子集（clk/gpio/tick/wdt/flash/usb/spi/ADC/UniqueID·uart 腿裁）/SPI 7.5 MHz 上限 8 MHz（SPI2）；uart 保留＝APP 工厂调试串口腿（SYS-69） |
| `00-启动与板级服务/` | **MCU-BRD** | **已落树·v0.1**〔BRD 卷批·本批 2026-12-11〕 | MCU-BRD 板级与板级服务 **v1.22**（475 行·BRD-01～09 全关·〔初登记 v1.12 系旧数据·勘正〕） | APP bring-up/看门狗〔**FWDGT 同参制 2000 ms**·`P_T_WDT_APP` 500→2000 勘正〕/日志排水/**MCU_STAT_1 直驱〔§6.2 指针〕/PART_CFG 回装〔§6.2〕/`PA_PSU_RC` OC〔**PB1**·FT 纯开漏·上拉 6V_SYS〕/FUSE 状态汇采〔MBX 0x007F·`V24_SENSE`=PA5〕/LMK04832 配钟〔§6.2〕**/身份装载 §15（HW-DD 回填锚） |
| `01-DDS启动配置/` | **MCU-DCFG（已取消）** | **废止占位·登记照抄** | 2026-10-01 REV（DCFG 取消·SPI_BOOT 归 FPGA＝本仓 FPGA-DD 01 册 `fpga_dds_spi_boot` 同构） | 仅 README 废止说明·不得开篇/开码 |
| `02-补偿阵持久化与标定数据/` | **MCU-ARR**（**旧 MCU-LUT 改型更名**） | 待平移（改型） | MCU-LUT LUT与标定转发 v0.7 | 点列 LUT/图元转发**裁除**→**补偿阵持久化腿**（S-ARR 借道回写＋`T_MERGE` 合并防抖＋对账链〔写后读回＋重启 `ARR_VER` 对账〕）＋标定数据面；真源＝ICD-STOR v0.7 §6 流程编排主真源 |
| `03-主机协议/` | **MCU-HOST** | 待平移（改型＋GH 人格新写章） | MCU-HOST 主机协议 v1.10 | USB CDC 文本词表（GH 人格 **L0 八词＋L1 六词**·MDR-24 分层红线·**L2 永不入 CDC**）＋Modbus **FC03/FC16 自有页**（写域白名单）＋AHP Bulk 命令族＋会话令牌（`ENTER_MAINT`·GAP 5 s）＋`cal_stale`/`CAL_ACK 0x0032`；**RS485/双从站裁**〔拍板⑦〕；MAP_VER **0x0201**·VID 0x1209/PID 0xA0E0 |
| `04-FPGA邮箱与命令/` | **MCU-MBX** | **已落树·v0.1**〔MBX 卷批·2026-12-11·**改型平移自文内 v0.18**〔册集表初记 v0.10 系旧数据·勘正〕〕 | MCU-MBX 邮箱与命令 **v0.18**（515 行·MBX-01..07 全关） | 邮箱 SPI（**7.5 MHz** 上限 8）＋**MDR 页 0x0100..0x013F** 通用读写（域校验/包络/超时窗/`PROT_EN` 真源＝ICD §6 不复制）＋**CTRL_CMD 收缩 1/3/4/7**（码 2 裁·**写后自清脉冲**·ICD v0.15）＋**§7 软停续打整章裁**＋**越界判 MDR 双段图界**＋连通探测三件（MAGIC/`MBX_VER=0x0100`/**PRODUCT_ID 0x4D44**）＋影子窗 MDR 六字＋`FUSE_SENSE` 0x007F 新增＋DF_REQ 交权原语（编排归 ARR/UPG）＋**RST_DONE 读法 INIT(5)→IDLE(0)**＋**调试联锁 MDR 定谳**（免维护五条件·TARGET1 裁）＋Golden 轻量邮箱分界（BL） |
| `05-监护与指示/` | **MCU-MON** | 待平移 | MCU-MON 监护与指示 v0.10 | 三保护软面投退（`PROT_EN[2:0]`·硬腿不受门控）/`FAULT_LATCH` 消费（**0x21FF 掩码**·bit8＝mmcm〔05-T5〕/bit13 LMK/bit15 温度告警黄级）/数字温度两路（`read 15`＋`0x0105`）/`V24_SENSE` 窄窗/驻波阈（占位 4.00·SW-07）/四色灯/心跳 `HB_CNT`/**E-5 运行期诊断**（上电发射否决）/分级日志环 |
| `06-升级与IAP/` | **MCU-UPG** | 待平移 | MCU-UPG 升级编排 v1.6 | S-UPG 编排（ICD-STOR §6 主真源）/**UPG 暂存容器解析**（image_type/双 CRC/**map_ver 兼容域**·ICD-STOR §5）/关射频意图/请求进 BL/`image?` 版本预检 |

## 方法资产（底座对批 2026-12-11 已落树·MCU/ 根）

| 资产 | 旧仓锚 | 处置 | 本仓件 |
| --- | --- | --- | --- |
| MCU 编码规范 **v0.5.2** | @1deaba9 | 逐字承接·豁免面注 MDR 无点列 | [2026-12-11_PLAN_MCU编码规范_v0.1.md](./2026-12-11_PLAN_MCU编码规范_v0.1.md) |
| MCU 编码偏离登记 v0.1 | @1deaba9 | 逐字承接（旧仓历史偏离行不迁移） | [2026-12-11_PLAN_MCU-编码偏离登记_v0.1.md](./2026-12-11_PLAN_MCU-编码偏离登记_v0.1.md) |
| MCU BL/FW 详设评审清单 **v0.15**〔初登记 v0.13 系旧数据·随本批勘正〕 | @1deaba9 | 逐字承接（开码前门禁勾选） | [2026-12-11_PLAN_MCU-BL与FW模块详设评审清单_v0.1.md](./2026-12-11_PLAN_MCU-BL与FW模块详设评审清单_v0.1.md) |
| MCU 固件代码评审清单 v0.1 | @1deaba9 | 逐字承接（合入/板级门禁·K2.7 全量核对） | [2026-12-11_PLAN_MCU-固件代码评审清单_v0.1.md](./2026-12-11_PLAN_MCU-固件代码评审清单_v0.1.md) |

## 三件套制（沿 FPGA-DD 例）

每卷＝**DD 正文＋设计 FMEA**（旧卷带设计 FMEA v0.1 随卷改型平移）＋**断言清单**（MCU 栈新立·编号制沿旧模块前缀制）三件 `.md`；联仿面＝宿主 pytest 栈（A-07 方案乙）＋假 FPGA 桩·与 W5 oracle TC 台账挂接（TC 真源制）。器件资料与工程原件**不迁**（旧仓只读锚）。

> **状态注（MBX 卷批 2026-12-11 更新）**：九卷夹骨架已立（`00/01/02/03/04/05/06/BL/HAL` 各夹 `README.md` 在位）——`01-DDS启动配置/README.md`＝**废止说明定稿**（DCFG 取消登记照抄·唯一允许文件·勿再新增 `DD_MCU-DCFG-*`）；**BL/HAL/00/04 四夹已替换为本仓版**（v0.1 三件套已落·断言清单 ABL/AHL/ABRD/**AMBX** 落 30-测试 树）；其余四夹（02/03/05/06）README＝**占位骨架**（主名/批次序/旧册锚/改型面·随各卷平移批替换为本仓版＋DD＋三件套同批落树）。批次序进行态＝根级✓→BL/HAL✓→BRD✓→**MBX✓**→MON→ARR→HOST→UPG。

## 开码消费方

**mcu-impl**（须知 [`2026-12-07_PLAN_MCU-实现Agent须知与文档索引_v0.1.md`](./2026-12-07_PLAN_MCU-实现Agent须知与文档索引_v0.1.md)·本仓已迁）——G4-MCU 冻结后届时开码票领受（沿 FPGA-IMPL-01 先例）；固件落树路径随开码票定谳。落册后 TEST 解 MCU 栈 BLOCKED 腿（W5-TEST-01 消费锚）。
