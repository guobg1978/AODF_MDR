# SUB ICD · MBX 板内邮箱与硬线（mdr-v20 · 流模式）

日期：2026-12-10 · **版本 0.15**（v0.1＝W2 交付物③·平移新版首册；v0.2＝增码 5=INIT＋§4a BOOT 时序＋Golden 轻量邮箱注；v0.3＝§4a 补 DFLASH_BORROW 消费面注；v0.4＝码 4 改名＋§0 勘正；v0.5＝§6 多字寄存器地址分配注；v0.6＝§6 补偿阵生命周期注；v0.7＝持久化腿 NA 倾向登记；v0.8＝ARR 会话面裁撤＋生命周期两腿化＋`MDR_STAT` bit8/9＋流程真源/配置持久化注〔拍板⑲〕；v0.9＝**生效腿翻转＝FPGA 自主装载〔`fpga_arr_load`〕＋ARR 装载窗整体裁撤＋§2 FPGA 作主例外条款**〔拍板⑳〕；v0.10＝**ICD-STOR 落地消费轮**：ARR_CRC/生命周期/流程真源/配置持久化指针精确化＋超时窗持久定谳〔拍板㉑·STOR v0.1 同轮〕；v0.11＝**拍板㉔ 八点评审批**：`MDR_CTRL_MODE` 撤 ENG 两态化＋工程许可迁维护会话＋SOFT_* 两态生效域＋PROT_EN bit2 电压类＋§2 装载期隔离＋MDR-FPGA-01 重验项③；v0.12＝**G2 指针复核轮**：STOR 指针 v0.1→v0.4 三处 sweep＋STATUS0 bit10+ 位族与 HOST 0x0100 对齐注＋配置持久化注补 T_MERGE/cal_stale 链〔拍板㉔〕；v0.13＝**G2 冻结轮**〔拍板㉕·冻结达成〕；**v0.14＝拍板㉛ 变更票落地轮**〔FRAME_STATUS 细目回填＋`ERR_FLAGS`(0x000E) 启用＋`MDR_STAT` bit10＋BASE_FTW 表行勘误——G2 冻结后修订第 1 笔·通道＝用户批准变更票〕；v0.15＝**勘正变更票 CHG-ICD-MBX-01**（用户批准「同意修复」·2026-12-11：文首主号漏升勘正〔0.13→链尾实际版·现版 0.15〕＋§5 0x0010 `CTRL_CMD` 自清/脉冲语义注回填〔DD_FPGA-04 §4.3.3 G4 已批面契约回填〕——G2 冻结后修订第 2 笔）） · 类型：`SUB_ICD`（**MDR 线 MCU↔FPGA 邮箱寄存器/硬线/共享 SPI/维护与升级定向的字节级真源·G2 已冻结**）
**平移登记（硬）**：旧仓 [`SUB_ICD-MBX v1.27`](../../../AODF/Cursor/specs/10-子系统设计需求/接口与数据约定/2026-09-29_SUB_ICD-MBX-MCU与FPGA邮箱与硬线_v1.15.md)（@`d06fd7c`·674 行·文内 v1.27/文件名茎 v1.15）——登记行＝治理册 §6（2026-12-10·重验四项）。**传输层 100% 复用**（§2/§3/§4/§7 与维护/Golden/守卫各章）；寄存器图裁 MOT 专属＋公共底座重定义（§5）；**MDR 页 `0x0100..0x013F` 新章（§6·逐址定谳）**。文内版本独立链（v0.1 起·与旧 v1.x 断链——`MBX_VER` 同步换链）。
**✅ G2 冻结（2026-12-10·W2 出口门禁·用户裁定〔拍板㉕〕）**：本卷冻结——此后任何修改走变更票＋A4.16（W4 Golden 轻量图定谳点等既有登记面照旧）。
**正本关联**：SYS **v0.29→v0.30**（MDR-30/03/13/16/51/52/55/62/05/50/53·v0.29＝拍板㉔ MDR-03 两态化变更票·v0.30＝G2 随注收口〔对本册零语义影响〕）＋ARCH v0.8 §7/§9/§10/§11（C 层两态＋拆层框架＋`fpga_arr_load`）＋ICD-GHMDR v0.5（并口面/观测位/MCU_STAT）＋**ICD-STOR v0.4（分区/阵文件/拣选/配置持久〔含 flags bit0 cal_stale＋合并防抖回写〕/流程主真源）**——冲突走变更票（契约 NA 在场制）。
**消费者**：FPGA-IMPL（W4·`fpga_mbx` 底层三件复用＋`fpga_mbx_reg_file_mdr`）/MCU-IMPL（W4·底层驱动复用）/ICD-HOST（W2 ④·镜像面）/ICD-STOR（W2 ⑤·DFlash 分区）/TEST（W5）。
**非本卷**：PC↔板帧（→ICD-HOST）；DFlash/PFlash 字节布局（→ICD-STOR 精简版）；GH_MDR 并口（→ICD-GHMDR）；各侧状态机实现细节（→W4 DD）。

---

## 0. 范围与三类处置总表

| 处置 | 面 | 章 |
| --- | --- | --- |
| **100% 复用（逐字承旧）** | 硬线六件（`DF_REQ`/`BUSY`/`FPGA_NRST`/`RST_DONE`/`FPGA_FORCE_BOOT`/`SPI_PATH_SEL`）＋`MBX_RSVD_1..4`；共享 SPI（Mode 0 默认/MSB/单 CS/7.5 MHz 上限 8/规避 3 倍频/DF_REQ 定向仲裁）；邮箱 SPI 帧（CMD+ADDR16+LEN+DATA·F-01..F-05·读时序空字节）；维护/Golden 定向（18.0/18.1 表与 SPI-01..05）；Golden 守卫 3 µs 时序（MBX-PF-01..06）；调试窗规则 D-01..D-15（SRAM 目标除外）；复位/RST_DONE（R-01..03）；单 CS 切换（C-01..06） | §2~§4/§7 |
| **裁除（读 0/写拒）** | MOT 专属 ~30 址：`CUR_GROUP`/`WIN_LEVEL`/`LOAD_STATUS`/`EXT_SRAM_SIZE_KiB`/`SRC_IMAGE_CRC_*`/`PLAY_CTX_*`/`ERR_PLAY`/`SOFT_CTRL0`/四项时间 `T_*`/`MOT_IF_TYPE`/`SYNC_SRC`/`TRIG_SRC`/`MOT_GTP_*`×3/`LIVE_BMIDX`；`FPGA_STATE` 码 1/2/10/11（**码 5 重定义保留＝INIT**·码 4 标签改名＝`DFLASH_BORROW`〔v0.4〕）；`FAULT_LATCH` bit8 失步；`CTRL_CMD` 码 2/5/6/8/9/10/11/12 | §5 |
| **重定义/新写** | 公共底座：`STATUS0` 位图重定义·`FAULT_LATCH`/`FAULT_CODE` 剪失步·`CTRL_CMD` 码表收缩·**新 `PRODUCT_ID`/`FRAME_STATUS`**；**MDR 页 `0x0100..0x013F` 全新**（v0.8 裁 ARR 会话面〔`ARR_CTRL`/`ARR_STATUS`〕·v0.9 **再裁装载窗**〔`ARR_ADDR`/`ARR_DATA`·拍板⑳〕——持久化归口 MCU 借道回写·**生效归口 FPGA 自主装载〔`fpga_arr_load`〕**·`ARR_VER/ARR_CRC` 读回观测保留·旧线零阵寄存器模式） | §5/§6 |

## 1. 硬线（复用·球号重定位）

| 信号 | 方向 | 语义（承旧 v1.27 §02·逐字） | MDR 线状态 |
| --- | --- | --- | --- |
| `DF_REQ` | MCU→FPGA | 高＝请求 SPI 向 DFlash；APP 阶段邮箱/DFlash 唯一选择位 | 冻（复用） |
| `BUSY` | FPGA→MCU | 高＝忙/禁交权；DF_REQ 高期间必高 | 冻（复用） |
| `FPGA_NRST` | MCU→FPGA | 低有效·外部下拉·最小脉宽 500 ns | 冻（复用） |
| `RST_DONE` | FPGA→MCU | 高有效＝配置/复位完成 | 冻（复用） |
| `FPGA_FORCE_BOOT` | MCU→FPGA | 仅 BOOT 窗采样·高＝驻留 Golden·APP 阶段 NC | 冻（复用） |
| `SPI_PATH_SEL` | MCU→FPGA | 仅 Golden 维护译码（×DF_REQ 定向）·APP 阶段 NC | 冻（复用） |
| `MBX_RSVD_1..4` | MCU↔FPGA | 预留 GPIO（3.3 V CMOS·未赋义两侧输入） | 冻（数量/网名复用） |

**针脚（重定位登记）**：MCU 侧＝GD32F303RCT6（LQFP64）·旧脚号（PB10/PB11/PA8/PB0/PB1/PA15/PB13/PB15/PB14/PB12/PC14/PC15/PA0/PA1）**维持复用**（同 MCU 同板；W3 复核）；FPGA 侧＝旧表 A50T ROT2 Bank35 球号**全部作废待重定位**（A35T retarget·W3 HW-DD 回填＋票 MDR-FPGA-01 核验）——板级真源＝S5 V20 冻结包。

## 2. 共享 SPI（复用·逐字承旧 §03）

主＝MCU；从（逻辑）＝APP：邮箱或 DFlash／Golden：邮箱/DFlash/FPGA-PFlash（`SPI_PATH_SEL`×`DF_REQ` 定向·表承 18.1）；Mode 0 默认（可 Mode 3）；MSB first；**时钟一期 7.5 MHz·上限 8 MHz**（GD32F303 SPI2＝APB1 60 MHz 八分频；FPGA 从机 100 MHz 系统钟两级同步过采样约束·**A35T 构建 STA 复核挂 MDR-FPGA-01**·规避 3 倍频）；单片选（CS 一颗·DF_REQ 切向·C-01..C-06 防毛刺）；DF_REQ 高＝仅 DFlash 事务·低＝仅邮箱事务；非空闲 FPGA 可拒 DF_REQ 拉高·MCU 超时置低报错。**FPGA 作主例外（v0.9·拍板⑳·逐字承旧 §03 冻结条款）**：boot 阵装载期 FPGA 自身作主访问 DFlash（`fpga_arr_load`·默认 25 MHz）**不受上述 7.5 MHz 上限约束**（该限＝MCU 作主经 FPGA 从口的过采样约束·旧线同款例外）；装载期与 MCU 访问的互斥编排＝W4 DD（保守＝MCU 等 `MDR_STAT` bit0 就绪再首访邮箱）。**装载期隔离（拍板㉔-二2）**：`fpga_arr_load` 期间 FPGA 为 DFlash 唯一电主——MCU 对 DFlash **无直连电气通路**（一切 MCU 访问经 FPGA 从口借道），从口自主装载期**不服务/写拒**·就绪门＝`MDR_STAT` bit0（§4a ③→④）；「从口写拒与装载主/从仲裁互斥」＝W4 RTL 设计义务＋**MDR-FPGA-01 重验项③**（不新增 BUSY 硬线——硬线表 §1 无此脚）。

## 3. 邮箱 SPI 帧（复用·逐字承旧 §10）

`CMD(8)+ADDR(16)+LEN(8)+DATA(LEN)`；字地址＝邮箱 u16 地址；多寄存器地址递增·每寄存器小端；命令码 0x00 NOP/0x01 WRITE/0x02 READ/0x03 WRITE_READ（可选）；F-01 片选帧内完成·F-02/F-03 读写边界与越界记错·F-04 调试窗同帧协议·F-05 速率随 §2；读时序＝CMD+ADDR+LEN 后 ≥1 空字节再采样（实现取 1·W4 DD）。

## 4. 维护·Golden·守卫（复用·逐字承旧 §05/§06/§14/§15/§18）

- 进/退维护（MAINT_CMD/STATE/ERR）、DFlash 交权（A1..A6 时序）、整镜像后复位装载（B1..B3）、复位与 RST_DONE（R-01..R-03）——**MDR 消费面＝升级流（MDR-70）＋DFlash 配置/阵文件读写**。
- Golden 定向 18.1 表与 SPI-01..05、BOOT 窗 FORCE 语义、Golden 守卫 3 µs 事务头间隙（MBX-PF-01..06·轻量邮箱 0x0004 原因码/粘滞）——**逐字复用**（A35T 本地钟复核挂 MDR-FPGA-01）。
- **Golden 轻量邮箱注（v0.2）**：Golden 与 APP＝**两份比特流不同时运行**——底层三件（`host_sync`/`spi_steer`/`spi_slave`）**逻辑同源、各自综合**（非共享活存储）；寄存器图**不共用一张表**：APP＝全图（§5 公共底座＋§6 MDR 页）；Golden＝**轻量邮箱**（独立最小集·已文档化＝0x0004 守卫原因码/粘滞〔**与 APP 图同址不同义**——APP 0x0004＝FAULT_LATCH·MCU 按当前镜像选表禁混读〕＋连通性/版本/状态字〔18.4 读状态邮箱〕）；**完整轻量图＝W4 Golden DD 定谳点（登记）**。
- Flash 写窗权限表（Golden 维护/FPGA-APP×{PFlash-APP/PFlash-Golden/DFlash/邮箱}）——逐字复用。

## 4a. BOOT 时序与镜像状态（v0.2 新增·消费 S-05/18.2/R-01..03＋SYS MDR-53）

| 阶段 | 活动镜像 | 邮箱可达性 | `FPGA_STATE` | 说明 |
| --- | --- | --- | --- | --- |
| ① 上电·Golden 载入 | 配置链 | **不可达**（从口未起） | —（不可读） | MultiBoot 金区优先；MCU 以 `RST_DONE` 电平判定·禁盲读邮箱 |
| ② BOOT 决策窗 | Golden | 可达（轻量邮箱） | 短暂驻 Golden 态 | 仅此窗采样 `FPGA_FORCE_BOOT`·完成后忽略（S-05） |
| ②a FORCE=**低**（正常生产） | Golden→重配 | 重配窗**不可靠** | Golden 轻量邮箱可短暂报 9=CFG·勿依赖轮询 | Golden 触发跳转 APP；MCU 等 `RST_DONE`·勿轮询 |
| ②b FORCE=**高**（维护/升级） | Golden 驻留 | 可达 | **8=GOLDEN_MAINT** | 轻量邮箱＋守卫；升级毕→FORCE 低＋重配→②a |
| ③ APP 载入完成·内部初始化 | APP | 可达（全图） | **5=INIT**（v0.2 重定义） | 时钟 PLL 锁定／AD9910 SPI 自举／**补偿阵装载（v0.9·`fpga_arr_load` 自主读 DFlash·FPGA 作主例外 §2）**／自检——细子态归 DD·粗枚举不打散；`MDR_STAT` bit0 就绪＝**0**；INIT 期仅读面可靠·命令/配置写拒（细部 W4 DD） |
| ④ 初始化完成·自检通过 | APP | 可达 | **0=IDLE** | 就绪位置 1 → MCU 拉高 **`MCU_STAT_1`（pin64）＋Main LED 常亮**（boot 完成口径 5~10 s·MDR-53）→ 机台开始编程（ICD-GHMDR §9）；IDLE＝业务基态（并口/软控数据面开放——**出光与否由五层门控与数据决定·与状态枚举正交**〔ARCH §7〕） |
| ⑤ 异常 | Golden 兜底/APP | — | APP 起跑后致命失败→**6=FAULT**（`lat_cfg_fail`）；APP 镜像坏→MultiBoot 回落 Golden（MCU 侧 DONE 超时报故） | 读到未定义码按 FAULT |
| ⑥ 运行中复位 | `FPGA_NRST`≥500 ns→重走① | 不可达→可达 | …→IDLE | 升级后强制复位＝同路径（B1..B3·RST_DONE 后 4 s 预算） |

**DFLASH_BORROW 消费面注（v0.3 立·v0.4 随改名更名）**：`4=DFLASH_BORROW`（旧标签 FLASH）**不入 BOOT 时序**——BOOT 走 FPGA 配置控制器硬 MultiBoot（配置闪存→Golden→APP），全程不经 `DF_REQ`/SPI 定向。DFLASH_BORROW 的消费面＝**运行期 DFlash 借道**（§4 A1..A6）：`IDLE →〔MAINT_CMD=1〕MAINT(3) →〔DF_REQ↑〕DFLASH_BORROW(4) →〔DF_REQ↓·退维护〕IDLE`；MDR 线具体消费时刻＝补偿阵文件读写（灌装/标定）·DFlash 配置分区·升级暂存落盘（MDR-70）。**观测微妙处**：DF_REQ 高期间单 CS 切向 DFlash·**邮箱不可达**——DFLASH_BORROW(4) 为 FSM 腿＋会话边界可读值；期后观测靠 `STATUS0` 镜像位（bit8=DFlash 交权·bit9=维护会话·bit5=综合忙·bit2=Flash 维护），此即粗枚举管会话拓扑/STATUS0 位管细状态的分工（承旧 S-04 读法）。Golden 维护期 DFlash 访问同理（轻量邮箱同样暂不可达）。

## 5. 公共底座寄存器（0x0000..0x00FF·重定义面）

**邮箱寄存器图（MDR 线 v0.1·`MBX_VER=0x0100`〔MDR 链换链首版〕）**：

| 字地址 | 名称 | 权限 | 复位 | 说明 | 状态 |
| --- | --- | --- | --- | --- | --- |
| 0x0000 | MBX_VER | R | 0x0100 | MDR 线邮箱图版本（换链首版） | 冻 |
| 0x0001 | MBX_MAGIC | R | 0x4D42 | 「MB」连通性探测 | 冻（复用） |
| 0x0002 | FPGA_STATE | R | — | 粗枚举：**0=IDLE·3=MAINT·4=DFLASH_BORROW〔v0.4 改名·旧标签 FLASH——语义＝DFlash 借道·SPI 已交权·码值不变〕·5=INIT〔v0.2 重定义＝APP boot 初始化·非旧 SRAM 装载〕·6=FAULT·7=DEBUG·8=GOLDEN_MAINT·9=CFG**（旧码 1 PLAY/2 SWITCH/10 ARM/11 PAUSE **裁**——读到未定义码按 FAULT；BOOT 全时序＝§4a·**DFLASH_BORROW(4) 不入 BOOT＝运行期 DFlash 借道〔§4a 注〕**） | 冻（重定义） |
| 0x0003 | STATUS0 | R | — | 位图重定义：bit2=Flash 维护·bit5=综合忙·**bit6=消隐（A 层执行态）**·**bit7=射频允许（E＝镜像 B·五层映射禁混名）**·bit8=DFlash 交权·bit9=维护会话；bit0/1/3/4 裁除读 0；bit10..15＝MCU 写入位族（沿旧）——**主机侧位语义真源＝ICD-HOST §5 0x0100**（USB 会话/写令牌/调试态/限功率/阵标定有效/cal_stale——HOST 直答不经 MBX·FPGA 不消费·W4 实现禁按旧线位义自拟） | 冻（重定义） |
| 0x0004 | FAULT_LATCH | R | 0 | 硬故障锁存：bit0=`lat_vswr_x`·bit1=`lat_vswr_y`·bit2=`lat_ot_pa`·bit3=`lat_ot_split`·bit4=`lat_pwr_24v_x`·bit5=`lat_pwr_dig`·bit6=`lat_sync_fail`·bit7=`lat_cfg_fail`·**bit8 失步裁**·bit13=`lat_lmk_unlock`·bit14=`lat_pwr_24v_y`（SYS-25 链·**激光失步腿不继承**） | 冻（剪位） |
| 0x0005 | FAULT_CODE | R | 0 | 码 1..8 对应 bit0..7·14=LMK·15=pwr_24v_y（**码 9 失步裁**） | 冻（剪位） |
| 0x0006 | **PRODUCT_ID** | R | 0x4D44 | 「MD」＝mdr 构建（mot 构建＝0x4D4F）——**防错刷比特流机器可检验面**（MDR-02 禁同比特流·MCU 启动校验） | 冻（新） |
| 0x0007/0x0008 | （裁） | R | 0 | 原 WIN_LEVEL/LOAD_STATUS——SRAM 播出面裁；FPGA 配置结果经 `RST_DONE`/`FPGA_STATE` | 冻（裁） |
| 0x0009 | HB_CNT | R | — | FPGA 心跳自由计数（MCU-MON 监视·异常→安全默认态 SW-21） | 冻（复用） |
| 0x000A..0x000C | （裁） | R | 0 | 原 EXT_SRAM_SIZE/SRC_IMAGE_CRC_*——点列镜像面裁（ICD-STOR 精简版） | 冻（裁） |
| 0x000D | **FRAME_STATUS** | R/W | 0 | SPI 帧错状态/计数（底层传输健康观测·C97 §5.4 提案）——**细目（v0.14·拍板㉛③·「细目 W4 DD」授权面回填）**：低 8 位粘滞标志＝bit0 非法命令/bit1 奇 LEN/bit2 地址越界/bit3 中途撤 CS/bit4 配置域外拒写〔含高位格式违例〕/bit5 语义 nack〔含 INIT 从口写拒·RSV 写拒〕；高 8 位＝帧错计数（u8 饱和不回绕）；写 0 清（粘滞与计数同清） | 冻（新·v0.14 细目回填） |
| 0x000E | **ERR_FLAGS** | R/W | 0 | 错误粘滞观测字（v0.14·拍板㉛①·RSV 槽启用）：bit0=`err_df_req_illegal`（非法 `DF_REQ` 拒绝定向）/bit1=`err_maint_reject`（进维护被拒）/bit2=`err_debug_reject`（进调试被拒）——写 0 清；异常出口「可邮箱读出」实现载体（DD_FPGA-04 §4.2/§4.3/§4.4 消费） | 冻（v0.14 新定义） |
| 0x000F | RSV | R | 0 | 写拒 | 冻 |
| 0x0010 | CTRL_CMD | R/W | 0 | **码表收缩**：1=清故障·3=Mute·4=解除 Mute（**权限门在 MCU/HOST 面〔SW-24 确认字·MDR-24/50〕·MBX 不重复**）·7=允许恢复；其余码（2/5/6/8/9/10/11/12）**拒**（CTRL_STATUS=3·可观察防旧固件误发）；**写后下一拍自清回 0（脉冲语义·防重复触发·DD_FPGA-04 §4.3.3〔v0.15 回填〕）** | 冻（收缩） |
| 0x0011 | CTRL_ARG0 | R/W | 0 | 命令 7：1=断言/0=撤销（余码忽略） | 冻（收缩） |
| 0x0012 | CTRL_STATUS | R | 0 | 0=空闲·1=执行中·2=成功·3=拒绝 | 冻（复用） |
| 0x0013..0x0018 | （裁） | R | 0 | 原 PLAY_CTX_*/ERR_PLAY——播出上下文面裁 | 冻（裁） |
| 0x0020..0x0022 | MAINT_CMD/STATE/ERR | R/W·R | 0 | 维护会话（§4）——逐字复用 | 冻（复用） |
| 0x0023..0x0024 | NOTIFY_CMD/STATUS | R/W·R | 0 | 会话通知——MDR 消费面＝升级会话＋DFlash 借道会话通知（原「补偿阵灌装提交」腿随 ARR 会话面裁撤〔v0.8〕） | 冻（复用） |
| 0x0030..0x003F | RSV | R | 0 | 原 SOFT_CTRL0 等——写拒 | 冻 |
| 0x0040..0x005F | DBG_*（调试窗全表） | R/W | 0 | **D-01..D-15 逐字承旧**（含 AD9910 全表 0x00..0x16·DSA 目标 4·`DBG_CMD=4` 公共同源 IO_UPDATE·退出不保持）；**DBG_TARGET：1=外部 SRAM 裁（`fpga_srw` 裁除·DBG_CAPS bit0=0）·2=BRAM（区号重定义＝补偿阵/插值表·组织与索引律＝ICD-STOR v0.1 §2·区号细表随 W4 FPGA-DD）·3=AD9910·4=DSA** | 冻（复用·目标裁 SRAM） |
| 0x0070..0x0077 | （裁） | R | 0 | 原四项时间 T_*——MOT 播出时序面裁（MDR 超时消隐窗在 MDR 页 0x0117） | 冻（裁） |
| 0x0078 | RF_FB_EN | R/W | 0x0003 | 前向/后向检波武装运行值（SYS-71/MDR-05·bit0 前向 bit1 后向）——**与 PROT_EN bit0 联动驻波武装**；播出/维护中写拒语义沿旧（MDR 无播出态→维护中写拒） | 冻（复用） |
| 0x007F | FUSE_SENSE | R | 0 | bit0=`fuse_ok_x`·bit1=`fuse_ok_y`（24 V 熔断后有电活态·真源 FPGA-FLT）——V20 `FUSE_24V_OK_X/Y` 端子腿 | 冻（复用） |
| 0x0079..0x007E/0x0080 | （裁） | R | 0 | 原 MOT_IF_TYPE/SYNC_SRC/TRIG_SRC/MOT_GTP_*/LIVE_BMIDX——MOT 面裁 | 冻（裁） |

## 6. MDR 页寄存器（0x0100..0x013F·新章·逐址定谳）

**MDR_CTRL_MODE 两态（拍板㉔·MDR-03 变更票 SYS v0.29 同步·ARCH §7 C 层）**：`0=HW`（复位默认·并口生产权威·USB 文本面运行控制可用＝双控共存〔拍板②〕）·`1=SW`（软控权威·并口编程被 C 层门控拒绝）；`0→1` 经 `soft on`/本址写；**`1→0` 仅断电重启**（GH 语义）；两态硬互斥。**工程/维护许可不占模式值〔拍板㉔·撤 ENG〕**：配置写/标定/灌装/升级的许可面＝**维护会话**（§4 `MAINT_CMD` 0x0020 族＋ICD-HOST §7——SW-24 确认字挂会话进入·写令牌·GAP 5000 ms 自动上锁）＋织物仲裁＝`FPGA_STATE` MAINT(3)/DFLASH_BORROW(4)（§4a 注·零改动）——控制源/工程许可/织物仲裁**三面正交**（旧线同构：旧仓主状态机只有 MAINT/FLASH 维护态·无 ENG 模式值；W2 起草期 NA 增设的 ENG(2) 系冗余概念·本轮撤销）。

**多字寄存器地址分配注（v0.5·v0.9 删 ARR_ADDR 条目）**：本页全 16-bit 字；**u32 值一律占 2 字·小端（低址＝低 16 位·承 §3 帧小端）**——`SOFT_FTW_X`＝0x0101..0x0102·`SOFT_FTW_X` 之 Y＝0x0103..0x0104（FTW20 载于低 20 位·高 12 位写 0）；`MDR_BASE_FTW_X`＝0x0108..0x0109·`_Y`＝0x010A..0x010B（CTW32 全 32 位有效）；`MDR_FREQ_MIN`＝0x0111..0x0112·`_MAX`＝0x0113..0x0114（FTW20 码）；`MDR_LAST_FTW_X`＝0x0120..0x0121·`_Y`＝0x0122..0x0123。u16 值（`SOFT_ACW`/`MDR_PWR_MAX`/`MDR_BLANK_TMO_S`/`ARR_VER`/`MDR_STAT`/`CNT_*`）各 1 字。FTW20→DDS 32 位域＝左移 12（2^12 格对齐·ICD-GHMDR §5 转换律同源）。

| 字地址 | 名称 | 权限 | 复位 | 说明 |
| --- | --- | --- | --- | --- |
| 0x0100 | MDR_CTRL_MODE | R/W | 0 | 两态见上（拍板㉔·撤 ENG）；复位默认 HW |
| 0x0101..0x0104 | SOFT_FTW_X/Y | W | 0 | 软控频率字 FTW20（各 u32·低址低 16 位）——经 `SOFT_LATCH_CMD` 生效·**两态均可（HW 态＝双控共存〔拍板②＋㉔-一2〕·后写覆盖）**·**走同一直通管线**（包络检查→FM 转换律→补偿乘法）·计为 MDR-52 成功编程 |
| 0x0105/0x0106 | SOFT_ACW_X/Y | W | 0 | 软控幅度 ACW14（各 u16）——同上（两态均可生效） |
| 0x0107 | SOFT_LATCH_CMD | R/W | 0 | 写 1＝软锁存拍（等效 LATCH↑·消费 SOFT_* 影子·自复位） |
| 0x0108..0x0109 | MDR_BASE_FTW_X | R/W | 默认基址码 | CTW32 基址（u32）——**名义值写入·吸附值回读**（2^12 对齐·MDR-13/16；默认＝170,000,076.29 Hz 吸附码）〔v0.14 表行勘误：4 字段记法→2 字·承多字注 u32=2 字法·拍板㉛⑦〕 |
| 0x010A..0x010B | MDR_BASE_FTW_Y | R/W | 同上 | 同上 Y〔v0.14 表行勘误同上·拍板㉛⑦〕 |
| 0x0110 | MDR_FM_GAIN | R/W | 12 | FM gain g·0..15（AD9910 CFR2[3:0] 域）——换档零重标定（MDR-13） |
| 0x0111..0x0112 | MDR_FREQ_MIN | R/W | 130 MHz 码 | 配置频窗下沿（FTW20 码·u32）——**写入域校验：须落设计包络 130–210 MHz 内且 <MAX·域外拒绝（保持前值＋回错）**（MDR-51/55） |
| 0x0113..0x0114 | MDR_FREQ_MAX | R/W | 210 MHz 码 | 频窗上沿·同上 |
| 0x0115/0x0116 | MDR_PWR_MAX_X/Y | R/W | 0x3FFF | 配置功率上限（ACW14 码·X/Y 分通道·MDR-55）——默认＝设计包络满码；运行期越上限＝**钳位＋计数＋状态位**（非拒绝） |
| 0x0117 | MDR_BLANK_TMO_S | R/W | 构建常量 | 超时消隐窗（u16·秒·**域 30..3600·域外拒绝：保持前值＋回错**·MDR-52）——复位默认＝开发构建 30／量产 release 构建 600（构建常量·MDR-02 矩阵）；**运行时写持久（v0.10·拍板㉑）**：成功写→MCU 回写 PART_CFG-MDR〔ICD-STOR §4〕＋boot 回装·擦除/校验败→构建常量兜底 |
| 0x0118 | PROT_EN | R/W | 0 | 三保护投退：bit0 驻波（联动 `RF_FB_EN`）·bit1 过温·**bit2 电压类（母线欠压＋过压——ICD-HOST 0x0102 MCU 软位 bit10/bit12 同受门控〔拍板㉔-一1〕·SYS MDR-05「电压监测与保护」一类完整覆盖）**——**默认全关**（O12）·独立于使能链（SYS-24）与配置包络（MDR-55⑤）；阈值＝板级硬件比较器（HW-10）不落 MBX |
| 0x0119 | RSV | R | 0 | 写拒 |
| 0x011A/0x011B | （裁·RSV） | R | 0 | 原 `ARR_CTRL`/`ARR_STATUS`——**ARR 会话面裁撤（v0.8·拍板⑲）**：FPGA 侧无灌装会话/提交/中止/待上电生效标志（系 DFL 自写路线遗物）；阵持久化归口 **MCU 借道回写 DFlash**（§4 A1..A6）；Null 防护位迁 `MDR_STAT` bit9；`array?` 待生效位＝MCU 侧比较法（见生命周期注） |
| 0x011C | ARR_CRC | R | — | 生效阵 CRC16 回读——**FPGA 对已装载生效 BRAM 阵体计算**（boot 自主装载时算·＝ICD-STOR §2 `body_crc16` **单一真源**：CRC-16/CCITT-FALSE 覆盖 8192 B 阵体·`array?` 查询词同值；MCU 可另借道直读文件头比对） |
| 0x011D | ARR_VER | R | 0 | 生效阵版本号（u16 单调递增·单表版本覆盖·MDR-62）——**FPGA boot 装载验证通过后自文件头自写（v0.9·拍板⑳·非 MCU 写入）**；`MDR_STAT` bit9 Null 位＝随本值有效而自清 |
| 0x011E..0x011F | （裁·RSV） | R | 0 | 原 `ARR_ADDR`——**ARR 装载窗整体裁撤（v0.9·拍板⑳）**：生效腿＝`fpga_arr_load` boot 自主装载（§2 FPGA 作主例外·ARCH §9/§11）·窗无生产角色（旧线零阵寄存器模式）；生产阵更新＝MCU 借道写文件→重新上电 |
| 0x0120..0x0123 | MDR_LAST_FTW_X/Y | R | 0 | 最后生效频率字回读（各 u32·FTW20 域——影子·超时消隐不污染） |
| 0x0124/0x0125 | MDR_LAST_ACW_X/Y | R | 0 | 影子幅度回读（ACW14·hold-last 影子·`amp?` 同源） |
| 0x0126 | MDR_STAT | R/W | — | bit0=就绪（联动 MCU_STAT_1/MDR-53）·bit1=超时消隐生效中·bit2=频窗拒写粘滞·bit3=功率钳位粘滞·bit4=chirp 越窗停步粘滞·bit5=CPW 码 0 拒绝粘滞·bit6=TRIG 电平镜像·bit7=SYNC 电平镜像·**bit8=chirp 活动（粘滞·自上次写 0 清除以来发生过有效硬件起扫〔含扫中再锁后续扫〕——事后审计面〔拍板⑲〕·HOST 轮询**不作** chirp 生效判定路径·生效判定＝FPGA 硬件闭环〔域校验＋越窗停步＋保持末频〕；进度观测仍不做〔拍板⑯维持〕）**·**bit9=未装阵/Null 防护态（复位默认 1·FPGA boot 装载 CRC 验证通过自写 `ARR_VER` 后自清〔v0.9·拍板⑳·FPGA 自判非 MCU 锚〕·MDR-63·联动 SYS-10 限功率）**·**bit10＝`part_cfg_default`（粘滞·写 0 清·v0.14 拍板㉛②＝PART_CFG 校验败/擦除态→已回固件构建默认的观测面〔STOR §4·D-4 销账〕·源＝`arr_cfg_strobe` 回装路径）**·bit11..15＝RSV（读 0）（C97 提案·观测位组；写语义＝**W0C 粘滞组 bit2..5/8/10 写 0 清**·只读位〔bit0/1/6/7/9〕与 RSV 位写值忽略〔DD_FPGA-04 §4.3.2 特则〕）——**Mute 源位图/故障码摘要值源＝本字×FAULT_LATCH（read 槽 n=25~29/`stat?`/`mute?` 终值随 ICD-HOST 定谳）** |
| 0x0127 | CNT_FREQ_REJ | R/W | 0 | 频窗拒写计数（u16 饱和·写 0 清零·MDR-51） |
| 0x0128 | CNT_PWR_CLAMP | R/W | 0 | 功率钳位越限计数（u16 饱和·写 0 清零·MDR-55） |
| 0x0129 | CNT_CHIRP_OOW | R/W | 0 | chirp 越窗停步计数（MDR-43⑦·挂既有越限位组） |
| 0x012A | CNT_CPW_CODE0 | R/W | 0 | CPW 码 0 拒绝计数（MDR-43⑪） |
| 0x012B..0x012F | RSV | R | 0 | 写拒 |
| 0x0130..0x013F | （裁·RSV） | R | 0 | 原 `ARR_DATA[0..15]`——**随装载窗整体裁撤（v0.9·拍板⑳）**：阵体入 BRAM＝`fpga_arr_load` boot 自主读 DFlash（不经邮箱）；调试期 BRAM 窥视走调试窗 DBG_TARGET=2（§7·组织与索引律＝ICD-STOR §2·区号细表随 W4） |

**补偿阵生命周期注（v0.6 立·v0.8 会话面裁撤·v0.9 生效腿翻转＝FPGA 自主装载〔拍板⑳〕）**：①**持久化腿**＝阵文件落 **DFlash**——**MCU 借道回写**（MAINT→`DF_REQ` 借道·MCU 作 SPI 主直写·§4 A1..A6；旧线标定/阵文件同款路径·A1..A6 与 MCU 驱动血统 100% 复用）；文件格式/原子性〔**单槽＋Null 语义〔拍板㉑〕**〕/DFlash 分区＝**ICD-STOR 精简版 v0.1（已定谳·§1/§2）**。②**生效腿**＝下次上电 boot 期 **FPGA 自主装载（`fpga_arr_load`〔ARCH §9·旧 `fpga_dfl` 精简复用〕）**：boot 后 FPGA 自作 SPI 主读 DFlash 阵文件（默认 25 MHz·§2 FPGA 作主例外——**不受 7.5 MHz 上限约束**·承旧线 §03 冻结条款）→按 ICD-STOR §3 拣选（单槽·分区表驱动）→阵体入**生效 BRAM**→CRC 验证→通过自写 `ARR_VER`＋自清 `MDR_STAT` bit9 Null；败/无有效文件→Null 维持（SYS-10 限功率·MDR-63）；**MCU 全程零参与搬运——FPGA boot 不依赖 MCU**（旧线 §06 B1..B3「RST_DONE 后自装载＋整包 CRC 扫＋LOAD_STATUS 发布」模式复刻·v1.27 重核在案）。「重新上电生效」（拍板⑥a）机制本体＝**生效阵只在 boot 装载·永不热切换**——借道写 DFlash 后本会话续用旧阵（BRAM 无人触碰）·`array?` 待生效位＝**MCU 侧比较法**（DFlash 文件头版本/CRC vs MBX 生效 `ARR_VER`/`ARR_CRC`·非 FPGA 位）。

**流程真源指针（v0.8 立·v0.9 随生效腿更新·v0.10 精确化至 STOR 实章）**：阵生产下载全流程（自有工具→MCU→借道写 DFlash→复位→**boot `fpga_arr_load` 自读装载＋CRC＋`ARR_VER`/Null 自判**→`array?` 比较）**编排主真源＝ICD-STOR §6a（v0.4 现行版·九步·含强制备份＋对账链〔拍板㉑：写后读回校验＋重启 `ARR_VER` 对账·不对账不算成功〕）**；本册只钉借道机制（§4）＋FPGA 作主例外（§2）＋读回观测面（本表）；实现＝W4 FPGA-DD（`fpga_arr_load`·消费 STOR 拣选/头格式）＋W4 MCU-DD（借道写·消费两卷·不得自立流程变体）。

**配置持久化模式注（v0.8·承旧线模式·用户问「旧设计 CFG 写入方式」）**：MDR 页配置寄存器（`MDR_BASE_FTW`/`MDR_FM_GAIN`/`MDR_FREQ_MIN/MAX`/`MDR_PWR_MAX`/`MDR_BLANK_TMO_S`/`PROT_EN`/`RF_FB_EN`）＝**运行值面**——复位值＝构建常量默认；持久化＝**MCU 成功写后回写 DFlash 配置分区（同借道路径）＋boot 期回装**（旧线 RF_FB_EN 模式同款：「装载自 PART_CFG 偏移＋成功写由 MCU 回写数据闪存」——旧仓勘察确认 v1.27 **无 CFG_* 邮箱寄存器族**；MDR 线同构·**不设独立 CFG 寄存器窗**〔定谳〕）；配置分区布局与回装时序＝**ICD-STOR §4（v0.4 现行版·PART_CFG-MDR·12 字段映射表·含超时窗持久〔拍板㉑〕＋flags bit0 cal_stale〔拍板㉔-二1〕）**；**回写执行方式＝STOR §4 合并防抖回写（拍板㉔-一3·T_MERGE 200 ms NA 拟案·W4 可调·借道期喂狗纪律）**；`MDR_PWR_MAX` 下调成功→MCU 置位 cal_stale（HOST `STATUS0` bit15 镜像·`CAL_ACK` 清除〔ICD-HOST §6〕）。

**页边界注**：温度/母线电压/电流/RF 检波功率＝MCU 直采**不走 MBX**（ARCH §10 边界）；chirp 配置**不落 MBX**（CPW 全经并口·ARCH §10）；`MDR_STAT` 观测语义详表＝ICD-GHMDR §13。

## 7. 调试窗（复用）

D-01..D-15 与 AD9910 全表逐字承旧 §09/§16（进入/退出联锁·DSA 码域·IO_UPDATE 公共同源·退出不保持）；**变更仅两处**：TARGET 1（外部 SRAM）裁；TARGET 2（BRAM）区号重定义（补偿阵/插值表·组织与索引律＝ICD-STOR v0.1 §2·区号细表随 W4 FPGA-DD）。升级/装载禁止用途（D-05）不变。

## 8. 时序（复用）

A1..A6（维护交权）/B1..B3（复位装载·DONE 后 4 s 预算）/C1..C3（调试窗）逐字承旧 §06；超时值不变。

## 9. 交叉引用

| 主题 | 本卷 | 他卷 |
| --- | --- | --- |
| 软控流命令面（`soft on/off`/`freq`/`amp`/`read`/查询词族） | SOFT_*/MDR_CTRL_MODE 语义 | ICD-HOST（W2 ④·分层命令表） |
| 并口生产面 | 无 | ICD-GHMDR |
| DFlash 分区/阵文件格式/装载编排/拣选规则 | ARR 读回观测＋`fpga_arr_load` 拣选消费 | **ICD-STOR v0.1**（§1 分区/§2 阵文件/§3 拣选/§4 配置/§6 流程主真源） |
| 升级包/整镜像 | Golden 守卫/定向 | ICD-HOST＋SYS-64~67/MDR-70 |
| 五层映射（E=bit7 镜像 B） | STATUS0 | ARCH §7＋ICD-GHMDR §12 |

## 10. 维护约定

1. 本册与正本同轮连动（改 SYS/ARCH 邮箱面条款同轮落本册）；冲突走变更票（契约 NA 在场制）。
2. 平移重验四项（治理册 §6）未闭前，§1 球号列为待回填；A35t STA 两项挂 MDR-FPGA-01（W4）。
3. TC 真源制：W5 MBX 面用例依据＝本册＋SYS 对应行。

## 11. 修订

| 版本 | 说明 |
| --- | --- |
| 0.1 | 2026-12-10（NA·W2 交付物③·票 W2-ARCH-01·平移新版首册·登记＝治理册 §6）：①三类处置总表（100% 复用/裁除 ~30 MOT 址/重定义＋新写）；②硬线复用＋A35T 球号重定位登记；③共享 SPI/邮箱帧/维护·Golden·守卫逐字复用；④公共底座重定义（FPGA_STATE 枚举裁 PLAY/SWITCH/LOAD/ARM/PAUSE·STATUS0 位图重定义〔bit6 消隐·bit7 E 镜像 B〕·FAULT_LATCH 剪失步·CTRL_CMD 收缩至 1/3/4/7·新 PRODUCT_ID「MD」防错刷＋FRAME_STATUS）；⑤**MDR 页 0x0100..0x013F 逐址定谳**（CTRL_MODE 三态/SOFT 流/CTW32 基址吸附/gain/频窗域校验/PWR_MAX/超时窗/PROT_EN/补偿阵灌装会话〔提交＋待上电生效·拍板⑥a〕/LAST 回读/MDR_STAT 观测位组＋四计数）；⑥调试窗复用（裁 SRAM 目标）；`MBX_VER=0x0100` 换链。 |
| 0.2 | 2026-12-10（NA·BOOT 状态呈现精化轮·用户问询触发）：①`FPGA_STATE` **恢复码 5＝INIT**（重定义＝APP boot 内部初始化〔时钟/DDS 自举/阵装载/自检〕——v0.1 裁旧 LOAD 后留有「初始化期读什么」空洞·未定义码按 FAULT 规则会误伤在途读数）；②新增 **§4a BOOT 时序与镜像状态**（①Golden 载入〔邮箱不可达〕→②BOOT 窗采样 FORCE→低＝CFG 窗跳 APP→③INIT〔就绪位 0·写拒〕→④**IDLE＋就绪位 1→MCU 拉高 MCU_STAT_1**；高＝GOLDEN_MAINT；异常/NRST 路径）；③§4 增 **Golden 轻量邮箱注**（两镜像不同时运行·底层三件逻辑同源各自综合·寄存器图不共用〔0x0004 同址不同义·禁混读〕·完整轻量图＝W4 Golden DD 定谳点登记）。 |
| 0.3 | 2026-12-10（NA·FLASH 消费面澄清轮·用户问询触发）：§4a 表后补 **FLASH 消费面注**——`4=FLASH` 不入 BOOT 时序（BOOT＝配置控制器硬 MultiBoot·不经 DF_REQ/SPI 定向）；消费面＝运行期 DFlash 借道（A1..A6：IDLE→MAINT→〔DF_REQ↑〕FLASH→IDLE；MDR 消费时刻＝补偿阵文件/配置分区/升级暂存）；观测微妙处＝DF_REQ 高期间邮箱不可达→FLASH(4) 为 FSM 腿＋边界值·期后观测靠 STATUS0 镜像位（bit8/9/5/2）；§5 FPGA_STATE 行交叉引用同步。 |
| 0.4 | 2026-12-10（NA·枚举标签消歧轮·用户提议触发）：①码 4 标签 **FLASH → `DFLASH_BORROW`**（码值不变＝4——旧标签占住「闪存」泛词·与 PFlash/BOOT-CFG 领地混淆·真义＝「SPI 已交权 DFlash 借道中」；与 `DF_REQ`/借道/交权词汇族同源；不取「占用」＝歧义未消且与硬线 `BUSY` 撞义）；②**§0 陈旧裁码清单勘正**＝「码 1/2/5/10/11 裁」改为「码 1/2/10/11 裁＋码 5 重定义保留＝INIT」〔v0.2 恢复码 5 时 §0 漏改·本轮校对发现〕；§4a 注/§5 行同步更名（修订行 0.2/0.3 按 append-only 不改写）。 |
| 0.5 | 2026-12-10（NA·多字寄存器分配注轮·用户问询触发）：§6 表前增**多字寄存器地址分配注**——u32 值一律 2 字小端（低址＝低 16 位）：SOFT_FTW_X＝0x0101..02/Y＝03..04（FTW20 低 20 位·高 12 位写 0）·BASE_FTW_X＝0x0108..09/Y＝0A..0B（CTW32 全 32 位）·FREQ_MIN/MAX＝0x0111..12/13..14·ARR_ADDR＝0x011E..1F·LAST_FTW_X/Y＝0x0120..21/22..23；u16 值各 1 字；FTW20→DDS 域＝左移 12（ICD-GHMDR §5 同源）。消表内 X/Y 合行需读者自行拆分的歧义。 |
| 0.6 | 2026-12-10（NA·补偿阵生命周期注轮·用户问询触发）：§6 表后增**补偿阵生命周期注**——`ARR_*` 直接写目标＝shadow BRAM（分级缓冲·非 Flash·非生效阵）；三段＝灌装腿（会话→shadow）→持久化腿（提交通过落 DFlash 阵文件·执笔者＝W4 DD 定谳点登记）→生效腿（下次上电 INIT 从 DFlash 装生效 BRAM·§4a ③）——「重新上电生效」机制本体＝生效阵只在 boot 装载永不热切换；shadow/生效分体＝原子性；Null 防护态 bit3 联动 SYS-10。 |
| 0.7 | 2026-12-10（NA·持久化腿倾向登记轮·用户问询触发）：生命周期注持久化腿补 **NA 倾向＝MCU 借道回写**（旧线标定/阵文件同款路径——MAINT→DF_REQ 借道·MCU 作 SPI 主直写 DFlash·A1..A6 与 MCU 驱动血统 100% 复用·旧线多年验证；代价＝MCU 从自身缓冲写·与 shadow 验证副本存在二次拷贝点→靠 boot 期文件级 CRC 校验兜底〔Null 防护〕＋文件原子性〔双槽/commit 块·随 ICD-STOR 定谳〕；FPGA DFL 自写〔写状态机新设计·单一真源最干净〕保留为 W4 低成本升级选项）——终裁仍归 W4 DD（NA 在场）。 |
| 0.8 | 2026-12-10（NA·ARR 会话面裁撤与观测位增补轮·用户四部指令触发·拍板⑲）：①**`ARR_CTRL`〔0x011A〕/`ARR_STATUS`〔0x011B〕裁撤→RSV**（会话/提交/中止/待上电生效标志＝DFL 自写路线遗物；持久化腿 MCU 借道回写由 v0.7 倾向**转定谳**·DFL 自写案注销〔`fpga_dfl` 已裁〕）；Null 防护位迁 **`MDR_STAT` bit9**（复位默认 1·`ARR_VER` 写入＝清除锚）；`array?` 待生效位＝**MCU 侧比较法**。②**装载窗保留并收窄为 boot 装载腿专用**——`ARR_ADDR` 写＝新装载起点＋CRC 累积复位〔命令免设计〕·`ARR_DATA` 直推生效 BRAM（ARCH §11·数 ms）·`ARR_CRC` 重定义＝FPGA 对推入数据递增折叠 CRC16 回读（MCU 比对 DFlash 文件头 CRC）·`ARR_VER` 写＝装载完成声明；无 shadow 分级的坏阵窗口由 Null 门控＋可重推兜底。③生命周期注两腿化改写＋**流程真源指针**（编排主真源＝ICD-STOR 精简版·本册钉机制与寄存器面·W4 MCU-DD 消费）＋**配置持久化模式注**（旧线 RF_FB_EN 模式同构·无 CFG_* 寄存器族〔旧仓 v1.27 勘察确认〕·MDR 不设独立 CFG 寄存器窗〔定谳〕）。④`MDR_STAT` 增 **bit8=chirp 活动粘滞位**（拍板⑲ 翻转拍板⑯本子项·事后审计面·写 0 清——**HOST 轮询不作 chirp 生效判定路径**·生效判定＝FPGA 硬闭环；进度观测仍不做）·权限 R→R/W（写 0 清 bit8）。⑤§0 处置表/§5 NOTIFY 行/§9 交叉表同步。同轮跨册：SYS v0.27·ARCH v0.6·ICD-GHMDR v0.5·FMEA v0.10·纪要 v0.20（A4.16 第 10 条）。 |
| 0.9 | 2026-12-10（NA·生效腿翻转轮·用户问询「ARCH §11 有『MCU 读 DFlash 经窗灌入』定义吗·FPGA boot 应该不依赖 MCU 读 DFlash 写 BRAM」→拍板⑳ DFL 自主装载）：①**`ARR_ADDR`〔0x011E..0x011F〕/`ARR_DATA`〔0x0130..0x013F〕整体裁→RSV**——旧线零阵寄存器模式（v1.27 重核：§03「FPGA 自身作主访问数据闪存〔DFL 装载·默认 25 MHz〕不受 7.5 MHz 约束」冻结条款＋§06 B1..B3 RST_DONE 后自装载＋整包 CRC＋LOAD_STATUS）；v0.8 所留「装载窗＝boot 装载腿必需载体」系 ARCH v0.1 §9 裁 `fpga_dfl` 的下游推论（NA 起草决定·非用户拍板）——§9 本轮撤裁〔ARCH v0.7 `fpga_arr_load`〕后窗失去存在理由。②`ARR_CRC`/`ARR_VER` 改 **FPGA 自写只读观测**（boot 装载时算/自写·`array?` 单一真源）；`MDR_STAT` bit9 Null 清除锚改 **FPGA 自判**（装载 CRC 通过自清·非 MCU 写 `ARR_VER` 锚）。③§2 增 **FPGA 作主例外条款**（boot 阵装载期 25 MHz·互斥编排 W4 DD·MCU 保守等就绪位）；§4a ③ INIT 行随注；§0/多字注〔删 ARR_ADDR 条〕/§9 交叉表同步。④生命周期注生效腿重写＋流程真源指针更新（实现消费方增 W4 FPGA-DD）。同轮跨册：SYS v0.28（MDR-62 生效腿改写）·ARCH v0.7（`fpga_dfl` 撤裁＋§11 改写）·FMEA v0.11·纪要 v0.21（拍板⑳段·A4.16 第 11 条）。 |
| 0.10 | 2026-12-10（NA·ICD-STOR 落地消费轮·随 STOR v0.1 新册同轮·拍板㉑）：①`ARR_CRC` 行精确化＝STOR §2 `body_crc16` 单一真源（CRC-16/CCITT-FALSE·8192 B 阵体）；②生命周期注原子性定谳回填（**单槽＋Null 语义〔拍板㉑〕**·STOR §1/§2 已定谳）＋拣选指针精确化（§3·单槽·分区表驱动）；③流程真源指针精确化至 **STOR v0.1 §6a**（九步·强制备份＋对账链〔写后读回校验＋重启 `ARR_VER` 对账·不对账不算成功〕）；④**`MDR_BLANK_TMO_S` 持久性定谳落条**（拍板㉑：成功写→MCU 回写 PART_CFG-MDR〔STOR §4〕＋boot 回装·校验败→构建常量兜底——O3 残余开口「运行时覆盖存续性」就此收口）；⑤配置持久化注/§5 DBG_TARGET=2/§7 调试窗/0x0130 行/§9 交叉表指针同步至 STOR 实章；⑥正本关联增 ICD-STOR v0.1。同轮跨册：ICD-STOR v0.1（新册）·FMEA v0.12·治理册 v1.2（承袭登记行）·纪要 v0.22（拍板㉑段·A4.16 第 12 条）。 |
| 0.11 | 2026-12-10（NA·拍板㉔ 八点评审批·用户评审 8 项＋撤 ENG 架构问询两轮裁定）：①**`MDR_CTRL_MODE` 撤 ENG(2) 两态化**（0=HW 复位默认/1=SW——工程/维护许可迁**维护会话**承载〔§4 MAINT_CMD＋ICD-HOST §7·SW-24 挂会话进入〕·织物仲裁＝MAINT(3)/DFLASH_BORROW(4) 零改动·三面正交；旧仓 FPGA-DD §4 主状态机核对＝旧线只有 MAINT/FLASH 维护态无 ENG——ENG 系 W2 NA 增设冗余概念·用户问询「不追加 ENG 简化状态机」触发撤销）；②SOFT_FTW/ACW 行生效域改**两态均可**（删「SW 态」限定——与 CTRL_MODE 注「0=HW 双控共存」自相矛盾·拍板㉔-一2）；③PROT_EN bit2 欠压→**电压类（欠压＋过压）**（FAULT_LATCH 软位 bit10/bit12 同受门控·SYS MDR-05 一类口径·拍板㉔-一1）；④§2 增**装载期隔离**注（MCU 无 DFlash 直连通路·从口装载期不服务/写拒·就绪门＝MDR_STAT bit0·MDR-FPGA-01 重验项③·拍板㉔-二2）。同轮跨册：SYS v0.29（MDR-03 变更票）·ARCH v0.8·ICD-HOST v0.5·ICD-STOR v0.4·FMEA v0.17·纪要 v0.27（拍板㉔段·A4.16 第 16 条）。 |
| 0.12 | 2026-12-10（NA·**G2 指针复核轮**·票 W2-ARCH-01 注册余项〔MBX 指针复核〕·语义零变化）：①STOR 指针三处 sweep v0.1→**v0.4 现行版**（正本关联/流程真源指针 §6a/配置持久化注 §4）；②`STATUS0`（0x0003）bit10..15 MCU 写入位族注——**主机侧位语义真源＝ICD-HOST §5 0x0100**（USB 会话/令牌/调试/限功率/阵标定/cal_stale·HOST 直答不经 MBX·FPGA 不消费·W4 禁按旧线位义自拟）；③配置持久化注补**回写执行方式＝STOR §4 合并防抖**（拍板㉔-一3·T_MERGE）＋**cal_stale 置位/清除链**（PWR_MAX 下调置位·`CAL_ACK` 清除·HOST STATUS0 bit15 镜像）；④正本关联 SYS v0.30（G2 随注收口·对本册零语义影响）。 |
| 0.13 | 2026-12-10（NA·**G2 冻结轮**·拍板㉕ 用户裁定「可以冻结」）：卷首 **✅G2 冻结块**（此后修改走变更票＋A4.16）；卷内容零变化。W2-ARCH-01 就此关票（G2 达成）。 |
| 0.14 | 2026-12-10（NA·**拍板㉛ 变更票落地轮**·用户裁定「拟案七项全通过」·**G2 冻结后修订第 1 笔**·通道＝用户批准变更票·票面＝DD_FPGA-04 §10 拟案 1+2+3+7）：①**FRAME_STATUS(0x000D) 细目回填**（低 8 位粘滞标志〔bit0 非法命令/bit1 奇 LEN/bit2 越界/bit3 中途撤 CS/bit4 配置域外拒写/bit5 语义 nack 含 INIT 写拒〕＋高 8 位饱和帧错计数·写 0 清·访问 R→R/W）；②**ERR_FLAGS(0x000E) RSV 槽启用**（bit0/1/2＝err_df_req_illegal/err_maint_reject/err_debug_reject·写 0 清·0x000F 保持 RSV）；③**MDR_STAT bit10＝part_cfg_default**（粘滞·写 0 清·STOR §4 D-4 观测面落定）＋写语义句改 W0C 粘滞组口径（bit2..5/8/10）；④**§6 表行 BASE_FTW 勘误**（0x0108..010B/010C..010F 各 4 字→X=0x0108..0109/Y=0x010A..010B·承多字注 u32=2 字法）。MDR 页其余逐址定义零改写。 |
| 0.15 | 2026-12-11（NA·**勘正变更票 CHG-ICD-MBX-01**·用户批准「同意修复」·三性检查纪要 P1-1/P2-3 兑现·**G2 冻结后修订第 2 笔**·A4.16 最小触发）：①**文首主号漏升勘正**（0.13→0.14 漏账补正·本批顺升 0.15——修订表为真源·语义零变化）；②**§5 0x0010 `CTRL_CMD` 行补「写后下一拍自清回 0（脉冲语义）」注**——语义真源＝DD_FPGA-04 §4.3.3 G4 已批面（`fpga_mbx_reg_file` 落码「EXEC→OK 单拍窗」已按此实现）·契约回填非新拟。纪要＝[`reviews/20-FPGA/2026-12-11_REV_NEW-ARCH-FPGA-DD三性检查与上游对表纪要_v0.1.md`](../../../reviews/20-FPGA/2026-12-11_REV_NEW-ARCH-FPGA-DD三性检查与上游对表纪要_v0.1.md)。 |
