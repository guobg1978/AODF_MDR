# DD · FPGA-SYN 同步与 IO_UPDATE（MDR 流模式·开篇）

日期：2026-12-11 · **版本 0.10**（0.9＝G4 冻结轮·冻结版终态·0.10＝变更票 CHG-FPGA-DD-01 断锚随注·详修订行） · 类型：`DD`  
模块：**FPGA-SYN**（英文：Sync & IO_UPDATE·中文：同步与 IO_UPDATE；目录 `02`）·例化 `u_syn`·建议源文件 `aodf_syn.v`  
状态：**G4 已冻结 v0.10**（2026-12-11·冻结版终态·**原样平移**·v0.10＝变更票随注修订零语义·W4-FPGA-01 票第 5 件·README 起草序 00→04→01→13→**02**→05→06→07→10）

> **🔒 G4 冻结块（2026-12-11·NA 在场制·用户指令「开 G4 冻结轮」·检查单八项全过）**：本册至此**冻结＝版终态 v0.9**——正文/端口/参数/时序标量不再修改；此后任何修改＝**变更票＋A4.16**；开口 T-row 开项（02-T2 残余 W3／02-T5 变更票 05-T5／02-T6 挂票 HW-DD／02-T7 W6·O14）维持随票面推进·**冻结不闭票**。真源＝[G4 冻结检查单 v0.1](../2026-12-11_G4_FPGA-DD冻结检查单_v0.1.md)。〔**v0.10＝变更票 CHG-FPGA-DD-01 随注修订**（2026-12-11·用户批准「同意修复」·正本关联 SYS-43 断锚随注·零语义零标量·冻结版现态 v0.10）〕

> **平移登记锚（硬·治理册 §6）**：旧仓 [`Cursor/specs/20-模块详细设计/FPGA/02-同步与IO_UPDATE/2026-09-29_DD_FPGA-SYN-同步与IO_UPDATE_v0.1.md`]（**文内 v0.8.1**·456 行·SYN-T1..T5 全关·G1 文档门通过·`E:\Project\Laser\AODF` @`d06fd7c` 只读）——**原样平移**（FPGA README 册集表 02 行：「同步与 IO_UPDATE v0.1（31 KB）｜`fpga_dds_ioupd`（复用底座）」）。伴生件（旧 `DD_FPGA-SYN-断言清单 v0.2`／`设计FMEA v0.2`）＝三件套素材·随册后补（02-T1）。**勘察原件不入库**。

**正本关联**：[SYS-MDR](../../../00-系统需求/2026-12-08_SYS_MDR系统需求清单.md) **v0.31**（G1 冻·MDR-15 运行期 IO_UPDATE=0 拍／FPGA-26 双轴 IO_UPDATE 偏差 ≤1 SYSCLK〔均冻〕·SYS-43 射频面〔旧仓历史锚·本仓 SYS v0.31 无对应行·〔v0.10 断锚随注〕·语义承接＝MDR-05/06＋MDR-15〕）·[ARCH-MDR](../../../15-系统架构设计/2026-12-09_ARCH_MDR系统架构.md) **v0.9**（G2 冻·§9 复用底座 `fpga_dds_ioupd`／§6 时钟诊断失锁链／§7 五层）·FMEA 摘要 **v0.18**（MDR-15/FPGA-26 两行）·[ICD-GHMDR](../../../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-GHMDR-GH并口协议_v0.1.md) **v0.7**（G2 冻·双轴同拍 ≤1 SYSCLK·chirp 起扫互差另限 §7）·[ICD-MBX](../../../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-MBX-MCU与FPGA邮箱与硬线_v0.1.md) **v0.14**（FAULT_LATCH bit6=`lat_sync_fail`／调试窗 D-01..D-15 公共同源 IO_UPDATE·退出不保持）·[DD_FPGA-00](../00-顶层与时钟域/2026-12-10_DD_FPGA-00-顶层架构与主状态机_v0.1.md) **v0.16**（§5.4.3 引脚组·§5.5 `u_syn` 域行·时钟域表）·[DD_FPGA-01](../01-DDS直通与消隐/2026-12-11_DD_FPGA-01-DDS直通与消隐_v0.1.md) **v0.13**（**本册主对端**·§9.1 `C_SYNC`／§9.2 SPI_BOOT／§9.4 运行期重写／§9.5 握手／§9.6 调试／§11 端口）·[DD_FPGA-13](../13-chirp自步进/2026-12-11_DD_FPGA-13-chirp自步进_v0.1.md) **v0.6**（零交互见·§0）·票 MDR-FPGA-01（重验四项）。

> **✅ G2 冻结块消费声明**：本册消费 SYS v0.30/ARCH v0.9/GHMDR v0.6/MBX v0.14 已冻卷——**零私改冻结标量**；发现冻结面与本册冲突＝变更票＋A4.16（承门禁广播）。**G4 冻结前＝本册在册可修；G4 冻结后＝变更票＋A4.16**。
> **三件套制**（FPGA README）：本册＝DD 正文；`断言清单`＋`设计 FMEA`＝**已补（三件套轮 2026-12-11·02-T1 收口）**——[设计 FMEA v0.1](./2026-12-11_DD_FPGA-02-同步与IO_UPDATE-设计FMEA_v0.1.md)（旧 SYN FMEA v0.2 底稿·八项 RPN≥100 复验映射沿旧号＋新线 T02-19 盲窗必做）＋[断言清单 v0.1](./2026-12-11_DD_FPGA-02-同步与IO_UPDATE-断言清单_v0.1.md)（必做九行）。旧仓 `.xlsx` 伴随表不迁移。**联仿向量件**＝[联仿向量 v0.1](./2026-12-11_DD_FPGA-02-同步与IO_UPDATE-联仿向量_v0.1.md)（联仿轮 2026-12-11·必做八用例·**02-T3 收口载体**·G4 前齐·方案真源＝[PLAN 联仿方案 v0.1](../2026-12-11_PLAN_FPGA-联仿方案_v0.1.md)）。
> **器件手册真源（只读·勘察原件不入库）**：AD9910 Rev.E＝旧仓 `RF/DDS/AD9910.pdf` @d06fd7c（**Table 26**＝Multichip Sync 寄存器真源）；AN-1580（三要素方法论）。本册摘录为工程意图·实现以手册页为准。

> **冻结注（承旧 2026-10-09/旧 ARCH §6.1·逐字平移）**：AD9910 片内 PLL **真正旁路**（CFR3 bit8=0）；**禁止**用 `LMK_PLL_OK`＋`DDS_1V8_OK` 推断 DDS PLL 已锁（`LMK_PLL_OK` 入 FLT·05 册失锁链消费面）。片间诊断真源＝板级 **`DDSX_SYNC_ERR`/`DDSY_SYNC_ERR`**（FPGA 内逻辑网名 `sync_smp_err_x`/`sync_smp_err_y`）。旧 `dds_lock_ok_i` 球脚**废止**作真源。

---

## 0. 模块定位

| 项 | 内容 |
| --- | --- |
| 主名 | **FPGA-SYN**（英文：Sync & IO_UPDATE） |
| 例化 | `u_syn`；建议源文件 `aodf_syn.v` |
| 时钟 / 复位 | `clk_play`=**100 MHz** / `rst_play`（与播出域同·00 册 §5.5 已钉；异步断言、播出域同步释放） |
| 所属面 | **配置 / 同步面**（不上拍流热路径；门控**运行时**公共 `IO_UPDATE`——拍流本身不经 IO_UPDATE〔MDR-15：并口 bypass 缓冲·相位连续零漂移〕） |
| 成对 | FPGA-DDS 01 册（`cfg_fsm`/`spi_cfg`〔`fpga_dds_spi_boot` 底座〕/直通管线）· FPGA-TOP 00 册（`mmcm_locked`→`ref_clk_ok` 真源）· FPGA-IOC 06 册（脚与球号·1.8 V 岛边界）· FPGA-CHIRP 13 册（**零交互**·见下互见声明）· HW-DD（1.8 V 同步岛／ADCLK846 等长·板级面＝W3 layout 承载） |

旧称 `FPGA-02` 仅目录号；对外只用 **FPGA-SYN**。

**拆夹契约（冻结·平移正主登记）**：旧线本册为 DDS §7.1.4 拆出真源，曾留「一期 RTL 暂放 `u_dds` 内同册实现」过渡条款——**新线裁除该条款**（无过渡阶段·00 册 §5.5 已钉 `u_syn` 独立例化行）；01 册 §9.5 握手指针＝本册入口（01 册 v0.5 联签随批把指针转实口·§4.3）。DDS 侧仅保留 `C_SYNC` 等待语义与 §9.5 口线（承旧拆夹惯例的镜像面）。

**互见声明（13 册 §4「02 册起草时互见」义务兑现）**：chirp 步进发射**不经 IO_UPDATE**（并口 bypass 缓冲·MDR-15·01 册 §2 已担）——本册与 13 册**零交**（全树资源叠放账除外·00 册 §8）；13 册侧「02 册（待开·指针）」字样随其下轮轻补（02-T8）。

## 1. 设计目标（一期·承旧五项）

1. 实现多片 Sync 规程状态机 **`SY_FSM`**（子块名 `sync_agent`）。  
2. 经 01 册 `spi_cfg`（`fpga_dds_spi_boot` 底座）写双片 Multichip Sync 寄存器（手册地址 **`0x0A`**）；本模块**不**另立 SPI 主机。  
3. 采样双轴 **SYNC_SMP_ERR**（同步采样校验错脚），步进 receiver delay 直至对齐或失败。  
4. 产出 `sync_ok` / `sync_busy` / `sync_fail` / `err_dds_sync`，以及运行时公共 **`IO_UPDATE` 门控** `ioupd_allow`；**公共同源 `IO_UPDATE` 引脚由本册驱动**（新线引脚主责定谳·§5）。  
5. 与 IOC 06 册对齐：1.8 V Sync 岛不进控制 Bank；进 FPGA 的仅为 3.3 V CMOS 错脚（双 FF 后入本册）。

## 2. 非目标（本册·承旧 MDR 化）

- 直通管线拍流 / chirp 步进 / DSA / Manual OSK 时序（→ **01 册 / 13 册**）  
- SPI 位级主机与 SPI_BOOT（→ 01 册 `spi_cfg`）  
- 1 GHz REFCLK：LMK CLKout2/0 LVDS→双 AD9910；ADCLK846 **仅 Sync**（OUT5/OUT3）等长（→ **HW-DD**·板级面＝W3 layout 承载·必要对证挂票）  
- 球脚编号与 xdc（→ **06 册**）  
- 产生 `ref_clk_ok`（→ 00 册时钟树；本模块只消费·真源＝`mmcm_locked`）  
- 清射频使能/出光禁令的最终门闩（→ **05 册**；本模块置 `err_dds_sync` 旁证·`cfg_fsm` 按 `C_FAULT_SYNC` 停机、A 层消隐由 00/01 册执行）

## 3. 职责边界

| 角色 | 做 | 不做 |
| --- | --- | --- |
| `sync_agent`（本模块） | Sync 规程状态机；读 `SYNC_SMP_ERR`（双 FF 后）；请求片内 sync delay / validation delay（经 SPI 请求）；产出 `sync_ok` / `ioupd_allow`；**公共同源 `IO_UPDATE` 引脚单点驱动与授权门** | 驱动 ADCLK846 模拟；直通拍流/chirp 时序；替代 `ref_clk_ok`；自建 SPI 主机 |
| `spi_cfg`（01 册） | 响应 Sync 期寄存器写（**`0x0A`**·仲裁优先级高于调试）；SPI_BOOT 与运行期重写的总线执行 | 自行判定 Sync 成功；驱动 IO_UPDATE 引脚（新线归本册） |
| `cfg_fsm`（01 册） | `C_SYNC` 发 `sync_start`、计重试（16·P_N_SYNC_RETRY 属 01 册·本册旁证）、进 `C_OK` / `C_FAULT_SYNC` | 细节 delay 搜索 |
| HW-DD / W3 layout | 1 GHz REFCLK（CLKout2/0）等长；846 Sync OUT5/OUT3；LVDS；`DDSX/Y_SYNC_ERR` 板级网 | — |

## 4. 模块对外端口总表（相对 `u_syn`）

时钟 / 复位：`clk_play`（100 MHz）、`rst_play`（高有效；异步断言、本域同步释放）。  
球脚归属 06 册；下表为逻辑边界。

### 4.1 时钟与复位

| 信号 | 方向 | 位宽 | 有效方式 | 复位默认 | 说明 |
| --- | --- | --- | --- | --- | --- |
| `clk_play` | 入 | 1 | 时钟 | — | 播出域 100 MHz |
| `rst_play` | 入 | 1 | 高=复位 | 顶层释放前视为 1 | 分域复位（00 册 §5.5） |

### 4.2 与 TOP / 时钟指示

| 信号 | 方向 | 位宽 | 有效方式 | 复位默认 | 说明 |
| --- | --- | --- | --- | --- | --- |
| `ref_clk_ok` | 入←TOP | 1 | 高=MMCM 已锁（**复位释放门闩镜像**·v0.2 定谳） | 期望 0 | **真源＝`mmcm_locked`（片内·00 册 §3.5 复位树脸·释放含滞回驻留 `P_T_LOCK_DWELL`〔00 册 v0.11〕）**〔板级旁证 `FPGA_MMCM_OK`〕；语义＝`rst_play` 释放门闩事实——门闩已释放 ⇔ 本口为高；运行中掉低＝与 `rst_play` 异步断言**同事件**（§7 失锁两分类·Class 1）。本册仅作 `SY_IDLE`→`SY_PROG` 启动门·**不设独立再同步器**（再同步结构性冗余：任何采样见 0 时 `rst_play` 已断言〔00 册 §3.5「未锁定两域保持复位」不变量〕）；板级 Sync 错脚为 `DDSX/Y_SYNC_ERR`（§4.4） |

### 4.3 与 FPGA-DDS 01 册（`cfg_fsm` / `spi_cfg` / 执行器）

| 信号 | 方向 | 位宽 | 有效方式 | 复位默认 | 说明 |
| --- | --- | --- | --- | --- | --- |
| `sync_start` | 入←01 册 | 1 | 高=请求一次 Sync 会话 | **0** | 仅 `C_SYNC`（及显式重配）置位 |
| `sync_busy` | 出→01 册 | 1 | 高=规程进行中 | **0** | — |
| `sync_ok` | 出→01 册 | 1 | 高=双片已对齐（粘滞至失锁/重配） | **0** | 门控 `ioupd_allow` |
| `sync_fail` | 出→01 册 | 1 | 单周期或粘滞至下轮 | **0** | 本轮失败；`cfg_fsm` 计重试 |
| `ioupd_allow` | 出→01 册 | 1 | 高=允许**运行时**公共 `IO_UPDATE` | **0** | 见 §5；01 册 §9.4 重写与 §9.6 调试写后消费 |
| `err_dds_sync` | 出→01/05 册·MBX 面 | 1 | **粘滞电平**（v0.1 定谳） | **0** | `SY_FAIL` 或运行失锁置 1·复位清·`sync_start` 不自动清；旁证消费＝05 册认领（MBX `FAULT_LATCH` bit6=`lat_sync_fail` 链·ICD-MBX §5）；**载荷＝Class 2（运行期 ERR 失锁）**——Class 1（mmcm 掉锁）路径不产生也不可达（本体在 `rst_play` 域·复位即清·可见性归系统级失锁链·§7） |
| `ioupd_req` | 入←01 册 | 1 | 单拍脉冲=请求一次运行时公共 UPDATE | 0 | 01 册 §9.4 运行期基址/gain 重写与 §9.6 `DG_IOUPD` 写后；授权门＝`ioupd_allow`（§5） |
| `ioupd_cfg_req` | 入←01 册 `spi_cfg` | 1 | 单拍脉冲=请求一次**配置类**公共 UPDATE | 0 | **本册新口（01 册 v0.5 联签增补）**：SPI_BOOT 阶段 A CFR1 批末·上电例外窗本册代打（§5/§8.2）——01 册 §9.2 措辞随注 |
| `sync_spi_req` | 出→01 册 `spi_cfg` | 1 | 高=请求一笔；保持至完成 | **0** | 详见 §8.3；别名 `spi_syn_req` |
| `sync_spi_axis` | 出→01 册 | 2 | 轴选 `01`/`10`/`11` | `00` | §8.3（方案甲 PROG/ADJUST 用 `11`） |
| `sync_spi_addr` | 出→01 册 | 8 | 串口地址 | 0 | Sync 配置恒 `0x0A` |
| `sync_spi_wdata` | 出→01 册 | 32 | X 轴写数据 | 0 | §8.1 |
| `sync_spi_wdata_y` | 出→01 册 | 32 | Y 轴写数据（可与 X 不同） | 0 | §8.1 |
| `sync_spi_bytes` | 出→01 册 | 3 | 字节数 | 0 | 恒 4 |
| `sync_spi_ioupd` | 出→01 册 | 1 | 高=本笔批末须公共 UPDATE | **0** | done 后本册自打引脚（§8.3 注） |
| `sync_spi_done` | 入←01 册 | 1 | **单周期脉冲＝总线事务完成** | 0 | **新线语义精化**：不含引脚脉冲（IO_UPDATE 引脚主责本册·done 后本册按 `sync_spi_ioupd` 标志自打）——旧「含约定的 UPDATE」措辞随引脚归属随改〔01 册 v0.5 联签〕 |
| `sync_spi_err` | 入←01 册 | 1 | 高=本笔失败 | 0 | → `SY_FAIL` |

> **说明**：口名与旧线 DDS §5 互联表统一为 `sync_spi_*`（`spi_syn_*` 仅别名·禁两套语义）。公共同源 `IO_UPDATE` **物理脚**由本册驱动（§4.4/§5·新线定谳——旧线在 `spi_cfg`·随 00 册 §5.4.3「IO_UPDATE…02 册」与 01 册 §11.3「引脚在 02 册」指针落定）。

### 4.4 器件侧（经 IOC 06 册）

| 信号 | 方向 | 位宽 | 有效方式 | 复位默认 | 说明 |
| --- | --- | --- | --- | --- | --- |
| `sync_smp_err_x` / `sync_smp_err_y` | 入←pad | 1+1 | 高=SYNC_SMP_ERR（同步采样校验错） | — | 板级网名 `DDSX/Y_SYNC_ERR`（冻结注真源）；1.8 V 岛经缓冲 3.3 V CMOS 入；**双 FF 本体在本册**（对齐 01 册捕获面先例·06 册只管脚与 IOSTANDARD） |
| `ioupd`（IO_UPDATE 引脚） | **出** | 1 | 高脉冲=提交双片 I/O 缓冲寄存器 | 0 | **双片公共同源单网**（一块 FPGA 脚·禁分轴独立 UPDATE 脚·00 册 §5.4.3「禁止分轴乱序」）；IOB 单寄存·脉宽 1 `clk_play` 拍＝10 ns（≥手册最短脉宽·06 册 STA 旁证） |

## 5. `IO_UPDATE` 门控（D4-A / FPGA-36·MDR-15 / FPGA-26）

| 窗口 | 是否允许公共 `IO_UPDATE` | 授权路径 |
| --- | --- | --- |
| `C_SPI`（SPI_BOOT·属 01 册） | **允许**（配置装载；此时尚未 `sync_ok`，属**上电例外**） | `ioupd_cfg_req`（01 册 §9.2 阶段 A 批末·本册代打） |
| `C_SYNC` / `sync_agent` 规程进行中 | **仅** Sync 规程所需的配置类 UPDATE（本册批末自打）；`ioupd_allow=0` | `sync_spi_ioupd`＋`sync_spi_done` |
| `C_OK` 且 `sync_ok=1` | **允许**运行时 UPDATE（`ioupd_allow=1`） | `ioupd_req` ∧ `ioupd_allow` |
| `sync_ok=0`（失锁/未同步） | **禁止**运行时 UPDATE；出光禁令＝`cfg_fsm` 态门＋A 层消隐（00/01 册·本册产 `err_dds_sync` 旁证） | — |

**MDR-15 澄清注**：运行期「禁 UPDATE」禁的是**运行时类脉冲**（重写/调试写后）；直通拍流本身**零 IO_UPDATE 需求**（并口 bypass 缓冲·相位连续无漂移·MDR-15 冻）——无 IO_UPDATE 侧泄径；01 册 §9.4 运行期重写在消隐窗或受理点执行（机理安全＝脉冲只提交缓冲寄存器、不扰拍流）。

物理偏斜目标：双轴（双片）`IO_UPDATE` ≤ `P_IOUPD_SKEW`（**1** 个 SYSCLK〔SYS FPGA-26 冻〕）。**禁止**分轴独立 UPDATE 脚——新线结构化禁令＝引脚唯一驱动点在本册·**公共同源单网**（两片同网·FPGA 侧零分轴可能）；分轴串口（方案甲）允许两片 **同时写** `0x0A`，批末仍 **恰好 1** 次公共更新。

**「对齐引擎」定谳（新线措辞·01 册 §2 指针兑现）**：＝**单源 IOB 单寄存**（1 `clk_play` 拍脉宽）＋**三源授权门**（§5 表）＋**窗纪律**（`ioupd_allow` 粘滞门控）。双片采样偏斜＝PCB 网残余＋两片 SYSCLK 相位（MCS 对齐后同相）——≤1 SYSCLK 由 MCS 面（§7/§8）与板级等长（HW-DD）共同保证；FPGA 侧 STA/IOB 约束归 06 册（02-T4·MDR-FPGA-01① 同轮）。

## 6. 本模块内部连接

```mermaid
flowchart LR
  CFG["01 册 spi_cfg"]
  RX["01 册直通管线（运行期重写执行器）"]
  AD["双片 AD9910"]
  IOC["IOC 同步采样错入（06 册脚面）"]

  subgraph syn["FPGA-SYN sync_agent"]
    SY["SY_FSM 同步规程"]
    IOP["IO_UPDATE 授权门＋IOB 驱动"]
  end

  CFG -->|"sync_start"| SY
  SY -->|"sync_spi_req 写 0x0A"| CFG
  CFG -->|"sync_spi_done / sync_spi_err"| SY
  SY -->|"sync_ok / sync_busy / sync_fail"| CFG
  SY -->|"ioupd_allow"| RX
  RX -->|"ioupd_req"| IOP
  CFG -->|"ioupd_cfg_req（boot 批末）"| IOP
  SY -->|"sync 批末（done∧ioupd）"| IOP
  IOP -->|"ioupd 公共同源单网"| AD
  IOC -->|"sync_smp_err_x/y（双 FF 后）"| SY
  AD -->|"SYNC_SMP_ERR"| IOC
```

### 6.1 子块互联信号表（A3.11）

本模块仅一个平级子块 **`sync_agent`（`SY_FSM`）＋IO_UPDATE 授权门/驱动**（授权门为实现级逻辑·§6.2 判定不升平级子块）。下表按「边界 ↔ 子块」逐网列出：

| 逻辑名 | 源 → 宿 | 位宽 | 有效方式 | 复位默认 | 时钟域 | 说明 |
| --- | --- | --- | --- | --- | --- | --- |
| `clk_play` | TOP → `sync_agent` | 1 | 时钟 | — | `clk_play` | 100 MHz |
| `rst_play` | TOP → `sync_agent` | 1 | 高=复位 | 1（释放前） | 异步入/本域释放 | — |
| `ref_clk_ok` | TOP → `sync_agent` | 1 | 高＝MMCM 已锁 | 0 | `clk_play`（已同步） | 真源 `mmcm_locked`；失锁清 `sync_ok` |
| `sync_start` | 01 册 `cfg_fsm` → `sync_agent` | 1 | 高=启动会话 | **0** | `clk_play` | 仅 `C_SYNC`/重配 |
| `sync_busy` | `sync_agent` → 01 册 | 1 | 高=规程中 | **0** | 同左 | — |
| `sync_ok` | `sync_agent` → 01 册 | 1 | 高=已对齐（粘滞） | **0** | 同左 | 门控旁证 |
| `sync_fail` | `sync_agent` → 01 册 | 1 | 脉冲或粘滞至下轮 | **0** | 同左 | 计重试 |
| `ioupd_allow` | `sync_agent` → 01 册执行器 | 1 | 高=允许运行时公共 UPDATE | **0** | 同左 | §5 |
| `err_dds_sync` | `sync_agent` → 01/05 册·MBX 面 | 1 | 粘滞电平 | **0** | `clk_play`（跨域 2FF 出·§11） | 失败/失锁旁证 |
| `ioupd_req` | 01 册 → 授权门 | 1 | 单拍脉冲 | 0 | 同左 | 运行时类·须 ∧`ioupd_allow` |
| `ioupd_cfg_req` | 01 册 `spi_cfg` → 授权门 | 1 | 单拍脉冲 | 0 | 同左 | 配置类·上电例外 |
| `sync_spi_req` | `sync_agent` → 01 册 `spi_cfg` | 1 | 高=请求一笔 | **0** | 同左 | §8.3 |
| `sync_spi_axis` | `sync_agent` → `spi_cfg` | 2 | 轴选编码 | `00` | 同左 | `01`/`10`/`11` |
| `sync_spi_addr` | `sync_agent` → `spi_cfg` | 8 | 串口地址 | 0 | 同左 | 恒 **`0x0A`** |
| `sync_spi_wdata` | `sync_agent` → `spi_cfg` | 32 | X 轴写数据 | 0 | 同左 | §8.1 |
| `sync_spi_wdata_y` | `sync_agent` → `spi_cfg` | 32 | Y 轴写数据 | 0 | 同左 | §8.1 |
| `sync_spi_bytes` | `sync_agent` → `spi_cfg` | 3 | 字节数 | 0 | 同左 | 恒 **4** |
| `sync_spi_ioupd` | `sync_agent` → `spi_cfg` | 1 | 高=批末须公共 UPDATE | **0** | 同左 | done 后本册自打引脚 |
| `sync_spi_done` | `spi_cfg` → `sync_agent` | 1 | 单周期脉冲＝总线完成 | 0 | 同左 | §8.3 语义精化注 |
| `sync_spi_err` | `spi_cfg` → `sync_agent` | 1 | 高=本笔失败 | 0 | 同左 | → `SY_FAIL` |
| `sync_smp_err_x/y` | pad → `sync_agent` | 1+1 | 高=采样校验错 | — | 异步→**双 FF（本册）**→`clk_play` | §4.4·06 册脚面 |
| `ioupd`（引脚） | 授权门 → pad | 1 | 高脉冲 | 0 | `clk_play`·IOB 寄存 | 公共同源单网 |

**主路径信号流（上电 Sync）**：`ref_clk_ok` ∧ `sync_start` → `SY_PROG`（经 `sync_spi_*` 写双片 `0x0A`）→ 批末自打公共 `IO_UPDATE` → `SY_VALIDATE`（采 ERR）→ 可选 `SY_ADJUST` → `SY_OK`（`sync_ok=1`，`ioupd_allow=1`）或 `SY_FAIL`（`sync_fail`/`err_dds_sync`）。  
**运行中失锁流**：`sync_ok=1` 后 ERR 或 `ref_clk_ok=0` → 清 `sync_ok`/`ioupd_allow`，置 `err_dds_sync`。

### 6.2 子块粒度判定（A3.12）

| 子块 | 判定 | 理由 |
| --- | --- | --- |
| `sync_agent`（`SY_FSM`） | **保持不拆分** | 单一主责＝多片 Sync 规程 + `ioupd_allow`＋引脚授权门；SPI 位级主机不在本块（委托 01 册 `spi_cfg`）；内部仅计数/组字/粘滞/单拍脉冲，属实现叶，**禁止**升为平级子块充数 |

二期若出现「独立 validation 引擎」或「分轴独立 delay 搜索」需求，再拆夹并升版；一期不拆。

## 7. 规程意图（FPGA-36·承旧）

前提：`ref_clk_ok=1`；双片已过 `MASTER_RESET` 与 SPI_BOOT（01 册 §9.1 `C_RESET`/`C_SPI`·Manual OSK 低、并行/FM gain 等已写）；全程消隐（MDR-53 复位默认＋A 层）。

1. 经 SPI 写双片 **Multichip Sync** 寄存器（手册 **`0x0A`**）：同步接收使能、input sync receiver delay、sync state preset（双片默认相同）、sync validation delay（默认意图 **4** @1 GHz ≈300 ps·参数 `P_SYNC_VAL_DLY`）。  
2. 确认 CFR2 **未**禁 validation（§8.2·`P_CFR2_BOOT` 已满足）。  
3. 等待硬件 Master SYNC_OUT→ADCLK846→双 SYNC_IN 稳定；**过 `P_T_SYNC_SAMPLE` 盲窗后**采样 `sync_smp_err_x/y`（双 FF 后·§8.4 C——盲窗＝每次装载/步进后 ERR 未生效期·防采旧值无谓跳步）。  
4. 若任一侧 ERR=1：在 `P_SYNC_DLY_MAX`（默认 **31**）内步进调整 receiver delay 并重试 validation；每步批末公共 UPDATE（本册自打）。  
5. 双轴 ERR 均为 0 并保持 `P_T_SYNC_STABLE`（默认 **10 µs**）→ 置 `sync_ok=1`、`ioupd_allow=1`。  
6. 超时或 delay 耗尽 → `sync_fail`；`cfg_fsm` 重试至 `P_N_SYNC_RETRY`（16·属 01 册）；耗尽 → `C_FAULT_SYNC` 并按五层门控停机（出光禁令由 FSM 态＋A 层消隐执行·清使能最终门闩归 05 册）。

**运行中失锁两分类（v0.2 勘正·用户指正）**：  
**Class 1＝`mmcm_locked` 掉锁（v0.4 随 00 册 v0.11 两相语义精化）**：**上电释放相**＝滞回门闩——2FF 后连续高满 `P_T_LOCK_DWELL`（默认 32 参考钟≈320 ns·域 16..64）才释放复位（防 MMCME2 锁定边界毛刺误释放·本册启动门消费的即稳定锁事实）；**运行相**＝功能域复位照旧（00 册 §3.5 不变量→`rst_play`/`rst_sys` 异步断言·`clk_play` 全域含本册 `sync_ok`/`ioupd_allow`/`err_dds_sync` 本体硬复位——本册**不可执行失锁流也无需执行**·任何采样判定前复位已断言·`sync_ok`/`ioupd_allow` 清零由复位完成）＋**故障可见性＝FLT 单拍直锁**：同步后 `~mmcm_locked_s` 下降沿**零去抖**·单 `clk_sys` 拍即锁存硬故障→A 层 `global_mute` 关断射频＋**粘滞状态位**（**解耦纪律＝复位脸仅 `FPGA_NRST`/显式清故障·不受锁门闩衍生复位清零**——运行期 1 拍低毛刺即相位滑移/丢钟·对高速流水发射的 DDS/Chirp 链已是致命时序违规·安全优先零延迟·证据粘滞优先）——FLT 实现主责 05 册（02-T5·`FAULT_LATCH` 位选随 05 册对表·涉冻结面走变更票）·复位重建后走 boot→`C_SYNC` 重同步。  
**Class 2＝运行期 ERR（本册失锁流主路径）**：`sync_ok=1` 期间同步后 `sync_smp_err_x/y` 任一拉高（时钟未停·`rst_play` 无效·双片 AD9910 同步相位滑移）→ **独立监视腿**（不依赖 FSM 态·`SY_IDLE` 保持态同样监听）清 `sync_ok`/`ioupd_allow`·置 `err_dds_sync`（粘滞）→ 05 册 `FAULT_LATCH` bit6；恢复须重新 `sync_start`（通常经重配/`C_POR` 路径）。原「`ref_clk_ok` 丢失→置 `err_dds_sync`」腿**勘正删除**（结构性不可达·见 Class 1）。

## 8. Multichip Sync 寄存器与 `sync_spi_*` 事务（SYN-T2 · 冻结·承旧 §7a 全量）

真源：AD9910 Rev.E **Table 26**（Multichip Sync Register）；CFR2 **Bit 5**（Sync timing validation disable）。  
多片同步串口地址为 **`0x0A`**（4 字节）。旧线开篇曾误写 `0x08`（实为 POW 地址）——**纠错史承旧在案**，不得再当作 Sync 配置口。

### 8.1 字段映射（手册 → 工程）

| 比特 | 手册名 | 工程用途 | 一期冻结 |
| --- | --- | --- | --- |
| `[31:28]` | Sync validation delay | 同步校验延迟（约 75 ps/码） | = `P_SYNC_VAL_DLY`（默认 **4** ≈300 ps） |
| `[27]` | Sync receiver enable | 同步接收使能 | **X/Y 均为 1**（经 ADCLK846 回灌/扇入均需收） |
| `[26]` | Sync generator enable | 同步发生使能 | **仅 X（Master）=1**；**Y=0** |
| `[25]` | Sync generator polarity | 发生器边沿 | **0**（与 SYSCLK 上升沿重合） |
| `[24]` | Open | — | **0** |
| `[23:18]` | Sync state preset value | 内部钟状态预置 | **0**（双片相同） |
| `[17:16]` | Open | — | **0** |
| `[15:11]` | Output sync generator delay | 发生器输出延迟 | **0**（一期靠接收端搜索） |
| `[10:8]` | Open | — | **0** |
| `[7:3]` | Input sync receiver delay | 接收端延迟（约 75 ps/码） | 搜索变量 `rx_dly`∈0…`P_SYNC_DLY_MAX`（**31**） |
| `[2:0]` | Open | — | **0** |

**组字公式**（32 bit·MSB=bit31）：

```text
word = (P_SYNC_VAL_DLY << 28)
     | (1 << 27)                         // receiver enable
     | ((is_master_x ? 1 : 0) << 26)     // generator enable
     | (0 << 25) | (0 << 24)
     | (0 << 18)                         // preset
     | (0 << 11)                         // generator delay
     | ((rx_dly & 0x1F) << 3)
```

| 轴 | `rx_dly=0` 初始字（十六进制） | 说明 |
| --- | --- | --- |
| X（Master） | **`0x4C000000`** | val=4、rx_en、**gen_en** |
| Y（Slave） | **`0x48000000`** | val=4、rx_en、**无 gen** |

`rx_dly=n` 时：在上表基础上或上 `(n << 3)`（例如 X 且 n=1 → `0x4C000008`）。

### 8.2 CFR2 校验使能前提

| 项 | 冻结 |
| --- | --- |
| CFR2 `[5]` Sync timing validation disable | 必须为 **0**（使能 `SYNC_SMP_ERR` 指示） |
| 与 SPI_BOOT | **`P_CFR2_BOOT`＝`0x0040005C`**（01 册 §9.1 冻·新线值——旧线 `0x0040005A` 退役）中 `[5]=0`，**已满足**；`SY_PROG` **不**改写 CFR2 |
| 台架例外 | 仅当参数显式关闭 validation 时才允许 `[5]=1`（此时 ERR 恒 0，本规程不可用，须另开需求） |

### 8.3 与 `spi_cfg` 交接口（统一名 `sync_spi_*`）

| 信号 | 方向 | 位宽 | 有效方式 | 复位默认 | 说明 |
| --- | --- | --- | --- | --- | --- |
| `sync_spi_req` | 出→01 册 | 1 | 高=请求一笔；保持至 done/err | **0** | 仲裁优先级：高于调试（01 册 §9.6 仲裁序·MASTER_RESET/BOOT→运行期重写→调试；**Sync 期写经本通道＝01 册 v0.5 联签增列**） |
| `sync_spi_axis` | 出→01 册 | 2 | `01`=仅 X；`10`=仅 Y；`11`=双轴同时移位 | `00` | 方案甲：`SY_PROG`/`SY_ADJUST` 用 `11` |
| `sync_spi_addr` | 出→01 册 | 8 | 串口地址 | 0 | Sync 配置恒 **`0x0A`** |
| `sync_spi_wdata` | 出→01 册 | 32 | X 轴写数据（bit31 先出） | 0 | 见 §8.1 |
| `sync_spi_wdata_y` | 出→01 册 | 32 | Y 轴写数据（可与 X 不同） | 0 | `axis[1]` 有效时使用 |
| `sync_spi_bytes` | 出→01 册 | 3 | 字节数 | 0 | Sync 配置恒 **4** |
| `sync_spi_ioupd` | 出→01 册 | 1 | 高=本笔批末须打**公共** `IO_UPDATE` | **0** | 引脚脉冲由本册在 done 后自打（下注）·禁止分轴独立 UPDATE |
| `sync_spi_done` | 入←01 册 | 1 | **单周期脉冲＝总线事务完成** | 0 | **新线语义精化**（引脚主责 00 册 §5.4.3/本册）：done 只报移位完成；引脚脉冲＝本册收 done 后按 `sync_spi_ioupd` 标志自打（§5 授权门）——旧「含约定的 UPDATE」措辞随引脚归属随改〔01 册 v0.5 联签注〕 |
| `sync_spi_err` | 入←01 册 | 1 | 高=失败（忙冲突/超时/物理错） | 0 | → `SY_FAIL` |

字节序：与 01 册稳态单向 SPI 相同——指令字节后 **MSB 先** 传 `wdata[31:24]`…`[7:0]`。旧线 `spi_syn_*` 别名禁令承旧（**禁止**两套语义）。

### 8.4 事务序列

**公共规则**：全程 Manual OSK 低、消隐；`ioupd_allow=0`；仅配置类公共 `IO_UPDATE`。

#### A · `SY_PROG`（初始装载）

| 步 | `axis` | `addr` | `wdata` / `wdata_y` | 批末引脚 | 完成条件 |
| --- | --- | --- | --- | --- | --- |
| P1 | `11`（双轴同时） | `0x0A` | X=`pack(X, rx_dly=0)`=`0x4C000000`；Y=`pack(Y, 0)`=`0x48000000` | **1**（本册自打） | 双方移位完成（done）＋公共更新结束 |

禁止再拆成先 X 后 Y 才打更新；任一步 `sync_spi_err` → `SY_FAIL`。

#### B · `SY_ADJUST`（接收延迟 +1）

内部计数 `rx_dly`（进入 `SY_PROG` 时清 0；每次进入 `SY_ADJUST` 先 `rx_dly := rx_dly+1`）。  
若 `rx_dly > P_SYNC_DLY_MAX` → **不发 SPI**，直接 `SY_FAIL`。

| 步 | `axis` | `wdata` / `wdata_y` | 批末引脚 |
| --- | --- | --- | --- |
| A1 | `11` 双轴同时 | X=`pack(X, rx_dly)`；Y=`pack(Y, rx_dly)` | **1**（本册自打） |

一期 **双片共用同一 `rx_dly`**（同码步进）；不按单侧 ERR 分轴独立搜索（简化；台架若证明不够再升版）。

#### C · 与 `SY_VALIDATE` 的衔接

写完（含批末公共 UPDATE）后进入校验：**先开 `P_T_SYNC_SAMPLE` 盲窗**（默认 **32 拍 `clk_play`＝320 ns**·v0.3 增）——窗内 ERR 监视抑制（不判 OK 不判 ADJUST·**旧值隔离**：刚打完 IO_UPDATE 的下一拍不得立刻采样旧 ERR=1 而无谓跳步）；窗满后开始真采样：双轴 ERR=0 并保持 `P_T_SYNC_STABLE`（10 µs·盲窗后起算）→ `SY_OK`；ERR=1 → `SY_ADJUST`；总超时 `P_T_SYNC_TO`（100 ms）盲窗期照常计时。搜索预算核算：32 档全遍历 ≈32×(4 µs SPI＋0.32 µs 盲窗＋10 µs 稳定窗) ≈ **0.46 ms ≪ 100 ms**（余量 >200×）。盲窗充分性（AD9910 内部校验重算界）＝器件/台架面·02-T7 对证。

### 8.5 调试白名单旁证

上位机/邮箱调试路径对 **`0x0A`**：**允许读、禁止写**（防破坏双片对齐）。**真源指针**＝01 册 §9.6 TARGET 3（只读白名单已列 `0x0A` Multichip Sync·写面全裁）＋04 册 D-01..D-15（公共同源 IO_UPDATE·退出不保持）——本册只消费声明，**零第二套白名单正文**。Sync 规程写仅经本册 → `spi_cfg` 通道（§8.3 仲裁），不走调试白名单写口。

### 8.6 验收（SYN-T2）

| 项 | 准则 |
| --- | --- |
| 地址 | 仿真/ILA：Sync 配置访问 **`0x0A`**，无对 `0x08` 的 Sync 意图写 |
| 初值 | X=`0x4C000000`、Y=`0x48000000`（`rx_dly=0`）；`P_SYNC_VAL_DLY`≠4 时仅改 `[31:28]` |
| UPDATE | 每批双片写完后**恰好 1** 次公共 `IO_UPDATE`（本册自打）；无分轴 UPDATE |
| 步进 | `SY_ADJUST` 后 `[7:3]` = 新 `rx_dly`；超 31 不发总线即失败 |
| 交接 | `sync_spi_*` 与 01 册仲裁优先级一致；`spi_syn_*` 仅别名 |

### 8.7 地址空号与同族旁证（A2.5 / B9.13）

| 项 | 冻结 |
| --- | --- |
| 本规程唯一写址 | Multichip Sync = **`0x0A`**，4 字节（Rev.E **Table 26**） |
| 手册空号（旁证，本规程**禁止占用**） | 串口图 **`0x05`、`0x06` 为空号**；不得当作 Sync/FTW/POW/ASF |
| 易混地址 | **`0x08`=POW**（相位偏移字），**不是** Sync；历史误写已废（纠错史承旧） |
| 同器件他表真源 | FTW/POW/ASF/DRG/CFR* 开机与白名单 → **01 册**（§9.1/§9.2/§9.6）；本册不复制第二套 |
| Table 26 Open 位 | `[24]`、`[17:16]`、`[10:8]`、`[2:0]` 写 **0**；禁止当工程变量 |

## 9. `sync_agent` 状态机 `SY_FSM`（A3.9·承旧）

**状态机名**：`SY_FSM`。**复位默认**：`SY_IDLE`。

| 状态 ID | 中文名 | 进入后必须 | 稳态输出 | 成功 → 下一态 | 失败/强制 → 下一态 | 参数 |
| --- | --- | --- | --- | --- | --- | --- |
| `SY_IDLE` | 空闲 | 无规程 | `sync_busy=0`；`sync_ok` 保持上次除非复位 | `sync_start=1` 且 `ref_clk_ok` → `SY_PROG` | — | — |
| `SY_PROG` | 写同步寄存器 | 请求 SPI 写双片 **`0x0A`**；`sync_busy=1`；清本轮 `sync_ok` | `ioupd_allow=0` | 写完（含批末引脚） → `SY_VALIDATE` | SPI 失败 → `SY_FAIL` | — |
| `SY_VALIDATE` | 校验采样 | **先盲窗 `P_T_SYNC_SAMPLE`**（ERR 抑制·防采旧值）；窗满采 ERR；开 `P_T_SYNC_TO` | 可微调 delay | 双轴 ERR=0 满 `P_T_SYNC_STABLE` → `SY_OK` | ERR=1 → `SY_ADJUST`；总超时 → `SY_FAIL` | `P_T_SYNC_SAMPLE`=**32 拍**·`P_T_SYNC_TO`=**100 ms** |
| `SY_ADJUST` | 调延迟 | receiver delay+1 并批末 UPDATE | — | → `SY_VALIDATE` | delay>`P_SYNC_DLY_MAX` → `SY_FAIL` | `P_SYNC_DLY_MAX`=**31** |
| `SY_OK` | 成功 | `sync_ok=1`；`ioupd_allow=1`；`sync_busy=0` | — | → `SY_IDLE`（保持 ok） | 运行期 ERR（Class 2）→ 清 ok/allow＋置 `err_dds_sync` 回 `SY_IDLE`〔Class 1＝复位树直清·§7〕 | — |
| `SY_FAIL` | 本轮失败 | `sync_fail` 脉冲；`sync_ok=0`；`ioupd_allow=0`；置 `err_dds_sync`（粘滞） | 消隐 | → `SY_IDLE` | — | 主机计重试 |

```mermaid
stateDiagram-v2
  [*] --> SY_IDLE
  SY_IDLE --> SY_PROG: "同步启动且参考时钟已锁"
  SY_PROG --> SY_VALIDATE: "同步寄存器写完（含批末公共更新）"
  SY_PROG --> SY_FAIL: "SPI失败"
  SY_VALIDATE --> SY_OK: "双轴采样校验通过并稳定"
  SY_VALIDATE --> SY_ADJUST: "采样校验错误且仍可调延迟"
  SY_VALIDATE --> SY_FAIL: "同步超时"
  SY_ADJUST --> SY_VALIDATE: "延迟步进后重验"
  SY_ADJUST --> SY_FAIL: "延迟步进耗尽"
  SY_OK --> SY_IDLE: "成功标志已保持"
  SY_FAIL --> SY_IDLE: "失败脉冲已发出"
```

> **运行失锁监视腿（Class 2·v0.2 定谳）**：`sync_ok=1` ∧ 同步后 `sync_smp_err_x/y` 任一高 → 立即清 `sync_ok`/`ioupd_allow`＋置 `err_dds_sync`（粘滞）——**监视器独立于 FSM 态**：`SY_OK` 成功即回 `SY_IDLE` 保持·故 `SY_IDLE` 粘滞保持期同样监听（`SY_OK` 态本身零驻留）；`sync_start`/`SY_PROG` 不清 `err_dds_sync` 粘滞（§4.3·证据面归 05 册/主机消费清零）。Class 1（mmcm 掉锁）不经此腿——复位树异步断言整域直清（§7）。

## 10. 与 `cfg_fsm` / 播出（承旧 §9·MDR 化）

- 仅 01 册 `C_SYNC`（及显式重配命令）置 `sync_start`。  
- `C_OK` 后运行期基址/gain 重写与调试写后 UPDATE 依赖 `ioupd_allow`（01 册 §9.4/§9.6）；`sync_ok=0` 时运行时 UPDATE 全禁。  
- `sync_ok=0` 时直通管线拍流/chirp 步进的**出光禁令**不靠 IO_UPDATE（并口 bypass·MDR-15）——由 `cfg_fsm` 态门（`C_FAULT_SYNC`/`C_POR` 回退）＋A 层消隐（00 册 §5.2/01 册 `fpga_dds_gate`）承担；本册产 `err_dds_sync` 旁证。  
- `C_FAULT_SYNC`：消隐＋`err_dds_sync`＋主机侧处置可见性（清使能最终门闩归 05 册认领·02-T5）。

## 11. 跨时钟域与复位（本册全域纪律·对齐 01 册 §10 制）

| 跨域 | 信号族 | 方式（00 册 §3.4） |
| --- | --- | --- |
| pad→`clk_play` | `sync_smp_err_x/y` | **双 FF 本体在本册**（对齐 01 册捕获面先例·06 册只管脚）——判定仅用同步后样本（`A02-06` 家族·02-T1 断言清单） |
| TOP→`clk_play` | `ref_clk_ok`（`mmcm_locked` 复位释放门闩镜像·滞回驻留满） | **零独立同步器**——`rst_play` 释放 ⇔ 高；运行中掉低＝`rst_play` 断言同事件（Class 1·§7·00 册 §3.5「未锁定两域保持复位」不变量）·仅作 `SY_IDLE` 启动门 |
| `clk_play`→`clk_sys` | `err_dds_sync`（MBX/FLT 面） | 电平 2FF（**载荷＝Class 2 运行期 ERR 失锁**·Class 1 路径复位即清·系统链可见性·消费端＝05 册认领·本册产 `clk_play` 域电平） |
| 同域直连 | `sync_start`/`sync_busy`/`sync_ok`/`sync_fail`/`sync_spi_*`/`ioupd_req`/`ioupd_cfg_req`/`ioupd_allow` | 与 01 册 `cfg_fsm`/`spi_cfg` 同 `clk_play` 域——**零跨域握手** |
| 复位 | `rst_play`（本域） | 异步断言·本域同步释放；复位默认＝`SY_IDLE`/`sync_ok=0`/`ioupd_allow=0`/`err_dds_sync=0`/`rx_dly=0` |

## 12. 参数表

| 参数 ID | 中文名 | 冻结值 | 说明 |
| --- | --- | --- | --- |
| `P_T_SYNC_TO` | 单次 Sync 规程超时 | **100 ms** | `SY_VALIDATE` 总超时（与 01 册 §9.1 `C_SYNC` 行「100 ms/轮」同值同源） |
| `P_T_SYNC_STABLE` | 双轴 ERR=0 保持窗 | **10 µs** | 进入 `SY_OK` 前（盲窗后起算） |
| `P_T_SYNC_SAMPLE` | 装载/步进后采样盲窗 | **32 拍（320 ns）** | 每次批末公共 UPDATE 后 ERR **未生效期隔离**——覆盖 IO_UPDATE 提交＋AD9910 内部校验重算＋板级回传＋双 FF；窗内不判 OK 不判 ADJUST（**防旧 ERR=1 无谓跳步**·甚至跳过唯一有效档致全搜索假失败）；内部重算界＝器件面·02-T7 台架对证（v0.3 增·用户提案） |
| `P_SYNC_DLY_MAX` | receiver delay 上限 | **31** | 步进耗尽 → 失败 |
| `P_SYNC_VAL_DLY` | sync validation delay 默认 | **4** | @1 GHz ≈300 ps 意图 |
| `P_N_SYNC_RETRY` | `cfg_fsm` 重试次数 | **16** | 属 01 册；本册旁证（§9.1 `C_SYNC` 行「重试 16」同源） |
| `P_IOUPD_SKEW` | 双轴 IO_UPDATE 偏斜顶 | **1** SYSCLK | 公共同源脚〔SYS FPGA-26 冻〕 |

## 13. 与 IOC / HW 交叉（承旧 §11·指针化）

| 项 | 真源 | 本册要求 |
| --- | --- | --- |
| 1.8 V Sync 岛不进控制 Bank | **06 册**（v0.1 已落册·§3 电压域表＋§7.5 交叉表＋§9.3 裁除声明） | 本模块**不**声明 LVDS Sync 脚 |
| 一期不另引 SYNC_CLK 监视脚 | 06 册 | 并行采样以 PDCLK 为准；本模块不消费 SYNC_CLK |
| `sync_smp_err_*` 脚与球号 | **06 册**（§9.2 网名行＋§8 异步终表行·02-T2 已认领落位）＋00 册 §5.4.3（组行补登·随 v0.10 批落） | 异步入；双 FF（本册）后进 `SY_FSM` |
| ADCLK846 等长/回灌扇入 | **HW-DD**（板级面＝W3 layout 承载·02-T6） | 本册只假定硬件已扇出；失败时靠 ERR 搜索 delay |

## 14. 验收

结构覆盖与设计失效模式及效应分析、断言清单并列，互不替代。度量口径（语句覆盖率验收下限 80%·目标带 80%~90%；判定覆盖率下限 70%·目标带 70%~80%·高于带上沿仍通过）与命令/用例随 TEST 波次册集（`Cursor/specs/30-测试/`）落定后生效·届时本表挂锚（承旧度量制·02-T1 伴生件同轮挂锚）。

| 项 | 准则 |
| --- | --- |
| 上电 | SPI_BOOT 后经 Sync 才 `dds_boot_done=1`（01 册 `C_OK`）；`sync_ok=1` |
| ERR | 台架注入使 `SYNC_SMP_ERR`→见重试或 `C_FAULT_SYNC`；成功时双轴 ERR=0 |
| 门控 | `sync_ok=0` 时运行时无公共 `IO_UPDATE`（`ioupd_allow=0`） |
| 失锁两分类 | 注入 mmcm 掉锁（Class 1）→ `rst_play` 整域复位重建·无 `err_dds_sync` 置位（可见性＝系统链·复位后 boot→`C_SYNC` 重同步）；注入运行期 ERR（Class 2·`sync_ok=1` 中）→ 清 `sync_ok`/`ioupd_allow`＋`err_dds_sync` 粘滞·`FAULT_LATCH` bit6 可见 |
| 偏斜 | ILA：双片 UPDATE 偏斜 ≤1 SYSCLK（TST-07/11 家族） |
| 拆夹 | 本册端口与 `SY_FSM` 状态表可独立例化；01 册无第二套 Sync 状态机（§9.5 仅指针与口线） |
| FMEA | RPN≥100 断言 `A02-*` 仿真全绿前不得宣称 Sync/门控路径合入（02-T1） |

### 14.1 逻辑资源粗估（开码前 · A5.5 / B5.1 · 承旧 §12.1·A35T 重述）

器件基准：**XC7A35T**（约 **20 800** 个 6 输入查找表）。下表为**结构推算区间**（对齐已冻 `SY_FSM`、§8 `sync_spi_*` 事务与参数计数器），不是综合报告。**冲突以本 Markdown 为准**。

| 子块 / 簇 | 查找表（约） | 触发器（约） | 块存储器 / 数字信号处理切片 | 依据 |
| --- | --- | --- | --- | --- |
| `SY_FSM` 六态与转移门闩 | 80~160 | 40~80 | 无 | IDLE/PROG/VALIDATE/ADJUST/OK/FAIL；`sync_start`/`ref_clk_ok` |
| `sync_spi_*` 事务步进与组字 | 70~140 | 50~90 | 无 | PROG/ADJUST 双轴步；`pack(axis,rx_dly)`；`0x0A`/4 字节 |
| 超时 / 稳定窗 / `rx_dly` 计数 | 40~80 | 50~100 | 无 | `P_T_SYNC_TO`=100 ms、`P_T_SYNC_STABLE`=10 µs、delay≤31 |
| 采样校验错粘滞与旁证（含双 FF） | 15~35 | 15~34 | 无 | 同步后 ERR 采样；`err_dds_sync`/`sync_fail` 整形 |
| `ioupd_allow` / 授权门 / IOB 驱动 | 15~35 | 10~20 | 无 | 与 §5 窗一致；失锁清零；单拍脉冲 IOB 寄存 |
| 互联与扇出 | 20~40 | 15~30 | 无 | 与 01 册 `spi_cfg`/`cfg_fsm` 握手缓冲 |

**模块合计（逻辑）**：查找表约 **240~490**（约器件的 **1.2%~2.4%**〔A35T retarget 重述——旧线按 A50T 32600 记 0.7%~1.5%〕）；触发器约 **180~350**。块存储器与数字信号处理切片：**0**。

**记账（防双计·承旧）**：

- 本行是 **`u_syn` / `sync_agent` 真源占用**。  
- 旧线 DDS §10.1 原「sync_agent」行改计本表；新线 01 册资源表**不含** Sync 行（拆夹正主＝本册）·已随 01 册 v0.1 落册口径。  
- 全树叠放＝00 册 §8 账（本册行已含）。

**偏上限情形**：超时比较做成超宽并行计数译码且未分级；`wdata` 组字每轴复制完整常量 ROM 而非共享移位。

**摆动项（必须避开·承旧）**：

- 禁止为本模块再例化一套 SPI 位级主机（占用应记 01 册 `spi_cfg`）。  
- `P_T_SYNC_TO` 用自由运行计数器即可；禁止用大块存储器存波形表。  
- 双轴共用同一 `rx_dly`；禁止为 X/Y 各复制完整搜索状态机（除非升版改需求）。

**结论**：相对 XC7A35T，FPGA-SYN 为**薄配置面模块**，单独不构成器件顶风险。综合后以工具占用报告替换本表。

### 14.2 验收分层（仿真 / 板级 · A7·承旧）

| 层 | 范围 | 最低用例意图 |
| --- | --- | --- |
| **模块仿真** | `u_syn`；须覆盖断言清单 `A02-*` 必做（02-T1） | 地址恒 `0x0A`；X/Y 初值字；批末单次公共 UPDATE（本册自打）；规程中 `ioupd_allow=0`；SPI 错→`SY_FAIL`；满稳定窗→`SY_OK`；运行 ERR 失锁清标志＋失锁两分类分流（Class 1 复位重建／Class 2 ERR 独立监视腿锁存）；delay 耗尽/超时失败；`P_T_SYNC_SAMPLE` 盲窗边界向量（窗内旧 ERR 不触发跳步/判 OK·窗满隔离解除） |
| **与 01 册联仿** | SYN + `spi_cfg`/`cfg_fsm` | `C_SYNC` 握手；仲裁优先级高于调试；`ioupd_cfg_req` boot 批末代打；`sync_ok=0` 时运行期重写/调试写无运行时 UPDATE |
| **板级 / 台架** | 双片 AD9910 + ADCLK846 路径 | 注入/观察 `SYNC_SMP_ERR`；成功后双轴 ERR=0；ILA 偏斜 ≤1 SYSCLK；失败重试至 `C_FAULT_SYNC` 旁证（02-T7·O14 同轮旁证） |

**回归（A7.4）**：改 `SY_FSM` 转移、§8 组字/地址、`ioupd_allow` 门控或参数超时后，须回归上表仿真必做包与「失锁清门控」向量。

## 15. 平移登记（预填·落治理册 §6 随批）

| 旧仓路径（@d06fd7c） | 新落点 | 重验 | 说明 |
| --- | --- | --- | --- |
| `Cursor/specs/20-模块详细设计/FPGA/02-同步与IO_UPDATE/2026-09-29_DD_FPGA-SYN-同步与IO_UPDATE_v0.1.md`（**文内 v0.8.1**·456 行·SYN-T1..T5 全关） | 本册（**原样平移**——README 册集表 02 行·`fpga_dds_ioupd` 复用底座） | **需重验**＝①IO_UPDATE 引脚 IOB 单寄存/脉宽/偏斜 A35T STA（02-T4·MDR-FPGA-01① 同轮·随 06 册总账）②`sync_smp_err_x/y` 脚面/球号/1.8 V 岛边界 retarget（02-T2·随 06 册）③与 01 册 `cfg_fsm`/`spi_cfg` 联仿对证（02-T3）；**承旧零重验**＝`0x0A` 字段表/组字公式/初值字（X `0x4C000000`/Y `0x48000000`）/`SY_FSM` 六态/参数六项/事务序列 A1·B1/C/地址空号旁证 | W4-FPGA 第 5 件（2026-12-11·用户指令「02」）登记：**承袭**＝SYN-T2 冻结章全量＋SY_FSM＋门控窗＋参数＋A3.9/A3.11/A3.12；**改型（单形态纯化＋新线定谳）**＝①消费者 MDR 化（点列/轨迹 `parallel_hop`/`traj_eng` 出局→运行期基址/gain 重写＋调试写后〔01 册 §9.4/§9.6〕）②**IO_UPDATE 引脚主责归本册**（旧线在 `spi_cfg`——随 00 册 §5.4.3/01 册 §11.3 指针落定·IOB 单寄存公共同源单网＋`ioupd_cfg_req` boot 代打新口＋done 语义精化＝总线完成不含引脚）③`P_CFR2_BOOT` 锚换 `0x0040005C`（01 册 §9.1 新线值）④`ref_clk_ok` 真源锚＝`mmcm_locked`（00 册）⑤`err_dds_sync` 定谳粘滞电平（05 册/MBX `FAULT_LATCH` bit6 链认领）⑥双 FF 本体收口本册（06 册只管脚）⑦资源 A35T 重述 1.2%~2.4% ⑧「暂放 u_dds」过渡条款裁除 |

伴生件素材锚：`2026-09-29_DD_FPGA-SYN-断言清单_v0.1.md`（文内 v0.2·`A02-01..09` 必做）＋`2026-09-29_DD_FPGA-SYN-设计FMEA_v0.1.md`（文内 v0.2·`T02-01..18`·RPN≥100 八项）@d06fd7c——02-T1 三件套后补的底稿（勘察原件不入库）。

## 16. 待展开/开口（02-T*）

| ID | 内容 | 状态/去向 |
| --- | --- | --- |
| 02-T1 | 断言清单＋设计 FMEA 伴随件（三件套·G4 前齐）——底稿＝旧 `T02-01..18`/`A02-01..09`·RPN≥100 八项（未双 FF 判定/未同步放行运行时 UPDATE/写错址/分轴 UPDATE·偏斜超限/Master-Slave 使能反/运行失锁仍 sync_ok/规程中 allow=1/SPI 败当成功）复验映射＋新线增面（done 语义/`ioupd_cfg_req` 上电例外窗/`err_dds_sync` 粘滞） | **收口（三件套轮 2026-12-11·伴生件 v0.1 落树）** |
| 02-T2 | `sync_smp_err_x/y` 板级脚/球号/IOSTANDARD/1.8 V 岛边界认领 | **大部收口（06 册 v0.1 已落册认领·同日）**＝§9.2 网名行（板网 `DDSX/Y_SYNC_ERR`）＋§8 异步终表行（FP_2FF@clk_play·PULLUP/PULLDOWN·极性归一化 01 册）＋§7.5 交叉表行（1.8 V 岛缓冲 3.3 V 出岛）；残余＝球号/1.8 V 岛缓冲原理图核对〔06-T4·W3〕 |
| 02-T3 | 与 01 册联仿对证（`C_SYNC` 全规程/仲裁优先级/`ioupd_allow` 门控向量/`ioupd_cfg_req` 代打） | **收口（联仿轮 2026-12-11·联仿向量件 v0.1 落树＝CS02-01..03·01 册 CS01 件旁证列联签）** |
| 02-T4 | IO_UPDATE 引脚 STA（IOB 单寄存/脉宽 10 ns/偏斜 ≤1 SYSCLK 路径） | **认领落位（06 册 v0.1 06-T5·同日）**——IOB 单寄存@clk_play/脉宽 10 ns/偏斜口径＋`mdr_timing.xdc` 面已落（06 册 §7.3.3/MDR-S15）；复账＝06-T2/MDR-FPGA-01① 同轮（实现后） |
| 02-T5 | `err_dds_sync` 旁证消费面认领（05 册·MBX `FAULT_LATCH` bit6=`lat_sync_fail` 链＋清使能最终门闩）**＋Class 1 系统级失锁链可见性认领**（mmcm 掉锁→运行相功能域复位＋FLT 单拍直锁·粘滞位解耦纪律〔复位脸仅 NRST/显式清故障〕·`LMK_PLL_OK` 入 FLT·ARCH §6——u_syn 零置位面·05 册消费·**单拍直锁/粘滞解耦/`FAULT_LATCH` 位选**＝05 册定谳点〔涉 ICD-MBX 冻结面走变更票〕） | **大部收口（05 册 v0.1 已落册认领·同日）**＝`err_dds_sync`→bit6 链兑现（清前提＝`err_dds_sync_s`=0·05 册 §7.3.3）＋Class 1a mmcm 腿＝05 册 §7.3.6 解耦域单拍直锁（`rst_flt_pin` 仅 NRST 复位脸）＋**位选定谳＝bit8 `lat_mmcm_unlock`/码 9 `FC_MMCM_UNLOCK`**（承失步裁空槽·变更票 05-T5 挂票板·HOST 掩码 0x21FF 已含 bit8 零改动）；残余＝联仿对证〔05-T3/T6〕＋板级注入〔05-T8〕 |
| 02-T6 | 板级 Sync 拓扑对证（ADCLK846 OUT5/OUT3 等长/X 回灌 Y 扇入/`DDSX/Y_SYNC_ERR` 板级网＝HW-DD/W3 layout 票面·拍板④ 前提） | 开（挂票） |
| 02-T7 | 台架实测（AN-1580 三要素验证/ERR 搜索收敛性/偏斜 ILA ≤1 SYSCLK/**`P_T_SYNC_SAMPLE` 盲窗充分性**〔AD9910 内部校验重算界〕——O14 同轮旁证） | 开（W6/O14） |
| 02-T8 | 13 册 §4「02 册（待开·指针）」指针更新（→已开 v0.1·互见已落） | **收口（G4 冻结轮 2026-12-11·13 册 §4 指针行兑现）** |

## 17. 修订

| 版本 | 说明 |
| --- | --- |
| **0.1** | 2026-12-11（NA·W4-FPGA 第 5 件·票 W4-FPGA-01·「02」用户指令）：开篇。**原样平移**自旧 FPGA-SYN 册 v0.8.1（@d06fd7c·SYN-T1..T5 全关）＋断言清单 v0.2/设计 FMEA v0.2 伴生素材：①SY_FSM 六态/A3.9 状态表/A3.11 互联/A3.12 粒度逐字承；②§8 SYN-T2 冻结章全量（Table 26 字段映射/组字公式/初值字/事务序列 A1·B1·C/地址空号 A2.5·B9.13/`sync_spi_*` 统一名）；③门控窗四行/参数六项/规程六步/运行失锁流逐字承。**单形态纯化＋新线定谳（八处·详 §15 登记行）**：消费者 MDR 化（点列/轨迹面出局）·IO_UPDATE 引脚主责归本册（IOB 单寄存公共同源单网＋`ioupd_cfg_req` boot 代打新口＋done 语义精化）·`P_CFR2_BOOT` 锚 `0x0040005C`·`ref_clk_ok` 真源锚 `mmcm_locked`·`err_dds_sync` 粘滞电平定谳·双 FF 本体收口本册·资源 A35T 重述 1.2%~2.4%·「暂放 u_dds」过渡条款裁除。**互见声明**＝13 册零交（§0·chirp 不经 IO_UPDATE/MDR-15）。**同批联签**：01 册 v0.5（§9.5 指针转实口·`sync_spi_*` 九线族＋`ioupd_cfg_req` 增补＋§9.2 批末代打注＋01-T3 大部收口）·00 册 v0.10（§5.4.3 补登 `SYNC_SMP_ERR_X/Y` 器件侧错脚）。开口 02-T1..T8。冻结卷零触碰（A4.16 不触发）。 |
| **0.2** | 2026-12-11（NA·用户勘正轮·同日·冻结卷零触碰·A4.16 不触发）：**失锁两分类定谳（用户指正 §4.2/§11 `ref_clk_ok` 复位/异步语义风险）**——前提核可＝00 册 §3.5 复位树（`FPGA_NRST`×MMCM 锁定相与·「未锁定两域保持复位」不变量）＋01 册 §9.1 `C_OK` 行「`mmcm_locked` 丢失→回 `C_POR`」：运行中 mmcm 掉锁＝`rst_play` **异步断言**·`clk_play` 全域（含本册 `sync_ok`/`ioupd_allow`/`err_dds_sync` 本体）硬复位——原「运行中 `ref_clk_ok` 丢失→置 `err_dds_sync`」腿**结构性不可达且具误导性**（SY_FSM 来不及走流·err 本体复位即清·05 册/主机抓不到原因）。定谳＝**Class 1（mmcm 掉锁）＝复位树事件·归 TOP/FLT 系统级失锁链**（`LMK_PLL_OK` 入 FLT·ARCH §6·05 册消费面·02-T5 扩）——`err_dds_sync` 该路径不置位也置不了·可见性由系统链＋复位重建（boot→`C_SYNC` 重同步）承担；**Class 2（运行期 ERR）＝本册失锁流主路径**——`sync_ok=1` 期间同步后 `sync_smp_err_x/y` 任一拉高（时钟未停·`rst_play` 无效·双片相位滑移）→**独立监视腿（不依赖 FSM 态·`SY_IDLE` 保持态同样监听）**清 `sync_ok`/`ioupd_allow`＋置 `err_dds_sync`（粘滞）→ `FAULT_LATCH` bit6。落点＝§4.2 端口行（`ref_clk_ok` 改「复位释放门闩镜像」语义＋**零独立同步器定谳**〔再同步结构性冗余：采样见 0 时 `rst_play` 已断言〕＋仅作启动门）·§4.3 `err` 行（载荷＝Class 2）·§7 运行中段整段改写·§9 `SY_OK` 行＋监视腿注·§11 CDC 两行（`ref_clk_ok` 直用→门闩镜像·`err` 载荷注）·§14 增「失锁两分类」验收行·§14.2 仿真意图随改·02-T5 扩。 |
| **0.3** | 2026-12-11（NA·用户勘正轮·同日·冻结卷零触碰·A4.16 不触发）：**采样盲窗参数增补（用户指正 §8.4 B/C 搜索时序耦合）**——隐患核可＝`SY_ADJUST` 每步写 `0x0A`（4 字节 @≤10 MHz ≈4 µs）＋批末公共 UPDATE 后立入 `SY_VALIDATE` 采样，而新 `rx_dly` 生效链＝IO_UPDATE 提交＋AD9910 内部校验重算＋板级回传＋双 FF——立采会读到**旧 ERR=1**：轻则无谓跳步（浪费档位），重则**跳过唯一有效 `rx_dly` 档致 32 档全遍历后假失败**。钉定＝**`P_T_SYNC_SAMPLE` 盲窗（默认 32 拍 `clk_play`＝320 ns）**：每次批末公共 UPDATE 后（含 `SY_PROG` 初载）ERR 监视抑制——不判 OK 不判 ADJUST；窗满开始真采样·`P_T_SYNC_STABLE`（10 µs）盲窗后起算；`P_T_SYNC_TO`（100 ms）盲窗期照常计时（总超时语义不变）。搜索预算核算落册＝32 档全遍历 ≈32×(4 µs SPI＋0.32 µs 盲窗＋10 µs 稳定窗) ≈ **0.46 ms ≪ 100 ms**（余量 >200×）。盲窗充分性（AD9910 内部校验重算界）＝器件/台架面→02-T7 扩对证。落点＝§7 步 3·§8.4 C 整段改写·§9 `SY_VALIDATE` 行（参数列增 `P_T_SYNC_SAMPLE`=32 拍）·§12 参数表增行·§14.2 仿真意图增盲窗边界向量·02-T7 扩。 |
| **0.4** | 2026-12-11（NA·用户裁定轮·同日·冻结卷零触碰·A4.16 不触发）：**锁两相语义定谳（用户裁定·上电滞回＋运行单拍直锁）**——00 册随升 v0.11（§3.5 上电释放相滞回门闩 `P_T_LOCK_DWELL`＋运行相 FLT 单拍直锁＋解耦纪律＋§5.9 参数行）；本册 Class 1 面随精化：§7 Class 1 段改两相表述（上电释放相＝滞回门闩·启动门消费稳定锁事实；运行相＝功能域复位照旧＋**故障可见性＝FLT 单拍直锁**〔`~mmcm_locked_s` 下降沿零去抖·单 `clk_sys` 拍锁存硬故障→A 层 `global_mute`＋粘滞位·**解耦纪律＝复位脸仅 `FPGA_NRST`/显式清故障·不受锁门闩衍生复位清零**〕）·§4.2 `ref_clk_ok` 行随注滞回驻留·§11 门闩镜像行随注·02-T5 扩（单拍直锁/粘滞解耦/`FAULT_LATCH` 位选＝05 册定谳点）。ARCH §6 冻结卷零触碰（实现精化·05 册起草对表·冲突走变更票）。 |
| **0.5** | 2026-12-11（NA·05 册联签认领回填轮·同日·冻结卷零触碰·A4.16 不触发）：**05 册 v0.1 已落册**（平移＋随注改·W4 第 6 件）——本册 02-T5 认领面兑现：①`err_dds_sync`→MBX `FAULT_LATCH` bit6=`lat_sync_fail` 链落定（05 册 §7.3.1/§7.3.3·**清使能最终门闩＝可清前提 `err_dds_sync_s`=0**〔02 册重同步已成功〕·承 v0.2 承诺）；②Class 1 mmcm 腿落定＝05 册 §7.3.6 `lock_mon` 解耦域监视腿（`rst_flt_pin` 仅 `FPGA_NRST` 复位脸·零去抖单拍直锁·释放沿屏蔽·无缝隙 mute·两态面）——00 册 v0.11 两相裁定的 FLT-DD 层实现；③**`FAULT_LATCH` 位选定谳＝bit8 `lat_mmcm_unlock`/`FAULT_CODE` 码 9 `FC_MMCM_UNLOCK`**（承失步裁空槽·语义零撞·变更票 05-T5 随批挂票板·ICD-HOST 0x0102 硬掩码 `0x21FF` 已含 bit8 零改动）；④`sync_ok` 旁证腿＝05 册 `RF_ENABLE` 第 8 项（2FF 入）。本册正文零口变化（仅本行＋02-T5 状态列＋卷首）。 |
| **0.6** | 2026-12-11（NA·06 册联签认领回填轮·同日·冻结卷零触碰·A4.16 不触发）：**06 册 v0.1 已落册**（平移＋A35T 重定位·W4 第 7 件）——两张票面认领兑现：①**02-T2 大部收口**＝`sync_smp_err_x/y` 脚面落位（06 册 §9.2 网名行·板网 `DDSX/Y_SYNC_ERR`）＋§8 异步终表行（FP_2FF@clk_play·双 FF 本体在本册·PULLUP/PULLDOWN·极性归一化 01 册）＋§7.5 交叉表行（1.8 V 岛缓冲 3.3 V 出岛＝控制 Bank 禁入的唯一例外脸）；残余＝球号/1.8 V 岛缓冲原理图核对〔06-T4·W3 HW-DD〕。②**02-T4 认领落位＝06-T5**（IO_UPDATE IOB 单寄存@clk_play/脉宽 10 ns/偏斜 ≤1 SYSCLK 口径＋`mdr_timing.xdc` 面·06 册 §7.3.3/MDR-S15）；复账＝06-T2/MDR-FPGA-01① 同轮（实现后）。§13 两行指针随正（「待开认领」→已落）。本册正文零口变化（仅本行＋两票状态列＋§13 两行＋卷首）。 |
| **0.7** | 2026-12-11（NA·三件套补齐轮〔拍板㉘〕·02-T1 收口）：伴生件双件落树——[设计 FMEA v0.1](./2026-12-11_DD_FPGA-02-同步与IO_UPDATE-设计FMEA_v0.1.md)（旧 v0.2 底稿原样平移：八项 RPN≥100 复验映射保持旧号〔未双 FF 128/七项 108〕·MDR 语义重锚〔三源授权门/引脚主责@clk_play/Class 1-2 两分类〕＋新线 **T02-19 盲窗必做 RPN 112**〔v0.3 定谳〕＋T02-20..22 建议）＋[断言清单 v0.1](./2026-12-11_DD_FPGA-02-同步与IO_UPDATE-断言清单_v0.1.md)（**必做九行**＝A02-01..04/06..09 沿旧号＋A02-19）；卷首三件套声明转「已补」；本册正文零口变化（仅本行＋两票状态列＋卷首）。 |
| **0.8** | 2026-12-11（NA·联仿轮·W4 剩余面·02-T3 收口）：**联仿向量件落树**——[联仿向量 v0.1](./2026-12-11_DD_FPGA-02-同步与IO_UPDATE-联仿向量_v0.1.md)（新写·素材＝§14 验收全节＋§14.2「与 01 册联仿」行＋断言清单 SIM 行·**必做八用例**＝C_SYNC 全规程/仲裁优先级/`ioupd_allow` 门控/盲窗边界/失锁两分类分流/搜索预算/批末单次公共 UPDATE/组字地址恒；拓扑＝`u_syn`＋01 册 `spi_cfg`/`cfg_fsm` 真 RTL＋AD9910 行为桩×2〔`rx_dly` 可编程/ERR 可注入/IO_UPDATE 响应可配〕）；**02-T3＝「开（W4 联仿轮）」随本件收口**（01 册 CS01 件旁证列联签）；根级 [PLAN 联仿方案 v0.1](../2026-12-11_PLAN_FPGA-联仿方案_v0.1.md) 随批（第二刀）；本册正文零口变化（仅卷首＋02-T3 状态列＋本行）。 |
| **0.9** | 2026-12-11（NA·G4 冻结轮·用户指令「开 G4 冻结轮」·检查单八项全过·NA 在场制）：**冻结版终态 v0.9**——①正本关联五引用现版化（SYS v0.31／GHMDR v0.7〔变更票卷〕／DD-00 v0.16／DD-01 v0.13／DD-13 v0.6·G2 消费声明行保持起草时点不改）；②02-T8 收口（13 册 §4 指针行兑现）；③16 伴生件「对象」行升版；④卷首 G4 冻结块落册；此后修改＝变更票＋A4.16。真源＝[G4 冻结检查单 v0.1](../2026-12-11_G4_FPGA-DD冻结检查单_v0.1.md)。 |
| **0.10** | 2026-12-11（NA·**变更票 CHG-FPGA-DD-01 断锚随注轮**·用户批准「同意修复」·三性检查纪要 P1-2 兑现·A4.16 最小触发·零语义零标量）：**正本关联行 SYS-43 断锚随注**——「SYS-43 射频面」补「〔旧仓历史锚·本仓 SYS v0.31 无对应行〕·语义承接＝MDR-05/06＋MDR-15」（旧仓 SYS 编号历史追溯口径·先例＝总体册改型总账行 25）；文首主号/状态行/冻结块注随升 **v0.10**。纪要＝[`reviews/20-FPGA/2026-12-11_REV_NEW-ARCH-FPGA-DD三性检查与上游对表纪要_v0.1.md`](../../../reviews/20-FPGA/2026-12-11_REV_NEW-ARCH-FPGA-DD三性检查与上游对表纪要_v0.1.md)。 |
