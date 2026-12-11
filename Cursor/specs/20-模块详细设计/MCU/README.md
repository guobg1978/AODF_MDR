# MCU 详设册集总索引（MDR 流模式线）

定位：**MCU-DD-01 票**（MCU-DD 起草·**NA 自办**〔拍板㉗ 三栈 DD 执笔制·impl 只开码〕·DD 平行轨非波次门禁·出口门禁 **G4-MCU＝MCU-DD 冻结**·冻结不闭票沿 G4 惯例）的分册结构真源。分册制＝**参考旧仓布局·改型平移·模块主名沿旧 `MCU-缩写`（不用数字号）·旧号保留＋裁撤登记**（旧仓 `E:\Project\Laser\AODF\Cursor\specs\20-模块详细设计\MCU\` @1deaba9 只读锚）。裁/复/新面＝ARCH v0.10 §11/§13（G2 冻结）＋ICD-MBX v0.15/ICD-STOR v0.7（流程编排主真源）/ICD-HOST v0.7。批次序＝根级先行→BL/HAL→BRD→MBX→MON→ARR→HOST→UPG（逐卷随用户指令·每卷落树治理册 §6 登记一行）。

## 册集表（旧号保留·裁撤/更名登记）

| 目录 | 主名 | 处置 | 旧册锚（旧仓·文内版本） | 承载面（ARCH §11 口径＋MDR 增量） |
| --- | --- | --- | --- | --- |
| 根 | （总体册） | **改型平移**〔根级先行·本批 v0.1 落树〕 | BL 与 FW 软件架构与总体设计 **v1.3.18** | 双镜像/BL-APP 职责切分/A-01~A-07 交权/HAL 分层/身份 HW_REV/板级硬线交权＋**MDR 增量七项**（MCU_STAT_1 直驱/阵装载两腿/FUSE 采集/PART_CFG 回装/T_MERGE/E-5/UPG 容器解析） |
| `BL-引导加载/` | **MCU-BL** | **已落树·v0.1**〔底座对·本批 2026-12-11〕 | MCU-BL 引导加载 **v0.28**（1047 行·B-01～B-07 全关） | 引导决策/IAP 写盘/USB AHP 精简升包会话（A-03 RS485 腿裁）/FPGA-APP FORCE+SEL 写槽编排（A-01 方案甲）/Golden 门闩 B-05；**MAP_VER 改钉 0x0201/FWDGT 统一参数制/K1-PC13 锁** |
| `HAL-可移植封装/` | **MCU-HAL** | **已落树·v0.1**〔底座对·本批 2026-12-11〕 | MCU-HAL 可移植封装 **v0.20**（480 行·H-01～H-05 全关） | `aodf_hal_*.h` 稳定头/`port/gd32f30x`＋`port/stub`/BL 子集（clk/gpio/tick/wdt/flash/usb/spi/ADC/UniqueID·uart 腿裁）/SPI 7.5 MHz 上限 8 MHz（SPI2）；uart 保留＝APP 工厂调试串口腿（SYS-69） |
| `00-启动与板级服务/` | **MCU-BRD** | **已落树·v0.1**〔BRD 卷批·本批 2026-12-11〕 | MCU-BRD 板级与板级服务 **v1.22**（475 行·BRD-01～09 全关·〔初登记 v1.12 系旧数据·勘正〕） | APP bring-up/看门狗〔**FWDGT 同参制 2000 ms**·`P_T_WDT_APP` 500→2000 勘正〕/日志排水/**MCU_STAT_1 直驱〔§6.2 指针〕/PART_CFG 回装〔§6.2〕/`PA_PSU_RC` OC〔**PB1**·FT 纯开漏·上拉 6V_SYS〕/FUSE 状态汇采〔MBX 0x007F·`V24_SENSE`=PA5〕/LMK04832 配钟〔§6.2〕**/身份装载 §15（HW-DD 回填锚） |
| `01-DDS启动配置/` | **MCU-DCFG（已取消）** | **废止占位·登记照抄** | 2026-10-01 REV（DCFG 取消·SPI_BOOT 归 FPGA＝本仓 FPGA-DD 01 册 `fpga_dds_spi_boot` 同构） | 仅 README 废止说明·不得开篇/开码 |
| `02-补偿阵持久化与标定数据/` | **MCU-ARR**（**旧 MCU-LUT 改型更名**） | **已落树·v0.1**〔ARR 卷批·2026-12-12·**改型平移自文内 v0.9**〔初记 v0.7 系文首「讨论稿 v0.7」残留·勘正〕〕 | MCU-LUT LUT与标定转发 **v0.9**（修订链 0.1→0.9·LUT-01..06 全关） | 点列 LUT/图元转发＋硬顶族＋FAC/USR＋`LOAD_STATUS` 旁证**裁除**→**补偿阵持久化腿**（S-ARR 九步·STOR §6a 主真源：备份前置＋头最后写＋写后读回对账①＋重启 `ARR_VER`/`ARR_CRC` 对账②〔拍板⑳ 生效腿＝FPGA boot 自主〕）＋**S-CFG 回写腿**（`T_MERGE` 200 ms＋`cal_stale` 软闭环〔拍板㉔〕）＋**PART_CFG 回装腿归属定谳**（FPGA boot 自主·MCU＝回写＋观测·总体册消歧）＋阵缓冲 8 224 B 定长＋三会话互斥；真源＝ICD-STOR v0.7 §6 流程编排主真源 |
| `03-主机协议/` | **MCU-HOST** | **已落树·v0.1**〔HOST 卷批·2026-12-12·**改型平移自文内 v1.31**〔册集表初记 v1.10 系旧数据·勘正〕〕 | MCU-HOST 主机协议 v1.31（800 行·HOST-01..10 全关） | USB 复合三脸（CDC 文本＋共口 Modbus 页＋AHP Bulk·PID 0xA0E0）·首字节分路（0x01/ASCII/丢弃＋分路错计数）＋**CDC 词表**（GH 人格 **L0 八词＋L1 六词＋`read` 10~15/20~24**·MDR-24 词表封闭红线·**L2 永不入 CDC**）＋Modbus **FC03/FC16 自有页**（写域白名单＝区 D＋区 M·从站固定 1）＋AHP 命令族**承 24/裁 8/新 3**（`SET_MDR_SOFT/SET_MDR_CFG/CAL_ACK 0x0032`·拍板㉖ 定谳）＋传输窗 OBJ 重定义（1=阵文件 8224 B·2/3=固件暂存·流程主真源＝STOR §6a 禁自立变体）＋会话令牌**单通道化**（仅 AHP 申请·`TOKEN_OWNER` 0/1）＋维护会话承载面〔拍板㉔·SW-24 确认字＋GAP 5 s 自动上锁〕＋**软控会话仲裁**（MDR-25 后到接管·前会话失效告警）＋区 M/N 译写汇聚＋区 A/B/C 镜像汇编（`MAP_VER` **0x0201**·`0x0102` 掩码 0x21FF·bit15 cal_stale·`MUTE_SRC` MCU 汇编）＋环缓 ISR 只搬运（三脸分路缓冲·容量 HOST-T2 回填）；**RS485/双从站/`P_HOST_ADDR`/MOT 口源/机台几何/区 K/软停续打章/四项时间裁**〔拍板⑦·总账 18 条〕；`RF_FB_EN` 回写腿＝ARR S-CFG |
| `04-FPGA邮箱与命令/` | **MCU-MBX** | **已落树·v0.1**〔MBX 卷批·2026-12-11·**改型平移自文内 v0.18**〔册集表初记 v0.10 系旧数据·勘正〕〕 | MCU-MBX 邮箱与命令 **v0.18**（515 行·MBX-01..07 全关） | 邮箱 SPI（**7.5 MHz** 上限 8）＋**MDR 页 0x0100..0x013F** 通用读写（域校验/包络/超时窗/`PROT_EN` 真源＝ICD §6 不复制）＋**CTRL_CMD 收缩 1/3/4/7**（码 2 裁·**写后自清脉冲**·ICD v0.15）＋**§7 软停续打整章裁**＋**越界判 MDR 双段图界**＋连通探测三件（MAGIC/`MBX_VER=0x0100`/**PRODUCT_ID 0x4D44**）＋影子窗 MDR 六字＋`FUSE_SENSE` 0x007F 新增＋DF_REQ 交权原语（编排归 ARR/UPG）＋**RST_DONE 读法 INIT(5)→IDLE(0)**＋**调试联锁 MDR 定谳**（免维护五条件·TARGET1 裁）＋Golden 轻量邮箱分界（BL） |
| `05-监护与指示/` | **MCU-MON** | **已落树·v0.1**〔MON 卷批·2026-12-12·**改型平移自文内 v0.23**〔初记 v0.10 系旧数据·勘正〕〕 | MCU-MON 监护与指示 **v0.23**（428 行·MON-01..06 全关） | 分级日志环（`LOG_LEVEL` **0x0117** 迁址）＋**数字温度两路**（板温 0x0104＋**钟温 0x0105**·TMP102 ×2 as-built·拍板㉓）＋`V24_SENSE`（PA5＋MBX 0x007F 活态）＋**`PROT_EN[2:0]` 三保护投退**（MDR-05·O12·硬腿不受门控）＋`FAULT_LATCH` 消费（**0x21FF**·bit2/3 绑 0·bit8＝mmcm〔05-T5〕/bit13 LMK/bit14 黄驻波/**bit15 橙温度**·失步档裁）＋检波镜像**电压 mV**（0xFFFF 未使能）＋驻波阈（占位 4.00）/四色灯（打点态裁）/**心跳借道期挂起**/**E-5 运行期诊断**（上电发射否决） |
| `06-升级与IAP/` | **MCU-UPG** | **已落树·v0.1**〔UPG 卷批·2026-12-12·**改型平移自文内 v1.6**〔UPG-01~09 全关随承〕〕 | MCU-UPG 升级编排 **v1.6**（修订链 0.1→1.6） | S-UPG 编排（**ICD-STOR §6c 流程主真源·禁自立变体**）＋**受理态域 MDR 定谳**（借道窗 `MAINT(3)`/`DFLASH_BORROW(4)`＋软控模式态 `MDR_MODE_M=1`〔旧 PLAY 等价·断电退出唯一腿拍板㉔〕＋读态失败三面拒）＋**暂存窗借道编排新写**（USER_IMAGE 裁·UPG＝编排卷·MBX §5 会话原语）＋**容器解析归 MCU**〔总体册 MDR 增量·STOR §5 组装＋`product_id` 自 MBX 0x0006 镜像填装〕＋**image_type↔OBJ 映射表**（OBJ2→2/OBJ3→1 错位钉死）＋**三元防错刷域**（MCU_ID＋PRODUCT_ID＋map_ver 0x02xx·PC-21/MDR-70②·旧线包拒收）＋交权核心承旧（`UPRQ` 0x5152_5055＋UPGRADE_TARGET＋系统复位·BL 决策优先级 K1＞UPRQ＞APP 有效·禁软跳）＋FPGA-APP 泳道指针（BL §6 全真源·A-01 方案甲零复制）＋禁射频出口唯一化（`AodfMbxRequestMute`·`P_T_UPG_RF_OFF_MS=20`·不读 OSK/DSA 脚）＋结果折叠承旧（FW_RESULT 真源 BL·无 APP 等待·`UPG_REJ_*` 内部名折叠）＋**MDR-70③ 升级后阵自检新线**（旁证非门闩·MDR-63 兜底 FPGA 侧）＋PC 握手承旧（两步 BEGIN·`P_T_HOST_WAIT_*_MS`=5000·FORCE≠进 MCU-BL）＋编排互斥单通道化（三会话互斥＋三脸仲裁＋单事务）；开口＝旧线全关随承＋**UPG-T1**（暂存槽处置＝STOR D-2·W4）/T2（暂存观测读面·W4）/T3（阵自检参数·W6） |

## 方法资产（底座对批 2026-12-11 已落树·MCU/ 根）

| 资产 | 旧仓锚 | 处置 | 本仓件 |
| --- | --- | --- | --- |
| MCU 编码规范 **v0.5.2** | @1deaba9 | 逐字承接·豁免面注 MDR 无点列 | [2026-12-11_PLAN_MCU编码规范_v0.1.md](./2026-12-11_PLAN_MCU编码规范_v0.1.md) |
| MCU 编码偏离登记 v0.1 | @1deaba9 | 逐字承接（旧仓历史偏离行不迁移） | [2026-12-11_PLAN_MCU-编码偏离登记_v0.1.md](./2026-12-11_PLAN_MCU-编码偏离登记_v0.1.md) |
| MCU BL/FW 详设评审清单 **v0.15**〔初登记 v0.13 系旧数据·随本批勘正〕 | @1deaba9 | 逐字承接（开码前门禁勾选） | [2026-12-11_PLAN_MCU-BL与FW模块详设评审清单_v0.1.md](./2026-12-11_PLAN_MCU-BL与FW模块详设评审清单_v0.1.md) |
| MCU 固件代码评审清单 v0.1 | @1deaba9 | 逐字承接（合入/板级门禁·K2.7 全量核对） | [2026-12-11_PLAN_MCU-固件代码评审清单_v0.1.md](./2026-12-11_PLAN_MCU-固件代码评审清单_v0.1.md) |

## 三件套制（沿 FPGA-DD 例）

每卷＝**DD 正文＋设计 FMEA**（旧卷带设计 FMEA v0.1 随卷改型平移）＋**断言清单**（MCU 栈新立·编号制沿旧模块前缀制）三件 `.md`；联仿面＝宿主 pytest 栈（A-07 方案乙）＋假 FPGA 桩·与 W5 oracle TC 台账挂接（TC 真源制）。器件资料与工程原件**不迁**（旧仓只读锚）。

> **状态注（G4-MCU 冻结轮 2026-12-12 更新）**：九卷夹骨架已立（`00/01/02/03/04/05/06/BL/HAL` 各夹 `README.md` 在位）——`01-DDS启动配置/README.md`＝**废止说明定稿**（DCFG 取消登记照抄·唯一允许文件·勿再新增 `DD_MCU-DCFG-*`）；**八夹已替换为本仓版**（BL/HAL/00/04/05/02/03/06 三件套已落·断言清单 ABL/AHL/ABRD/AMBX/AMON/AARR/AHOST/**AUPG** 落 30-测试 树）。批次序＝根级✓→BL/HAL✓→BRD✓→MBX✓→MON✓→ARR✓→HOST✓→UPG✓（末卷·八卷全齐）。**三性检查已毕（2026-12-12·票 MCU-DD-01 轮 9）**＝纪要 [`reviews/30-MCU/2026-12-12_REV_NEW-ARCH-MCU-DD八卷三性检查与上游对表纪要_v0.1.md`](../../reviews/30-MCU/2026-12-12_REV_NEW-ARCH-MCU-DD八卷三性检查与上游对表纪要_v0.1.md)（三性通过·M-1/M-2/M-5 勘正落树·M-3＝05-T5 挂票保持）。**🔒 G4-MCU 冻结已达成（2026-12-12·用户指令「继续下一面」·先查后冻沿 FPGA-DD G4 先例）**＝门禁记录件 [`2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md`](./2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md)（八项检查全过·引用现版化 sweep＝九册约 54 处＋伴生件 17 处＋三组版本错引勘正 DD_FPGA-04 v0.9→v0.8/DD_FPGA-00 v0.17→v0.16/DD_FPGA-07 v0.5→v0.4·历史性声明行 append-only 保留）；**九册冻结版终态＝总体册 v0.5／BL 0.3／HAL 0.2／BRD 0.2／MBX 0.3／MON 0.3／ARR 0.2／HOST 0.2／UPG 0.2**（各册卷首 🔒G4 冻结块落册·此后修改＝变更票＋A4.16）；**冻结不闭票**＝票 MCU-DD-01 保持开——mcu-impl 届时开码票领受（沿 FPGA-IMPL-01 先例）·TEST 解 MCU 栈 BLOCKED 腿（W5-TEST-01）；开口面 MON-T1..T7/ARR-T1..T3/HOST-T1..T3/UPG-T1..T3＋E 族/O10 承接维持随票面推进（检查单 §4 台账）。待办保持：05-T5 变更票落 ICD-MBX 待用户批准（NA 面跟踪）。

## 开码消费方

**mcu-impl**（须知 [`2026-12-07_PLAN_MCU-实现Agent须知与文档索引_v0.1.md`](./2026-12-07_PLAN_MCU-实现Agent须知与文档索引_v0.1.md)·本仓已迁）——G4-MCU 冻结后届时开码票领受（沿 FPGA-IMPL-01 先例）；固件落树路径随开码票定谳。落册后 TEST 解 MCU 栈 BLOCKED 腿（W5-TEST-01 消费锚）。
