# 30-测试 目录入口（MDR 线）

TEST 角色主责目录：测试策略、回归矩阵、TC 台账（oracle）、系统场景目录。**可执行用例仍在三栈开码树**（`fpga/`／`firmware/`／`software/` 的 tests 面，三栈 fork 落树后启用）。

## 现役文件

| 文件 | 内容 | 状态 |
| --- | --- | --- |
| [`2026-12-07_PLAN_TEST-测试Agent须知与文档索引_v0.1.md`](./2026-12-07_PLAN_TEST-测试Agent须知与文档索引_v0.1.md) | TEST 角色须知（W0 立册） | 现役 |
| [`2026-12-11_PLAN_TEST-回归矩阵_v0.1.md`](./2026-12-11_PLAN_TEST-回归矩阵_v0.1.md) | 回归矩阵首版（G5a 载体·分层/入口/覆盖分母/G5a 判据/场景顺序） | **W5-TEST-01 首轮交付** |
| [`oracle/README.md`](./oracle/README.md) | ORACLE 台账三层法（方法层平移·内容不迁）＋流转/编码/执行纪律 | **W5-TEST-01 首轮交付** |
| [`oracle/ORACLE-TC台账.csv`](./oracle/ORACLE-TC台账.csv) | TC 台账（16 列·UTF-8 带 BOM·行零继承待填） | 骨架已立 |
| [`oracle/ORACLE-BUG台账.csv`](./oracle/ORACLE-BUG台账.csv) | BUG 台账（22 列·UTF-8 带 BOM·行零继承待填） | 骨架已立 |
| [`oracle/ORACLE-TC台账-列说明.md`](./oracle/ORACLE-TC台账-列说明.md) ＋ [`oracle/ORACLE-BUG台账-列说明.md`](./oracle/ORACLE-BUG台账-列说明.md) | 两台账列定义 | 现役 |

## 待立（随波次）

- 边清单（A 层独立件）：首版分母由回归矩阵 §3 承担，按 MDR 契约面重建后另立。
- 系统场景目录（`ST-*`）：回归矩阵 §4 已定首版场景顺序，目录册随系统级用例展开立册。
- 有板意图登记（D 层）：W6 上板前立（板前不计绿分母）。

## 纪要落点

TEST 回归回传、漏检、系统联调纪要 → `Cursor/reviews/55-测试/`。

## 修订

| 版本 | 说明 |
| --- | --- |
| 0.1 | 2026-12-11（TEST·W5-TEST-01 领票首轮）：立目录入口——现役文件表＋待立面清单 |
