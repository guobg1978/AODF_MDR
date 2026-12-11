# DD · MCU Bootloader（BL）与 Application（FW）软件架构与总体设计（MDR 流模式）

日期：2026-12-11 · **版本 v0.5**（本仓文内版本独立链 v0.1 起·v0.5＝G4-MCU 冻结轮引用现版化 sweep〔SYS v0.32/ARCH v0.10/ICD-MBX v0.15·五笔指针族·详检查单·2026-12-12〕·v0.4＝三性检查批 §6 跨栈职责红线＋HW-30 落条〔随三性检查纪要 2026-12-12〕·v0.3＝ARR 卷批 PART_CFG 回装措辞消歧〔两处·随 ARR 卷批 2026-12-12〕·v0.2＝硬件实证勘正批） · 类型：`DD` / 架构开篇  
栈：**MCU**（器件 **GD32F303RCT6**·LQFP64 / 256 KiB Flash / 48 KiB SRAM·ARCH v0.10 §11 承袭）  
票：**MCU-DD-01**（NA 自办〔拍板㉗ 三栈 DD 执笔制〕·出口门禁 G4-MCU＝MCU-DD 冻结·冻结不闭票）  
底稿＝旧仓改型平移：`旧仓 Cursor/specs/20-模块详细设计/MCU/2026-09-30_DD_MCU-BL与FW软件架构与总体设计_v0.1.md`（**文内 v1.3.18**·590 行·A-01～A-07 全冻·G0 通过）@1deaba9 只读锚——**结构与结论面逐字承接＋MDR 改型**（改型面逐条见下方「MDR 改型总账」；旧修订史 0.1→1.3.18 全量 append 承接见 §13）  
消费锚（六面·引用一律现版）：**SYS v0.32**（SYS-24/25/26/64~67/69/71·SW-07/10/21 现行读法；SYS-70＝mot 专属不继承〔本仓正本 §1.2〕）／**ARCH v0.10**（§11 MCU 三栈与 USB 架构＋§13 存储精简面）／**ICD-MBX v0.15**（MBX_VER=0x0100·MDR 页 0x0100..0x013F·§4a BOOT 时序·Golden 轻量邮箱禁混读·CTRL_CMD 收缩 1/3/4/7）／**ICD-STOR v0.7**（**流程编排主真源**·§4 PART_CFG-MDR＋T_MERGE·§5 UPG 容器·§6 S-ARR/S-CFG/S-UPG）／**ICD-HOST v0.7**（VID 0x1209/PID 0xA0E0·CDC 词表 L0/L1·Modbus FC03/16 自有页·AHP 命令族·MAP_VER=0x0201·区 C/0x0102 硬掩码 0x21FF）／**FPGA-DD 九卷 G4 冻结版**（04 邮箱册/07 阵装载册/10 配置 Flash 册等）  

> **🔒 G4-MCU 冻结块（2026-12-12·NA 在场制〔拍板㉗ 三栈 DD 执笔制〕·用户指令「继续下一面」·先查后冻检查八项全过）**：本册至此**冻结＝版终态 v0.5**——正文/架构结论/参数/标量不再修改；此后任何修改＝**变更票＋A4.16**；开口面维持随票面推进·**冻结不闭票**（票 MCU-DD-01 保持开）。真源＝[G4-MCU 冻结检查单 v0.1](./2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md)。

器件资料（**留旧仓只读锚**·本仓不迁）：旧仓 `Datasheet/MCU/`（DS/AN/FW GD32F30x 库 V3.0.3＋Addon V2.6.0）  
本仓方法资产随批登记：MCU 编码规范 v0.5.2／编码偏离登记 v0.1／详设评审清单 v0.13／固件代码评审清单 v0.1（旧仓 @1deaba9 逐字承接·豁免面注 MDR 无点列——平移批次随轮落树）  
纪要（本仓）：[`reviews/10-系统与FMEA/2026-12-08_REV_NEW-ARCH-W1-SYS拍板八项销账与SYS-MDR起草纪要_v0.1.md`](../../reviews/10-系统与FMEA/2026-12-08_REV_NEW-ARCH-W1-SYS拍板八项销账与SYS-MDR起草纪要_v0.1.md)（v0.67 轮）

---

## MDR 改型总账（本仓 v0.1 平移改型面·先读）

> **单形态纯化裁除登记（无点列兼容义务·正本 §1.2）**：
>
> | 旧面 | 处置 | 依据 |
> | --- | --- | --- |
> | **RS485 全腿**（主机现场口/BL 精简升包 A-03/完整 Modbus RTU 从站） | **裁除**（BL/APP 升级通道＝USB 单通道·AHP 精简升包会话） | 拍板⑦（H4 RS485 总线宿主裁撤）·ARCH v0.10 §11 |
> | **USER_IMAGE**（上传 FPGA 执行镜像/点列业务） | **裁除**（MDR 页无此命令族·业务面＝MDR 页配置/遥测/维护） | 无点列兼容义务·ICD-MBX v0.15 MDR 页 |
> | **四项时间**（邮箱 `0x0070..77`↔主机 `0x0630..37`） | **裁除**（mot 专属） | SYS §1.2·ICD-MBX v0.15 |
> | **软停续打透传**（SW-30） | **裁除**（点列播放语义） | 无点列兼容义务 |
> | **失步面**（进码 6/故障码 9 旧义） | **裁除**；bit8/码 9 重定义＝`lat_mmcm_unlock`/`FC_MMCM_UNLOCK`（05 册·变更票 05-T5） | SYS §1.2·ICD-MBX 剪失步·FPGA-DD 05 册 v0.1 |
> | **旧线子系统 ID**（MCU-09~16/HW-11/17/41 等） | 本仓 SYS v0.32 无对应行——旧号仅作历史追溯，消费落点换引本仓（HW 面→HW-DD 册·V20 板级差分册） | 锚换引纪律 |
> | **GD25Q64 订货尾缀变更票**（MCU-FLASH-01~03 已关） | 结论随登记制承接（GD25Q64E×2 数据闪存＋配置 Flash·ARCH v0.10 §13） | 旧仓 REV 2026-10-18 @1deaba9 |
>
> **MDR 增量交权（旧册无·本册新钉）**：
>
> | 项 | 交权 | 真源 |
> | --- | --- | --- |
> | **`MCU_STAT_1` 直驱** | MCU 单 IO 直驱双缓冲→两座 pin64（**非 FPGA 出脚**）；APP boot 完成口径＝邮箱就绪位 1 后拉高；复位/高阻期靠板级下拉保持低 | FPGA-DD 00 册 v0.9 定谳·ICD-MBX v0.15 §4a |
> | **阵装载两腿** | boot 装载腿＝**FPGA 自主**（`fpga_arr_load`·MCU 全程零参与搬运·FPGA boot 不依赖 MCU）；持久化腿＝**MCU 借道回写**（`DF_REQ` 借道·S-ARR 编排＝ICD-STOR §6 主真源） | 拍板⑳·ICD-MBX v0.15·ICD-STOR v0.7 |
> | **`FUSE_24V_OK_X/Y` 状态汇采** | MCU **不直采板级硬线**（V20 PCB 无 MCU GPIO 连线·2026-12-11 原理图实证·v0.2 勘正）——熔断前公共母线＝自身 ADC `24V_SENSE_ADC`（U30.22/PA5）直采；熔断后分轴活态＝**读 FPGA 邮箱 `0x007F FUSE_SENSE`**（bit0/1＝fuse_ok_x/y·只读非锁存实时镜像·FPGA-DD 05 册 §7.3.1a）——MON 据此汇总 SYS-24 使能联锁链（六项之一·独立于保护投退） | SYS v0.32 SYS-24·ICD-MBX v0.15 0x007F·FPGA-DD 05 册 §7.3.1a |
> | **配置回装面** | boot 期读 PART_CFG-MDR（12 字段）→ 经 MDR 页回装超时窗/功率上限/频窗/`PROT_EN` 等；安全侧默认兜底 | ICD-STOR v0.7 §4 |
> | **借道期喂狗纪律** | `DF_REQ` 借道期邮箱不可达（窗 ≤~0.5 s）——BRD 踢狗照常；**`T_MERGE` 合并防抖回写**（拟案 200 ms·读改擦写＋读回校验·防抖窗掉电＝该批未持久化） | 拍板㉔-④·ICD-STOR v0.7 §4 |
> | **E-5 运行期诊断** | 使能态 FWD 基线·黄级告警不 trip·**上电发射方案否决**（违 MDR-53/SYS-26）——落 MCU-MON | 拍板㉔-⑧ |
> | **升级容器解析** | UPG 暂存容器（image_type/双 CRC/map_ver 兼容域）解析＝**MCU 侧**；FPGA 守卫只见地址窗＋命令白名单（升级七步） | ICD-STOR v0.7 §5·FPGA-DD 10 册 |

---

## 0. 本册定位

本册是 **MCU 双镜像（BL + FW/APP）** 的软件架构与总体设计真源（MDR 流模式线），回答：

1. 片内 Flash 如何分 BL / APP，上电谁先跑、何时跳转。  
2. BL 与 APP 各自职责边界（含与 FPGA 配置 Flash / 邮箱 / 主机协议的交权）。  
3. 与本仓 `MCU-BRD`～`MCU-UPG` 详设卷如何映射，开篇顺序（§9＝票面批次序）。

**不**在本册钉死：逐寄存器初始化表、USB 描述符字节、Modbus 全地图、邮箱事务状态机细表（分别落入 BL 详设与 `MCU-HOST / MCU-MBX / MCU-UPG` 等）。

命名约定（模块主名 = `MCU-` + **英文字母缩写**，**不用** `MCU-00` 数字号·沿旧制）：

| 名称 | 含义 |
| --- | --- |
| **MCU-BL** | Bootloader 镜像（引导加载程序） |
| **MCU-APP / FW** | Application 镜像（业务固件；口语「FW」默认指本镜像，不含 BL） |
| **MCU-HAL** | 可移植封装（稳定头 + port） |
| **MCU-BRD** | APP 板级服务 / bring-up（夹 `00-启动与板级服务/`） |
| **MCU-DCFG** | **已取消**（废止登记照抄·原夹 `01-DDS启动配置/` 仅留废止说明）；SPI_BOOT/`cfg_fsm` 在 FPGA（本仓 FPGA-DD 01 册 `fpga_dds_spi_boot`）；调试→MCU-MBX |
| **MCU-ARR** | **补偿阵持久化与标定数据**（夹 `02-…`·旧 MCU-LUT 改型更名——点列 LUT/图元转发裁除·承持久化腿＝借道回写＋标定数据面） |
| **MCU-HOST** | 主机协议 USB CDC + Modbus FC03/16 自有页 + AHP（夹 `03-…`；**RS485 腿裁**·拍板⑦） |
| **MCU-MBX** | FPGA 邮箱与 DF_REQ 借道（夹 `04-…`·MDR 页 0x0100..0x013F） |
| **MCU-MON** | 监护与指示（夹 `05-…`·三保护监测/E-5/四色灯） |
| **MCU-UPG** | 升级编排（夹 `06-…`；擦写原语在 MCU-BL·UPG 容器解析在本模块） |

说明：旧线系统需求子条目 ID（MCU-09～16 等）**不是**详设模块主名且本仓 SYS 无对应行（见改型总账）；MDR 需求引用一律 MDR-xx/SYS-xx 现行 ID。目录夹前缀 `00`～`06` 保留作排序，主名以本表英文字母缩写为准。

---

## 1. 目录结构结论（是否需要改）

### 1.1 结论

| 项 | 建议 |
| --- | --- |
| 既有 `00`～`06` 功能夹 | **保留**，继续作为 **APP 功能详设** 落点（本仓逐卷改型平移落新树） |
| 新建夹 | **`BL-引导加载/`**（主名 MCU-BL）＋**`HAL-可移植封装/`**（主名 MCU-HAL） |
| 模块主名 | 英文字母缩写制（MCU-BRD / **ARR〔旧 LUT 改型更名〕** / HOST / MBX / MON / UPG；**MCU-DCFG 已取消**） |
| `MCU-BRD` | 范围＝**APP 上电后** 的板级服务（时钟再确认、看门狗、外设 bring-up、**`MCU_STAT_1` 直驱**、`PA_PSU_RC` 硬线面＋FUSE 状态汇采〔MBX 0x007F·非 GPIO 直采〕），**不含** BL 向量与 IAP 写盘 |
| `MCU-UPG` | 范围＝**升级编排与现场升级协议**（UPG 容器解析·S-UPG 编排·可请求进 BL、编排 FPGA-APP 升级），**片内擦写原语** 主责在 MCU-BL |
| `MCU-DCFG` | **已取消独立模块**（旧仓 2026-10-01 REV 结论随登记制承接）；不得再开篇/开码 |
| 总架构文 | 放在 `MCU/` 根目录（本文件） |

### 1.2 目录树（本仓）

```text
Cursor/specs/20-模块详细设计/MCU/
  README.md                          ← 本仓总索引（新写·沿 FPGA README 例）
  2026-12-11_DD_MCU-BL与FW软件架构与总体设计_v0.1.md   ← 本册
  BL-引导加载/                       ← MCU-BL
  HAL-可移植封装/                     ← MCU-HAL
  00-启动与板级服务/                 ← APP bring-up（MCU-BRD）
  01-DDS启动配置/                    ← **废止占位**（DCFG 取消登记照抄·仅 README 废止说明）
  02-补偿阵持久化与标定数据/          ← MCU-ARR（旧 `02-LUT与标定转发` 改型更名）
  03-主机协议/ 04-FPGA邮箱与命令/ 05-监护与指示/
  06-升级与IAP/                      ← 升级编排（MCU-UPG）
```

器件资料**不迁**（旧仓 `Datasheet/MCU/` 只读锚·见文首）。

---

## 2. 器件与原厂库锚点

（逐字承接·资料面留旧仓只读锚）

| 资料 | 用途 |
| --- | --- |
| `DS/GD32F303xC` 手册（旧仓库存） | 封装/存储器/外设有无；**GD32F303RCT6**（LQFP64 / 256 KiB Flash / 48 KiB SRAM） |
| `AN/GD32F30x_User_Manual_Rev3.4.pdf` | 内核、Flash、复位、选项字 |
| `AN/AN049` · `AN050` | USBD / USBFS 库使用 |
| `AN/AN053` · `AN191` | 硬件与 Layout；与 HW-DD 册（V20 板级差分册）对照 |
| `FW/.../GD32F30x_standard_peripheral` | SPL 外设驱动（源码可分可合·见 **A-04**；BL 可钉稳定版） |
| `FW/.../GD32F30x_usbd_library` | **内置 USBD FS**（对齐 MCU-HOST：禁止外挂 USB 桥） |
| `FW/.../Examples/FMC/Erase_Program` | 片内擦写原语参考 |
| `Addon V2.6.0` | 附加组件；选用时在 BL/APP 详设写明版本钉死 |

（旧仓 DFU/IAP 例程行随注：`dev_firmware_update`/`in_application_program_hid` 仅作 USBD/Flash 编程参考·**不**照搬为产品协议——A-02 结论照承·MDR 升级协议真源＝ICD-HOST v0.7 §6 AHP 命令族＋ICD-STOR v0.7 §5。）

开码前须在 BL/APP 详设写清：工具链（Keil / IAR / GCC）、**各镜像自己的**启动文件、链接脚本、向量表与 `system_gd32f30x.c`（**A-04**：禁止两镜像运行时互调对方已链入库）。

---

## 3. 双镜像与片内 Flash 分区（架构意图）

一期片内程序 Flash 分为 **BL 区** 与 **APP 区**；现场 **USB 只升 APP**（SYS-64~67 口径承袭·BL 产线或返修可 JTAG/SWD 更新）。

```mermaid
flowchart LR
  subgraph flash ["MCU 片内程序 Flash"]
    BL["BL 区<br/>向量表 + IAP + 最小驱动"]
    APP["APP 区<br/>业务 FW"]
    FLAG["共享元数据页<br/>升级请求标志 / 版本旁证"]
  end
  BOOT["复位向量 → BL"] --> BL
  BL -->|"校验通过且未强制驻留"| APP
  APP -->|"请求升级或强制 BOOT"| BL
```

| 项 | 架构默认（待详设钉数值） |
| --- | --- |
| 复位入口 | **永远先进入 BL** |
| 器件 / 总 Flash | **GD32F303RCT6**；片内程序 Flash **256 KiB** |
| BL 大小意图 | **承旧冻 32 KiB**（MCU-BL B-01 承接） |
| APP 起始 | **承旧冻 `0x0800_8800`**（元数据页之后；VTOR 同址） |
| APP 一期窗 | **94 KiB**（至 `0x0801_FFFF`）；其上 **128 KiB** 为 `RESERVED_EXT`（禁止现场擦写） |
| 共享元数据 | 独立页或 BL 尾部保留区：升级请求魔数、APP 有效标志、版本串旁证 |
| 写保护意图 | 选项字/软件策略：**禁止 APP 擦写 BL 区与 RESERVED_EXT**；BL 只擦写 APP 区与元数据页 |
| 掉电/校验失败意图 | 升包未完成或 CRC 失败时：保持可驻留 BL 救砖；**不**自动跳无效 APP（细则 → MCU-BL 详设） |

【MDR 随注】外部存储架构＝**GD25Q64E×2（8 MiB 各）＝数据闪存＋配置 Flash**（Golden 仅 JTAG·ARCH v0.10 §13）；分区表/阵文件/PART_CFG/UPG 容器字节真源＝**ICD-STOR v0.7 §1**；分区 CRC 继承（SW-18/22 承袭）＋升级后阵完好性自检（MDR-70③）。补偿阵 boot 装载＝**FPGA 自主**（拍板⑳·MCU 零参与——本册 §3 不涉阵装载编排）。

---

## 4. 上电与模式决策

```mermaid
flowchart TD
  reset["上电或系统复位"] --> bl_init["BL: 时钟 GPIO 最小初始化"]
  bl_init --> force{"强制 BOOT 开关有效?<br/>SYS-66 口径"}
  force -->|"是"| stay["驻留 BL 升级态"]
  force -->|"否"| flag{"共享区升级请求标志有效?"}
  flag -->|"是"| stay
  flag -->|"否"| appok{"APP 向量/CRC/标志有效?"}
  appok -->|"否"| stay
  appok -->|"是"| jump["关中断 设 VTOR 跳转 APP"]
  stay --> iap["受理 USB 升 APP<br/>可选编排升 FPGA-APP"]
  iap --> clear["清升级标志"]
  clear --> reset
  jump --> app["APP: MCU-BRD bring-up → 业务循环"]
```

| 进入 BL 升级态的条件（或） | 说明 |
| --- | --- |
| 强制 BOOT 开关 | 硬件开关＝**K1→U30.2/PC13（网名 `FORCE_MCU_BL`·低有效·按下 K1 为低）**〔V20 原理图 2026-12-11 实证·MCU-BL 详设锁死〕；与 FPGA `FPGA_FORCE_BOOT` **不是同一根网**（后者仅 FPGA Golden BOOT 窗·ICD-MBX v0.15 §4a）；**与芯片原生 BOOT0 分家**＝BOOT0（U30.60）经 R87 10K 下拉接地·仅出厂串口 ISP 救砖·**不参与** BL 驻留判断（K2→U30.7/NRST `MCU_RST_N`＝复位键·亦非 BOOT 语义） |
| APP 请求 | APP 写共享魔数后软复位 / 看门狗复位 |
| APP 无效 | 空片、CRC 失败、栈指针非法 |

【MDR 随注】APP bring-up 链（BRD）次序＝时钟确认→看门狗→外设→**PART_CFG 回装观测**（字段族＝超时窗/功率上限/频窗/`PROT_EN` 等〔ICD-STOR §4〕·**回装执行＝FPGA `fpga_arr_load` boot 自主**〔STOR §3 序 4 冻面·拍板⑳ 同族·MCU 零参与〕·MCU 面＝`MDR_STAT` bit10 兜底观测＋字段旁证·回写腿归 MCU-ARR〔v0.3 措辞消歧·原「PART_CFG 回装」系执行主体歧义源·详 MCU-ARR 卷总账 #13〕）→邮箱 INIT 期观测（`FPGA_STATE=5=INIT`·就绪位 0 写拒）→**就绪位 1 后拉高 `MCU_STAT_1`**（boot 完成口径·MBX §4a/00 册 v0.9）→业务循环。GOLDEN_MAINT 期＝MCU_STAT_1 保持低（两比特流不同时运行·Golden 轻量邮箱禁混读·MBX §4a）。

---

## 5. 软件架构总图

### 5.1 镜像级（MDR 改型）

```mermaid
flowchart TB
  subgraph blimg ["MCU-BL 镜像"]
    BL_BOOT["启动与决策"]
    BL_COM["升级通道<br/>USBD FS（AHP 精简升包）"]
    BL_FMC["片内 Flash 擦写"]
    BL_FPGA["FPGA-APP 写槽编排<br/>FORCE / SEL / DF_REQ<br/>（A-01 已冻）"]
    BL_JMP["跳转 APP"]
  end
  subgraph appimg ["MCU-APP 镜像"]
    APP0["MCU-BRD 板级服务"]
    APP3["MCU-HOST 主机协议"]
    APP4["MCU-MBX 邮箱与借道"]
    APP2["MCU-ARR 补偿阵持久化"]
    APP5["MCU-MON 监护指示"]
    APP6["MCU-UPG 升级编排"]
  end
  PC["上位机 H1/H2/H3/H5"] --> BL_COM
  PC --> APP3
  APP6 -->|"请求进 BL"| BL_BOOT
  BL_FPGA --> GOLD["FPGA Golden 维护态"]
  APP4 --> MBX["FPGA 邮箱 / DFlash 借道"]
```

### 5.2 APP 内逻辑分层（业务固件）

| 层 | 内容 | 对应详设 |
| --- | --- | --- |
| **MCU-HAL** | 可移植外设接口；屏蔽原厂库 | **MCU-HAL** |
| 板级服务 | 时钟确认、看门狗、嘀嗒；经 HAL 初始化外设；调试串口 bring-up 与日志排水调度；**PART_CFG 回装＋`MCU_STAT_1` 直驱** | MCU-BRD |
| 通信适配 | USB CDC 文本词表（GH 人格 L0∪L1）＋Modbus FC03/16 自有页＋AHP Bulk；三脸写互斥 | MCU-HOST |
| FPGA 代理 | 邮箱 SPI（MDR 页 0x0100..0x013F）、维护会话（`ENTER_MAINT`/令牌）、**借道 `DF_REQ`**、软控组整组写 | MCU-MBX |
| 领域服务 | **补偿阵持久化（借道回写＋T_MERGE 防抖）**、标定数据、监护指示与分级日志策略 | MCU-ARR / MCU-MON |
| 升级编排 | 接收升级命令、关射频意图、UPG 容器解析（image_type/双 CRC/map_ver）、置「进 BL」标志；**FPGA-APP 擦写仅在 BL**（A-01），本模块只编排进 BL | MCU-UPG |

**硬规则（与整机一致）**：MCU **不进** 微秒级跳频环；实时出光门闩在 FPGA-TOP（A 层权威·FPGA-DD 01 册）。

## 5.3 可移植封装层（MCU-HAL）

（逐字承接·SW-34 平台面）

在厂商 **Firmware Library**（GD32F30x SPL + USBD）之上增加一层 **MCU-HAL**，使业务与协议与具体 MCU 解耦，便于后续换芯。

```mermaid
flowchart TB
  subgraph app_logic ["业务与协议（BL 或 APP）"]
    PROT["主机协议 / 升级状态机"]
    DOM["邮箱代理 / 领域服务"]
  end
  subgraph hal ["MCU-HAL 接口（稳定）"]
    HCLK["时钟与复位"]
    HGPIO["GPIO"]
    HUART["UART"]
    HSPI["SPI 主机"]
    HUSB["USB 设备"]
    HFMC["片内 Flash"]
    HWDT["看门狗"]
    HTICK["嘀嗒 / 超时"]
  end
  subgraph vendor ["厂商适配（可替换）"]
    SPL["GD32 SPL / USBD / 启动文件"]
  end
  PROT --> hal
  DOM --> hal
  hal --> vendor
```

| 规则 | 冻结意图 |
| --- | --- |
| 依赖方向 | 业务 → HAL 头文件 → 适配 `.c` → 原厂库；**禁止**业务 → 原厂库 |
| 一期适配 | 金样旧仓 `Datasheet/MCU/FW/GD32F30x_Firmware_Library_V3.0.3`（只读锚）；**开码起 BL/APP 立刻分叉目录并各自钉版本**（**H-01** / A-04） |
| BL / APP | **各链 HAL/SPL/USBD 所需子集**（**A-04**）；**同名接口语义一致**；原厂库**允许分源分版** |
| 换芯工作量 | 预期主要改：HAL 适配、链接脚本、启动文件、时钟树；协议/领域理想零改 |
| 详设落点 | `HAL-可移植封装/`（MCU-HAL）；命名与 BL 子集见 **A-06** / §6.1.6 |

【MDR 随注】旧 A-06 BL 子集中 UART（RS485 精简升包）一腿**裁除**（A-03 裁·见 §6.1.3）；BL HAL 子集＝clk/gpio/tick/wdt/flash/usb(AHP)/spi/ADC(`HW_REV_SENSE_*`)/Unique ID。经 FPGA 的 SPI 主机速率一期固定 **7.5 MHz**、上限 **8 MHz**（ICD-MBX §3 承袭·`P_F_SPI_SCK`，port 不得提供更高档）。

## 5.4 自动化测试友好（SW-35 平台面）

| 原则 | 要求 |
| --- | --- |
| 可桩 | HAL 可替换为宿主桩（PC/POSIX 或单元测试框架），协议与领域逻辑不依赖真实寄存器 |
| 用例表 | 每个关键状态机/拒绝码/升级分块/借道顺序有编号用例，可映射到脚本 |
| 可观测 | 状态字、结果码、测试钩子（`#ifdef AODF_TEST`）；**量产关闭**危险后门 |
| 分层 | 单元（状态机）→ 集成（桩 HAL + 假 FPGA）→ 板级 HIL；禁止只有 HIL |
| CI 意图 | 至少「桩宿主核心用例子集」可本地一键跑；正式 CI 门禁二期可挂 |

**A-07 已冻（方案乙·照承）**：主路径为 **pytest 编排 + 宿主编译的待测 C（链 `port/stub`）**；目录意图与钩子见 §6.1.7。与 W5 TEST 回归矩阵（oracle CSV）挂接＝MCU 栈 BLOCKED 腿解除后的消费面（TC 真源制·用例依据只认本仓 SYS/ARCH/ICD/DD/FMEA）。

## 5.5 分级串口日志（SYS-69 现行·平台面照承）

本地**工厂/调试串口**吐日志正文（物理口与主机 USB 业务口分离）；**运行时阈值**经主机协议改写（ICD-HOST v0.7 承袭面 `LOG_LEVEL` / AHP `SET_LOG_LEVEL`），由 MCU-HOST 解帧后调 MON。

| 项 | 冻结意图 |
| --- | --- |
| 级别 | **错误 / 警告 / 信息 / 调试** 四级；运行时阈值过滤；**量产默认关闭调试级**（默认阈值 = 信息） |
| API | 统一 `AodfLog*`；带模块标签；**每行行首带系统运行时间毫秒戳**（读 `aodf_hal_tick_ms`）；业务禁止直打 USART |
| 交权 | **MCU-MON**：级别策略、行首毫秒戳格式化、静态环、`AodfLogSetLevel`；**MCU-HOST**：解帧读写阈值（须写令牌才可写）并调用 MON；**MCU-BRD**：调试串口 bring-up、主循环排水；**MCU-HAL**：UART 发送 + 嘀嗒毫秒读数 |
| 控制面 vs 正文 | 主机协议只改/读**阈值**；日志**正文**仍出工厂调试串口 |
| 实时纪律 | 中断路径禁止完整格式化与阻塞发送；环满丢弃；排水单模块 ≤2 毫秒预算，不得拖死踢狗 |
| BL | 允许仅错误/警告精简日志，同物理调试口；**不**实现主机改级别 |
| 禁则 | 禁止输出密钥/签名私钥；禁止用日志正文占用主机写会话 |

详设落点：MCU-MON · MCU-HOST · MCU-BRD §6.1；协议真源 **ICD-HOST v0.7**（命令字终值以现版 §3 分层命令表为准·L2 永不入 CDC 文本面）。

---

## 5.6 监护与指示交权（MDR 改型·SYS-24/71·SW-07/10/21 现行）

| 项 | 冻结意图 |
| --- | --- |
| 板温 | **板载数字温度两路**（`read 15` 钟温槽＋区 C `0x0105 TEMP_CLK_x10C`·拍板㉓①）——MON 采样与阈值；**无壳温硬腿**（J23 TEMP 预留不启用·MDR-06 壳温腿转机台域兜底）；**未停机温度告警＝`FAULT_LATCH` bit15 黄级**（橙·板温或钟温任一·拍板㉔-⑨·阈值 W3/W4）；未贴装/传感器失效报「传感器未使能」并按安全侧处置，**禁止**假温、**禁止**假亮橙灯 |
| 24 V | 射频母线 **`V24_SENSE`** 窄窗约 23.5～25.0 V（含回差与浪涌静默·欠压/过压均 Mute＋故障码·细则 MCU-MON；PROT_EN bit2 电压类＝欠压＋过压同门控·拍板㉔-②）；HAL ADC（V20 实证＝网 `24V_SENSE_ADC` U30.22/PA5·**熔断前**公共母线·11:1 分压〔ARCH §4〕） |
| 分轴熔断活态（v0.2 新增） | MCU **不直采**板级 `FUSE_24V_OK_X/Y` 硬线（V20 PCB 无 MCU GPIO 连线·勘正详见 §5.9/文首总账）——熔断后分轴活态＝**MBX `0x007F FUSE_SENSE`**（bit0/1＝fuse_ok_x/y·只读非锁存实时镜像·ICD-MBX v0.15／FPGA-DD 05 册 §7.3.1a）入 MON；与自身 ADC `24V_SENSE_ADC`（PA5）母线直采合并汇总 SYS-24 使能联锁链（六项之一·独立于保护投退；主机镜像＝ICD-HOST `0x011A INTERLOCK_SENSE`） |
| 驻波 | 硬件/FPGA-FLT 真源；MON 读 MBX `FAULT_LATCH` 并镜像 HOST；检波侧电压驻波比告警阈见 MCU-MON / SW-07（占位 **4.00**·终值随 MDR-51/W3 复核）；SYS-71 关闭侧不报假驻波、不点黄灯 |
| 三保护投退 | `PROT_EN[2:0]`（bit0 驻波/bit1 温度/bit2 电压类·ICD-MBX 0x0118）——**软保护面投退**（MCU-MON 执行）；熔断/轨硬腿**不受投退门控**（SYS-24 使能联锁链不缺项·ARCH §4 严禁实现层耦合·FPGA-DD 05 册 §3.2 同构） |
| 面板灯 | **四色灯**（SYS SW-10 现行）：**绿**=加载完成常亮，打点中以 2 Hz 闪烁；**红**=故障停机或加载失败以 2 Hz 闪烁（**不**表示电源正常）；**黄**=未停机驻波告警常亮；**橙**=未停机温度告警常亮。硬跳闸点红灯、**不**记黄灯。**无**蓝灯。面板灯由 MCU-MON 驱动 |
| Mute | 软件路径经 MBX `CTRL_CMD=3`（MDR CTRL_CMD 收缩族 1/3/4/7·ICD-MBX v0.15）；与 BRD 踢狗分家 |
| FPGA 心跳 | MBX `HB_CNT`；100 毫秒无变化 → Mute + 锁存；**不得**停 BRD 踢狗 |
| E-5 运行期诊断 | 使能态 FWD 基线·黄级告警**不 trip**；**上电发射方案否决**（违 MDR-53/SYS-26）——落 MCU-MON（拍板㉔-⑧） |
| 主机镜像 | 温度/电压/故障由 MON 产出，HOST 只映射 **ICD-HOST v0.7 区 C**（`0x0104/0x0105` 温度·`0x0106/07/0118/119` 检波四路＝`read 21~24` 同语义·`0x0102` 故障硬掩码 **0x21FF**） |

详设：MCU-MON §3～§5。

---

## 5.7 状态字、故障镜像与交权（架构交权·MDR 改型）

本册**不**汇编 `STATUS0`/`MDR_STAT` 各位，也**不**实现逐位校验；只钉 MCU 栈交权，位组真源＝**ICD-MBX v0.15 §6**（字节真源）。

| 项 | 冻结意图 |
| --- | --- |
| `STATUS0` | 片内位真源在 FPGA（经邮箱·**MDR 重定义版**）；MCU-HOST 向主机镜像；软件位（若有）由 HOST/MON 按 ICD-HOST v0.7 合并，须写清位源（检查单 A4.15） |
| `MDR_STAT` 位组 | 装载期就绪门 bit0（装载窗 MCU 观测写拒态）/chirp 活动粘滞 bit8（写 0 清·**HOST 轮询不作生效判定**）/Null 防护 bit9（复位默认 1）/功率越限计数族——真源 ICD-MBX v0.15 |
| 故障字 | FPGA 硬锁存经 **MCU-MBX** 读出（`0x0004`/`0x0005`）；MCU-MON 监护；HOST 按 ICD-HOST v0.7 合并镜像（**`0x0102` 硬掩码 `0x21FF` 保持**·含 `lat_lmk_unlock` bit13/故障码 14·**勿占 bit9…12**）；**失步面裁**——bit8/码 9＝`lat_mmcm_unlock`/`FC_MMCM_UNLOCK`（05 册定谳·变更票 05-T5 挂票板） |
| 四项时间 | **裁除**（mot 专属·MDR 页无此族——ICD-MBX v0.15） |
| 软停续打 | **裁除**（点列播放语义） |
| `LAST_FTW`/`ARR_CRC`/`ARR_VER` 观测 | `ARR_CRC`/`ARR_VER`＝**FPGA boot 自写只读**（拍板⑳/⑨）——MCU 只读观测＋boot 后对账（S-ARR 对账链·ICD-STOR §6：重启 `ARR_VER` 对账·不对账不算成功） |

详设：MCU-HOST · MCU-MBX · MCU-MON。

---

## 5.9 板级硬线与时钟配置交权（逐字承接＋MDR 增量）

本册只钉**谁驱动、禁止什么**；电路与脚表真源在 **HW-DD 册（V20 板级差分册·投板冻结真源）**，协议位图真源在 ICD。

| 项 | 冻结意图 |
| --- | --- |
| 功放电源遥控 | MCU 经板级硬线 **`PA_PSU_RC`**（U30.28/**PB1**）**开漏输出**驱动功放电源远程开关机；**不经**邮箱寄存器转继电器命令；**禁止**推挽强驱高。**开漏写高（释放靠板上拉）＝请求输出关**、写低（灌）＝撤除关断允许输出——板上标注 **「OD, Low => 24V on」**·极性与本册口径 100% 吻合〔2026-12-11 原理图 Sheet 18 实证〕；**V20 上拉轨＝6V_SYS（R216 22K）**（旧册 3V3_DIG＝旧板读法·v0.2 勘正）→ **PB1 必须配置 5V 容忍（FT）纯开漏输出**（`GPIO_MODE_OUT_OD`＋**关内部上拉**·防内部二极管向 3V3_MCU 倒灌·22K 限流上拉 6V_SYS 安全承受·GD32F303 PB1＝FT 脚）；链路＝R220 10K→NPN Q6（MMBT3904）→PMOS Q5（AO3401）开关 `PA_PSU_RC+`；复位/高阻期靠板上拉保持关断（SYS-24 联锁物理执行面跨 MCU/FPGA 分工·as-built 注 SYS v0.32 SYS-24 备注列；详设 MCU-BRD / HW-DD 差分册） |
| LMK04832 配钟 | **仅 MCU** 在应用启动路径写 LMK 全表（BL 默认不写）；三线 `LMK_SCK`/`LMK_SDIO`/`LMK_CS_N`；**禁止**与邮箱 SPI2 共脚或经 FPGA 转发；PLL1 选 CLKin1；运行时锁定真源为板级 **`LMK_PLL_OK`→FPGA**，MCU 不以 GPIO 当锁定脚；失锁**不**自动拉低 `PA_PSU_RC`（ARCH §6/06 册同构） |
| `RF_FB_EN` | 主机经 MCU 写入邮箱 `0x0078`（ICD-MBX 公共底座·出厂默认 `0x0003` 前后向全开）＋`PART_CFG` 掉电保持语义（ICD-STOR §4）；本册不另定字节 |
| **`MCU_STAT_1` 直驱**（MDR 新增） | MCU 单 IO 直驱（双缓冲→两座 pin64·**非 FPGA 出脚**）；**就绪位 1 后拉高**＝boot 完成口径；复位/高阻期板级下拉保持低；GOLDEN_MAINT 期保持低 | 
| **`FUSE_24V_OK_X/Y` 状态汇采**（MDR 新增·v0.2 勘正） | **MCU 不直采板级硬线**——V20 实证 `FUSE_24V_OK_X`＝U1.E2+U53.1+RP10.3／`FUSE_24V_OK_Y`＝U1.G2+U53.7+RP10.1·**均无 MCU GPIO 连线**（2026-12-11 原理图 Sheet 11/18）：分轴熔断活态经 **MBX `0x007F FUSE_SENSE`**（只读非锁存·ICD-MBX v0.15／FPGA-DD 05 册 §7.3.1a）入 MON；母线电压＝自身 ADC `24V_SENSE_ADC`（PA5）直采；MON 汇总 SYS-24 使能联锁链（六项之一）——**MCU-BRD 禁写 `FUSE_24V_OK_X/Y` GPIO 初始化**（板上无此引脚） |
| **配置回装**（MDR 新增） | **回装执行＝FPGA boot 自主**（`fpga_arr_load` 顺带读 PART_CFG-MDR 12 字段→MDR 页初始化·ICD-STOR §3 序 4/§4 冻面）；校验败/擦除态→构建默认兜底＋`MDR_STAT` bit10 观测〔拍板㉛〕；MCU 面＝S-CFG 回写腿（`T_MERGE`）＋观测（MCU-ARR 卷·v0.3 消歧） |
| ARCH 交权 | 整机就绪/允许/失电失锁矩阵真源 **ARCH v0.10**；MCU 侧实现不得另写第二套整机状态叙事 |

详设：MCU-BRD · MCU-MBX · HW-DD 册（`specs/20-模块详细设计/HW/`）。

---

## 5.8 身份装载与硬件改版号（照承·锚换引 ICD-HOST v0.7）

本册只钉 **谁采样、谁组装、谁映射、失败语义**；窗表电阻毫伏真源在 HW-DD 册，协议字段布局真源在 ICD-HOST v0.7 承袭章（身份编码承袭·§0 处置总表）。

| 项 | 冻结意图 |
| --- | --- |
| 传感 | 两路电阻分压网名 **`HW_REV_SENSE_HI`** / **`HW_REV_SENSE_LO`**，各进 MCU ADC 一路；每串满量程 **8 区**（两端禁区 + **6 可用码** `0x01`…`0x06`） |
| 译码映射 | HI → `PRODUCT_LINE`（`HW_REV` 高字节）；LO → `BOARD_REV_CODE`（低字节） |
| 装载时机 | **MCU-BRD** 在 APP bring-up、以及 **MCU-BL** 在进入可受理主机会话之前，均经 **MCU-HAL ADC / Unique ID** 完成双通道采样、窗译码与机号填充；须在主机可查询身份**之前**就绪 |
| 失败语义 | **任一路**开路、近地、越窗或 ADC 未就绪 → 整字发布 **`HW_REV=0xFFFF`**；**禁止**半合法高低字节组合；**禁止**用编译期常量冒充有效改版码 |
| `MCU_ID` | 读 GD32 Unique device ID 填 16 字节；全 0 视为无效机号 |
| 主机可见（APP） | **MCU-HOST** 映射组装后的 `HW_REV`、`MCU_ID` 及版本/晶体等身份字段（AHP 身份命令族覆盖面随 ICD-HOST v0.7 现版；L1 `ver?`/`sn?` 文本面同源）；**不**映射各串毫伏或传感标志寄存器 |
| 主机可见（BL） | Bootloader **必须**装载并发布升级确认所需身份子集：至少 `MAP_VER`（**0x0201**·ICD-HOST v0.7）、`DEVICE_MAGIC`、`PROTO_VER`、`MCU_FW_*`（报 **BL** 版本）、`HW_REV`、`MCU_ID[16]`、`BIND_FLAGS` bit0；**USB AHP 单通道同值**（RS485 精简升包腿裁·A-03）。晶体 UUID / 面板 `SERIAL_ASCII` 在 BL **可不装**（读 0） |
| 升级门闩 | **禁止**因 `HW_REV=0xFFFF` 或 `MCU_ID` 无效而拒绝救砖升包（强制 BOOT / 救砖优先）。上位机升级工具**应当**展示并请操作者确认板改版与机号后再下发 BEGIN |

详设：MCU-BRD §15 · MCU-HAL 附录 · MCU-HOST §3.1 · HW-DD 册。

---

## 6. BL 与 APP 职责切分

**跨栈职责红线（SYS v0.32 文首四句·继承旧主本·三性检查纪要 M-2 落条）**：①上位机不进实时环；②**MCU 不写 DDS 并行口**（HW-30：AD9910 SPI Master 仅 FPGA·MCU 禁并联访问——MCU 侧 SPI 从端只有邮箱与 DFlash 借道·DDS 配置经 MBX 代理）；③FPGA 不做文件系统（存储编排骨法归 MCU-ARR/UPG·字节布局真源 ICD-STOR）；④30 W 功率级不回数字板（A3 功放后级链不进 V20 板·MDR-04）。红线系跨栈切分约束·本册为 MCU 侧锚点（全栈 DD 各自随注）。

| 职责 | MCU-BL | MCU-APP |
| --- | --- | --- |
| 复位后首指令 | **是** | 否 |
| 写自身 APP 区 Flash | **是（唯一写者）** | **禁止**（只可写元数据请求字，若策略允许） |
| 主机升 MCU-APP | **主路径** | 可转发「请进 BL」 |
| 主机升 FPGA-APP（FORCE+SEL） | **主路径（已冻 A-01）**：BL 升级态内打 FORCE/SEL、写 PFlash APP 槽 | 可预检/**UPG 容器解析**/组包后**请求进 BL**；**禁止**在 APP 内完成 PFlash 擦写 |
| 写 FPGA Golden | **禁止** | **禁止** |
| 邮箱业务 / 调试 | 否（BL 保持最小） | **是**（MCU-HOST / MCU-MBX / MCU-ARR） |
| AD9910 上电配置 / SPI_BOOT | 否 | **否**（真源 **FPGA-DD 01 册** `fpga_dds_spi_boot`；调试经 MCU-MBX） |
| 看门狗 | **FWDGT 统一参数制**（BL/APP 同一套·拟案 2 s 超时·预分频/重装终值 BL/BRD 详设钉）——GD32F303 FWDGT 一旦开启**硬件复位前不可软件关闭**：BL 开启后**跳转前喂满一次**；APP 入口（`main` 首行·外设初始化前）**立即同参重装喂狗**——杜绝交接期误复位〔v0.2 新钉〕 | APP 正常喂狗（**借道期照常**·邮箱不可达窗 ≤~0.5 s·同参制） |

### 6.1 打开项（全部已冻·照承＋MDR 随注）

| ID | 问题 | 结论 / 默认 | MDR 随注 |
| --- | --- | --- | --- |
| **A-01** | FPGA-APP 现场写入放在 BL 还是 APP 维护态 | **已冻 · 方案甲**：写入与 FORCE/SEL 编排在 **BL 升级态**。APP 只可预检后请求进 BL，**不得**在 APP 内擦写 FPGA-PFlash | 升级七步（STOR §5 兑现＝FPGA 守卫只见地址窗＋命令白名单·容器解析归 MCU）；FPGA 侧实现＝本仓 FPGA-DD 10 册 MultiBoot |
| **A-02** | USB 升 MCU 用官方 DFU 类还是沿用 AHP/自定义 Bulk | **已冻**：**ICD-HOST 命令族 + AHP Bulk**；**不**实现 USB DFU 设备类 | ICD-HOST v0.7 §6 AHP 命令族现版 |
| **A-03** | RS485 升级是否允许在 BL | 旧冻＝BL 在 RS485 提供精简升包状态机 | **MDR 裁除**（RS485 全腿裁·拍板⑦）——BL 升级通道＝**USB AHP 精简升包会话**单通道；救砖＝USB |
| **A-04** | BL/APP 是否静态链接同一份 SPL/USBD | **已冻**：两镜像独立链接单元各链子集；原厂库分源分版（BL 钉稳定版）；**禁止**运行时跨镜像调对方函数 | 照承 |
| **A-05** | APP 向量偏移与 VTOR | **已冻**：跳转前 **VTOR→APP**；与链接脚本/启动文件成对 | 照承 |
| **A-06** | HAL 头文件/目录命名与 BL 子集范围 | **已冻**：`aodf_hal_*.h`（不带器件名）；适配 `port/gd32f30x/`、桩 `port/stub/`；BL 子集＝clk/gpio/tick/wdt/flash/usb(AHP)/spi/ADC/Unique ID（**UART 精简升包腿裁**） | 随注已内联 §5.3 |
| **A-07** | 自动化测试框架与目录 | **已冻 · 方案乙**：pytest 编排 + 宿主桩；`AODF_TEST` 量产关闭 | 与 W5 oracle 台账挂接见 §5.4 随注 |

#### 6.1.1 A-01 冻结说明（方案甲·照承）

1. 现场升 **FPGA-APP** 时，MCU 须处于 **BL 升级态**（强制 BOOT、升级请求标志、或 APP 预检后复位进入）。  
2. **MCU-BL** 负责：拉高 `FPGA_FORCE_BOOT` 并重配 → Golden BOOT 窗驻留 → `SPI_PATH_SEL`×`DF_REQ` 只写 APP 槽 → 校验 → 安全默认后重配且 FORCE 采样为低。  
3. **MCU-APP / MCU-UPG** 负责：与主机命令握手、关射频意图、版本/矩阵预检、**UPG 容器解析（image_type/双 CRC/map_ver 兼容域·ICD-STOR §5）**、置「进 BL 升 FPGA」请求；**不**实现 PFlash 编程原语。  
4. 上位机可对已驻留 BL 的会话直接传 FPGA-APP 包，或先令 APP 进 BL 再传包；命令族真源＝ICD-HOST v0.7 §6（S-UPG 流程编排真源＝ICD-STOR §6）。

#### 6.1.2 A-02 冻结说明（HOST / AHP·照承＋MDR 锚）

1. USB 上升级 **MCU-APP**（及按 A-01 在 BL 内升 **FPGA-APP**）使用 **ICD-HOST v0.7 升级命令与状态语义**，线上帧为 **AHP + USBD Full-Speed Bulk**。  
2. **禁止**把现场升级主路径做成 USB **DFU 设备类**。  
3. （旧 RS485/Modbus 承载腿**裁除**——拍板⑦；自有 Modbus 页 FC03/16＝APP 运行业务面·非升级通道。）  
4. 原厂库例程仅作 **Flash 擦写与 USBD 栈**参考，不得照搬为产品协议。  
5. 详设落点：MCU-BL 升级会话、MCU-HOST（APP 侧 USB）、PC 栈（H3/H5 消费）、ICD-HOST v0.7 升级章、ICD-STOR v0.7 §5。

#### 6.1.3 A-03 处置说明（**MDR 裁撤登记**）

1. 旧冻＝BL 在 RS485 上提供精简升包状态机（无 USB 场景救砖）。  
2. **MDR 裁除依据**＝拍板⑦（H4 RS485 总线宿主裁撤·主机现场口＝USB CDC 单通道）＋无点列兼容义务。  
3. **MDR 口径**＝BL 升级通道＝**USB AHP 精简升包会话**（与 APP 侧 HOST 升级语义同族·仅传输适配层不同）；救砖＝USB。  
4. 旧 §5.1/§5.3/§8/§10 中 RS485/Modbus-from-站腿一律按本条裁读。

#### 6.1.4～6.1.7 A-04/A-05/A-06/A-07 冻结说明（逐字照承）

（A-04 两镜像独立链接子集/禁止跨镜像运行时调库；A-05 关中断→写 VTOR→装栈指针→取复位入口跳转/APP 保险再写同值 VTOR；A-06 `aodf_hal_*.h`＋`port/gd32f30x`/`port/stub`＋BL 子集〔MDR 裁 UART 升包腿〕；A-07 pytest 宿主桩＋`#ifdef AODF_TEST` 量产关闭＋目录意图 `tests/mcu/`——正文逐字承旧册 §6.1.4～§6.1.7 @1deaba9，改型面仅 A-06 子集腿与 A-07 W5 挂接随注。）

---

## 7. 与 FPGA / 主机的交权（总体·MDR 改型）

```mermaid
sequenceDiagram
  participant PC as 上位机
  participant BL as MCU_BL
  participant APP as MCU_APP
  participant FG as FPGA_Golden
  participant FA as FPGA_APP

  Note over PC,FA: 正常运行（MDR 页命令/遥测/维护）
  PC->>APP: 业务命令 / 遥测读 / 维护会话
  APP->>FA: 经邮箱 MDR 页

  Note over PC,FA: 升 MCU-APP
  PC->>APP: 升级请求或强制 BOOT
  APP->>BL: 置标志并复位
  PC->>BL: 分块写 APP 区并校验
  BL->>APP: 跳转

  Note over PC,FA: 升 FPGA-APP（A-01 已冻：仅 BL）
  PC->>APP: 可选预检后请求进 BL
  APP->>BL: 置标志并复位（或主机已对 BL 会话）
  PC->>BL: FW-FPGA-APP 包
  BL->>FG: BOOT 窗 FORCE 驻留
  BL->>FG: SEL 写 PFlash APP 槽
  BL->>FG: 重配且 FORCE 为低
  FG->>FA: MultiBoot 进入业务
```

细则真源：**ICD-HOST v0.7**（升级命令族/身份/MAP_VER 0x0201）·**ICD-MBX v0.15**（§4a BOOT 时序·Golden 轻量邮箱禁混读·MDR 页）·**ICD-STOR v0.7**（§5 UPG 容器·§6 S-UPG 编排主真源）·FPGA-DD 10 册（MultiBoot/守卫白名单）·**A-01 方案甲**。

【MDR 随注】**补偿阵两腿不涉本图升级泳道**：boot 装载腿＝FPGA 自主（`fpga_arr_load`·MCU 零参与·FPGA boot 不依赖 MCU）；持久化腿＝APP 期 MCU 借道回写（S-ARR 九步＝ICD-STOR §6 主真源：强制备份＋借道擦写＋对账链〔写后读回＋重启 `ARR_VER` 对账〕＋`array?` 收尾）。

---

## 8. 任务与并发模型（APP·照承＋MDR 改）

| 项 | 默认 |
| --- | --- |
| 操作系统 | **一期无 RTOS**（前后台 + 中断）；二期再评 |
| 主循环 | 通信轮询/事件 → 邮箱代理 → 监护扫描 → **日志排水**（SYS-69） |
| 中断 | USB、SPI 完成、SysTick；**禁止**在中断里擦 Flash |
| 互斥 | USB **双脸写互斥**（CDC 文本 × AHP Bulk 同栈·MCU-HOST 口径；RS485 腿裁） |
| 超时 | 邮箱空闲等待、**借道 `DF_REQ` 事务**、装载观测：带单位参数，落 MCU-MBX / MCU-ARR |
| **借道期纪律**（MDR 新增） | `DF_REQ` 借道期邮箱不可达（≤~0.5 s）——踢狗照常、命令排队/拒绝语义、`T_MERGE` 合并防抖回写（拟案 200 ms·读改擦写＋读回校验·防抖窗掉电＝该批未持久化）〔拍板㉔-④·ICD-STOR §4〕 |

BL 内：**单线程状态机**（空闲 / 收包 / 编程 / 校验 / 跳转 / 错误）；**USB 单通道升包核心**（A-02；A-03 RS485 腿裁）。

---

## 9. 开篇顺序（本仓批次序·票 MCU-DD-01）

1. 本册（总体册·v0.1）＋MCU README（新写）＝根级先行批。  
2. **MCU-BL** → **MCU-HAL**（底座对·改型平移）。  
3. **MCU-BRD** → **MCU-MBX** → **MCU-MON** → **MCU-ARR**（旧 LUT 改型更名）→ **MCU-HOST** → **MCU-UPG**——逐卷随用户指令；每卷落树＝治理册 §6 登记一行。  
4. 方法资产四件（编码规范/偏离登记/两评审清单）随底座对批落树登记。  
5. 三件套制沿 FPGA-DD 例：每卷＝DD 正文＋设计 FMEA（旧卷带 v0.1 随卷改型平移）＋断言清单（MCU 栈新立·编号制沿旧 `B-xx`/模块前缀制）；联仿面＝宿主 pytest 栈（A-07）＋假 FPGA 桩，与 W5 oracle 台账挂接。

---

## 10. 验收（架构级）

结构覆盖与设计失效模式及效应分析、断言清单并列，互不替代。度量按开码产物：引导加载镜像统计 BL 业务源；应用固件统计 APP 业务源；金映像统计 FPGA Golden 可综合源；应用逻辑统计 FPGA APP 可综合源（MDR 开码树落位随 mcu-impl 开码票·构建目标命名届时定谳）。测试台、厂商库、桩，以及未编入该次仿真的源文件，不计入已覆盖分母。语句覆盖率验收下限 80%（目标带 80%~90%），判定（分支）覆盖率下限 70%（目标带 70%~80%），高于目标带上沿仍通过。

| 项 | 准则 |
| --- | --- |
| 双镜像 | 空 APP 或强制 BOOT 时设备可被主机救砖升 APP |
| 写保护 | APP 运行中无法擦 BL 区（策略+测试） |
| 业务隔离 | BL 不跑出光/跳频；APP 不进微秒环 |
| 升级分家 | MCU-APP / FPGA-APP / Golden 命令与存储不混（USER_IMAGE 裁·无此分家项） |
| A-01 | 实机或联仿：FPGA-APP 擦写仅在 BL 升级态发生；APP 运行态无 PFlash 编程路径 |
| A-02 | USB 现场升级枚举为 AHP/自定义 Bulk 业务设备，**不是** DFU 类；命令语义对照 ICD-HOST v0.7 |
| A-03 | ~~BL 在 RS485 上可完成升包会话~~ **MDR 裁撤**——验收改：BL 经 USB AHP 精简升包会话可救砖；升包核心与 APP 侧共用 |
| A-04 | 两镜像 map/链接产物各自完整；无 APP 对 BL 区函数地址的运行时依赖；原厂库版本可分叉且文档可追溯 |
| A-05 | 跳转后中断进入 APP 向量；VTOR 等于 APP 链接基址；运行态不改回 BL 向量基址 |
| A-06 | BL/APP 仅通过 `aodf_hal_*.h` 访问外设；BL map 含 USB(AHP)/SPI/Flash 等规定子集且无业务域符号；换芯只改 `port/` |
| A-07 | 本地可一键跑 pytest 宿主核心用例子集；量产无 `AODF_TEST` 后门；不以 HIL 为唯一验收 |
| **MDR 增量** | `MCU_STAT_1` 就绪位 1 后拉高（§4a 口径）；借道期踢狗照常＋T_MERGE 防抖；PART_CFG 回装＋安全侧兜底；UPG 容器解析＋map_ver 兼容域 |
| 资料可追溯 | 各镜像所用 SPL/USBD 版本分别钉到其工程引用的库目录名 |

---

## 12. 门禁与检查单适用性（架构层 · G0）

本册目标门禁＝**G0（架构可讨论）**，不是 G0.5 / G1（评审清单 v0.13 本仓批随底座对落树登记·逐字承接旧 v0.13 面）。

### 12.1 架构层已覆盖（G0）

| 清单簇 | 架构落点 |
| --- | --- |
| A1 边界/主名 | §0 / §1 / §5 / §6 |
| A2 追溯意图 | 文首消费锚六面（SYS v0.31/ARCH v0.9/ICD-MBX v0.14/ICD-STOR v0.7/ICD-HOST v0.7/FPGA-DD 九卷 G4） |
| A2.7 整本重检 | 本轮改型平移＝命名、双镜像、升级泳道、DCFG 取消、监护交权、状态字交权对 ICD-MBX v0.14 全对表 |
| A3 启动/升级主路径 | §4 / §6.1 / §7（完整中文转移条件） |
| A4 写互斥/通道分家意图 | §8；A-02；升级与业务分家 |
| A4.15 意图 | §5.7：STATUS0/MDR_STAT/故障交权落 HOST/MBX/MON；本册不逐位接线 |
| A5 安全默认意图 | 禁写 Golden；APP 不擦 BL；升级关射频：MCU-UPG 编排前置 + BL Golden 门闩（**B-05**） |
| C 可移植意图 | §5.3 / A-04 / A-06 |
| D 可测意图 | §5.4 / A-07 |
| E1～E5 / E8 / E9 | 双镜像、强制 BOOT、FORCE/SEL、命令族分离、内置 USB FS；DCFG 取消；STATUS0 交权 |

### 12.2 明确不适用或延后（勿在本册误勾 G1）

（逐字照承旧册 §12.2 表——子块状态机细表延后各卷详设/管脚 API 总表延后 HAL/BRD/逐位来源表延后 HOST/MBX/MON/A5.5 改评 B4/B1.1 延后 BL/B2.1 延后详设/B4.1 延后开码前/B5.* 板级 G2·G3/D1.* 用例正文 G1·G2。MDR 随注：E6 看门狗与 FPGA 心跳＝BRD 踢狗＋MON 心跳照承；E7 软停续打＝**裁除**；E9 状态字交权照承。）

### 12.3 详设开篇承接（不挡 G0）

| 优先开篇 | 须从本册带走的已冻约束 | 检查单主攻 |
| --- | --- | --- |
| **MCU-HAL** | A-04 / A-06 / A-07；C1.* | C 全节；D 可桩与目录 |
| **MCU-BL** | A-01～A-05；Flash 禁区策略；**USB 单通道升包核心** | B1.*；B3.1/3.3；分区数值与误擦防护 |
| **MCU-BRD** | A-05 二次 VTOR；APP bring-up；**MCU_STAT_1 直驱/PART_CFG 回装/`PA_PSU_RC` OC〔FT 纯开漏·6V_SYS 上拉〕/FUSE 状态汇采〔MBX 0x007F·非 GPIO〕** | A4.5；看门狗纪律〔FWDGT 同参制·APP 入口即喂〕 |
| **MCU-UPG** | 只编排进 BL；关射频意图；**容器解析** | B3.1；S-UPG 对表 |
| **MCU-HOST / MCU-MBX** | 双脸写互斥；MDR 页命令族；**A4.15** STATUS0/MDR_STAT/故障镜像；维护会话/借道会话语义 | B3；E4/E5/E9；A2.7 |
| **MCU-MON** | 监护交权；心跳；故障旁证；E-5；四色灯 | A4.15（软件故障位若有）；E6 |
| **MCU-ARR** | 借道回写＋T_MERGE＋对账链；标定数据面 | ICD-STOR §6 对表 |
| **MCU-DCFG** | **已取消**；勿开篇 | — |

---

## 13. 修订

**本仓独立链（自 v0.1 起）**：

| 版本 | 说明 |
| --- | --- |
| **v0.5** | 2026-12-12：**G4-MCU 冻结轮引用现版化 sweep**（票 MCU-DD-01·G4 批·检查单 [`2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md`](../MCU/2026-12-12_G4-MCU_MCU-DD九册冻结检查单_v0.1.md)）——消费锚 SYS v0.31→**v0.32**／ARCH v0.9→**v0.10**／ICD-MBX v0.14→**v0.15**（三笔上游差量均不在 MCU 消费域·语义零损·沿 G2 冻结轮 sweep 先例）＋修订史历史行保持起草时点不改（append-only）；同批卷首落 G4 冻结块＝**版终态 v0.5** |
| **v0.4** | 2026-12-12：**三性检查批 §6 跨栈职责红线＋HW-30 落条**（票 MCU-DD-01 随批·纪要 [`reviews/30-MCU/2026-12-12_REV_NEW-ARCH-MCU-DD八卷三性检查与上游对表纪要_v0.1.md`](../../reviews/30-MCU/2026-12-12_REV_NEW-ARCH-MCU-DD八卷三性检查与上游对表纪要_v0.1.md) M-2·①类勘正）——SYS v0.32 文首「职责切分红线四句」（①上位机不进实时环②MCU 不写 DDS 并行口③FPGA 不做文件系统④30 W 功率级不回数字板）在 MCU-DD 九册零落条（SYS FMEA §4 第 5 条 M05 对策核验钩子 HW-30 无锚）·§6 章首补红线段＋HW-30 锚注（MCU 侧架构天然满足·红线入册补文面）；零契约触碰·零语义新增（架构既有约束文面化）。 |
| **v0.3** | 2026-12-12：**ARR 卷批 PART_CFG 回装措辞消歧**（票 MCU-DD-01 ARR 轮随批·文面勘正零语义新增）——行 180 bring-up 链「**PART_CFG 回装**」→「**PART_CFG 回装观测**」（**回装执行＝FPGA `fpga_arr_load` boot 自主**〔ICD-STOR §3 序 4/§4 冻面·拍板⑳ 同族〕·MCU 面＝`MDR_STAT` bit10 兜底观测＋字段旁证·回写腿归 MCU-ARR）＋§配置回装表行同步（回装执行＝FPGA boot 自主·校验败→构建默认＋bit10·MCU＝S-CFG 回写腿＋观测）——原措辞「PART_CFG 回装」未分执行主体·系 impl 期双实现歧义源·消歧防双真源（详 MCU-ARR DD 总账 #13）。 |
| **v0.2** | 2026-12-11：**硬件实证勘正批**（票 MCU-DD-01·用户四点核对〔两条必修冲突＋两条工程约定〕·对照 2026-12-11 V20 原理图 Sheet 11/18）——①**`FUSE_24V_OK_X/Y` 交权口径勘正**＝MCU 不直采板级硬线（V20 无 MCU GPIO 连线·X＝U1.E2+U53.1+RP10.3／Y＝U1.G2+U53.7+RP10.1）：熔断前母线自身 ADC `24V_SENSE_ADC`（U30.22/PA5）直采＋熔断后分轴活态读 **MBX `0x007F FUSE_SENSE`**（bit0/1＝fuse_ok_x/y·只读非锁存·ICD-MBX v0.14／FPGA-DD 05 册 §7.3.1a）——文首总账/§1.1/§5.6〔新增分轴熔断活态行〕/§5.9/§12.3 五处对齐＋**MCU-BRD 禁写该二网 GPIO 初始化**②**`PA_PSU_RC` 上拉轨勘正**＝3V3_DIG→**6V_SYS（R216 22K）**〔Sheet 18·链路 R220 10K→Q6 MMBT3904→Q5 AO3401〕＋板上标注「OD, Low => 24V on」极性确认与本册 100% 吻合＋**PB1 必须配 5V 容忍（FT）纯开漏**（关内部上拉·防向 3V3_MCU 倒灌）③**§4 强制 BOOT 硬件映射钉死**＝K1→PC13 `FORCE_MCU_BL` 低有效；与 BOOT0（U30.60·R87 10K 下拉·仅出厂串口 ISP 救砖）分家；K2→NRST＝复位键非 BOOT 语义（MCU-BL 详设锁死）④**§6 看门狗 FWDGT 统一参数制新钉**（拟案 2 s·终值 BL/BRD 详设钉）＝BL 跳转前喂满一次＋APP `main` 首行立即同参重装喂狗（FWDGT 开启后不可软件关闭·杜绝交接期误复位）。冻结卷零触碰（SYS-24 六项原文「①24 V＝`V24_SENSE` 母线感测…端子保留·挂接随 W3」与本勘正同向·A4.16 不触发）。 |
| **v0.1** | 2026-12-11：**MDR 改型平移批**（票 MCU-DD-01·根级先行·NA 自办拍板㉗）——自旧仓总体设计（文内 v1.3.18·590 行·A-01～A-07 全冻）@1deaba9 改型平移：①单形态纯化裁除＝RS485 全腿〔A-03 裁撤登记·拍板⑦〕/USER_IMAGE/四项时间/软停续打/失步旧义〔bit8/码 9 重定义 mmcm〕②MDR 增量交权＝`MCU_STAT_1` 直驱〔00 册 v0.9〕/阵装载两腿〔拍板⑳〕/`FUSE_24V_OK_X/Y`/PART_CFG 回装/借道期喂狗＋`T_MERGE`/E-5/UPG 容器解析归 MCU③模块更名＝MCU-LUT→**MCU-ARR**；DCFG 废止登记照抄④锚换引＝SYS v0.31/ARCH v0.9/ICD-MBX v0.14〔MDR 页/§4a/Golden 禁混读〕/ICD-STOR v0.7〔编排主真源〕/ICD-HOST v0.7〔PID 0xA0E0/MAP_VER 0x0201/0x21FF〕/FPGA-DD 九卷 G4⑤旧修订史 0.1→1.3.18 全量承接（下表·append-only）⑥数字温度两路/E-4 bit15 黄级改型（拍板㉓①·拍板㉔-⑨）⑦§9 改批次序·§10 验收 A-03 改 USB 口径。 |

**旧修订史（全量承接·append-only·不改写）**：

| 版本 | 说明 |
| --- | --- |
| **1.3.18** | 2026-11-19：MCU-HOST 1.29——COMMIT 失败细因码拆分（ICD-HOST「02m3」）。 |
| **1.3.17** | 2026-11-13：§12.3——上电／进程重启恢复 HOST `IMAGE_CRC_*`（旧线 USER_IMAGE 面·MDR 裁除·仅作历史承接）。 |
| **1.3.16** | 2026-11-05：§12.3 MCU-HOST/MBX 承接 ICD-HOST `IMAGE_CRC_HI`/`LO`（同上·MDR 裁除面）。 |
| **1.3.15** | 2026-10-27：§5.9 `PA_PSU_RC` 改为 **开漏输出**（写高＝释放关断、写低＝灌允许）；废止推挽强驱高。 |
| **1.3.14** | 2026-10-27：§5.9 `PA_PSU_RC` 补 **高=关断请求** 与板上拉到 3V3_DIG。 |
| **1.3.13** | 2026-10-17：主机现场口口径由 RS422 改为 **RS485**（**MDR 裁除面·历史承接**）。 |
| **1.3.12** | 2026-10-17：§5.6 面板灯四色语义；一期贴 TMP102（MDR 改型＝数字温度两路）。 |
| **1.3.11** | 2026-10-11：一期器件改 **GD32F303RCT6**。 |
| **1.3.10** | 2026-10-09：栈顶层补钉——ICD v1.15、ARCH/主文件链挂接；§5.6 V24 窄窗；§5.7 故障合并 bit13/`0x21FF`；新增 §5.9。 |
| **1.3.9** | 2026-10-06：§5.8 / A-06——BL 升级态必须装载并发布 `HW_REV` 与 `MCU_ID`；救砖不因身份无效拒包。 |
| **1.3.8** | 2026-10-04：新增 §5.8 身份装载与硬件改版号交权；双串 8 区与 `HW_REV=0xFFFF`。 |
| **1.3.7** | 2026-10-03：BL HAL 子集补经 FPGA 的 SPI 速率一期 7.5 MHz、上限 8 MHz。 |
| **1.3.6** | 2026-10-02：对照检查单 0.10：新增 §5.7 状态字/故障/四项时间交权；§12 补 A2.7/A4.15/E9。 |
| **1.3.5** | 2026-10-01：**取消 MCU-DCFG**：SPI_BOOT/`cfg_fsm` 仅 FPGA；调试→MBX；夹 `01` 废止不新开。 |
| **1.3.4** | 2026-10-01：MCU-DCFG 边界对账：SPI_BOOT/`cfg_fsm` 真源在 FPGA。 |
| **1.3.3** | 2026-09-30：MCU-MON-02～04：§5.6 监护交权；E6 心跳落 MON；阈值 35.0/40.0 ℃。 |
| **1.3.2** | 2026-09-30：SYS-69：§5.5 每行日志行首须含系统运行时间毫秒戳。 |
| **1.3.1** | 2026-09-30：SYS-69 补强：运行时日志阈值经 HOST 改写。 |
| **1.3** | 2026-09-30：SYS-69/MCU-15/SW-37：分级串口日志交权。 |
| **1.1.2** | A-04/§5.3：HAL H-01——开码起原厂库立刻分叉。 |
| **1.1.1** | §9：MCU-HAL 详设已开篇。 |
| **1.1** | G0 三性再审：§12 检查单适用性与详设承接。 |
| **1.0** | 关闭 A-07（方案乙）：pytest＋宿主桩；**A-01～A-07 全部关闭**。 |
| **0.9** | 关闭 A-06：`aodf_hal_*.h`＋port 目录＋BL 子集。 |
| **0.8** | 关闭 A-05：跳转前 VTOR→APP。 |
| **0.7** | 补强 A-04：原厂库源码允许 BL/APP 分开。 |
| **0.6** | 关闭 A-04：BL 与 APP 各自静态链接所需子集。 |
| **0.5** | 关闭 A-03：BL 精简升包状态机（RS485 腿·**MDR 裁除面**）。 |
| **0.4** | 关闭 A-02：USB 现场升级用命令族＋AHP Bulk；不用 DFU 类。 |
| **0.3** | 关闭 A-01（方案甲）：FPGA-APP 现场 FORCE/SEL 擦写仅在 BL 升级态。 |
| **0.2** | 增补 §5.3 MCU-HAL、§5.4 自动化测试；打开项 A-06/A-07。 |
| **0.1** | 开篇：目录结论、双镜像、职责切分、打开项、开篇顺序。 |
