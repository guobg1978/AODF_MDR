# TEST · MCU-ARR 断言清单（AARR·MDR 流模式）

日期：2026-12-12 · **版本 0.1** · 类型：`TEST` / 断言清单（模块级）
对象：[MCU-ARR DD v0.2](../20-模块详细设计/MCU/02-补偿阵持久化与标定数据/2026-12-12_DD_MCU-ARR-补偿阵持久化与标定数据_v0.1.md)（G4 冻结版·改型平移自旧仓文内 v0.9·MCU-LUT 改型更名）
FMEA：[MCU-ARR 设计 FMEA v0.1](../20-模块详细设计/MCU/02-补偿阵持久化与标定数据/2026-12-12_DD_MCU-ARR-设计FMEA_v0.1.md)（TLUT-01..18 承接改写＋TARR-20..23 新线）
**TC 真源制（硬）**：本清单生成依据＝**SYS v0.32／ARCH v0.10／ICD-STOR v0.7／ICD-MBX v0.15／ICD-HOST v0.7／DD_MCU-ARR v0.2（G4 冻结版）／FMEA v0.1**——禁止对照代码或实现写 TC；TC 与实现冲突走变更票、禁改 TC 贴实现。
消费：W5-TEST-01 回归矩阵分母（MCU 栈·本卷落树即入分母）· mcu-impl 开码宿主测例映射（L1/L2）· W6 板级（L3）

## 0. 编号与门闩

- 编号 `AARR-xx`（MCU 栈断言族·与 ABL/AHL/ABRD/AMBX/AMON 同族）。
- 层次：L1 单元（字段门闩/单调门/CRC16/写序态机/`T_MERGE`/`cal_stale` 腿）·L2 桩集成（假 flash＋假 MBX 原语＋S-ARR/S-CFG 编排全流程·中断注入）·L3 板级（真 GD25Q64E/真借道/真 boot 对账·W6 G5b）。
- 必做集＝**TARR 高 RPN 十三行对应断言**（§2）＋**契约冻结面三行 AARR-03/04/11**；宿主桩面＝假 flash/假 MBX 注入·量产镜像禁 `AODF_TEST`。

## 1. 断言清单

| ID | 断言 | 层 | FMEA | 依据 |
| --- | --- | --- | --- | --- |
| **AARR-01** | 对账链①：步 6 写后读回验双 CRC16·败＝显式报错＋重试·**不报下载成功**·细因折叠 HOST | L1/L2 | TARR-01/07 | STOR §6a 步 6 |
| **AARR-02** | 对账链②数据面：步 8 `ARR_VER`/`ARR_CRC` 与预期不等＝「待生效/不一致」如实呈报·不报成功（「下载成功」定义含本步） | L2 | TARR-01/08 | STOR §6a 步 8 |
| **AARR-03** | 写序纪律：擦 3 扇区→体→**头最后写**；擦后/体中途/头中途各中断点注入→boot 拒装→Null 语义（模拟）·无「半头可装」路径 | L2 | TARR-06/20 | STOR §2 |
| **AARR-04** | 字段门闩：magic≠0x44525241／fmt_ver≠1／body_len≠8192／体任一 u32 高 14 bit 非 0／头或体 CRC16 败→全部拒·越窗拒（累计>8192） | L1 | TARR-02/13 | STOR §2 |
| **AARR-05** | `arr_ver` 单调门：≥板载+1（源＝MBX `ARR_VER` 现值）·回退版/同版拒·Null 态（=0）首灌放行；0x040D 双保险重复校验 | L1/L2 | TARR-17 | STOR §2·ICD-HOST §5 |
| **AARR-06** | 短收门：缓冲累计 ≠8 224 B 时 COMMIT＝拒绝·不头写·语义同 CRC 失败 | L1/L2 | TARR-06 | STOR §2/§6a |
| **AARR-07** | 忙拒：FPGA 非允许态/播出中/调试窗活动期 BEGIN＝拒·维护态本身不自动拉高 `DF_REQ` | L2 | TARR-09 | DD §4·MBX §8 |
| **AARR-08** | 三会话互斥：S-ARR×S-UPG×S-CFG 并行 BEGIN＝拒一（消费 HOST 写锁·本册不另造锁） | L2 | TARR-10 | ICD-HOST §5/§7 |
| **AARR-09** | Poll 预算：借道擦写逐扇拆片·单次 Poll ≤2 ms（`P_T_BRD_MOD_MAX_MS`）·任一步超时**必置低 `DF_REQ`** 折失败码·禁悬挂 | L1/L2 | TARR-12 | DD §7·BRD |
| **AARR-10** | 资源纪律：8 224 B 缓冲静态定长·无堆分配·无第二套缓冲；业务源零厂商头（DOC 静态扫描面） | L1/DOC | TARR-05/15 | DD §7·C1.* |
| **AARR-11** | `T_MERGE` 防抖：配置写→200 ms 静默重置合并→到期**单次**读改擦写＋重算 hdr_crc32＋读回校验；**到期前掉电＝该批未持久化**（boot 旧值回装·观测如实） | L2 | TARR-21 | STOR §4 |
| **AARR-12** | `cal_stale` 置位腿：`MDR_PWR_MAX` 下调成功／阵头写提交成功→PART_CFG flags bit0 置位（随回写批持久或触发到期） | L1/L2 | TARR-23 | STOR §4·拍板㉔-二1 |
| **AARR-13** | `cal_stale` 清除越权拒：`CAL_ACK` 无维护会话或无令牌＝拒·有之＝bit0 清 0 走回写腿 | L2 | TARR-23 | ICD-HOST §7 |
| **AARR-14** | 借道期纪律：擦写窗 MCU 喂狗不中断（分片间喂）＋FPGA↔MCU 心跳独立持续（MON 借道期挂起交界）＋窗 ≤~0.5 s；禁停狗/拖死主循环模拟忙 | L2 | TARR-22 | STOR §4·MBX §4a·MON §6 |
| **AARR-15** | 待生效位比较法：`array?` 输出＝DFlash 文件头 vs MBX 生效值比较·一致/待生效/Null 三态如实·不虚报 | L1/L2 | TARR-08 | ICD-HOST §3b·拍板⑲ |
| **AARR-16** | 禁面：`SLOT≠0` 拒·分区级单独写命令无入口·业务直调借道原语写 PART_ARR 无第二入口 | L1/DOC | TARR-03/18 | ICD-HOST §5 |
| **AARR-17** | 备份前置：无备份旗标（`ARR_BACKUP_DONE`）的写会话入口＝拒（无备份不更新·步 2 纪律承接面） | L2 | TARR-01 前置 | STOR §6a 步 2 |
| **AARR-18** | calibrated 透传链：flags bit0 只透传不仲裁·0=装而 SYS-10 限功观测链（Null＝不装两态并存）·`cal_date_ymd` 只读透传 | L1 | TARR-04（裁）注 | STOR §2·SYS-10 |

## 2. 必做集

高 RPN 十三行（TARR-01/02/03/06/07/08/09/11/12/14/15/22/23）对应＝**AARR-01..14**（13 行断言）＋**契约冻结面三行 AARR-03/04/11**（STOR §2 写序/字段·§4 T_MERGE）——合计必做 14 条；AARR-15..18 随宿主映射与 W6 板级执行。

## 3. 修订

| 版本 | 说明 |
| --- | --- |
| 0.1 | 2026-12-12 首版：AARR-01..18（与 ABL/AHL/ABRD/AMBX/AMON 同族·TC 真源制·依据＝SYS/ARCH/ICD-STOR/ICD-MBX/ICD-HOST/DD/FMEA·零对照代码）；必做集＝高 RPN 十三行对应＋契约冻结面三行 |
