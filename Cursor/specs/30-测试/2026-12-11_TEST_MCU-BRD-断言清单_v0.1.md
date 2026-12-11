# TEST · MCU-BRD 断言清单（v0.1）

日期：2026-12-11 · **版本 0.1** · 类型：`TEST` / 断言清单  
栈：**MCU** · 对象：[MCU-BRD DD 本仓 v0.2](../20-模块详细设计/MCU/00-启动与板级服务/2026-12-11_DD_MCU-BRD-板级与板级服务_v0.1.md)（G4 冻结版·承旧仓文内 v1.22·@1deaba9）  
依据（**TC 真源制**）：对象 DD ＋ [MCU-BRD 设计 FMEA](../20-模块详细设计/MCU/00-启动与板级服务/2026-12-11_DD_MCU-BRD-设计FMEA_v0.1.md)（TBRD 族）＋ [ICD-HOST v0.7](../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-HOST-主机协议复合栈_v0.1.md)＋ [SYS v0.32](../00-系统需求/2026-12-08_SYS_MDR系统需求清单.md)＋[总体册 v0.5](../20-模块详细设计/MCU/2026-12-11_DD_MCU-BL与FW软件架构与总体设计_v0.1.md)（G4 冻结版）；**零对照代码写 TC**  
票：**MCU-DD-01**（NA 自办·BRD 卷批随件）

## 必做规则

- **编号**：`ABRD-xx`（Assertion / MCU-BRD）·与 FMEA `TBRD-xx` 一一对应（本清单只收**必做门**）。
- **必做＝FMEA RPN≥100**（TBRD-01/02/05/06/07/09/10/12/13/14/15/16/19/20/21/23/24/25 十八条）；其余归 FMEA 全表与 `APP_CASES`（APP-TC-001～022）映射。
- **层**：`SIM`＝宿主（stub/L1/L2·`app_core`）·`TGT`＝板级（真机·G2/G3）·`DOC`＝文档/静态扫描。多层层格＝任一层未绿则断言未关。
- **MDR 改型读法**：RS485 主机腿裁〔A-03〕→通道降级按 USB 单通道读法；**FWDGT 统一参数制**（`P_T_WDT_APP`=2000 ms 与 BL 同参）；`PA_PSU_RC`=PB1／上拉轨 6V_SYS·FT 纯开漏；`V24_SENSE`=PA5；强制 BOOT＝K1/PC13 只读观测。

## 必做断言（18 条）

| 编号 | 对象 | 层 | 属性 | 激励 | 观察 | 通过判据 |
| --- | --- | --- | --- | --- | --- | --- |
| **ABRD-01** | TBRD-01（108） | SIM | 时钟失败不进业务 | stub 注入 `ClkInit`/`TickInit` 失败×3 | 状态机走向 | 重试 3 次（间隔 10 ms）仍败→**故障驻留**·不进主循环（BRD-01·`P_N_BRD_CLK_RETRY`） |
| **ABRD-02** | TBRD-02（108） | SIM | 故障驻留不武装狗 | 同上场景读 WDT 状态 | 未武装 | 故障驻留态零 `wdt_start` 调用（防硬时钟失效复位风暴） |
| **ABRD-03** | TBRD-05（108） | SIM＋DOC | 量产必狗 | 量产配置（无 `AODF_TEST`）全量构建 | WDT 武装 | 量产镜像 bring-up 必 `wdt_start`（`AODF_TEST` 无狗仅调试/宿主） |
| **ABRD-04** | TBRD-06（128） | SIM | 单模块阻塞预算 | stub 注入单 `Poll` >2 ms 长阻塞 | 狗咬/告警 | 主循环节拍 5 ms/单模块 2 ms 契约检出（BRD-04）·FWDGT 2000 ms 下裕量复核 |
| **ABRD-05** | TBRD-07（105） | SIM＋DOC | 踢狗唯一编排点 | 全源扫描 `WdtKick` 调用点 | 白名单 | 除 §5.2 临界区授权点外零散布踢狗（业务多处踢狗=死锁掩盖） |
| **ABRD-06** | TBRD-09（128） | SIM | 长事务踢狗 | stub 注入 Flash 擦写/SPI 大块长事务 | 临界区踢狗间隔 | 不可拆临界区内 `WdtKick` 间隔 ≤100 ms（`P_T_BRD_LONGOP_KICK_MAX_MS`）·轮询环内踢狗 |
| **ABRD-07** | TBRD-10（108） | SIM＋DOC | 禁量产停狗 | 量产路径扫描 `wdt_stop`/重配窗口 | 零命中 | 量产镜像零停狗/零拉长窗口（BRD-05·`AODF_TEST` 除外） |
| **ABRD-08** | TBRD-12（108） | SIM | 无主机通道驻留 | stub 注入 USB 重试 2 次耗尽〔MDR：RS485 裁·单通道〕 | 故障驻留 | USB 重试耗尽→与 §4.3 同类故障驻留（无主机通道） |
| **ABRD-09** | TBRD-13（112） | SIM | HOST 消费通道标志 | stub 注入「USB 不可用」后跑 HOST 轮询 | 标志消费 | HOST 读通道可用性标志并按其行为（不盲跑主机业务） |
| **ABRD-10** | TBRD-14（120） | SIM＋TGT | 禁射频意图维持 | bring-up 各失败态＋故障驻留态采样安全 GPIO | OSK 关＋`PA_PSU_RC` 高 | 任何失败态保持禁射频意图（`PA_PSU_RC` 开漏写高=关断请求·PB1/6V_SYS） |
| **ABRD-11** | TBRD-15（120） | SIM＋DOC | APP 永不擦 BL 窗 | APP 驻留态 Flash 地址窗扫描＋用例注入 | 拒绝 | APP 零 BL 窗/元数据禁区擦写路径（策略真源 BL/H-05） |
| **ABRD-12** | TBRD-16（108） | SIM | 强制 BOOT 只读 | stub 置强制 BOOT 脚有效＋注入 APP 路径 Flash 写/跳转调用 | 零写/零跳 | APP 仅只读观测（指示/日志）·零升级请求/零元数据改/零自跳 BL（BRD-06·K1/PC13） |
| **ABRD-13** | TBRD-19（112） | DOC＋SIM | 原厂头隔离 | APP 业务源 `#include` 扫描 `gd32f30x_*.h` | 零命中 | 业务源仅 `aodf_hal` 头族（C1.3·与 AHL-04 同门） |
| **ABRD-14** | TBRD-20（105） | SIM | FPGA 挂死不被狗掩盖 | stub 注入 FPGA 心跳停＋MCU 狗正常 | MON 告警 | 心跳监视归 MON（`HB_CNT`/Mute）·MCU 不以停狗模拟心跳故障（SW-21 交界） |
| **ABRD-15** | TBRD-21（128） | SIM＋DOC | smoke 编号与桩不假绿 | `APP_CASES` 编号映射完整性＋stub 语义对照 | 表映射＋L3 对照 | 编号 APP-TC-001～022 全挂接；桩绿不豁免 L3（与 ABL-08 同族） |
| **ABRD-16** | TBRD-23（144） | SIM | 禁编译期常量冒充 HW_REV | stub 注入毫伏→扫描编译期有效码路径 | 拒绝 | 有效 `PRODUCT_LINE`/`BOARD_REV_CODE` 只能出自双通道采样译码（§15.2 规则 1） |
| **ABRD-17** | TBRD-24（135） | SIM | 单串失败整字无效 | stub 注入 HI/LO 任一路失败 | `HW_REV=0xFFFF` | 任一路失败→整字 `0xFFFF`（禁止半合法组合）·不阻塞看门狗武装 |
| **ABRD-18** | TBRD-25（120） | SIM＋TGT | 双串对调/窗表漂移检出 | 工装 HI/LO 对调＋窗表边界值采样 | 译码结果 | HI→`PRODUCT_LINE`／LO→`BOARD_REV_CODE` 映射零对调；窗表与 HW-DD 回填真源一致 |

## 覆盖说明

- 本清单为**必做门**；全泳道验证分层见对象 DD §8.3 与 `APP_CASES.md`（APP-TC-001～022·落树随 mcu-impl 开码票定谳）·一键入口 `run_app_host_core.ps1`（§8.2）路径同随注。
- 与 [ABL 族](./2026-12-11_TEST_MCU-BL-断言清单_v0.1.md)（BL 卷）交界面：FWDGT 同参（ABRD-04↔ABL-06 步 8）、原厂头（ABRD-13↔AHL-04）、桩不假绿（ABRD-15↔ABL-08）——三对同族断言跨卷互引不重复计数。
- 变更联动：DD 改型面（RS485 裁/FWDGT 2000/PB1/PA5/ARR 更名）或 FMEA TBRD 族 RPN 变化→本清单随变更票同步修订。

## 修订

| 版本 | 说明 |
| --- | --- |
| **0.1** | 2026-12-11：首版随票 MCU-DD-01 BRD 卷批落树——18 条必做断言（对应 TBRD 高 RPN 十八条）；MDR 改型读法取值（USB 单通道/FWDGT 2000 同参/PB1-6V_SYS/PA5/K1-PC13）。 |
