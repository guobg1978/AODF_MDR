# DD · FPGA-CFG 配置 Flash 与 MultiBoot（MDR 流模式）

日期：2026-12-11 · **版本 0.3**（0.3＝联仿轮·10-T3 收口·详修订记录） · 类型：`DD`
模块：**FPGA-CFG**（配置 Flash 与 MultiBoot；目录 `10`）·RTL 形态 `fpga_cfg_app`·顶层例化 **`u_cfg`（APP 仅 stub）**·Golden 工程＝独立轻量比特流（00 册 §5.4 逐字）
状态：**G4 已冻结 v0.3（2026-12-11·零修正原版冻结〔G2 先例〕·冻结块下）**（平移·联仿轮·开口 **10-T1..T6**）
正本关联：**ICD-MBX v0.14**（G2 冻结·§1 硬线六件／§2 共享 SPI 与作主例外／§3 帧格式＝轻量邮箱同形短帧／§4a BOOT 时序；**「Golden 定向 18.1 表与 SPI-01..05、BOOT 窗 FORCE 语义、Golden 守卫 3 µs 事务头间隙（MBX-PF-01..06·轻量邮箱 0x0004 原因码/粘滞）——逐字复用〔A35T 本地钟复核挂 MDR-FPGA-01〕」＝MBX §4 冻结声明逐字消费**） · ICD-STOR **v0.7**（G2 冻结·§5 PART_UPG 容器＝「提交/搬运＝W4 MDR-70〔Golden 维护态〕；本卷只钉容器与校验」指针落卷） · ICD-HOST **v0.7**（§5 区 F 暂存传输窗 OBJ 2/3＋`FW_FORBIDDEN_GOLDEN`/`FW_VERIFY_FAIL` 主机细码） · SYS-MDR **v0.31**（SYS-64~67 并号全形态继承·MDR-02 构建矩阵·MDR-53 默认态·MDR-70 升级流） · ARCH-MDR **v0.9**（§5 整机启动·板级「双 Flash 分离＝GD25Q64E×2〔8 MiB 各〕」） · SYS 需求分解与设计 FMEA 摘要 **v0.18**；G4 冻结前＝在册可修·冻结后＝变更票＋A4.16。
上游真源：00 册 §4（主状态码 8/9＝配置路径产出·**不在 APP 主状态机内**）／§5.4（FPGA-CFG 行＝APP stub·Golden 独立比特流）／§5.8（共享资源唯一主责）／§6（复位与 BOOT 顺序①..⑥）；04 册 §7.1（APP 侧仅 DF_REQ 定向·SEL/FORCE 不译码〔本册 §11 回写要求兑现面〕）；06 册 §9.2A（G_CFG pf 组＋G_MBX 组 as-built 球号）／§10.4（pf_clk=L12＝STARTUPE2 纪律）；07 册（DFlash 主口＝APP INIT 窗·Golden 无涉——Golden 期 DFlash 向＝MCU 主透明转发）；02/01/05/13 册（无涉）。
平移锚：旧仓 `E:\Project\Laser\AODF`（只读·锚 **`d06fd7c`**）`Cursor/specs/20-模块详细设计/FPGA/10-配置Flash与MultiBoot/2026-09-29_DD_FPGA-CFG-配置Flash与MultiBoot_v0.1.md`（**文内 v1.10**·1151 行·**CFG-T1/T2/T3 全闭·无未闭债迁入**）＋伴随件断言清单 v0.1（`A10-*`）＋设计 FMEA v0.1（`T10-*`）＝**三件套素材锚**（10-T1 回填·旧 `.xlsx` 不迁移＝三件套制）。**伴生件已补（三件套轮 2026-12-11·v0.1 落树·G4 前齐·10-T1 收口）**：[设计 FMEA v0.1](./2026-12-11_DD_FPGA-10-配置Flash与MultiBoot-设计FMEA_v0.1.md)（旧 CFG FMEA v0.5 复验映射沿旧号＋新线 T10-24/25/26 轻量邮箱图三笔·**必做十一行 RPN≥100**）＋[断言清单 v0.1](./2026-12-11_DD_FPGA-10-配置Flash与MultiBoot-断言清单_v0.1.md)（APP 五条＋Golden 八条＝**必做十三行**）。**联仿向量件**＝[联仿向量 v0.1](./2026-12-11_DD_FPGA-10-配置Flash与MultiBoot-联仿向量_v0.1.md)（联仿轮 2026-12-11·必做十用例·**10-T3 收口载体**·G4 前齐·方案真源＝[PLAN 联仿方案 v0.1](../2026-12-11_PLAN_FPGA-联仿方案_v0.1.md)）。README 册集表 10 行＝**平移**（`fpga_cfg_app`·Golden/APP MultiBoot·Golden 轻量邮箱**图定谳点**＝本卷 §10 兑现）。
**🔒 G4 冻结块（2026-12-11·NA 在场制·用户指令「开 G4 冻结轮」·检查单八项全过）**：本册**零修正原版冻结（G2 先例）＝版终态 v0.3**——正文零口变化仅落冻结块；此后任何修改＝**变更票＋A4.16**；开口 T-row 开项（10-T2 W4＋W3／10-T4 MDR-FPGA-01／10-T5 W6·O14＋W5 TC／10-T6 W3）维持随票面推进·**冻结不闭票**。真源＝[G4 冻结检查单 v0.1](../2026-12-11_G4_FPGA-DD冻结检查单_v0.1.md)。

---

## 0. 模块定位

| 项 | 内容 |
| --- | --- |
| 主名 | **FPGA-CFG**（Config Flash & MultiBoot） |
| **双比特流形态** | **Golden 比特流**（轻量白名单设计：FORCE/MUX/GUARD/MB/轻量邮箱·本卷主体）＋**APP 比特流**（全业务·本卷仅 `u_cfg`＝**stub**）——两比特流**不同时驻留**（00 册 §4 注逐字）；同封装同球脚·未用脚安全策略＝§12 GIO 族 |
| 职责一句话 | Golden 侧：BOOT 决策（FORCE）／SPI 三向定向（MUX）／PFlash 守卫（GUARD·仅 APP 槽可写）／软 MultiBoot 跳转（MB·WBSTAR+IPROG）／轻量维护邮箱；APP 侧：**无 PFlash 写通路 stub**（配置启动＝配置控制器硬 MultiBoot·不经 DF_REQ/SPI 定向） |
| 不承载 | 升级包容器解析/兼容校验（＝MCU 侧·STOR §5/ICD-HOST §5 区 F——本卷钉机制与 checkpoint）；升级命令面（ICD-HOST）；借道 A1..A6（04 册·APP）；DFlash 主读（07 册·APP INIT） |
| 域（Golden 工程） | `clk_sys` 100 MHz（同 APP 时钟结构·MMCM 自参考钟；Golden 轻量树）＋`P_N_SYNC`=2 全异步入同步 |
| 逻辑资源 | Golden 合计 ≈**600–1 310 LUT／395–790 FF／0 BRAM18／0 DSP**（§15·A35T 复述） |
| 生死线 | 金区 `[0, P_PF_APP_BASE)` **仅 JTAG 可写**（守卫禁写）；APP 对 PFlash **零写通路**；升级全程安全态（MDR-70①·§12 承载） |

## 1. 迁移登记与裁除面（平移登记制）

| # | 旧资产（锚 `d06fd7c`·文内 v1.10） | 新落点 | 需重验 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | CFG-FORCE 五态＋规则 T2-F1..F5＋MCU 产品时序四步 | 本册 §5（逐字承） | 是（A35T BOOT 窗/时钟·10-T4） | 逐字平移 |
| 2 | CFG-MUX 五态＋T2-M1..M7＋定向真值表（＝ICD 18.1） | 本册 §6 | 是（P_T_SETTLE_MUX 口径勘正·§6.3） | 平移＋勘正 |
| 3 | CFG-GUARD 八态＋命令分流＋原因码 0..5＋MBX-PF-01..04 checkpoint | 本册 §7 | 是（A35T 本地钟 3 µs gap·10-T4/MDR-FPGA-01） | 逐字平移 |
| 4 | PFlash 分区模型＋`P_PF_*` 六常量＋T3-A1..A5 | 本册 §8（GD25Q64E 与 ARCH 板级互证） | 器件 as-built 复核（10-T6） | 承值 |
| 5 | CFG-MB `MB_FSM` 四态＋ICAPE2＋工程属性 T1（WBSTAR/IPROG/Fallback/加密） | 本册 §9 | 是（A35T 工程重建） | 承值 |
| 6 | 轻量邮箱 LM 图五行（MAGIC/VER/GUARD_CODE/GUARD_STICKY/FORCE_FLAGS） | 本册 §10 承值＋**`LM_STATE` 新增定谳** | 否（新寄存器·co-sim） | 平移＋新线定谳 |
| 7 | Golden 顶层安全策略 GIO-1..7（含 DSA keeper） | 本册 §12（名单 MDR 化） | 板级 LE/拉阻 as-built（10-T6） | 承载＋MDR 注 |
| 8 | CFG-APP-STUB＋断言 A10-01..05 | 本册 §11 | 是（co-sim 10-T3） | 承值 |
| 9 | 双工程部署（量产加密比特流·eFUSE·XAPP1239 SOP） | 本册 §16 | 是（A35T 工程重建 10-T2） | 承值 |
| 10 | 资源表（A50T 百分比语境） | 本册 §15（A35T 复述） | 否 | 复述 |
| 11 | 旧 §10.1 语境注「SCK 25 MHz（DFL 装载主）」 | **裁/勘正**（MDR 共享 SPI 一期 7.5/上限 8 MHz·MCU 主·§6.3 勘正） | 否 | 勘正 |

**裁除面汇总（零兼容开关）**：MOT 业务残留无（旧卷本身即单形态配置面）；「ISE」字样勘正为 Vivado；旧 25 MHz SCK 计算语境裁除；APP 内不译码 `SPI_PATH_SEL`/`FPGA_FORCE_BOOT`（T2-F4/§9.4·04 册已兑现）。

## 2. 真源消费声明（只消费·不自立流程变体）

1. **MBX v0.14 冻结面逐字消费**：硬线六件中 `FPGA_FORCE_BOOT`（仅 BOOT 窗采样·APP NC）与 `SPI_PATH_SEL`（仅 Golden 维护译码·APP NC）＝本卷全消费者；定向真值表＝18.1 承载（§6.2）；MBX-PF-01..06／SPI-01..05／S-05（FORCE 采样为高并完成配置→码 8·完成后忽略）／C-03（建立 ≥2 SCK 或 ≥100 ns 取大）／C-04（禁 CS 毛刺）——**全部逐字复用，本卷不重定义**。
2. **STOR §5 容器消费**：`PART_UPG`@`0x006000`/4 MiB·magic `0x44504755`「UPGD」·`map_ver`＝u16 (MAJOR<<8)+(MINOR&0xFF)＝**0x0201**（拍板㉒-d·旧线 0x01xx 链隔离）·`fw_ver`＝u32 (MAJOR<<16)+(MINOR&0xFFFF)——暂存传输＝ICD-HOST §5 区 F（OBJ 2/3·0x040D..0x0F·product_id＝MCU 自 MBX `0x0006` 镜像·COMMIT＝暂存定稿＋读回校验）；**STOR「提交/搬运＝W4 MDR-70」指针由本卷 §13 兑现**（机制面）。
3. **兼容校验属 MCU**：`map_ver`/`product_id` 兼容矩阵门控＝MCU 搬运前校验（STOR §5 注·本卷 FPGA 侧守卫不解析容器）。
4. **SYS-64~67 并号全形态继承**（SYS v0.31 §8）：MCU IAP 面＝MCU 域（非本卷）；FPGA MultiBoot/强制 BOOT/回滚＝本卷；**MDR-70**＝升级流需求（①升级全程并口强制安全态 ②升级包构建校验〔工具/构建侧〕③提交/搬运机制〔本卷 §13〕）。

## 3. BOOT 链总序（00 册 §6 对账·MBX §4a 承载）

```mermaid
flowchart TD
  NRST["FPGA_NRST 释放〔MCU 预置 FORCE·P_T_FORCE_HOLD_MCU〕"] --> G["硬 MultiBoot 自地址 0 载入 Golden〔邮箱不可达·MCU 以 RST_DONE 判〕"]
  G --> DEC{"②BOOT 决策窗采样 FPGA_FORCE_BOOT〔仅此窗·去抖 1 µs〕"}
  DEC -->|"低〔正常生产〕"| JA["②a：MB_FSM 写 WBSTAR=P_PF_APP_BASE＋IPROG→重配〔重配窗不可靠·勿轮询〕"]
  JA --> APP["APP 配置→RST_DONE 再现→INIT(5)→IDLE"]
  DEC -->|"高"| GM["②b：GOLDEN_MAINT(8)·轻量邮箱＋守卫开放"]
  APP -->|"APP 镜像配置失败"| FB["配置控制器硬 Fallback→回 Golden〔MCU DONE 超时报故〕"]
  APP -->|"APP 起跑致命失败"| FAULT["FAULT(6)·lat_cfg_fail〔00 册〕"]
  GM -->|"升级毕 FORCE 低→重走 ②a"| JA
  NRST2["⑥运行中 NRST≥500 ns"] --> G
```

| 项 | 冻结 |
| --- | --- |
| BOOT 决策窗 | **不晚于**发起跳转的指令·**不早于** Golden 用户逻辑时钟稳定（T2-F1 承旧）；`RST_DONE`＝Golden 配置完成且 FORCE 模块进入 HOLD/已发起跳转后方呈现（T2-F5） |
| Fallback | APP 槽配置失败→配置控制器硬回落 Golden（比特流属性勾选·§9.3 CFG-T1）——**硬件级**·非本卷状态机 |
| 码 8/9 产出 | **Golden 比特流产出**（`LM_STATE` 呈现·§10.2）·**不在 APP 主状态机内**（00 册 §4 注逐字对账） |
| 升级后复位 | 同 ① 路径（MBX §4a ⑥·`RST_DONE` 后 4 s 壳预算 `P_T_INIT_DONE`·00 册 §5.9） |

## 4. 子块划分（承旧 §5·双工程归属）

| 子块 | 职责 | 所在镜像 | 状态机 | 判定 |
| --- | --- | --- | --- | --- |
| **CFG-FORCE** | 仅 BOOT 窗采样 FORCE；决策后锁存并忽略脚 | Golden | `FORCE_FSM` 五态 | 保持不拆 |
| **CFG-MUX** | SPI 三向定向（SEL×DF_REQ）＋片选屏蔽窗＋BUSY 旁证 | **仅 Golden**（APP 内 MBX 仅译 DF_REQ·同形骨架 §6.4） | `MUX_FSM` 五态 | 保持不拆 |
| **CFG-GUARD** | 地址窗与拒写（仅 APP 槽）＋事务头重放 | **仅 Golden** | `GRD_FSM` 八态 | 保持不拆（窗判用比较器·禁微码 BRAM） |
| **CFG-MB** | 软 Warm Boot（WBSTAR+IPROG·FORCE 门控） | Golden | `MB_FSM` 四态 | 保持不拆（ICAPE2＝硬核叶） |
| **轻量维护邮箱** | Golden SPI 从口只读短地图 | Golden | 无 | 保持不拆（禁膨胀向业务图·§15 摆动项） |
| **CFG-APP-STUB** | 无 PFlash 写通路＋断言绑定 | **仅 APP 工程** | 无（综合为空/常量） | 承旧 |

## 5. CFG-FORCE（`FORCE_FSM`·仅 BOOT 决策窗·承旧 §10.2 逐字）

| 态 | 进入后必须 | 出口 |
| --- | --- | --- |
| `FORCE_WAIT_CFG` | 同步（`P_N_SYNC`=2）并去抖（`P_T_DEB_FORCE`=1 µs）FORCE·**不**发起跳转 | 配置逻辑就绪（`cfg_user_ready`）→`FORCE_SAMPLE` |
| `FORCE_SAMPLE` | 去抖后采样**一次**并锁存 `force_latched` | 高→`FORCE_HOLD_GOLDEN`／低→`FORCE_ALLOW_JUMP` |
| `FORCE_HOLD_GOLDEN` | 禁跳转·开放维护 mux（`force_latched=1`） | 锁存驻留→`FORCE_IGNORE` |
| `FORCE_ALLOW_JUMP` | 武装 MB_FSM（`jump_arm=1`→WBSTAR+IPROG） | 已发起跳转→`FORCE_IGNORE` |
| `FORCE_IGNORE` | **不再读 FORCE**·直至重配重建 | — |

**规则 T2-F1..F5（承旧逐字）**：F1 决策窗时域界；F2 毛刺不得改 `force_latched`；F3 忽略态脚变化不得改跳转/mux 主责；F4 **APP 工程不实现本状态机**（脚按 NC）；F5 与 `RST_DONE` 呈现时序（§3 表）。
**MCU 产品时序（承旧四步·MCU 侧义务）**：①断言 NRST 前或同时驱动 FORCE 并满足 `P_T_FORCE_HOLD_MCU`（≥释放前 1 µs·保持至见 `RST_DONE`）→②等 `RST_DONE`→③维护目标＝BOOT 窗采到高→驻留·此后 FORCE 电平可放下（改用 SEL×DF_REQ）→④业务目标＝采到低→跳 APP→`RST_DONE` 再现（器件行为）→MCU 按 INIT 汇合。

## 6. CFG-MUX（Golden 三向定向·承旧 §10.3 逐字）

### 6.1 `MUX_FSM` 五态

| 态 | 动作 |
| --- | --- |
| `MUX_IDLE` | 按真值表接通当前从端·允许片选有效事务 |
| `MUX_ARM` | 检测 SEL/DF_REQ 相对锁存值变化；**片选非空闲或 SCK 非静＝保持旧从端等待** |
| `MUX_MASK` | 片选空闲且 SCK 静止：断言片选屏蔽（`cs_mask`）·断开旧从端 |
| `MUX_SETTLE` | 接通新从端·等待 `P_T_SETTLE_MUX` |
| `MUX_COMMIT` | 撤屏蔽·锁存新 SEL/DF_REQ·回 IDLE（配置闪存支路交 `CFG-GUARD`·`pflash_path_en=1`） |

**规则 T2-M1..M7（承旧逐字）**：M1 仅片选无效＋SCK 静止才切（SEL 与 DF_REQ 均适用·SPI-04）；M2 屏蔽窗禁任何从端半帧（C-04）；M3 未满建立不 COMMIT；M4 MCU 顺序义务＋FPGA 状态机兜底（不假设固件永不出错）；M5 `DF_REQ` 高＝`BUSY` 高·切回邮箱释放；M6 PFlash 支路仅 Golden·COMMIT 后交守卫；M7 切换中再变化→回 ARM（禁屏蔽窗内跟随毛刺连跳）。

### 6.2 定向真值表（＝ICD 18.1 承载·MBX v0.14 §2 逐字复用）

| `SPI_PATH_SEL` | `DF_REQ` | Golden SPI 从端 | APP SPI 从端 |
| --- | --- | --- | --- |
| 低 | 低 | **轻量邮箱** | 业务邮箱（04 册） |
| 低 | 高 | **DFlash**（透明转发·无守卫） | DFlash（借道·04 册） |
| 高 | 低 | **FPGA-PFlash（仅 APP 槽·经守卫·拒写 Golden）** | （忽略 SEL→业务邮箱） |
| 高 | 高 | **DFlash**（少非法码容错） | （忽略 SEL→DFlash） |

### 6.3 `P_T_SETTLE_MUX` 口径勘正（本卷 v0.1 新线勘正·登记 #11）

旧卷语境注「SCK 25 MHz（DFL 装载主）→2 SCK＝80 ns<100 ns」**作废**——MDR 共享 SPI 一期 **7.5 MHz·上限 8 MHz（MCU 主·MBX v0.14 §2 逐字）**→2 SCK＝**250 ns**＞100 ns 下限→**实际口径 250 ns**；max(2 SCK·100 ns) 规则与 100 ns 下限**不变**（更慢 SCK 兼容·A35T 本地钟复核 10-T4）。`P_T_CS_MASK` 与之同窗（C-03/C-04 承旧）。

### 6.4 对 APP 侧（04 册）回写要求（§9.4 承旧·已兑现）

APP 内 `DF_REQ` 切换采用与 T2-M1..M5/M7 及 `P_T_SETTLE_MUX`/`P_N_SYNC` **相同语义**（可共用 RTL 库）；**不得**复制 CFG-FORCE、**不得**译码 SEL/FORCE——04 册 §7.1 现行面逐字一致（**04 册 v0.5 联签随注·同批**）。

## 7. CFG-GUARD（`GRD_FSM`·PFlash 守卫·承旧 §15.3 逐字）

**使能**＝`pflash_path_en`（MUX COMMIT 交出后）；地址窗＝§8。**复位默认** `GRD_IDLE`。

| 态 | 进入后必须 | 成功→ | 失败/强制→ |
| --- | --- | --- | --- |
| `GRD_IDLE` | 等 PFlash 路径片选变低（真闪存片选无效） | 路径使能且片选有效→`GRD_CMD` | 路径失能留本态 |
| `GRD_CMD` | 移入 8 bit 命令·未转发 | 满→`GRD_ADDR`（需寻址类）或按分流直`GRD_REPLAY`/`GRD_REJECT` | 片选中途释放→IDLE |
| `GRD_ADDR` | 移入 3 字节地址（一期）·未转发 | →`GRD_CHECK` | 片选中途释放→IDLE |
| `GRD_CHECK` | 计算影响范围对照 `P_PF_*` | 全落应用槽→`GRD_REPLAY` | 触金区/窗外→`GRD_REJECT` |
| `GRD_REPLAY` | 拉低真闪存片选·**以 Golden 本地钟重放 8/32 位事务头**（MISO 回 1） | 重放完且 MCU 片选仍低→`GRD_FORWARD`；重放完 MCU 已释放→`GRD_DRAIN` | 重放期间 MCU 送时钟→非字节边界 `GRD_REJECT`（码 5） |
| `GRD_FORWARD` | 余下字节透明转发（正常 MISO 回路） | 片选释放→IDLE | — |
| `GRD_REJECT` | 真闪存片选保持无效·MISO 回 `0xFF`·锁存原因码（`guard_reject_sticky=1`） | 片选释放→IDLE | — |
| `GRD_DRAIN` | 字节边界拉高真闪存片选（命令照常执行） | →IDLE | — |

**命令分流（承旧逐字）**：只读与写使能类（03h/0Bh/06h 等）自 `GRD_CMD` 直 `GRD_REPLAY`（重放 8 位·全片可读）；**整片擦直 `GRD_REJECT`（码 3）**；**非白名单命令直 `GRD_REJECT`（码 4）**；编程/扇区块擦（02h/20h/52h/D8h）走地址收取窗判·允许后重放 32 位头。

### 7.1 守卫原因码（承旧·轻量邮箱呈现 §10）

| 码 | 语义 | 主机细码映射（ICD-HOST） |
| --- | --- | --- |
| 0 | 无拒写 | — |
| 1 | 触及金区 | `FW_FORBIDDEN_GOLDEN` |
| 2 | 越出应用槽 | `FW_FORBIDDEN_GOLDEN` |
| 3 | 整片擦 | `FW_FORBIDDEN_GOLDEN` |
| 4 | 非白名单命令 | `FW_FORBIDDEN_GOLDEN` |
| 5 | 事务头后间隙不足（MCU 时序缺陷） | `FW_VERIFY_FAIL` |

**3 µs 事务头间隙（MBX-PF-01..03 承旧·参数 `P_T_HDR_GAP_NS`=3000）**：命令字节送完后（带地址命令再于地址第 3 字节后）MCU 保持片选低＋SCK 静止 **≥3 µs** 再送数据——守卫须收齐事务头并重放（重放 32 位头约 1.92 µs·余量内）；不足＝中止本笔（真闪存不执行）＋MISO 全 1＋码 5。**MBX-PF-04 checkpoint**：每块擦除后＋提交前，MCU 切回邮箱向（低/低）读 `0x0004` **单字**（§10.1 并字定谳·低字节＝原因码＋次字节＝粘滞）；**粘滞＝1 不得报成功**。粘滞清除＝MCU 写 1（同清原因码）或重配（承旧 §11.2·粘滞期保留**第一次**原因码·后续不覆盖）。

## 8. PFlash 地址窗与分区模型（承旧 §11·T3-A1..A5 逐字）

```text
字节地址（FPGA-PFlash＝GD25Q64E 8 MiB·ARCH 板级互证）
0x0000_0000 ─┬─ Golden 槽（金镜像；仅 JTAG 可写）
0x0040_0000 ─┼─ FPGA-APP 槽起点 = WBSTAR / NEXT_CONFIG_ADDR
0x0080_0000 ─┴─ APP 槽终点（不含）= P_PF_CAPACITY
```

| 参数 | 值 | 状态 |
| --- | --- | --- |
| `P_PF_GOLDEN_BASE` | `0x0000_0000` | 冻 |
| `P_PF_APP_BASE` | `0x0040_0000`（4 MiB·＝Warm Boot 起始/下一配置地址） | 冻 |
| `P_PF_APP_SIZE` | `0x0040_0000`（4 MiB） | 冻 |
| `P_PF_APP_END_EXCL` | `0x0080_0000`（导出） | 冻 |
| `P_PF_GOLDEN_END_EXCL` | ＝`P_PF_APP_BASE` | 冻 |
| `P_PF_CAPACITY` | `0x0080_0000`（8 MiB·**GD25Q64E**） | 冻（器件 as-built 复核＝10-T6） |

**T3-A1..A5（承旧逐字）**：A1 上电自 `P_PF_GOLDEN_BASE` 取 Golden；A2 跳转目标＝`P_PF_APP_BASE`（与软 WBSTAR/工程下一配置地址一致）；A3 现场维护**只允许** `[APP_BASE, APP_END_EXCL)` 编程/擦除；A4 金区 `[0, APP_BASE)` 禁经共享 SPI 写·**仅 JTAG**；A5 `[APP_END_EXCL, CAPACITY)` 禁写（现行＝空区间）。**A35T 增注**：A35T 比特流 ≈1.1 MiB 级（加密含头）≪4 MiB 槽（较旧 A50T 2.09 MiB 更宽裕）——双槽图维持；**镜像逼近 4 MiB 时须同改 `P_PF_APP_BASE`/工程属性/本表并开修订票·不得只改一侧**（承旧禁令逐字）。

## 9. CFG-MB（`MB_FSM`·软 Warm Boot＋工程属性）

### 9.1 `MB_FSM` 四态（承旧逐字·ICAPE2 为硬核叶）

| 态 | 动作 | 出口 |
| --- | --- | --- |
| `MB_IDLE` | 等 `jump_arm=1`（FORCE 门控·驻留维护则永留本态） | →`MB_WBSTAR` |
| `MB_WBSTAR` | 经 ICAPE2 写 Warm Boot 起始地址＝`P_PF_APP_BASE`（UG470 时序） | 写序完成→`MB_IPROG` |
| `MB_IPROG` | 发 IPROG 内部重配置 | →`MB_HANDOFF` |
| `MB_HANDOFF` | 已移交（用户逻辑即将被重配冲刷·旁证 `mb_handoff=1`） | 重配后本机重建 |

### 9.2 硬 Fallback 与工程属性（CFG-T1 承旧·已闭面重建义务）

比特流工程属性勾选清单（A35T 两工程各一份）：**WBSTAR＝`0x0040_0000`**（写值必须＝`P_PF_APP_BASE`）·**IPROG 启用**·**Fallback 启用**（APP 槽配置失败→硬回落 Golden）·**加密量产镜像**（`ENCRYPTKEYSELECT`=**eFUSE**·密钥仅 JTAG 产线烧写）·**HMAC 认证随 XAPP1239 清单**（产线 SOP 分步·先验证再烧不可逆位）——对齐 SYS-64~67/XAPP1247/UG470/UG908。ICAPE2 时钟/时序按 UG470·实现封装在 CFG-MB（与 mux 正交）。

## 10. 轻量维护邮箱（无独立状态机·**Golden 轻量邮箱图定谳点＝本卷兑现**）

| 项 | 冻结 |
| --- | --- |
| 作用 | Golden SPI 从口：只读版本/魔数/守卫粘滞/FORCE 旁证/镜像态呈现 |
| 帧格式 | 与 MBX v0.14 §3 **同形短帧**（CMD+ADDR16+LEN+DATA·Mode 0/MSB first·100% 复用）·只实现下表地址 |
| 禁止 | 调试代理、装载代理、完整播出上下文、业务 `CTRL_CMD`·**不得镜像业务全图**（RSV 邻位拒写/忽略·§15 摆动项禁膨胀） |

### 10.1 寄存器图（**16-bit 字地址寻址·与 MBX §3 帧／04 册协议一致**）

**寻址口径注（本卷 v0.1 定谳·复核轮钉死）**：轻量邮箱与业务邮箱**同一帧层**（CMD+ADDR16+LEN+DATA·偶 LEN·**16-bit 字搬运**·MBX v0.14 §3／04 册 §7.2「本页全 16-bit 字」同构）→**地址步进＝1 字（16 bit）非 1 字节**；单字节有效载荷寄存器＝**低字节有效·高字节读 0**；`0x0000`/`0x0002` 均为**单地址 16-bit 寄存器·不占 `0x0001`/`0x0003`**（RSV 字读 0）——防 RTL 按字节寻址把 `0x0002` 拆成 `0x0002`/`0x0003` 两址。**旧卷 §15.5.1「字节地址·小端字访问按实现对齐」表头＝旧线含混措辞·作废**（`0x0004`/`0x0005` 双行拆分随废·并字定谳见下表）。

| 地址 | 名称 | 访问 | 复位/值 | 说明 |
| --- | --- | --- | --- | --- |
| `0x0000` | `LM_MAGIC` | R | **`0x4647`**（ASCII「GF」小端·本卷 v0.1 钉·旧「实现自定」兑现） | 16-bit 探活字 |
| `0x0001` | RSV | R | 0 | 读 0 |
| `0x0002` | `LM_VER` | R | `(GOLDEN_MAJOR<<8)\|(MINOR&0xFF)`＝**`0x0100`**（v0.1 钉） | u16·HOST `FPGA_GOLDEN_MAJOR/MINOR` 拆包源 |
| `0x0003` | RSV | R | 0 | 读 0 |
| `0x0004` | **`LM_GUARD`（并字定谳·v0.1）** | R/W1C | 0 | **低字节＝守卫原因码 0..5**〔粘滞期保留**第一次**·§7.1〕·**次（高）字节＝粘滞标志 bit0**——＝**MBX-PF-04 逐字面**（「读地址 `0x0004`：低字节为原因码·次字节为粘滞」·**单字读即得**·粘滞＝1 不得报成功）；MCU 写 1 至粘滞位＝同清粘滞＋原因码 |
| `0x0005` | `LM_FORCE_FLAGS` | R | 0 | bit0=`force_latched`·bit1=`force_ignore`·bit2=`jump_arm`（高字节 0） |
| `0x0006` | **`LM_STATE`（本卷 v0.1 新增定谳）** | R | 9 | **低字节**镜像态呈现：**9=CFG**（Golden 载入即报·重配窗短暂·勿依赖轮询）→**8=GOLDEN_MAINT**（FORCE 驻留）——**MBX v0.14 §4a ②「短暂报 9=CFG」唯一呈现口兑现**；跳转后邮箱切换为 APP 全图（同址不同义·本寄存器随 Golden 消失） |
| 其它 | — | — | — | 拒写/忽略·**不得镜像业务全图**（§15 摆动项禁膨胀） |

### 10.2 同址不同义对例（定谳点随注）

| 地址 | Golden 义 | APP 义（MBX v0.14 §5/§6） |
| --- | --- | --- |
| `0x0002` | `LM_VER`（Golden 版本） | `FPGA_STATE`（主状态码） |
| `0x0003` | RSV（读 0） | `STATUS0` |
| `0x0004` | `LM_GUARD`（原因码＋粘滞并字） | `FAULT_LATCH` |
| `0x0005` | `LM_FORCE_FLAGS` | `FAULT_CODE` |
| `0x0006` | `LM_STATE` | `PRODUCT_ID` |

两图**同址不同义**为**有意设计**（04 册 §6.2 行 42 逐字）——MCU 以 `RST_DONE`/BOOT 窗判别当前镜像后再解图（MBX §4a「禁盲读邮箱」）。

## 11. CFG-APP-STUB（仅 APP 工程）

无状态机·综合为空/绑定常量：**无 PFlash 写通路**（`pf_cs_n` 不由 APP 逻辑驱动·配置启动全归配置控制器硬 MultiBoot）＋断言 A10-01..05 绑定（三件套素材锚·10-T1）。§6.4 回写要求已在 04 册兑现（联签同批）。

## 12. Golden 顶层安全策略（GIO-1..7 承旧承载·MDR 名单化）

| ID | 规则 | MDR 落点 |
| --- | --- | --- |
| GIO-1 | Golden 顶层**白名单**例化（本卷 §4 五子块＋输入同步/时钟复位）；禁例化业务全集 | MDR 禁例：`u_dds`/`u_chirp`/`u_mbx`（业务全图）/`u_arr`/`u_flt`/`u_syn`/`u_cfg`(业务)/并口捕获等 |
| GIO-2 | 仅 APP 使用的输出脚·Golden 以**已知安全电平**驱动（禁隐式高阻扰动后级） | `osk_x/y=0`·`txenable_x/y=0`·`rf_enable=0`·`master_reset_dds` 安全态等——安全默认表＝10-T2 与 06 册联签 |
| GIO-3 | 维护通路脚按 ICD 极性与空闲默认 | 六件硬线＋共享 SPI（MBX v0.14 §1） |
| GIO-4 | 配置专用脚（JTAG/配置主串）遵循器件与 HW 规范·不挪用 | `pf_*` 组＝06 册 G_CFG（as-built 球号 §9.2A） |
| GIO-5 | 未用输入脚上/下拉到安全态·禁悬空进时钟/复位敏感逻辑 | 同 GIO-2 联签面 |
| GIO-6 | 管脚安全默认表与 xdc 由 **IOC（06 册）与 Golden 工程联签**；本卷钉策略与验收 | **10-T2**（06 册 §9.2A as-built 对账·B1..B5 波次） |
| GIO-7 | **DSA keeper（承旧逐字·MDR 化）**：Golden 下 HMC1119 两路衰减码恒最大 `0x7F`＋锁存使能平时低（与板上下拉同电平·重配高阻窗不产生锁存边沿）；配置结束后 1 µs 首个高脉冲 100 ns·此后每 1 ms 重打（覆盖衰减器晚于 FPGA 上电）；**禁常高透明模式**。参数 `P_DSA_LE_DLY_CYC`/`P_DSA_LE_HI_CYC`/`P_DSA_LE_PER_CYC`＝**100/10/100 000**（clk_sys 拍） | 双轴独立（01 册 §9.3 同款两轴纪律）·板级 LE 下拉/码脚上拉/PUDC_B as-built 复核＝10-T6（W3） |

**MDR-70①「升级全程并口强制安全态」承载声明**：GOLDEN_MAINT 期无并口消费面（直通核未例化）＋GIO-2 安全电平＋GIO-7 DSA keeper＝三件套安全态（对齐 MDR-53 默认态语义·SYS-64~67）。

## 13. 升级机制总序（MDR-70③ 机制面·STOR §5 指针兑现）

| 步 | 主责 | 面 |
| --- | --- | --- |
| ① 暂存 | MCU（APP 期） | MAINT→`DF_REQ` 借道→写 `PART_UPG` 容器（ICD-HOST §5 区 F OBJ 2/3·COMMIT＝暂存定稿＋读回校验·STOR §5） |
| ② 进维护 | MCU | 预置 `FPGA_FORCE_BOOT` 高（`P_T_FORCE_HOLD_MCU`）→NRST≥500 ns→释放 |
| ③ Golden 载入 | 配置链 | ①→②b：`GOLDEN_MAINT(8)`（§3）·轻量邮箱/守卫开放 |
| ④ 读容器 | MCU | mux 低/高→DFlash 透明转发·读 `PART_UPG`；**`map_ver==0x0201`＋`product_id` 兼容校验＝MCU 侧**（不符→中止·防跨线误刷〔拍板㉒-d 隔离语义〕） |
| ⑤ 搬运 | MCU＋守卫 | mux 高/低→PFlash APP 槽：擦/编程**全经 `GRD_FSM`**（§7）·逐块擦后＋提交前 LM `0x0004` **单字**轮询（MBX-PF-04·低字节码＋次字节粘滞·粘滞 1＝不得报成功）·3 µs 间隙纪律（MBX-PF-01..03·违例＝码 5） |
| ⑥ 提交＋切换 | MCU | 写毕对账→FORCE 低→NRST 循环（或直接重走 ②a）→②a 跳 APP→INIT（4 s 壳预算） |
| ⑦ 自检 | APP | INIT 自检＋**阵 CRC 自检**（00 册/07 册面·ARCH 升级流行⑤「升级后阵 CRC 自检」）——MDR-70② 构建校验在包构建侧（工具族） |

**FPGA 侧零容器解析**（守卫只看地址窗与命令白名单·容器字段全 MCU 消费）——STOR §5「本卷只钉容器与校验」分工逐字对账。

## 14. 时钟／复位／CDC（Golden 工程）

| 项 | 冻结 |
| --- | --- |
| 时钟 | `clk_sys` 100 MHz（Golden 轻量树·同 APP 参考钟结构；**不建** `clk_play`/pdclk 树——业务域不存在） |
| 复位 | `FPGA_NRST` 异步断言·同步释放（00 册 §3.4 同法）；`rst_done` 呈现＝T2-F5 时序 |
| 同步 | 全异步入（FORCE/SEL/DF_REQ/片选/SPI）经 `P_N_SYNC`=2；无跨域数据组（无浅 CDC 快照面） |
| 出脚 | 出脚寄存 `clk_sys` 一级（00 册 §5.12 同法）；Golden xdc＝10-T2 与 06 册联签（禁直写 `PACKAGE_PIN L12`·STARTUPE2 纪律承 06 册 §10.4⑥——**Golden 工程不发起配置写·CCLK 仅消费侧**） |

## 15. 资源（A35T 复述·承旧表）

| 子块 | LUT（约） | FF（约） | BRAM/DSP |
| --- | --- | --- | --- |
| CFG-FORCE | 40..90 | 35..70 | 无 |
| CFG-MUX | 90..180 | 50..100 | 无 |
| CFG-GUARD | 220..480 | 120..240 | 无 |
| CFG-MB | 80..180 | 60..120 | 无（ICAPE2 硬核） |
| 轻量维护邮箱 | 120..280 | 100..200 | 无 |
| 互联与旁证 | 50..100 | 30..60 | 无 |
| **合计** | **600..1 310**（≈A35T 20800 的 **2.9%..6.3%**） | **395..790** | **0／0** |

**摆动项禁令（承旧逐字）**：地址窗用普通比较器对照 `P_PF_*` 常量·**禁**为窗判开 BRAM 微码；去抖/建立用小计数器·**禁**长移位链凑延时；轻量邮箱**禁**向业务图膨胀。

## 16. 部署与构建（承旧 §12）

两工程（Golden/APP）各出一份**量产加密比特流**（文件名/版本可区分·LM_VER/MBX `PRODUCT_ID` 独立可读）；`mdr-v20` 构建矩阵新增 **Golden 目标**（SYS MDR-02「Golden 面随 W4 三栈开码波评估」＝本卷兑现·10-T2）；产线 SOP：eFUSE 密钥烧写→HMAC 认证验证→不可逆位烧写（XAPP1239 分步·承旧）；JTAG 仅写金区（T3-A4·产线唯一通道）。

## 17. 验收（架构级）

| 项 | 准则 |
| --- | --- |
| FORCE 窗 | 去抖前后跳变仅稳态影响跳转；`FORCE_IGNORE` 后拨动脚不改变结果（§5 验收承旧 1/2） |
| MUX | 片选有效期翻转 SEL/DF_REQ＝从端不变无半帧；空闲后切且建立满才收新事务；毛刺连跳禁止（承旧 3＋T2-M7） |
| GUARD | 码 1..5 五类注入（金区/窗外/整片擦/非法命令/间隙不足）→真闪存零动作＋MISO `0xFF`＋粘滞**首次码保留**；写 1 清粘滞同清码 |
| MB | `jump_arm`→WBSTAR 值读旁证＝`0x0040_0000`→IPROG→重配；驻留维护永留 `MB_IDLE` |
| LM | **字地址**读回全表（MAGIC/VER/`GUARD` 并字/FLAGS/STATE＋RSV 字读 0·不占邻址核）；`0x0004` **单字**读＝码＋粘滞（MBX-PF-04 面核）；`LM_STATE`=9→8 随 FORCE；APP 侧同址义翻转（对例表逐项） |
| 复位链 | NRST 脉宽/RST_DONE 汇合下维护进 Golden/业务进 APP 可重复（承旧 4） |
| 安全态 | Golden 期 `osk=0`/`txenable=0`/`rf_enable=0`/DSA `0x7F`＋LE 周期重打可观测 |
| 升级演练 | §13 七步全链（含 map_ver 不符中止·粘滞 1 报败）——10-T5 W6/O14 实件 |

## 18. 开口（10-T1..T6）

| 票 | 内容 | 状态 |
| --- | --- | --- |
| **10-T1** | 三件套素材回填：断言清单（旧 `A10-01..05` 过筛＋新线增量：LM_STATE/安全电平/守卫五类）＋设计 FMEA（旧 `T10-19/20/22` 等＋新线增量：同址不同义误读/守卫时钟域/LM 膨胀摆动项） | 收口（三件套轮 2026-12-11·伴生件 v0.1 落树） |
| **10-T2** | **Golden 工程与 06 册联签（GIO-6 兑现）**：Golden 顶层未用脚安全默认表＋`mdr_golden` xdc（06 册 §9.2A as-built 球号对账·B1..B5 波次·STARTUPE2 纪律）＋`mdr-v20` Golden 构建目标落地（SYS MDR-02） | 开（W4＋W3 球号） |
| **10-T3** | co-sim 向量包：§17 全表＋MBX-PF-01..04 时序边界（3 µs 临界/码 5 注入）＋MUX 毛刺连跳＋FALLBACK 硬回落仿真 | **收口（联仿轮 2026-12-11·联仿向量件 v0.1 落树＝本 T 载体；本地钟复核 10-T4 挂 MDR-FPGA-01·实件 10-T5 挂 W6/O14 维持开）** |
| **10-T4** | **A35T 本地钟复核**（MBX v0.14 §4 冻结声明「挂 MDR-FPGA-01」）：`P_T_HDR_GAP_NS`=3000 对本地钟裕量/`P_T_SETTLE_MUX` 250 ns 口径实值/LM 访问窗——并 06-T2 STA 复账同轮出账 | 开（并 MDR-FPGA-01） |
| **10-T5** | W6/O14 实件：**真升级演练**（§13 七步全链·守卫五类拒写实件·粘滞轮询 checkpoint·升级后阵 CRC 自检）——SYS-64~67「升级注入试验」W5 TC 形态面挂账 | 开（W6/O14＋W5 TC） |
| **10-T6** | as-built 复核（W3）：配置闪存器件（GD25Q64E×2·ARCH 板级互证 vs V20 BOM/网表）/DSA LE 下拉＋码脚上拉/PUDC_B 接法/A35T 比特流容量实测（双槽图维持确认） | 开（W3） |

## 19. 冻结卷零触碰声明

本批 **ICD-MBX v0.14／ICD-STOR v0.7／ICD-HOST v0.7／SYS v0.31／ARCH v0.9 零触碰**（A4.16 不触发）；全卷只消费。跨卷轻碰仅及：04 册（「归 10 册」指针联签收口·v0.5 随注）——本 NA 自办 DD 册·同批落工作树（推迟入库令在案）。06 册零私改（10-T2 联签义务在册·待执行轮回写）。

## 20. 修订记录

| 版 | 日期 | 内容 |
| --- | --- | --- |
| 0.1 | 2026-12-11 | 首版（W4 第九件·起草序末卷 00→04→01→13→02→05→06→07→**10**）：**平移**自旧 CFG 卷文内 v1.10（@`d06fd7c`·1151 行·CFG-T1/T2/T3 全闭·登记 11 行）——FORCE 五态/MUX 五态＋真值表（＝18.1 承载）/GUARD 八态＋原因码 0..5/`P_PF_*` 六常量＋T3-A1..A5/`MB_FSM` 四态＋CFG-T1 工程属性/LM 图/GIO-1..7 全量承值；**新线定谳三笔**＝①`LM_STATE`@`0x0007` 新增（MBX v0.14 §4a ②「短暂报 9=CFG」唯一呈现口兑现·LM_MAGIC=`0x4647`/LM_VER=`0x0100` 钉值·同址不同义对例表）②`P_T_SETTLE_MUX` 口径勘正（旧 25 MHz DFL-SCK 语境作废→MDR 8 MHz MCU 主·实际 250 ns·max 规则不变）③MDR-70① 安全态承载声明（白名单＋GIO-2＋GIO-7 DSA keeper 双轴 `0x7F` 周期重打）；升级机制七步序（STOR §5「提交/搬运＝W4 MDR-70」指针兑现·FPGA 零容器解析·MCU 兼容校验）；开口 10-T1..T6。**复核增补（用户一点评审·同批并入未落库 v0.1·2026-12-11）**＝§10.1 **寻址口径定谳**：轻量邮箱与业务邮箱同一帧层→**16-bit 字地址寻址**（与 MBX §3／04 册协议一致·单地址 16-bit 寄存器不占邻址·`0x0001`/`0x0003`＝RSV 字读 0·防 RTL 按字节寻址拆 `0x0002`；旧卷「字节地址」表头作废）→**`0x0004` 并字定谳**（低字节＝原因码＋次字节＝粘滞·＝MBX-PF-04 逐字面·旧 `0x0004`/`0x0005` 双行拆分随废）＋**`LM_STATE` 落址 `0x0007`→`0x0006`**＋§7.1 checkpoint／§13 步⑤／§17 验收／§10.2 对例表随更 |
| 0.2 | 2026-12-11 | 三件套补齐轮（拍板㉘）：伴生件双件落树——[设计 FMEA v0.1](./2026-12-11_DD_FPGA-10-配置Flash与MultiBoot-设计FMEA_v0.1.md)（旧 CFG FMEA v0.5 底稿复验映射沿旧号——必做十一行全量继承（01＝128·02..09/19/20＝108·`u_cfg` stub/GIO/六常量 MDR 改锚）＋建议 T10-10..18/21..23（T10-22 改锚 `LM_GUARD` 0x0004 打包字·T10-15 改锚 `P_T_SETTLE_MUX` 250 ns）＋**新线三笔＝T10-24 同址不同义误读（84）**（§10.2 配对表·16-bit 字寻址零字节劈叉·`LM_STATE` 0x0006）**/T10-25 守卫时钟域（96）**/**T10-26 LM_GUARD 清写-再拒摆动（54）**；无裁除行；**必做十一行 RPN≥100**）＋[断言清单 v0.1](./2026-12-11_DD_FPGA-10-配置Flash与MultiBoot-断言清单_v0.1.md)（APP 五条 A10-01..05＋Golden 八条 A10-06..13＝**必做十三行**·附录建议 A10-14/15/16 沿旧号＋新线 A10-17/18/19）；卷首平移锚行转「已补」；本册正文零口变化（仅卷首＋10-T1 状态列＋本行）。 |
| 0.3 | 2026-12-11 | 联仿轮（W4 剩余面·10-T3 收口）：**联仿向量件落树**——[联仿向量 v0.1](./2026-12-11_DD_FPGA-10-配置Flash与MultiBoot-联仿向量_v0.1.md)（新写·素材＝§17 验收全表＋断言清单 SIM 行＋MBX §4a 冻结消费·**必做十用例**＝FORCE 窗 `P_T_DEB_FORCE` 1 µs/MUX 五类 `P_T_SETTLE_MUX` 250 ns/GUARD 五类路由矩阵〔码 1..5·`P_T_HDR_GAP_NS=3000` 临界〕/MB 重配旁证 WBSTAR=`0x0040_0000`/LM 字地址全表〔A10-17 零字节劈叉〕/MBX-PF-01..04 时序边界/FALLBACK 硬回落/安全态 `osk=0`·DSA `0x7F`/复位链/升级七步仿真预演；拓扑＝FORCE/MUX/GUARD/MB 四 FSM＋ICAPE2＋DFlash 行为模型×2）；**10-T3 收口**（10-T4 挂 MDR-FPGA-01·10-T5 挂 W6/O14 维持开）；根级 [PLAN 联仿方案 v0.1](../2026-12-11_PLAN_FPGA-联仿方案_v0.1.md) 随批（第三刀）；本册正文零口变化（仅卷首＋10-T3 状态列＋本行）。 |
| **0.3＋G4 批注** | 2026-12-11（NA·G4 冻结轮·用户指令「开 G4 冻结轮」·检查单八项全过）：**零修正原版冻结（G2 先例）＝版终态 v0.3**——卷首 G4 冻结块落册（本行零内容变更·仅事实批注）；此后修改＝变更票＋A4.16；开口 T-row 开项维持随票面推进（冻结不闭票）。真源＝[G4 冻结检查单 v0.1](../2026-12-11_G4_FPGA-DD冻结检查单_v0.1.md)。 |
