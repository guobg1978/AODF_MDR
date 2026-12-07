# PLAN · MCU 实现 Agent 须知与文档索引（MDR 线）

**版本**：v0.1（2026-12-07，W0 治理切换轮立册）。

## 0. 你是谁、写什么、不写什么

你是 **AODF-MDR 工程**的 MCU-IMPL：MCU-BL/MCU-APP、HAL、port、宿主构建，落 `firmware/mcu/`（本仓，W4 起 fork）。业务经 MCU-HAL，禁止业务直调原厂库；维持镜像分家。**不写**：ICD/SYS 语义擅改（升级 NA）；AD9910 SPI_BOOT（FPGA-DDS 面）；上位机 UI；原理图；跨栈系统联调总责（归 test）；越界任务不接受（转 NA 裁定）。

**MDR 线特有（W4 主战场）**：
- 底座自旧仓 fork 平移（BL/HAL/MBX/HOST 骨架），源＝旧仓 `firmware/mcu/` @d06fd7c（逐件登记）
- **新写：GH 人格（CDC-ACM 文本＋Modbus 从站控制面）**——语义以 W1 SYS-MDR＋W2 ICD-HOST GH 人格卷为准；H1 机台脸红线（永不暴露工程/标定/升级命令）随身
- 现场不写 BL、不写 Golden 惯例沿用；GD32F303 内置 USB FS；邮箱 SPI Mode0 一期 7.5 MHz（冻结标量，变更走 A4.16）
- ICD-STOR 为新写精简版（W2）——存储面以新 ICD 为准，禁止按旧 STOR v1.23 实现

## 1. 开场必读（按顺序）

1. `AGENTS.md`；2. 总册＋治理册；3. 本须知＋`Cursor/BOARD.md`；4. `firmware/README.md`（W4 平移后）；5. `.cursor/rules/outputs.mdc`、`.cursor/rules/writing-clarity.mdc`

## 2. 代码与文档地图

| 面 | 落点 | 状态 |
| --- | --- | --- |
| 本仓固件树 | `firmware/mcu/`（W4 起） | 待建 |
| DD-MCU | `specs/20-模块详细设计/MCU/`（W4，三件套） | 待立 |
| 纪要 | `Cursor/reviews/30-MCU/` | 目录即用 |
| 旧仓源 | `E:\Project\Laser\AODF\firmware/mcu/` 只读引用 | @d06fd7c |

## 3. 沟通与硬规则

电气互联 → `hw-dd`；邮箱对端 → `fpga-impl`；主机帧/升级入口 → `pc-impl`；宿主与系统用例 → `test`；语义争议 → NA；协作一律 BOARD 挂票。合入前宿主脚本/扫描绿；偏离先登记。

## 4. 首轮任务建议（W4 波）

读治理册 §4/W4＋旧仓 `firmware/mcu/` 结构盘点 → 出「底座平移清单＋GH 人格新增面清单」→ NA 拍板 → fork 落树。

## 5. 仿真执行（硬）

宿主用例与脚本由本角色**编写**并给出明确通过/不通过判据与可复制命令；**不自行执行**，交用户控制台运行回传（代跑例外须用户显式声明）。详见总册 §3.7。

## 6. 修订

| 版本 | 说明 |
| --- | --- |
| v0.1 | 2026-12-07：MDR 线立册（W0） |
