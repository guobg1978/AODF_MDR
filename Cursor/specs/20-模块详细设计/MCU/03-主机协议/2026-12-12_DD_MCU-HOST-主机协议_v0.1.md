# DD · MCU-HOST 主机协议（USB 复合三脸＋CDC 词表＋Modbus 自有页＋AHP 面与会话令牌）

日期：2026-12-12 · **版本 0.2**（本仓独立链·0.2＝G4-MCU 冻结轮引用现版化 sweep〔总体册 v0.5·详检查单·2026-12-12〕·0.1＝本仓首版·改型平移自旧仓文内 v1.31＋GH 人格新写章） · 类型：`DD`  
栈：**MCU** · 模块：**MCU-HOST** · 目录：`03-主机协议/`  
状态：**改型平移**（自旧仓文内 **v1.31**·修订链 0.1→1.31·HOST-01..10 全关随承·THOST-01..24＋RF1..03 全承改写）·票 **MCU-DD-01 领票执行轮 7**（批次序第 7 位）  

> **🔒 G4-MCU 冻结块（2026-12-12·NA 在场制〔拍板㉗〕·用户指令「继续下一面」·先查后冻检查八项全过）**：本册至此**冻结＝版终态 0.2**——正文/CDC 词表/命令族/镜像汇编/时序标量不再修改；此后任何修改＝**变更票＋A4.16**；开口 HOST-T1..T3＋O5 承＋E-1/E-2 承（全系挂点级·W4 冻结轮/O10 专题）维持随票面推进·**冻结不闭票**（票 MCU-DD-01 保持开）。真源＝[G4-MCU 冻结检查单 v0.1](../2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md)。

上游：[总体册 **v0.5**](../2026-12-11_DD_MCU-BL与FW软件架构与总体设计_v0.1.md) §5（HOST 角色/日志阈值/区 C 镜像/身份 §5.8·G4 冻结版）· [MCU-HAL](../HAL-可移植封装/2026-12-11_DD_MCU-HAL-可移植封装_v0.1.md)（USBD FS·usbser/Bulk）· [MCU-BRD](../00-启动与板级服务/2026-12-11_DD_MCU-BRD-板级与板级服务_v0.1.md)（主循环 Poll·通道可用）· [MCU-MBX](../04-FPGA邮箱与命令/2026-12-11_DD_MCU-MBX-邮箱与命令_v0.1.md)（MDR 页译写/CTRL/调试透传）· [MCU-ARR](../02-补偿阵持久化与标定数据/2026-12-12_DD_MCU-ARR-补偿阵持久化与标定数据_v0.1.md)（S-ARR 字段门闩/S-CFG 回写腿）· [MCU-MON](../05-监护与指示/2026-12-12_DD_MCU-MON-监护与指示_v0.1.md)（区 C 镜像源/日志级别）· [MCU-BL](../BL-引导加载/2026-12-11_DD_MCU-BL-引导加载_v0.1.md)（仅对照：BL 态精简升包不在本镜像）  
协议真源：[**ICD-HOST v0.7**](../../../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-HOST-主机协议复合栈_v0.1.md)（**主机接口字节真源·G2 已冻结**——CDC 词表/Modbus 页/AHP 命令族/主机寄存器图 `MAP_VER=0x0201`/会话令牌；本册不另造第二套字节）·流程编排主真源＝[ICD-STOR v0.7 §6](../../../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-STOR-存储与数据文件_v0.1.md)  
系统需求：**SYS-61**（MDR 版·RS485 裁）· **SW-02/07/24** · **MDR-20/21/22/23/24/25/26** · MDR-51/54/55 · **MDR-62/63** · **MDR-70/71/72** · SYS-10 · PC-18/21/27/48  
设计 FMEA：[THOST-01..24＋RF1..03 改写版 v0.1](./2026-12-12_DD_MCU-HOST-设计FMEA_v0.1.md)（同批）·断言清单＝[AHOST](../../../30-测试/2026-12-12_TEST_MCU-HOST-断言清单_v0.1.md)（同批·30-测试 树）

---

## 0. 改型总账（18 条随身·逐条＝旧 HOST v1.31→本册 MDR 读法）

| # | 面 | 旧线读法（v1.31） | 本册 MDR 读法 | 真源 |
| --- | --- | --- | --- | --- |
| 1 | 通道拓扑 | USB AHP＋RS485 Modbus RTU 双物理栈·双通道写令牌（USB/RS485） | USB-B 单口**复合三脸**（CDC-ACM 文本＋CDC 共口 Modbus 页＋AHP vendor Bulk·IAD composite·PID `0xA0E0`）；**RS485 物理口全裁**〔拍板⑦〕·令牌**单通道化**（`TOKEN_OWNER` 0/1·仅 AHP 会话申请） | SYS-61·ICD-HOST §0/§1/§7 |
| 2 | CDC 文本词表 | —（旧线无 CDC） | **新写**：L0 GH 人格 **八词**（`soft on/off`·`soft?`·`freq`·`freq?`·`amp`·`amp?`·`latch`）＋L1 自有只读 **六词**（`ver?/sn?/stat?/mute?/array?/fault?`）＋`read n`（模拟量遥测专载 10~15/20~24·25~29 RSV 读 0）·`pha/pha?` 裁→「未知命令」·**词表封闭**（MDR-24 红线·L2 永不入 CDC） | ICD-HOST §2/§3·MDR-21/24 |
| 3 | CDC 分路 | — | **首字节分路**：`0x01`→Modbus 帧；ASCII ≥0x20→文本行；其它二进制→丢弃＋分路错计数（E-3 观测挂点 W4）；两域零重叠·Modbus 帧尾＝静默 ≥1 ms | ICD-HOST §2·MDR-20① |
| 4 | Modbus 页 | RS485 RTU 完整从站 FC03/04/06/10·双从站·`P_HOST_ADDR` 1..247 可配 | CDC 共口**自有页** FC03＋FC16（FC04 同址镜像可选）·**固定从站 1**（`P_HOST_ADDR` 裁）·**写域白名单＝区 D＋区 M**（区 E/F/I/N＝AHP 专属·其余写→异常 0x02） | ICD-HOST §4·拍板⑨ |
| 5 | 寄存器图换链 | `MAP_VER=0x0120`·九区 0x0000..0x0719 | **`0x0201` 换链**（(MAJOR<<8)\|MINOR·旧线工具读图即拒防误连）；区分制承袭＋字段重定义·区 J/K 裁·**新 区 M**（0x0280..0x0287 软控镜像）/**区 N**（0x0290..0x029C 配置镜像·AHP 专属写） | ICD-HOST §5·拍板㉒-d |
| 6 | AHP 命令族 | 34 命令 | **承 24**（语义零触碰 MDR-20③）＋**裁 8**（`SET_MOT_IF_TYPE/SYNC/TRIG_SRC`·`GET/SET_MACHINE_GEOM`·`GET/SET_RUN_TIMING`·`DBG_ONESHOT_TIMING`）＋**新 3**（`0x0030 SET_MDR_SOFT`/`0x0031 SET_MDR_CFG`/`0x0032 CAL_ACK`·拍板㉖ 定谳） | ICD-HOST §6 |
| 7 | 传输窗对象 | OBJ=USER_IMAGE（4 657 152 B 整镜像流式） | **OBJ 重定义**：1=`ARR_FILE`（8224 B 阵全文·S-ARR 步 4~6）·2/3=固件→**PART_UPG 暂存**（STOR §5）·**读向＝S-ARR 步 2 强制备份通道**（禁假读承旧）·`EXPECT_CRC` 双义（OBJ=1=`body_crc16` 低 16 位／OBJ=2/3=`image_crc32`） | ICD-HOST §5 区 F·STOR §6a |
| 8 | 会话流程主真源 | HOST §4.3 自钉会话骨架（`DF_REQ` 拉高/置低/复位 FPGA 等 Done 旁证编排） | **流程纪律以 STOR §6a 为准·禁止自立变体**——HOST 只持传输面（令牌/窗相位/链路写锁）；字段门闩＝**ARR 独占**；借道编排＝ARR/MBX；**生效腿＝FPGA boot 自主**〔拍板⑳〕（旧「先置低 `DF_REQ` 再复位 FPGA 等 Done」装载旁证腿裁） | ICD-HOST §9·STOR §6a·ARR 卷 |
| 9 | `CTRL_CMD` | 1..12 全族＋软停续打 5/6/7 同号转发整章（旧 §4.4·`PLAY_CTX` 镜像） | **收缩 1/3/4/7**（清故障/Mute/解除/允许恢复·余码拒 `CTRL_STATUS=3`）；**软停续打整章裁**（MOT 播出面·旧 §4.4 对应裁除）；写后自清脉冲 | ICD-HOST §5 区 D·MBX 卷 |
| 10 | 维护会话 | 令牌＋维护门闩（`MAINT_CMD` 1/2·双通道令牌） | 承＋**工程/维护许可承载面新立**〔拍板㉔撤 ENG〕＝`ENTER_MAINT` 前置 **SW-24 确认字**＋**GAP 5 s 超时自动上锁**＋掉线自动上锁；配置写（`SET_MDR_CFG`）/标定灌装（S-ARR）/升级（S-UPG）类门＝**本会话＋令牌** | ICD-HOST §7·SW-24 |
| 11 | 软控会话仲裁 | — | **新立**（MDR-25）：CDC 文本/Modbus/AHP 三脸会话软控态互斥·单一活动会话·**后到接管·前会话失效并告警**；VBUS 掉→句柄失效＋告警位；`MDR_CTRL_MODE` 不因掉线自动回 HW〔拍板②〕 | ICD-HOST §1/§7·MDR-25 |
| 12 | `RF_FB_EN` 回写腿 | HOST 编排回写 PART_CFG 偏移 32（直写闪存头＋重算 CRC） | 承语义（`0x0204` bit0 前向/bit1 后向·镜像 MBX `0x0078`）·**回写腿移交 ARR 卷 S-CFG**（`T_MERGE` 200 ms 合并防抖·读改擦写＋读回校验；防抖窗掉电＝该批未持久化如实申报）＋联动 `PROT_EN` bit0 驻波武装 | ICD-HOST §5 区 D/§9·STOR §4·ARR 卷 |
| 13 | 区 C 镜像汇编 | `STATUS0` 位源表＋`FAULT_LATCH` 合并（0x21FF＋MON 软位 9..12＋告警 14/15）＋四项时间直通 0x0630..37 | 承合并式＋**位重定义**（bit11 单通道令牌·bit12 调试态·**bit15=cal_stale**〔拍板㉔〕）；**`FAULT_LATCH` bit15＝橙温度告警**（板温或钟温任一·E-4 收口）；新镜像字＝`MDR_STAT` 0x0110/`ARR_VER_M` 0x0111/`ARR_CRC_M` 0x0112/CNT 四字 0x0113..16/**`MUTE_SRC` 0x011B MCU 汇编**；四项时间/`IMAGE_CRC_*`/`LIVE_BMIDX` 裁 | ICD-HOST §5 区 C·MON 卷 |
| 14 | 身份映射 | §3.1 六字段映射（`HW_REV`/`MCU_ID`/Golden/`EXT_SRAM_SIZE_KiB`@0x001C/毫伏诊断禁） | 承袭（`HW_REV` 双串·`MCU_ID` 真源·`SERIAL_ASCII`·Golden `LM_VER` 缓存）·**`EXT_SRAM_SIZE_KiB`/`CRYSTAL_UUID` 裁**（0x001C..0x001F RSV·点列工作集面）·`FEATURE_FLAGS` 重定义（bit2 CDC 脸在位/bit3 AHP 会话曾建立）·V20 `HW_REV_SENSE` 诊断 2 路保留 | ICD-HOST §5 区 A·总体册 §5.8 |
| 15 | 日志阈值 | `LOG_LEVEL=0x010D`＋`SET_LOG_LEVEL=0x0021`·写须令牌 | **迁址 `0x0117`**（换链重排）·语义全承（0..3·写须令牌·交 MON `AodfLogSetLevel`）·在 Modbus 写域白名单内 | ICD-HOST §5 区 C/§4·MON 卷 |
| 16 | 调试窗 | 区 I 0x0600..0x062F 透传＋四项时间 0x0630..37 直通＋TARGET 1=SRAM | 透传**承袭**（语义零触碰）·`HDBG_TARGET` 1=SRAM 裁（`fpga_srw` 裁·余 2=BRAM/3=AD9910/4=DSA）·0x0630..37 裁→RSV·`DBG_ONESHOT_TIMING` 裁；调试联锁＝**MBX 卷免维护五条件定谳**（HOST 只透传） | ICD-HOST §5 区 I·MBX 卷 |
| 17 | 环缓/ISR | USB/RS485 收环 512×2＋发送 256×2＝1536 B 静态·ISR 只搬运·单生产单消费 | 纪律**全承**（ISR 只拷贝入环/前台解帧/静态 `.bss` 禁堆/APP-BL 分镜像）；结构改 **CDC/Modbus 共口分路缓冲**（收环→首字节分路→三会话缓冲）·RS485 环裁·**容量重估开口 HOST-T2**（B4.1 回填） | 旧 §6.1·ICD-HOST §2 |
| 18 | 裁撤清单 | — | RS485 物理口/双从站/`P_HOST_ADDR`/`MOT_IF_TYPE`/`SYNC_SRC`/`TRIG_SRC`/机台几何（旧 §4.8 区 J）/运行时序（旧 §4.9 区 K）/`IMAGE_CRC_*`/`LIVE_BMIDX`/软停续打章/`PLAY_CTX`/四项时间路径（旧 §4.5）/`PAT_*`——MOT/点列/播出面**无兼容义务** | SYS §1.2·拍板⑦ |

---

## 1. 定位与范围

回答：USB 复合口三脸（CDC 文本/CDC Modbus 页/AHP Bulk）字节流到达后，**谁**分路解帧、**如何**按层（L0∪1∪2）与命令族分流并交付下游；会话/令牌/维护许可如何在 HOST 检查点收口后交 ARR/UPG/MBX；三脸写面如何互斥并让上位机看见忙。

**在**本册钉：首字节分路与词表封闭检查（MDR-24 红线执行面）；L0/L1 译写 `MDR_CTRL_MODE`/`SOFT_FTW`/`SOFT_ACW`/`SOFT_LATCH_CMD`（区 M 汇聚层）；Modbus FC03/16 引擎与写域白名单；AHP 命令族分流与拒绝码折叠；传输窗会话相位（OBJ=1/2/3）与链路写锁；令牌/维护会话检查点矩阵；区 A/B/C 镜像汇编；环缓与 ISR 只搬运。

**不**在本册钉：字节级命令/寄存器布局终表（真源 ICD-HOST §5/§6·本册不抄全图）；阵文件字段门闩与 `DF_REQ` 借道编排（→ ARR 卷/MBX 卷·ICD-STOR §6a）；S-UPG 暂存容器搬运与生效编排（→ UPG 卷·ICD-STOR §6c）；`DF_REQ` 脚级时序（→ MBX 卷）；监护阈值判决与日志正文（→ MON 卷）；USBD 描述符字节与枚举行为（→ HAL/ICD-HOST §1·VID `0x1209`/PID `0xA0E0` 已冻）。

## 2. 与架构 / ICD 的承接

| 来源 | 本册承接 |
| --- | --- |
| 总体册 §5（角色表/日志/镜像/身份） | HOST＝通信适配层（CDC 词表＋Modbus 页＋AHP·三脸写互斥）；日志只改/读**阈值**（`LOG_LEVEL` 迁 0x0117）；区 C 由 MON 产出 HOST 只映射；身份经 §5.8 装载链映射发布 |
| **A-02** | USB 现场路径＝ICD-HOST 命令族＋AHP Bulk；**不**实现 USB DFU 设备类 |
| **A-03**（MDR 版） | RS485 全腿裁〔拍板⑦〕——BL 升级通道＝USB AHP 精简升包单通道；本册 APP 全图与 BL 精简子集**分镜像不混表**（THOST-08 承） |
| SYS-61（MDR 版） | USB Type-B 单口 CDC＋AHP composite 共存〔拍板①〕；枚举行为＝MDR-25 验收 |
| MDR-20/21/23/24 | 三栈构建期选择；CDC 词表契约化（L0∪1 封闭）；统一命令面内核共享语义；**H1 机台脸永不暴露工程/标定/升级命令**（红线执行面在本册 §4.1） |
| MDR-25 | composite 单设备双接口分脸；软控会话仲裁（后到接管·前会话失效告警）；usbser 免 INF＋WCID/INF 双轨 |
| MDR-70/71/72 | 升级入口仅 H2/H3/H5；工程模式仅经 H2/H3/H5；维护读面载体（AHP＋CLI＋headless API） |
| ICD-HOST §7/§9 | 维护会话＝工程/维护许可承载面〔拍板㉔〕；§9 S-ARR/S-UPG/S-CFG 消费对表——本册钉传输面·流程纪律以 STOR §6 为准（**禁止自立变体**） |

## 3. 角色交权与身份映射

| 角色 | 做什么 | **不**做什么 |
| --- | --- | --- |
| **MCU-HOST**（本册） | 三脸分路解帧；L0/L1 译写与词表封闭检查；Modbus 引擎与写域白名单；AHP 分流与拒绝码折叠；令牌/维护检查点；传输窗相位与链路写锁；区 A/B/C 镜像汇编；日志阈值交 MON | 不做字段门闩机（第二套禁·ARR 独占）；不擦写 PFlash/DFlash；不跑 S-UPG 搬运编排；不判监护阈值；不直打 AD9910/SRAM 总线 |
| **MCU-UPG**（卷） | S-UPG 编排：暂存容器解析/版本矩阵预检/关射频意图/请求进 BL | 不解 USB 帧 |
| **MCU-ARR**（卷） | OBJ=1 字段门闩/双 CRC16/`arr_ver` 单调；S-ARR 借道编排；S-CFG 回写腿（`T_MERGE`） | 不解帧；不仲裁会话（消费 HOST 链路写锁） |
| **MCU-MBX**（卷） | MDR 页寄存器（域校验/包络真源）；CTRL 脚级与自清脉冲；调试透传；`DF_REQ` 原语 | 不解析主机帧；不定主机可见码 |
| **MCU-MON**（卷） | 监护采集/阈值判决/`FAULT_LATCH` 软位/`MUTE_SRC` 联动/E-5 诊断；日志级别策略 | 不解帧；不动主机区（HOST 映射其产出） |
| **MCU-BRD**（卷） | 主循环 Poll 调度；踢狗；调试串口排水 | 不解析协议 |

身份字段映射（承旧 §3.1·MDR 面）：`HW_REV`＝BRD 双串译码组装（失败整字 `0xFFFF`·禁止半合法拆解）；`MCU_ID`＝HAL Unique ID（16 B·绑定真源·全 0＝无效）；`SERIAL_ASCII` 可全 0（禁止冒充绑定键）；Golden `MAJOR/MINOR`＝曾进 Golden 维护读轻量邮箱 `LM_VER` 拆包缓存（未读过=0·禁止伪造）；`EXT_SRAM_SIZE_KiB`/`CRYSTAL_UUID` **裁**（0x001C..0x001F RSV 读 0）；各串毫伏诊断**不存在·禁止再映射**（THOST-23 承）。身份在 BRD bring-up 完成前不得对主机声称就绪。

## 4. 三脸解帧与命令面

### 4.0 首字节分路与分流（MDR-20① 执行面）

| 脸 | 识别 | 去向 |
| --- | --- | --- |
| CDC 口首字节 `0x01` | Modbus 帧（静默 ≥1 ms 判帧尾）→ FC03/16 引擎 | §4.2 |
| CDC 口 ASCII ≥0x20 | 文本行（`\r`/`\n`/`\r\n` 三态结尾·词间空格 0..N 容忍）→ 词表解析 | §4.1 |
| CDC 口其它二进制 | **丢弃＋分路错计数**（观测位挂点＝E-3·HOST-T1） | — |
| AHP Bulk 接口 | AHP 帧（Magic `0xADF1`·语义零触碰 MDR-20③）→ 命令族分流 | §4.3 |

传输窗 `XFER_PHASE≠0` 又用另一 `OBJ_TYPE` 开新会话 → 忙拒（承旧 §4.0.1·THOST-01）。

### 4.1 CDC 文本词表（L0∪1·词表封闭红线）

**L0 GH 人格八词**（静态面·细部字面＝O5 占位·MDR-45 二访回填）：

| 词 | 译写（本册执行面） | 响应（ICD-HOST §3a 静态面） |
| --- | --- | --- |
| `soft on` | `MDR_CTRL_MODE` 0→1（HW→SW 放行·三态硬互斥 MDR-03 验门） | 「Enabled Software Control」 |
| `soft off` | 退出申请（1→0 **仅断电生效**·GH 语义复刻·回显后实际保持 SW） | 「DisEnabled Software Control」（GH 原文拼写忠实复刻） |
| `soft?` | 软控态查询 | 态字符串 |
| `freq <ch>,<MHz>` | 写 `SOFT_FTW_X/Y`（Shadow·`latch` 后生效·量化吸附回显） | 吸附后频率回显 |
| `freq?` | X/Y Shadow＋Output **4 数** | 4 数（`,` 隔开） |
| `amp <ch>,<%>` | 写 `SOFT_ACW_X/Y`（max 99.99·ACW14 换算） | 回显 |
| `amp?` | X/Y 输出 **2 数** | 2 数 |
| `latch <ch>` | 写 `SOFT_LATCH_CMD`（ch=1/2/3=双通道·计 MDR-52 成功编程） | 回显 |

**L1 自有只读六词**（字段集钉死·响应字面**维持转正**〔拍板㉕〕·O5 兜底门保留）：`ver?`（MCU/FPGA/MAP 同源区 A）·`sn?`（`SERIAL_ASCII` 空→`MCU_ID` 24 hex）·`stat?`（`MDR_STAT`＋`FAULT_CODE`）·`mute?`（`MUTE_SRC` 位图）·`array?`（`ARR_VER`/`ARR_CRC`＋待生效位〔MCU 比较法〕＋标定位）·`fault?`（`FAULT_LATCH` 明细）。

**`read <n>`**＝模拟量遥测专载：10~13 安全占位 0（板外 A3 无 PA 温度）·14 板温·15 钟温（×0.01 ℃）·20 `V24`·21~24 检波四路 ×0.001 V（未使能=无效字·`RF_FB_EN` 联动）·25~29 RSV 读 0〔拍板㉓〕。

**红线（MDR-24）**：CDC 文本面 ⊆ L0∪1∪`read` **封闭集合**——除上述词外一律「未知命令」；**L2（维护/令牌/传输窗/调试/区 N 配置写）永不入 CDC 文本面**，经 CDC 文本执行＝「未知命令」，经 CDC Modbus 页写白名单外＝异常 0x02。验收＝词表集合比对（AHOST-01）。

### 4.2 自有 Modbus 页（CDC 共口）

| 项 | 冻结（ICD-HOST §4） |
| --- | --- |
| 功能码 | FC03 读保持＋FC16 写多（FC04 同址镜像可选·W4 按需）；其余→异常 0x01 |
| 从站 | 固定 1（单从站点对口） |
| 写域白名单 | **区 D**（`CTRL_CMD`/`CTRL_ARG0`/`RF_FB_EN`/`LOG_LEVEL`）＋**区 M**（软控镜像）——其余区写→异常 0x02；**区 E/F/I/N＝AHP 专属** |
| 字序 | 寄存器 u16 大端；u32 低地址高 16 位；CRC16 低字节在前 |
| 未列地址 | 读 0；写→异常 0x02（承旧 THOST-09） |
| 异常码 | 0x01/0x02/0x03/0x04/0x06（映射 AHP 码族承旧 §05·忙→06·值非法→03·内部失败→04） |

### 4.3 AHP 命令族分流（承 24/裁 8/新 3·ICD-HOST §6）

- **承 24**：`PING`/身份族/`GET_STATUS`（含 `E_STALE` 暂败语义承旧 §4.2.4 读暂败填 0 整帧照答）/`SET_LOG_LEVEL`/`SET_CTRL`/`SET_RF_FB_EN`/`HOST_RELOAD`/`ENTER/EXIT_MAINT`/`IMAGE_BEGIN/DATA/COMMIT`＋`IMAGE_READ_*`/`IMAGE_ABORT`/`FW_BEGIN/DATA/COMMIT/ABORT`/`FW_FORCE_BOOT`/`FW_QUERY`/`LOG_READ`（载荷细目＝O10 开口）/`DBG_*`。
- **新 3**：`SET_MDR_SOFT`（区 M 整块 16 B 原子写）·`SET_MDR_CFG`（区 N 块·**须维护会话＋令牌**）·`CAL_ACK`（清 `cal_stale`·须维护会话＋令牌）〔拍板㉖ 定谳〕。
- **拒绝码折叠（承旧 §4.1/§7.4）**：UPG/ARR 返回**原样**映 ICD 已登记码·**禁止另造细码**；AHP `E_PARAM` 线码＝`0x0004`（`FW_RESULT` 参数类细码 6 仅入结果寄存器·映 AHP 发 `0x0004`）；门闩失败＝`FW_NEED_MAINT(2)`/`E_STATE`·争用＝`E_BUSY`·参数错禁充门闩错（THOST-15）。
- `HOST_RELOAD`（0x030A 写 1）＝有序软复位＋FPGA 再装载·脉冲·复位后会话必断（承）。

### 4.4 阵文件传输会话（OBJ=1·S-ARR 传输面）

| 步 | HOST 做什么 | 交出 | 禁止 |
| --- | --- | --- | --- |
| 前置 | 令牌＋维护会话检查（§5）；`SLOT` 必 0 | — | 无令牌/未维护开窗；`SLOT≠0` |
| BEGIN | 占链路写锁；收 `ARR_VER_NEW`（0x040D·≥板载+1）与 `ARR_FLAGS_NEW`（0x040E）**递交 ARR 作会话参数** | `AodfArrOnFile*`（符号可调） | HOST 内做字段门闩（第二套禁·TARR-11）；未过 ARR 忙门闩即灌窗 |
| DATA | 维护传输窗相位与 256 B 数据窗；本窗载荷交 ARR | 计数/双 CRC16/流式写＝ARR | HOST 直打 DFlash SPI |
| 读向 | `IMAGE_READ_*`/`XFER_CMD` 5/6/7＝**S-ARR 步 2 强制备份通道**（`EXPECT_CRC` 须 0·禁假读承旧） | ARR 借道读回 | 与写会话并行 |
| COMMIT | 折叠 ARR 读回对账①结果：成功＝清窗；失败＝**细因码**（`E_ARR_CRC/E_ARR_LEN/E_ARR_VER/E_ARR_FIELD` 族映 ICD-HOST 细因表·**禁止一律折 CRC**）·`GAP` 收尾折 `E_FAIL` | ARR 不对账不算成功 | 失败报成功；失败仍退出维护；借道未归还清窗 |
| 间隙 | `P_T_ARR_XFER_GAP_MS`（承 5000 ms 语义·参数挂 ARR-T1）超时→Abort 终态 | 收片中走 Abort | 假成功半包 |

**生效腿注**：MDR 无「复位 FPGA 等 Done」装载腿（拍板⑳·FPGA boot 自主）——COMMIT 成功＝持久化腿收口；**下载成功的定义含步 8 重启对账②**（工具经 `GET_STATUS`/`array?` 消费·ARR/STOR §6a 面）·HOST 不代宣称「已生效」。

### 4.5 固件升级族路由（OBJ=2/3·S-UPG 分工）

承旧 §4.1 路由骨架全量：`FW_BEGIN`→UPG 预检/编排；`FW_DATA/COMMIT`＝暂存容器定稿（体→头最后写·`image_crc32` 读回校验·容器头字段源＝0x040D..0F＋`product_id` 自 MBX 0x0006 镜像）；`FW_ABORT/QUERY` 承旧语义；结果**原通道**回·折叠禁改写。**搬运/生效＝S-UPG（UPG 卷）非本窗职责**——APP 内**禁止** PFlash 编程原语（THOST-02）；镜像忙→UPG 回 `FW_BUSY`（§5.5 承旧链）；交权后设备复位进 BL·HOST 容忍链路中断·BL 内须主机再次 `FW_BEGIN`。

### 4.6 区 M/区 N 译写（软控/配置汇聚层）

| 面 | 冻结 |
| --- | --- |
| 区 M（0x0280..0x0287） | `MDR_MODE_M` 两态（0→1 经 `soft on`/本写·**1→0 仅断电·写 0 拒绝回错**〔拍板㉔〕）；`SOFT_FTW/ACW` 两态均可（HW 态双控共存·后写覆盖）；`SOFT_LATCH_M` 写 1＝软锁存拍（自复位）；**三入口汇同一译写层**（L0 文本/FC16/`SET_MDR_SOFT`） |
| 区 N（0x0290..0x029C） | **AHP 专属写**（`SET_MDR_CFG`·须维护会话＋令牌）；`MDR_BASE_FTW/FREQ_MIN/MAX/PWR_MAX/BLANK_TMO/PROT_EN`（bit2=电压类〔欠压＋过压〕）译写 MBX＋成功回写 PART_CFG-MDR＝**ARR S-CFG 回写腿**（`T_MERGE` 合并防抖·非本册直写闪存）；域校验＝MBX 侧（域外拒绝保持前值回错·MDR-51 越界拒写） |
| `CAL_ACK`（0x0032） | 清 `cal_stale`：PART_CFG flags bit0 写 0（经 ARR 回写腿）＋`STATUS0` bit15 镜像归 0——MDR-55⑥ 机内确认点 |

### 4.7 控制面（`CTRL_CMD` 收缩）

`CTRL_CMD`（0x0200）＝**1 清故障/3 Mute/4 解除/7 允许恢复**（ARG0 命令 7：1=断言/0=撤销）；余码拒（`CTRL_STATUS=3`·细码 `AHP_LAST_ERR`）；Mute 解除＝SW-24 确认字门在 HOST 面（MBX 不重复）；写后自清脉冲（MBX v0.15）；`CTRL_STATUS` 轮询＋超时毫秒真源 MBX。**旧 2 选组/5 软停/6 续打/9 软触发/10 中心频驻留＝裁**（软停续打整章裁·总账 #9）。

### 4.8 `RF_FB_EN` 与检波门控

`0x0204` bit0 前向/bit1 后向（bit2..15 须 0 否则参数错）·默认 `0x0003`；写门闩＝须令牌；写成功＝①更新运行值②写 MBX `0x0078`③**回写 PART_CFG-MDR 经 ARR S-CFG 腿**（`T_MERGE`·非本册直写）④联动 `PROT_EN` bit0 驻波武装。检波四路镜像（0x0106/07/0118/119 mV）＝MON 换算 HOST 只门控映射·关侧 `0xFFFF`（THOST-RF3 承）；**与调试分家**承旧（不经区 I）。

### 4.9 区 A/B/C 镜像汇编（承旧 §4.2.4·MDR 版）

- **区 A**：`MAP_VER=0x0201`/`DEVICE_MAGIC`/`PROTO_VER`/固件版本拆字/`HW_REV`/`SERIAL_ASCII`/`FEATURE_FLAGS`（重定义 bit0 USBD/bit1 DF_REQ/bit2 CDC 脸在位/bit3 AHP 会话曾建立）/Golden 缓存·0x0010..18 与 0x001C..1F RSV 读 0。
- **区 B**：`MCU_ID` 8 字＋`BIND_FLAGS`（重定义 bit0 MCU_ID 有效/bit1 calibrated/bit2 Null 限功率中/bit3 阵待生效/bit4 CFG 校验败回默认中）＋`ARR_CRC` 0x0029/`ARR_VER` 0x002B（MBX 0x011C/0x011D 同值单一真源）。
- **区 C**：`STATUS0`（对齐 MBX＋主机会话位·bit15=cal_stale〔拍板㉔〕）；`FPGA_STATE`（MDR 枚举·旧码 1/2/10/11 裁·读到未定义按 FAULT）；`FAULT_LATCH` 合并式＝邮箱硬位掩码 **0x21FF**（bit14 折 bit4）＋MON 软位 bit9..12＋bit14 黄驻波＋**bit15 橙温度**（板温或钟温任一·不进 `FAULT_CODE` 不关射频）；`FAULT_CODE`（码 9 失步裁·10..15 MON/LMK/Y 熔断承 SYS-25 链）；`TEMP_BRD/CLK_x10C`（0x0104/0x0105 两路〔拍板㉓〕）；检波四路；`TOKEN_OWNER`（0/1 单通道）；`V24_mV`；`AHP_LAST_ERR`；`MDR_STAT`/`ARR_VER_M`/`ARR_CRC_M`/CNT 四字镜像；`LOG_LEVEL` 0x0117；`INTERLOCK_SENSE`；`MUTE_SRC`（MCU 汇编·E-2 联动 W4）。**读暂败可观测承旧**：任一字读暂败→整帧照答·暂败字填 0·AHP Status=`E_STALE(0x0010)`·禁止 OK 掩盖。

### 4.10 日志阈值链（承 SYS-69 旧 §4.2.2）

`LOG_LEVEL`＝**0x0117**（迁址）·上电默认 2·取值 0..3 其它参数错；AHP `SET_LOG_LEVEL` 承；写须令牌（不强制维护）·Modbus 白名单内可写；写成功→`AodfLogSetLevel`（MON）·读→`AodfLogGetLevel`；禁止经本寄存器读写日志正文或另造第二套级别机。

### 4.11 调试窗透传（区 I·承＋域收缩）

0x0600..0x062F 承旧透传（`HDBG_*`→MBX `DBG_*`·语义零触碰）；`HDBG_TARGET`＝2 BRAM/3 AD9910/4 DSA（**1=SRAM 裁**）；0x0630..0x0637 四项时间**裁→RSV**；`DBG_ONESHOT_TIMING` 裁；调试联锁/免维护五条件/调试态域＝**MBX 卷定谳**（HOST 只透传·错误映 `E_DBG`）；调试特权掉电回默认（SYS-27/MDR-71 面）。

## 5. 会话·令牌·互斥（承旧 §5/§7·MDR 单通道化）

### 5.1 三会话面与链路写锁

| 会话面 | 占链路写锁 | 门 |
| --- | --- | --- |
| 阵文件传输窗（OBJ=1 写向/读向） | **是** | 令牌＋维护会话 |
| 固件暂存窗（OBJ=2/3） | **是** | 令牌＋维护会话（S-UPG 面） |
| 需改设备的业务写/维护写/区 N 配置写 | **是** | 令牌（区 N 另须维护会话） |
| 调试 `DBG_WRITE` | **是** | MBX 卷五条件（透传） |
| L0/L1 文本·FC03 读·身份/状态只读·`DBG_READ/POLL` | **否** | —（承旧只读降级 §5.4） |

链路写锁＝HOST 独占单消费（ARR/UPG 消费·不另造锁）；取得/争用/释放承旧 §5.3（争用立即 `E_BUSY` 禁静默丢弃·THOST-06）；通道不可用（BRD 标志）不开写会话。

### 5.2 写令牌（单通道化）

`TOKEN_OWNER`＝0 无/1 AHP；申请＝区 E `TOKEN_REQ` 1（仅 AHP 会话）·释放＝2；**持令牌掉线（VBUS 丢失）→自动释放＋收片中 Abort**（承旧 §7.1 掉线终态 MDR 化）；两通道同时持令牌风险随 RS485 裁**结构性消除**（THOST-16 留空号）。

### 5.3 维护会话（工程/维护许可承载面·拍板㉔）

进入＝已持令牌后 `ENTER_MAINT`（**前置 SW-24 确认字**·H2/H3 交互确认/H5 脚本化确认字）；`MAINT_STATE` 位义承旧；**GAP 5 s 超时/掉线→自动上锁**（重开须再过确认字）；配置写（`SET_MDR_CFG`）/标定灌装（S-ARR）/升级（S-UPG）门＝本会话＋令牌；会话内可查询（MBX `STATUS0` bit9/区 C 0x0100 bit9）；织物侧仲裁＝FPGA MAINT(3)/DFLASH_BORROW(4)（MBX 卷·零改动）。

### 5.4 软控会话仲裁（MDR-25·新立）

CDC 文本/CDC Modbus/AHP 三脸会话在**软控态**互斥：单一活动会话持有控制权·**后到接管·前会话失效并告警**；VBUS 掉→软控会话句柄失效＋告警位；`MDR_CTRL_MODE` 不因掉线自动回 HW〔拍板②·Software→Hardware 须重新上电〕（THOST-27）。

### 5.5 检查顺序（每帧高风险写·承旧 §7.3）

①按 §4.0 识别→②**本册门闩**（令牌/维护·下表）→③链路写锁与镜像忙→④下游（UPG/ARR/MBX）。加工态禁升（播出/借道中）由 MBX 侧域校验与 ARR 忙门闩拒·本册不替代。

| 动作 | 须令牌 | 须维护会话 | 失败可见 |
| --- | --- | --- | --- |
| 申请/释放令牌 | 申请无主即可·释放须所有者 | 否 | 争用 `E_BUSY` |
| `ENTER/EXIT_MAINT` | **是** | 退出须已在维护 | 无令牌 `E_STATE` |
| 传输窗 OBJ=1/2/3（BEGIN/DATA/COMMIT/读向） | **是** | **是** | `FW_NEED_MAINT`/`E_STATE` |
| `SET_MDR_CFG`/`CAL_ACK` | **是** | **是** | `E_STATE` |
| `FW_FORCE_BOOT`/`PATH_SEL` | **是** | **是** | `E_STATE`（只操镜像·不是进 BL 承旧 THOST-22） |
| `DBG_ENABLE/DBG_WRITE` | MBX 卷五条件 | 免维护面定谳（MBX） | `E_STATE`/`E_DBG` |
| 业务 `CTRL_CMD`（1/3/4/7）·`RF_FB_EN`·`LOG_LEVEL` | **是** | 否 | `E_STATE` |
| L0/L1 文本·FC03·只读身份/状态 | 否 | 否 | — |

## 6. 环缓与 ISR 只搬运（承旧 §6.1 纪律·结构改型）

纪律**全承**：ISR 只拷贝入环＋置标志（禁解帧/分流/取锁/调下游/碰 Flash·THOST-17）；单生产者（ISR）单消费者（Poll）分环禁第二消费者（THOST-18）；静态 `.bss` 禁堆禁默默吃栈；APP 与 BL 分镜像不共用环对象（THOST-19）；单次 Poll 遵 BRD `P_T_BRD_MOD_MAX_MS`；不自封唯一踢狗点。

结构改型（总账 #17）：USB Bulk 收环→**首字节分路**→文本行缓冲/Modbus ADU 工作区/AHP 拼帧区三路前台缓冲；RS485 收环裁；发送拼帧区按脸分置。**容量意图**：收环 512 B 承旧基线·三路缓冲随 CDC 分路重估——**开口 HOST-T2**（B4.1 回填·静态总量与 BRD RAM 预算复核）。分路错计数面＝E-3（HOST-T1）。

## 7. 原语意图与资源（开码符号可微调）

`AodfHostPoll`（BRD 主循环每拍·分路＋三脸解帧）/`AodfHostOnTextLine`/`AodfHostModbusAdu`/`AodfHostDispatchAhp`/`AodfHostOnXferBegin/Data/Commit/Read*`（OBJ 路由→ARR/UPG）/`AodfHostTokenReq/Release`/`AodfHostMaintEnter/Exit`/`AodfHostSoftCtl*`（区 M 译写）/`AodfHostCfgWrite`（区 N·门后转发）/`AodfHostCalAck`/`AodfHostRfFbEnRead/Write`/`AodfHostLogLevelRead/Write`/`AodfHostIsImageOrWriteBusy`（UPG 消费承旧）/`AodfHostService`（掉线收尾·经 BRD PollOnce）。

| 资源 | 意图 |
| --- | --- |
| Flash | 计入 APP 窗（BRD 软顶/硬顶·开码尺寸工具回填） |
| RAM | 静态环/缓冲（§6·总量 HOST-T2 回填）；禁堆 |
| 栈/堆 | 跟 BRD（不另开专用堆） |

## 8. 可测意图（AHOST·TC 真源制）

- 断言清单＝[AHOST-01..20](../../../30-测试/2026-12-12_TEST_MCU-HOST-断言清单_v0.1.md)（30-测试 树）——依据＝SYS v0.32/ARCH v0.10/ICD-HOST v0.7/ICD-STOR v0.7/ICD-MBX v0.15/DD/FMEA·**禁对照代码写 TC**；宿主测例映射随 mcu-impl 开码（L1/L2·宿主 pytest 栈 A-07 方案乙）；板级 L3＝W5 串口兼容用例（ICD-HOST §12.4 三硬约束）＋W6 G5（实机回环/双脸并发）。
- L1/L2 覆盖意图＝分路/词表封闭/FC 引擎与白名单/AHP 分流/传输窗相位/令牌维护门闩/会话仲裁/区 C 汇编/暂败语义；L3＝USB 复合枚举（COM 口＋AHP 同现）/H1 flytest 兼容回归（GH 子集·O5）/实机 S-ARR 全程。

## 9. 开口清单

| ID | 题目 | 门控/收口 |
| --- | --- | --- |
| **HOST-T1** | 分路错计数/杂帧观测位挂点（E-3·区 C 预留选址） | W4 MCU-DD 冻结轮定谳 |
| **HOST-T2** | 三脸缓冲容量重估与 RAM 预算回填（§6/§7·B4.1） | mcu-impl 开码回填 |
| **HOST-T3** | `LOG_READ` 载荷细目（O10·PC-48 下载协议专题） | 随专题立票同轮 |
| O5 承 | CDC 响应字面细部/大小写容忍（字面已转正·兜底门保留） | MDR-45 二访正控回填 |
| E-1/E-2 承 | 区 M/N 逐址对齐复核/`MUTE_SRC` bit5 联动时序 | W4 冻结轮（MON 卷同名开口） |

## 10. 检查单映射

A4.15（故障位真源）＝§4.9 区 C 位源全表（MBX/MON/HOST 会话位分列）；A4.16＝**零触发**（改型平移·字节真源全承 ICD-HOST v0.7 G2 冻结面·零契约语义新增）；A3/A5＝§4/§5 主路径；A6＝设计 FMEA v0.1 同批；A7/D1.*＝§8 AHOST；B3.1＝§4 分流；B3.2/B3.5＝§4.4/§5（借道/超时毫秒外推 ARR/MBX）；B3.4＝§5 门闩矩阵；B4.1＝§7（T2 回填）；C1.*＝经 HAL（禁厂商头·THOST-21）；E4＝§5 互斥与忙暴露；E9＝§4.9 暂败/位源；§G＝§11。

## 11. 编码规范自检（§G）

真源＝[MCU 编码规范](../2026-12-11_PLAN_MCU编码规范_v0.1.md)：`AodfHost*` 命名/成员 `m_`/C99 2 空格/控制语句大括号/文件与函数头注释；业务源只含 `aodf_hal_*.h`·**禁止**直含 `gd32f30x_*.h`（THOST-21·C1.3 静态扫描）；USBD 为 HAL 裸接口·AHP 会话在本模块；可桩面＝维护忙/通道可用/校验结果由调用参数或 `AODF_TEST` 注入（量产禁定义 `AODF_TEST`）。

## 12. 修订史（旧链全量承接）

**本仓链**：v0.1＝2026-12-12（NA·MCU-DD HOST 卷批·票 MCU-DD-01 轮 7）：自旧仓文内 v1.31 改型平移＋GH 人格新写章（改型总账 18 条随身）。
**v0.2**＝2026-12-12（NA·G4-MCU 冻结轮引用现版化 sweep·检查单 [`2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md`](../2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md)）：文首上游行总体册 v0.3→**v0.5**（G4 冻结版）——差量不在 HOST 消费域·语义零损；其余引用本已现版零改；同批卷首落 G4 冻结块＝**版终态 0.2**。

**旧链承接（0.1→1.31·只读锚 @1deaba9·语义面以本册总账为准）**：0.1 开篇→0.2 HOST-04（FW 路由）→0.3 HOST-01（分流终表）→0.4 HOST-02（写互斥）→0.5 HOST-06（令牌门闩）→0.6 HOST-03/05/08（Modbus 边界/DF_REQ/环缓）→0.7 HOST-09（FMEA）→0.8 HOST-07（用例）→0.9 三性复审→1.0/1.1/1.2（G1-C2/C3/C4）→1.3 SYS-69 日志→1.4 温压镜像归 MON→1.5 HOST-10 软停续打→1.6 LUT-06 回链→1.7 整镜像实接 LUT→1.8 检查单再审→1.9 G1 残差清理→1.10 身份映射→1.11 SYS-71 RF_FB_EN→1.12 MOT 口/源→1.13 双轴功率→1.14 实现票关→1.15 故障合并 0x21FF→1.16 掉线终态→1.17/1.18 Golden/SRAM 身份→1.19 区 K 持久→1.20 P_HOST_ADDR→1.21 分轴熔断→1.22 CTRL 9/10→1.23 IMAGE_CRC→1.24 调试 AHP 扩→1.25 读向/ABORT/HOST_RELOAD→1.26 R1/L1→1.27 Modbus 异常码→1.28 E_PARAM=0x0004→1.29 COMMIT 细因拆分→1.30 暂败可观测→1.31 LIVE_BMIDX（**以上涉 MOT/点列/播出面条目随总账 #18 裁除·余承袭面以本册为准**）。
