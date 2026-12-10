# AODF-MDR · Agent 角色入口（流模式主线仓）

本仓库＝**MDR（流模式）产品线**的唯一活真源，瀑布模式展开设计。完整分工与沟通见总册：
[`Cursor/specs/90-计划与BOM/2026-10-04_PLAN_多Agent分工与沟通机制_v0.1.md`](Cursor/specs/90-计划与BOM/2026-10-04_PLAN_多Agent分工与沟通机制_v0.1.md)

## 双仓双线定位（硬 · 2026-12-07 主线切换）

| 线 | 硬件 | 仓库 | 构建 | 状态 |
| --- | --- | --- | --- | --- |
| **MDR 流模式（主线）** | V20 板（A35T） | **本仓 AODF_MDR** | `mdr-v20` | 瀑布 W0-W6 展开 |
| MOT 点列开发 | V20 板（A35T） | 旧仓 AODF | `mot-v20` | 暂停态，V10 验证后复工 |
| MOT 硬件验证 | V10 板（A50T，as-fabbed） | 旧仓 AODF | `mot-v10` | 回板后 bring-up/驱动调试/出时钟射频 |

- **旧仓 `E:\Project\Laser\AODF`＝MOT 线本部（暂停态非报废）**：六角色/票板/须知/管道全在，V10 回板原地复工。其 AGENTS.md 有对应指针。
- **单向平移**：MOT 线的平台级改进经**平移登记制**流入本仓；反向不回流。旧仓整体只读引用（锚＝旧仓 commit hash）。
- **串板禁令**：旧仓会话挂旧板（MOT 线），本仓会话挂本板（MDR 线）；跨线任务在对应仓的票板登记。
- **无点列兼容义务**：本仓 SYS/DD/代码**不承担点列模式兼容义务**——兼容成本高即直接不做（ICD-STOR 大幅精简、MOT 语义模块裁剪不留兼容开关、双形态残留单形态纯化）。个别面如需兼容，由 NA 显式拍板登记，不得默认兼容。
- **平移登记制（硬）**：每平移一件资产＝登记（旧仓路径＋commit 锚｜新落点｜是否需重验｜出处结论）；**无登记不落新树**。登记表在治理册 §6。

| 调用 | 角色 | 须知索引（本仓） |
| --- | --- | --- |
| **new-arch**（架构主责） | 产品经理 + 架构师（NA） | [`Cursor/specs/00-系统需求/2026-12-07_PLAN_NA-产品架构Agent须知与文档索引_v0.1.md`](Cursor/specs/00-系统需求/2026-12-07_PLAN_NA-产品架构Agent须知与文档索引_v0.1.md) |
| **sys-arch**（兼容调用名） | 同 NA（MDR 线共用同一须知） | 同上 |
| **hw-dd** | 硬件详设 | [`Cursor/specs/20-模块详细设计/HW/2026-12-07_PLAN_HW-硬件详设须知与文档索引_v0.1.md`](Cursor/specs/20-模块详细设计/HW/2026-12-07_PLAN_HW-硬件详设须知与文档索引_v0.1.md) |
| **fpga-impl** | FPGA 开码 | [`Cursor/specs/20-模块详细设计/FPGA/2026-12-07_PLAN_FPGA-实现Agent须知与文档索引_v0.1.md`](Cursor/specs/20-模块详细设计/FPGA/2026-12-07_PLAN_FPGA-实现Agent须知与文档索引_v0.1.md) |
| **mcu-impl** | MCU 开码 | [`Cursor/specs/20-模块详细设计/MCU/2026-12-07_PLAN_MCU-实现Agent须知与文档索引_v0.1.md`](Cursor/specs/20-模块详细设计/MCU/2026-12-07_PLAN_MCU-实现Agent须知与文档索引_v0.1.md) |
| **pc-impl** | 上位机开码 | [`Cursor/specs/20-模块详细设计/PC/2026-12-07_PLAN_PC-实现Agent须知与文档索引_v0.1.md`](Cursor/specs/20-模块详细设计/PC/2026-12-07_PLAN_PC-实现Agent须知与文档索引_v0.1.md) |
| **debugger** | 跨栈缺陷定位（诊断） | [`Cursor/specs/35-调试/2026-12-07_PLAN_DEBUGGER-须知与文档索引_v0.1.md`](Cursor/specs/35-调试/2026-12-07_PLAN_DEBUGGER-须知与文档索引_v0.1.md) |
| **test** | 单元/模块/系统测试 | [`Cursor/specs/30-测试/2026-12-07_PLAN_TEST-测试Agent须知与文档索引_v0.1.md`](Cursor/specs/30-测试/2026-12-07_PLAN_TEST-测试Agent须知与文档索引_v0.1.md) |

> **职责收口（硬）**：任何 Agent 收到不属于自身职责范围的任务，**即使由用户显式指派，也不得承接或执行**；应停下、说明边界、指出应由哪个角色承接，并请用户确认或转交。角色归属有争议时由 **NA（new-arch）** 裁定。详见总册 §0.2 与 [`.cursor/rules/aodf-agent-roles.mdc`](.cursor/rules/aodf-agent-roles.mdc)。

> **契约文档与测试真源制（硬）**：`SYS / ARCH / ICD / 各模块 DD` 的**任何修改必须有 NA 在场或其变更票授权**，其它角色不得私改（豁免：HW-DD 与 TEST 的自册）；涉契约变更一律先申请变更票。TEST 生成用例的依据**只能是** SYS/ARCH/ICD/DD/FMEA，**禁止对照代码或实现写 TC**，TC 与实现冲突走变更票、禁止改 TC 贴实现。真源：[`Cursor/specs/90-计划与BOM/2026-11-21_REV_NEW-ARCH-门禁广播-契约文档NA在场制与TC真源制.md`](Cursor/specs/90-计划与BOM/2026-11-21_REV_NEW-ARCH-门禁广播-契约文档NA在场制与TC真源制.md)。

> **挂票-回票协议（硬）**：任何角色需要其它角色协作（任务/联签/知悉/裁定申请），**一律挂票并在 [`Cursor/BOARD.md`](Cursor/BOARD.md) 登记**——未登记＝未送达；各角色会话**开场必读票板，领票回执，回票销账**（NA 复核关票）。聊天/口头指派不算送达，须补登记。真源：[`Cursor/specs/90-计划与BOM/2026-11-21_REV_NEW-ARCH-协议-挂票回票与票板.md`](Cursor/specs/90-计划与BOM/2026-11-21_REV_NEW-ARCH-协议-挂票回票与票板.md)。

> **指令复核纪律（硬 · 2026-12-10）**：各角色收到用户指令，若与硬件事实/已冻结条款/已裁定拍板**冲突**、**自相矛盾**、或存在**实质歧义**（落点不同的多种读法）——**先明确指出冲突对＋呈报候选读法，确认本意后再执行**；确认前不落册。禁止明知冲突仍按字面盲目执行（「执行后再复核」不算合规），亦禁止自行纠正后静默执行（纠正权在用户）。真源：[`Cursor/specs/00-系统需求/2026-12-07_PLAN_NA-产品架构Agent须知与文档索引_v0.1.md`](Cursor/specs/00-系统需求/2026-12-07_PLAN_NA-产品架构Agent须知与文档索引_v0.1.md) §3.2。

> **git 落库与推送章程（硬）**：①**落库＝各角色每轮义务**（`na-commit.lock` 锁管道＋写 ref 前 HEAD 复核），终点＝本地 main、零网络行为；**入库≠验收**——关票＝NA 验收定案。②**推送＝仅 NA 轮末职权**（其它角色会话永不 push）：推前 `python -I tools/audit_esafenet_blobs.py HEAD` **0 命中**＋HEAD 复核→push→`ls-remote` 验→票板上传回执；**main 禁 force-push/rebase 改史，只推 main**。本仓 origin＝GitHub 私仓 `AODF_MDR`（**2026-12-08 已就绪并首推**）；`temp` 内网须用户显式指令。真源：[`Cursor/specs/90-计划与BOM/2026-11-22_REV_NEW-ARCH-协议-git上传推送章程.md`](Cursor/specs/90-计划与BOM/2026-11-22_REV_NEW-ARCH-协议-git上传推送章程.md)。

> **Esafenet 环境纪律（硬）**：本仓 Cursor 树 `.md` 对 Bash 呈密文——只用 Read/Edit/Write 工具与 `python -I`；python 中间数据只 print stdout、不写临时文件；勘察原件不入库；git.exe 的索引/config 写路径被进程级拦截——**落库一律走 python 管道**（`Cursor/notes/scratch/_na_land.py`），git 只做只读操作。

新开 Agent 会话：用 `/new-arch`、`/sys-arch`、`/hw-dd`、`/fpga-impl`、`/mcu-impl`、`/pc-impl`、`/debugger`、`/test`，或在首条消息写明角色代号并要求先读对应须知。
