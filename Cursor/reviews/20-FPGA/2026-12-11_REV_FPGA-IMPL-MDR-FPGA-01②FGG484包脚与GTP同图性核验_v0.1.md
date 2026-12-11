# REV · FPGA-IMPL · MDR-FPGA-01 ② FGG484 包脚与 GTP 同图性核验纪要

**版本**：v0.1（2026-12-11，FPGA-IMPL 执笔）。
**票面**：MDR-FPGA-01（mdr-v20 A35T 重定目标四项重验）之 **②GTP 球位/FGG484 引脚图同图性**（DS180/UG475 一手）；载体＝06 册 v0.5 §13 06-T3＋§10.5 MDR-S18（实现前包脚库审计面）。
**执行授权**：总册 §3.7 例外成立——用户显式指令「vivado 指令, 你直接运行」，由 FPGA-IMPL 代执行；本纪要按该条记录命令、结果与原始日志路径。

## 1. 执行记录

| 项 | 值 |
| --- | --- |
| 脚本 | [`Cursor/notes/scripts/live/_mdr_v20_pin_audit.tcl`](../../notes/scripts/live/_mdr_v20_pin_audit.tcl) **v0.6**（v0.1 落树后同轮迭代：v0.2 包名勘正 ffg484→fgg484；v0.3 catch 包裹＋逐行 flush＋PIN_FUNC 口径；v0.5 elseif 命令链与插值勘正；v0.6 BANK 改从 package pin 读） |
| 工具 | Vivado v2026.1（64-bit）·SW Build 6511674（2026-06-16）·`D:\AmdDesignTool\2026.1\Vivado\bin\vivado.bat` |
| 命令 | `vivado -mode batch -source Cursor/notes/scripts/live/_mdr_v20_pin_audit.tcl`（运行目录 `Cursor/notes/scratch/_pin_audit_run/`） |
| 原始日志 | `Cursor/notes/scratch/_pin_audit_run/mdr_v20_pin_audit_log.txt`（479 行）＋随本纪要存档副本 [`2026-12-11_LOG_FPGA-IMPL-mdr_v20_pin审计日志_v0.1.txt`](./2026-12-11_LOG_FPGA-IMPL-mdr_v20_pin审计日志_v0.1.txt) |
| 器件 | 主件＝`xc7a35tfgg484-1`（订购号 XC7A35T-1FGG484I·工业级变体 `xc7a35tifgg484-1L` 在库）；对照件＝`xc7a50tfgg484-1`（V10 板·A50T as-fabbed） |

**包名勘误声明**：脚本 v0.1 误用 `ffg484`（双 F）致 J1 未命中——2026.1 器件库实测 Artix-7 的 484 翻转芯片封装名＝**`fgg484`**（单 F·与订购号 XC7A35T-1**FGG484**I 一致）；Artix-7 封装族全表含 `fbg484/fgg484/fgg676/ffg1156` 等，`ffg484` 在 Artix-7 从不存在（此为我方笔误非器件库缺陷；未产生任何误数据——v0.1 未命中即停）。

## 2. 判读结论（J1..J7）

| ID | 判据 | 结论 | 一手证据（日志行） |
| --- | --- | --- | --- |
| J1 | 器件可得性 | **过** | 4 个速度档在库＋工业级变体在库（行 10-12） |
| J2 | A35T GTP 硬件存在性 | **实存＝5 site**（GTPE2_CHANNEL_X0Y0..Y3＋GTPE2_COMMON_X0Y0）；`get_iobanks` 含 **Bank 216** | 行 13-19 |
| J2c | A35T MGT 球清单 | **32 球全 Bank 216**＝TX 4 对（A4/B4·C5/D5·A6/B6·C7/D7）＋RX 4 对（A8/B8·C11/D11·A10/B10·C9/D9）＋REFCLK0 对（E6/F6）＋REFCLK1 对（E10/F10）＋MGTAVCC×6＋MGTAVTT×4＋MGTRREF（F8） | 行 20-53 |
| J3 | F10/E10 球身份 | **F10＝`MGTREFCLK1P_216`、E10＝`MGTREFCLK1N_216`**（IS_BONDED=1·IS_GENERAL_PURPOSE=0·差分对互指·IS_USED=0）——06 册 §9.2A 所指两球实为 **A35T 真实 GTP 参考钟专用球** | 行 54-106 |
| J4 | §9.2A 194 球逐球账 | **零 MISSING**；NOSITE＝5 恰为专用脚（`L12＝CCLK_0`〔须 STARTUPE2·与 06 册 §9.2A 注一致〕＋JTAG 四球 `TCK/TMS/TDI/TDO_0`）；IO＝187；IPAD＝2（F10/E10）；**零 GTP site/MGT 球碰撞** | 汇总行＋逐球账 |
| J5 | 时钟能力主张 | **六项全验证**：J19＝`IO_L12P_T1_MRCC_15`（Bank15 MRCC ✔·06 册 v0.2 勘正「J19 系 MRCC」实证）；B17＝`IO_L11P_T1_SRCC_16`（Bank16 SRCC ✔）；K18/K19＝`IO_L13P/N_T2_MRCC_15`（参考钟对 ✔）；Y18＝`IO_L13P_T2_MRCC_14` ✔；R4＝`IO_L13P_T2_MRCC_34` ✔ | 行 280-435 |
| J6 | 重复球 | 零重复（194 球去重后仍 194） | 无 DUP 行 |
| J7 | A50T 同图对照 | **同图**：xc7a50tfgg484 GTP site 结构与数量完全一致（5 site·同坐标同类型）＋MGT 球同为 32——A35T/A50T FGG484 的 GTP 四通道一 common 象限完全同图 | 行 436-478 |

**分组 bank 账（187 IO 球·逐组）**：GH 双缆 X_J24＝Bank 15/16；Y_J22＝Bank 15/16；参考钟 K18/K19＝Bank 15；pdclk＝Y18@14＋R4@34；DDS 并口 X 轴 23 球**全 Bank 14**、Y 轴 23 球**全 Bank 34**（＝06-T4⑤ BUFIO/BUFR 成立门的「19 腿×2 轴同 Bank 维持」主张获得 as-built 级实证）；DSA X＝Bank 14、Y＝Bank 34；`sync_smp_err`＝N17@14＋R2@34（02-T2 retarget 主张吻合）；MBX 14 球全 Bank 35；传感组 8 球全 Bank 35；DFLASH IO＝Bank 14/35（＋L12 专用）；RF_ENABLE/MMCM_OK＝Bank 35。

## 3. 发现（呈 NA 裁定）

**F1（缺陷·＝票 MDR-FPGA-02 的终证）**：06 册 v0.5 §9.2A「GTP 死源」行前提「**A35T 无 GTP** 不消费」**与一手器件库相悖**——XC7A35T FGG484 实存 GTP 四通道＋common（Bank 216·32 MGT 球），F10/E10 为已绑定的 `MGTREFCLK1P/N_216` 专用球。V20 板 U4（125 MHz 振荡器）恰接于真实 GTP 参考钟球＝板级走线与封装完全一致（进一步旁证封装含 GTP）。**结论面不变**：Bank 216 整域无用户约束＝死源不消费＝MDR-S18 实质满足；**求勘正面**＝前提措辞（「A35T 无 GTP」→「A35T FGG484 含 GTP（Bank 216·本设计不消费）」）＋MDR-S18「无 GTP 残留」判据语义（＝「无对 GTP 球的有效用户约束·MGTRREF 类不入约束」而非「器件无 GTP」）；另请 NA 排查 00 册等他卷同源表述。网检初证（DS180 多源一致：A35T FGG484＝4 GTP·仅 CPG236 为 0）与器件库终证互相印证。
**F2（旁注·W3 复核面）**：06 册 06-T7③ LATCH 捕获域跨 Bank 注记「X 数据组跨 Bank14/15/16」与 as-built 不符——X_J24 33 球实际跨 **Bank 15/16**（无 14）；Y「跨 Bank15/16」与 as-built 一致。不影响约束正确性（跨 Bank 捕获由 BUFG 承载·06-T7③ 同款论证），建议 W3 球号锁定轮随 06 册勘正顺带对齐该注记。

## 4. 残余开口（②票面余量）

1. **XDC 面**（「xdc 无对 GTP 球的有效 PACKAGE_PIN」判据）＝06-T9/W3 球号驱动重生 `mdr_io.xdc` 后复核（实现前无 xdc 可查·本审计已证 §9.2A 输入零 GTP 球）。
2. **DS180/UG475 原文补引**：PDF 一手直取被环境拦截（application/pdf 不支持·AMD 门户 JS 壳）；本审计以 **Vivado 2026.1 器件包脚库**为 UG475 同源一手（AMD 随工具发布的封装数据），网检 DS180 多源转述为旁证——如 NA 认为仍须纸面原文，请经用户渠道提供 DS180/UG475 PDF 后补引归档。
3. **装贴态复核**（U4 实装与 F10/E10 走线）归 W3/06-T4（HW-DD 票面主承载）。

## 5. 修订

| 版本 | 说明 |
| --- | --- |
| v0.1 | 2026-12-11：首版（②首轮审计判读全量＋F1/F2 发现＋残余开口登记） |
