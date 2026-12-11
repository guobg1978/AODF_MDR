# HW · 03 FPGA 硬件（MDR 线平移版 · 夹索引）

> **MDR 线平移头（硬）**：本夹自旧仓 `E:\Project\Laser\AODF\Cursor\specs\20-模块详细设计\HW\03-FPGA硬件\` **@d06fd7c** 改型平移（票 HW-DD-01 轮 5·2026-12-12）；登记＝治理册 §6「HW-DD 03 册平移」行（v1.37·差分册补登记行同批）。

- **范围**：V20 板 FPGA（XC7A50T as-written → 本仓 as-built **XC7A35T-1FGG484I**）硬件详设——球脚冻结与矩阵、SRAM 双片互联（MOT 变体消费面）、供电去耦与电源好链、手册约束与投板检查、PFlash/DFlash、球脚变更控制、HW03-ROT2 朝向重锁章、按 Bank 引脚处理方式（附件册）。
- **上游**：HW-00〔本仓 00 册 v0.3〕·HW-01〔本仓 01 册 v0.2〕·HW-02〔本仓 02 册 v0.1〕·SYS/ARCH/ICD 族〔本仓现版〕；旧仓锚：`Cursor/specs/20-模块详细设计/HW/03-FPGA硬件/`（主本 2026-10-11_DD_HW-03-FPGA硬件_v0.1.md 文内 **0.42.5**·附件册 2026-10-20_DD_HW-03-FPGA引脚处理方式按Bank_v0.1.md 文内 **0.1.5**）。
- **现行主本（本仓两件）**：
  - [2026-12-12_DD_HW-03-FPGA硬件_v0.1.md](./2026-12-12_DD_HW-03-FPGA硬件_v0.1.md)（文内版本独立链 v0.1·旧修订史 0.42.5→0.8 全量 append 承接·含球脚矩阵图全章＋HW03-ROT2 章）
  - [2026-12-12_DD_HW-03-FPGA引脚处理方式按Bank_v0.1.md](./2026-12-12_DD_HW-03-FPGA引脚处理方式按Bank_v0.1.md)（文内 v0.1·旧史 0.1.5→0.1 append 承接·分 Bank 明细含 NC）
- **工程原件不迁（留旧仓锚 @d06fd7c）**：`_hw03_rot2_pins.tsv`（ROT2 球表·A50T 口径）·`2026-10-20_...按Bank_v0.1.xlsx`（勾选工作副本）·`_hw03_pin_treatment.tsv`·`Cursor/notes/scripts/live/_gen_hw03_pin_treatment.py`·`Cursor/notes/scratch/xc7a50tfgg484pkg.txt`（封装文本）·`Datasheet/FPGA/`（UG470/471/472/475/482/483/DS181）·`Datasheet/SPI_NOR/GD25Q64ESIGR.pdf`·旧仓 REV 链（各修订行已旧仓锚文本化）。
- **MDR retarget 读法（硬）**：全册球号/封装面＝**A50T 口径作废**——本仓 as-built 球账真源＝本仓 FPGA-DD 06 册 §9.2A·XDC 重生动作＝06-T4/06-T9（挂 W3）；XC7A50T 电流/去耦消费随 02 册开口 T1 A35T 复算。消费分野随注：SRAM 双片＋`EXT_SRAM_SIZE_KiB`＝MOT 变体消费面（MDR DNP 贴互斥·ARCH-MDR §9 `fpga_srw` 裁除·消费面随 ICD-STOR/ICD-HOST 本仓现版）；GTP Bank216 整组裁（NA 票 HW-DD-03 裁定①）·MGT 两轨保留轨 as-built 保留；DB44 运动面改 GH 并口 2×MDR68（ICD-GHMDR v0.7·随 09 册轮对表）；检波 AD8310＝V10 口径·as-built ARW22347CR7×4（裁定②·差分册 v0.4 补登记）。
- **MDR 锚换引（本批）**：FPGA-IOC→本仓 06 册·FPGA-CFG→本仓 10 册（配置Flash与MultiBoot v0.3）·FPGA-DFL→本仓 07 册（补偿阵装载·旧仓 DFlash与存储平移改题锚）·FPGA-FLT→本仓 05 册·ICD-MBX→本仓 v0.15·ICD-STOR→本仓现版（写锚不带版本号）·FPGA-SRW＝裁除留旧仓锚（不迁）·HW-04/05/06/08/09/11/12/14＋TASK-HW-01＋SUB 固件升级冻结＝旧仓卷锚随平移轮落树回填。
- **平移史**：v0.1（2026-12-12·轮 5）两件首发——结构与结论面逐字承接·MOT/陈旧面随注不改 as-written·主本三册合订小节修订表（§3.7/§4.4/§5.6）＋重复 §10 编号（球脚变更控制／HW03-ROT2 章两处）系旧卷历史账如实承接。
