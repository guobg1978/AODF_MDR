# DD · HW-03 FPGA 引脚处理方式（按 Bank）（MDR 线平移版）

> **MDR 线平移头（硬）**：本册自旧仓 `E:\Project\Laser\AODF\Cursor\specs\20-模块详细设计\HW\03-FPGA硬件\2026-10-20_DD_HW-03-FPGA引脚处理方式按Bank_v0.1.md` **@d06fd7c** 改型平移（票 HW-DD-01 轮 5·随 03 主本同批）；旧文内版本 **0.1.5**；结构与结论面逐字承接＋旧修订史全量 append（§4）；登记＝治理册 §6「HW-DD 03 册平移」行（v1.37·差分册补登记行同批）。
> **MDR retarget 总注**：全册球脚号列＝**XC7A50T-1FGG484I 口径作废**——本仓 as-built 球账真源＝本仓 FPGA-DD 06 册 §9.2A；XDC 重生动作＝06-T4/06-T9（W3）；型号面（上下拉/串阻/对端器件/电气意图）＝as-written 事实账逐字承接。
> **消费分野随注**：Bank216 GTP 章＝MOT PCBA 变体消费面（本仓 GTP＝器件有而设计不消费·NA 票 HW-DD-03 裁定①·06 册 §9.3 整组裁）；SRAM 章＝MOT 变体消费面（MDR DNP 贴互斥·差分册 §7.5/§7A）；其余 Bank＝电气意图消费面·球号随 06-T9 retarget。

日期：2026-12-12（平移版 v0.1·旧文 0.1.5） · **版本 v0.1** · 类型：DD  
模块：HW-03 · 栈：HW  
门禁意图：开原理图——按 Bank 列出上下拉/串阻/对端（含 NC）；**勾选在 Excel 工作副本完成**  
上游球脚真源：旧仓锚 `_hw03_rot2_pins.tsv`（A50T 口径）@d06fd7c · [HW-03 主本（本仓平移版）](./2026-12-12_DD_HW-03-FPGA硬件_v0.1.md)  
电阻/对端真源：HW-03 §3.5/§8/§9/§10（本仓平移版） · HW-02 §5〔本仓 02 册〕 · HW-04〔旧仓卷锚〕 · HW-05〔旧仓卷锚〕 · HW-06 §3〔旧仓卷锚〕 · HW-08〔旧仓卷锚〕 · HW-09〔旧仓卷锚〕 · ICD-MBX〔本仓 v0.15 现版〕 / HW-11〔旧仓卷锚〕  
**勾选工作副本（Excel）**：旧仓锚 `2026-10-20_DD_HW-03-FPGA引脚处理方式按Bank_v0.1.xlsx` @d06fd7c（「勾选」列下拉 ☐/☑；分 Bank 工作表 +「全部」）——工程原件不迁  
机读副本：旧仓锚 `Cursor/notes/scratch/_hw03_pin_treatment.tsv` @d06fd7c——工程原件不迁  
生成脚本：旧仓锚 `Cursor/notes/scripts/live/_gen_hw03_pin_treatment.py` @d06fd7c——工程原件不迁

---

## 1. 读表约定

> Markdown 普通表格**不能**做可点击勾选（`☐` 只是字符；任务列表 `- [ ]` 也不能放进表格单元格）。原理图对照打勾请用同目录 **xlsx**〔旧仓锚〕。

| 列 | 含义 |
| --- | --- |
| 网络名 | 板级网名（与 xdc / 原理图一致） |
| FPGA信号名 | 封装/约束信号名（如 `IO_L6P_T0_FCS_B_14`、`TCK_0`、`MGTRREF_216`） |
| 球脚号 | XC7A50T-1FGG484I `PACKAGE_PIN`〔A50T 口径作废→06 册 §9.2A/06-T9〕 |
| 上下拉 | 相对 `3V3_DIG` 或 GND 的偏置电阻；差分端接也记在本列 |
| 串接电阻 | FPGA 球与对端焊盘之间的串联电阻；「—」表示不要求串阻 |
| 对端器件 | 信号另一端的芯片/座/测点 |
| 标注【意图】/【布局期】 | 邻册已给方向但未钉死唯一阻值；开原理图可先按表占位，布局仿真后回填 |
| 标注【HW06-T1】 | Manual OSK 阻值细表仍挂该票；默认低（关断）语义已冻〔MDR 现行注：Manual OSK＝MOT 变体消费面·随 HW06 册轮对表〕 |

**本表含 NC**：封装无连接球（Bank「NC」、网名 `NC_<球号>`）、ROT2 未分配的 HR（各 Bank 内 `NC_<球号>`）、未用 GTP 差分。各 Bank 明细与 Excel「全部」均按**网络名**排序。  
**不在本表展开**：电源/地球（`VCCINT`/`VCCO`/`GND`/`MGTAVCC` 等）见主本 §6.1；Bank13 仅有 `VCCO`（仍接 `3V3_DIG`）。

---

## 2. 分 Bank 明细

### 2.0 Bank0（配置 / JTAG / XADC 专用）

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `CFGBVS` | `CFGBVS_0` | **U8** | 接高 → 3V3_DIG | — | 配置电压选择 | 与 VCCO_0 同域 |
| `DONE` | `DONE_0` | **G11** | 4.7 kΩ 上拉 → 3V3_DIG | — | 配置完成（可接指示） | 开漏/弱内上拉 |
| `DXN_0` | `DXN_0` | **N9** | 接 GND | — | 未用外接热二极管 | UG475 |
| `DXP_0` | `DXP_0` | **N10** | 接 GND | — | 未用外接热二极管 | UG475 Table 1-13 |
| `GNDADC_0` | `GNDADC_0` | **K9** | 接 GND | — | 模拟地 |  |
| `INIT_B` | `INIT_B_0` | **U12** | 4.7 kΩ 上拉 → 3V3_DIG | — | 开漏状态 | 配置初始化 |
| `JTAG_TCK` | `TCK_0` | **V12** | 4.7 kΩ 上拉 → 3V3_DIG | 22 Ω | CJT-A1251WV-S-6P + PESD3V3X2UT | 未插电缆时确定电平 |
| `JTAG_TDI` | `TDI_0` | **R13** | 4.7 kΩ 上拉 → 3V3_DIG | 22 Ω | CJT-A1251WV-S-6P + PESD3V3X2UT |  |
| `JTAG_TDO` | `TDO_0` | **U13** | 不接上拉（FPGA 推挽） | 22 Ω | CJT-A1251WV-S-6P + PESD3V3X2UT | FPGA→座 |
| `JTAG_TMS` | `TMS_0` | **T13** | 4.7 kΩ 上拉 → 3V3_DIG | 22 Ω | CJT-A1251WV-S-6P + PESD3V3X2UT |  |
| `M0` | `M0_0` | **U11** | ≤1 kΩ 上拉 → 3V3_DIG | — | 配置模式脚（无芯片对端） | Master SPI：M[2:0]=001 |
| `M1` | `M1_0` | **U10** | ≤1 kΩ 下拉 → GND | — | 配置模式脚 | Master SPI |
| `M2` | `M2_0` | **U9** | ≤1 kΩ 下拉 → GND | — | 配置模式脚 | Master SPI |
| `PROGRAM_B` | `PROGRAM_B_0` | **N12** | 4.7 kΩ 上拉 → 3V3_DIG | — | 可被外部开漏拉低重配 | 与 FPGA_NRST 分网 |
| `VCCADC_0` | `VCCADC_0` | **K10** | 接 1V8_FPGA（电源，非上下拉） | — | VCCAUX 域 | 即便不用 XADC 仍须供电 |
| `VCCBATT_0` | `VCCBATT_0` | **E12** | 接 1V8_FPGA（无电池偏置） | — | 电池脚 | 禁止浮空 |
| `VN_0` | `VN_0` | **M9** | 接 GND | — | 未用模拟差分负 | UG480 Table 1-1 |
| `VP_0` | `VP_0` | **L10** | 接 GND | — | 未用模拟差分正 | UG480 Table 1-1 |
| `VREFN_0` | `VREFN_0` | **L9** | 接 GND | — | 无外基准 | UG480 |
| `VREFP_0` | `VREFP_0` | **M10** | 接 GND（=GNDADC） | — | 无外基准 | UG480 片内基准 |

〔MDR 现行注：本表电气意图＝as-built 消费面（JTAG CJT 座/PESD、配置簇、XADC 簇）·球号列随 06-T9 retarget。〕

### 2.14 Bank14（配置双功能 + DSA-X + DDS-X）

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `DDS_X_CS` | `IO_L9N_T1_DQS_D13_14` | **Y22** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D0` | `IO_0_14` | **P20** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D1` | `IO_L15P_T2_DQS_RDWR_B_14` | **AA19** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D10` | `IO_L20N_T3_A07_D23_14` | **T18** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D11` | `IO_L20P_T3_A08_D24_14` | **R18** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D12` | `IO_L16N_T2_A15_D31_14` | **W17** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D13` | `IO_L16P_T2_CSI_B_14` | **V17** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D14` | `IO_L18P_T2_A12_D28_14` | **U17** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D15` | `IO_L24N_T3_A00_D16_14` | **R17** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D2` | `IO_L12P_T1_MRCC_14` | **W19** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D3` | `IO_L14N_T2_SRCC_14` | **V19** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D4` | `IO_L5P_T0_D06_14` | **P19** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D5` | `IO_L17N_T2_A13_D29_14` | **AB18** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D6` | `IO_L17P_T2_A14_D30_14` | **AA18** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D7` | `IO_L14P_T2_SRCC_14` | **V18** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D8` | `IO_L18N_T2_A11_D27_14` | **U18** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_D9` | `IO_L13N_T2_MRCC_14` | **Y19** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_DRCTRL` | `IO_L4N_T0_D05_14` | **U21** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_DRHOLD` | `IO_L7P_T1_D09_14` | **W21** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_DROVER` | `IO_L4P_T0_D04_14` | **T21** | — | 约 22 Ω【意图】 | AD9910-X | 芯片→FPGA |
| `DDS_X_F0` | `IO_L11P_T1_SRCC_14` | **U20** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_F1` | `IO_L6N_T0_D08_VREF_14` | **T20** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_IO_RESET` | `IO_L10N_T1_D15_14` | **AB22** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_OSK` | `IO_L15N_T2_DQS_DOUT_CSO_B_14` | **AB20** | 10 kΩ 下拉 → GND【意图·HW06-T1】 | 约 22 Ω【意图·HW06-T1】 | AD9910-X（Manual OSK，幅度键控） | 默认低=关断射频幅度 |
| `DDS_X_PDCLK` | `IO_L13P_T2_MRCC_14` | **Y18** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_PROFILE0` | `IO_L8P_T1_D11_14` | **AA20** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_PROFILE1` | `IO_L12N_T1_MRCC_14` | **W20** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_PROFILE2` | `IO_L11N_T1_SRCC_14` | **V20** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_SCLK` | `IO_L10P_T1_D14_14` | **AB21** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_SDIO` | `IO_L9P_T1_DQS_14` | **Y21** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DDS_X_SDO` | `IO_L8N_T1_D12_14` | **AA21** | — | 约 22 Ω【意图】 | AD9910-X | 芯片→FPGA |
| `DDS_X_SYNC_SMP_ERR` | `IO_L21P_T3_DQS_14` | **N17** | — | 约 22 Ω【意图】 | AD9910-X | 芯片→FPGA |
| `DDS_X_TXENABLE` | `IO_L5N_T0_D07_14` | **R19** | — | 约 22 Ω【意图】 | AD9910-X | FPGA→芯片（并行/SPI/控制） |
| `DSA_X_C025` | `IO_L22N_T3_A04_D20_14` | **R16** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-X（C025） | 高阻时偏置最大衰减码 |
| `DSA_X_C05` | `IO_L24P_T3_A01_D17_14` | **P16** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-X（C05） | 高阻时偏置最大衰减码 |
| `DSA_X_C1` | `IO_L22P_T3_A05_D21_14` | **P15** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-X（C1） | 高阻时偏置最大衰减码 |
| `DSA_X_C16` | `IO_L23N_T3_A02_D18_14` | **N14** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-X（C16） | 高阻时偏置最大衰减码 |
| `DSA_X_C2` | `IO_25_14` | **N15** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-X（C2） | 高阻时偏置最大衰减码 |
| `DSA_X_C4` | `IO_L19N_T3_A09_D25_VREF_14` | **R14** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-X（C4） | 高阻时偏置最大衰减码 |
| `DSA_X_C8` | `IO_L19P_T3_A10_D26_14` | **P14** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-X（C8） | 高阻时偏置最大衰减码 |
| `DSA_X_LE` | `IO_L23P_T3_A03_D19_14` | **N13** | 10 kΩ 下拉 → GND | — | HMC1119LP4ME-X（LE，锁存使能） | 平时低；高阻窗不产生误锁存边沿 |
| `NC_V22` | `IO_L3N_T0_DQS_EMCCLK_14` | **V22** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L3N_T0_DQS_EMCCLK_14；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_W22` | `IO_L7N_T1_D10_14` | **W22** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L7N_T1_D10_14；VCCO 仍须供电；禁止当业务脚误锁 |
| `pf_cs_n_o` | `IO_L6P_T0_FCS_B_14` | **T19** | — | 约 22 Ω | PFlash GD25Q64ESIGR | Master SPI 双功能脚 |
| `pf_io2_o` | `IO_L2P_T0_D02_14` | **P21** | 约 10 kΩ 上拉 → 3V3_DIG（可选） | 约 22 Ω | PFlash GD25Q64ESIGR（WP#/HOLD#） | FPGA 输出钉高；上拉保未驱时为高 |
| `pf_io3_o` | `IO_L2N_T0_D03_14` | **R21** | 约 10 kΩ 上拉 → 3V3_DIG（可选） | 约 22 Ω | PFlash GD25Q64ESIGR（WP#/HOLD#） | FPGA 输出钉高；上拉保未驱时为高 |
| `pf_miso_i` | `IO_L1N_T0_D01_DIN_14` | **R22** | — | 约 22 Ω | PFlash GD25Q64ESIGR DO | 闪存出 / FPGA 入 |
| `pf_mosi_o` | `IO_L1P_T0_D00_MOSI_14` | **P22** | — | 约 22 Ω | PFlash GD25Q64ESIGR | Master SPI 双功能脚 |
| `pf_sck` | `CCLK_0` | **L12** | — | 约 22 Ω | PFlash GD25Q64ESIGR CLK（CCLK_0） | STARTUPE2；无普通用户 IO 端口 |
| `PUDC_B` | `IO_L3P_T0_DQS_PUDC_B_14` | **U22** | 0 Ω 下拉 → GND | — | 配置专用（无外部器件） | 关闭配置期 SelectIO 内部上拉 |
| `RAM_X_SWP_OVER` | `IO_L21N_T3_DQS_A06_D22_14` | **P17** | — | 约 22 Ω【意图】 | AD9910-X | 芯片→FPGA |

〔MDR 现行注：本表 PFlash/DSA 面＝as-built 消费面（DSA 位权 0.30 序·PFlash 主本 §8）；DDS 并口＝MOT 变体消费面·MDR 变体 DDS 面随 DDS 册轮对表；`NC_V22`/`NC_W22`＝封装注记（主本 §10.7 EMCCLK 行）。〕

### 2.15 Bank15（SRAM 东缘 + MOT 部分 + 参考钟）

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `bmidx_le_o` | `IO_L19P_T3_A22_15` | **K13** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[0]` | `IO_L22P_T3_A17_15` | **L14** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[10]` | `IO_L24P_T3_RS1_15` | **M15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[6]` | `IO_L2P_T0_AD8P_15` | **G15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[7]` | `IO_L5N_T0_AD9N_15` | **H15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[8]` | `IO_L5P_T0_AD9P_15` | **J15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[9]` | `IO_L22N_T3_A16_15` | **L15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmsel_i[5]` | `IO_L3N_T0_DQS_AD1N_15` | **H14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `bmsel_i[6]` | `IO_L3P_T0_DQS_AD1P_15` | **J14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `bmsel_i[7]` | `IO_L19N_T3_A21_VREF_15` | **K14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `busy_o` | `IO_L1P_T0_AD0P_15` | **H13** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `FPGA_REF_CLK_N` | `IO_L13N_T2_MRCC_15` | **K19** | 差分端接 100 Ω（近脚跨 P/N）+ 偏置约 VCCO/2 | —（交流耦合 100 nF×2） | LMK04832 CLKout7（LVDS 100 MHz） | UG471 交流耦合收 LVDS_25；DIFF_TERM=FALSE |
| `FPGA_REF_CLK_P` | `IO_L13P_T2_MRCC_15` | **K18** | 差分端接 100 Ω（近脚跨 P/N）+ 偏置约 VCCO/2 | —（交流耦合 100 nF×2） | LMK04832 CLKout7（LVDS 100 MHz） | UG471 交流耦合收 LVDS_25；DIFF_TERM=FALSE |
| `home_i` | `IO_L1N_T0_AD0N_15` | **G13** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `los_a_i` | `IO_L20P_T3_A20_15` | **M13** | 4.7 kΩ 上拉 → 3V3_DIG | — | SFP 笼A（LOS） | 高=不在位/断座（ABS）；LOS 仅旁证 |
| `los_b_i` | `IO_L24N_T3_RS0_15` | **M16** | 4.7 kΩ 上拉 → 3V3_DIG | — | SFP 笼B（LOS） | 高=不在位/断座（ABS）；LOS 仅旁证 |
| `mod_abs_a_i` | `IO_L20N_T3_A19_15` | **L13** | 4.7 kΩ 上拉 → 3V3_DIG | — | SFP 笼A（MOD_ABS） | 高=不在位/断座（ABS）；LOS 仅旁证 |
| `mod_abs_b_i` | `IO_L23P_T3_FOE_B_15` | **L16** | 4.7 kΩ 上拉 → 3V3_DIG | — | SFP 笼B（MOD_ABS） | 高=不在位/断座（ABS）；LOS 仅旁证 |
| `NC_G17` | `IO_L4P_T0_15` | **G17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L4P_T0_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_G18` | `IO_L4N_T0_15` | **G18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L4N_T0_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_H17` | `IO_L6P_T0_15` | **H17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L6P_T0_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_H18` | `IO_L6N_T0_VREF_15` | **H18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L6N_T0_VREF_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_J16` | `IO_0_15` | **J16** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_0_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_J17` | `IO_L21N_T3_DQS_A18_15` | **J17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L21N_T3_DQS_A18_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_K16` | `IO_L23N_T3_FWE_B_15` | **K16** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L23N_T3_FWE_B_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_K17` | `IO_L21P_T3_DQS_15` | **K17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L21P_T3_DQS_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_L18` | `IO_L16N_T2_A27_15` | **L18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L16N_T2_A27_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_M17` | `IO_25_15` | **M17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_25_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_M18` | `IO_L16P_T2_A28_15` | **M18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L16P_T2_A28_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_N18` | `IO_L17P_T2_A26_15` | **N18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L17P_T2_A26_15；VCCO 仍须供电；禁止当业务脚误锁 |
| `point_phase_o[2]` | `IO_L2N_T0_AD8N_15` | **G16** | — | 22～100 Ω【布局期·可选】 | 运动口附近测试点（不进 DB44） | 只到 TP；丝印 STAT/PHASE |
| `SRAM_A[12]` | `IO_L18N_T2_A23_15` | **M20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[13]` | `IO_L18P_T2_A24_15` | **N20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[19]` | `IO_L12N_T1_MRCC_15` | **H19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[4]` | `IO_L8N_T1_AD10N_15` | **G20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[5]` | `IO_L8P_T1_AD10P_15` | **H20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[6]` | `IO_L11P_T1_SRCC_15` | **J20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[7]` | `IO_L14N_T2_SRCC_15` | **L20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[8]` | `IO_L14P_T2_SRCC_15` | **L19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[9]` | `IO_L17N_T2_A25_15` | **N19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_CE0_N` | `IO_L15N_T2_DQS_ADV_B_15` | **M22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_CE1_N` | `IO_L12P_T1_MRCC_15` | **J19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| SRAM_CE2_N | IO_L16N_T2_A27_15 | **L18** | 未用驱高（不选中） | — | 预留第3片 SRAM CE# | 禁止并到南/北片 CE |
| SRAM_CE3_N | IO_L16P_T2_A28_15 | **M18** | 未用驱高（不选中） | — | 预留第4片 SRAM CE# | 禁止并到南/北片 CE |
| `SRAM_D[14]` | `IO_L11N_T1_SRCC_15` | **J21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[15]` | `IO_L9P_T1_DQS_AD3P_15` | **K21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[5]` | `IO_L7N_T1_AD2N_15` | **H22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[6]` | `IO_L7P_T1_AD2P_15` | **J22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[7]` | `IO_L9N_T1_DQS_AD3N_15` | **K22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_LB_N` | `IO_L10N_T1_AD11N_15` | **L21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_OE_N` | `IO_L10P_T1_AD11P_15` | **M21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_WE_N` | `IO_L15P_T2_DQS_15` | **N22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |

〔MDR 现行注：本表 SRAM 族/`bm*` DB44 运动族/`point_phase_o[2]`＝MOT 变体消费面（MDR SRAM DNP 贴互斥·运动面改 GH 并口 2×MDR68〔ICD-GHMDR v0.7〕·随 09 册轮对表）；`FPGA_REF_CLK`/`mod_abs_*`/`los_*`＝as-built 消费面·球号随 06-T9 retarget。〕

### 2.16 Bank16（MOT 西缘 + SRAM 西缘）

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `bmidx_o[1]` | `IO_L9P_T1_DQS_16` | **A15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[2]` | `IO_L7P_T1_16` | **B15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[3]` | `IO_L3N_T0_DQS_16` | **C15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[4]` | `IO_L6N_T0_VREF_16` | **D15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmidx_o[5]` | `IO_0_16` | **F15** | — | —（座侧上行串阻布局期定） | FPGA→SN74LVC8T245PWR→PRTR5V0U4D-N→DB44→运动卡 | 3.3 V→5 V 上行 |
| `bmsel_i[0]` | `IO_L10N_T1_16` | **A14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `bmsel_i[1]` | `IO_L3P_T0_DQS_16` | **C14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `bmsel_i[2]` | `IO_L6P_T0_16` | **D14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `bmsel_i[3]` | `IO_L4N_T0_16` | **E14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `bmsel_i[4]` | `IO_L1N_T0_16` | **F14** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `bmsel_le_i` | `IO_L1P_T0_16` | **F13** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `NC_B17` | `IO_L11P_T1_SRCC_16` | **B17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L11P_T1_SRCC_16；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_C17` | `IO_L12N_T1_MRCC_16` | **C17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L12N_T1_MRCC_16；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_C18` | `IO_L13P_T2_MRCC_16` | **C18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L13P_T2_MRCC_16；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_D17` | `IO_L12P_T1_MRCC_16` | **D17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L12P_T1_MRCC_16；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_E17` | `IO_L2N_T0_16` | **E17** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L2N_T0_16；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_E18` | `IO_L15N_T2_DQS_16` | **E18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L15N_T2_DQS_16；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_F18` | `IO_L15P_T2_DQS_16` | **F18** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L15P_T2_DQS_16；VCCO 仍须供电；禁止当业务脚误锁 |
| `point_phase_o[0]` | `IO_L5P_T0_16` | **E16** | — | 22～100 Ω【布局期·可选】 | 运动口附近测试点（不进 DB44） | 只到 TP；丝印 STAT/PHASE |
| `point_phase_o[1]` | `IO_L2P_T0_16` | **F16** | — | 22～100 Ω【布局期·可选】 | 运动口附近测试点（不进 DB44） | 只到 TP；丝印 STAT/PHASE |
| `SRAM_A[0]` | `IO_L16P_T2_16` | **B20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[10]` | `IO_L17P_T2_16` | **A18** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[11]` | `IO_L11N_T1_SRCC_16` | **B18** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[14]` | `IO_L17N_T2_16` | **A19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[15]` | `IO_L13N_T2_MRCC_16` | **C19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[16]` | `IO_L14N_T2_SRCC_16` | **D19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[17]` | `IO_L14P_T2_SRCC_16` | **E19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[18]` | `IO_L18P_T2_16` | **F19** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| SRAM_A[20] | IO_L15P_T2_DQS_16 | **F18** | —（未用驱 0） | — | IS61 BGA H6（204816=A20；两片并联） | 扩容预留；一期驱 0 |
| SRAM_A[21] | IO_L15N_T2_DQS_16 | **E18** | —（未用驱 0） | — | IS61 BGA E3（预留；两片并联） | 扩容预留；一期驱 0 |
| `SRAM_A[1]` | `IO_L19N_T3_VREF_16` | **C20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[2]` | `IO_L19P_T3_16` | **D20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_A[3]` | `IO_L18N_T2_16` | **F20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[0]` | `IO_L20N_T3_16` | **B22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[10]` | `IO_L23N_T3_16` | **D21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[11]` | `IO_L23P_T3_16` | **E21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[12]` | `IO_25_16` | **F21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[13]` | `IO_L24P_T3_16` | **G21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[1]` | `IO_L20P_T3_16` | **C22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[2]` | `IO_L22N_T3_16` | **D22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[3]` | `IO_L22P_T3_16` | **E22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[4]` | `IO_L24N_T3_16` | **G22** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[8]` | `IO_L21N_T3_DQS_16` | **A21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_D[9]` | `IO_L21P_T3_DQS_16` | **B21** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `SRAM_UB_N` | `IO_L16N_T2_16` | **A20** | —（选项 C 时 CE1_N 另 上拉为高） | — | IS61WV25616EDBLL-10BLI×2（地址/数据并联） | 异步 SRAM；不按差分级等长 |
| `stat_o[0]` | `IO_L9N_T1_DQS_16` | **A16** | — | 22～100 Ω【布局期·可选】 | 运动口附近测试点（不进 DB44） | 只到 TP；丝印 STAT/PHASE |
| `stat_o[1]` | `IO_L7N_T1_16` | **B16** | — | 22～100 Ω【布局期·可选】 | 运动口附近测试点（不进 DB44） | 只到 TP；丝印 STAT/PHASE |
| `stat_o[2]` | `IO_L5N_T0_16` | **D16** | — | 22～100 Ω【布局期·可选】 | 运动口附近测试点（不进 DB44） | 只到 TP；丝印 STAT/PHASE |
| `sync_bnc_i` | `IO_L4P_T0_16` | **E13** | —（BNC 空闲由驱动侧/限幅定） | 22～100 Ω【布局期】 | 板载 SYNC-BNC KH-BNC75-3511（经 PESD3V3X2UT） | 3.3 V 域进 FPGA |
| `sync_db44_i` | `IO_L8P_T1_16` | **C13** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |
| `trig_bnc_i` | `IO_L8N_T1_16` | **B13** | —（BNC 空闲由驱动侧/限幅定） | 22～100 Ω【布局期】 | 板载 TRIG-BNC KH-BNC75-3511（经 PESD3V3X2UT） | 3.3 V 域进 FPGA |
| `trig_db44_i` | `IO_L10P_T1_16` | **A13** | —（5 V 域座侧另有 10 kΩ；见 HW-09 §3） | —（座侧 TVS 后串阻布局期定） | 运动卡 DB44→PRTR5V0U4D-N→SN74LVC8T245PWR→FPGA | 5 V→3.3 V 下行 |

〔MDR 现行注：本表 SRAM 族/`bm*`/`sync_db44`/`trig_db44` DB44 运动族/`stat_o`/`point_phase_o` TP 族＝MOT 变体消费面（MDR 运动面改 GH 并口 2×MDR68〔ICD-GHMDR v0.7〕·随 09 册轮对表）；`sync_bnc_i`/`trig_bnc_i` 板载 BNC＝**挂 W3**（板载 BNC 面随 09 册轮对表裁决·本仓 01 册 §3.5 注③同口径）；`SRAM_A[20]`/`SRAM_A[21]` 两行系 0.42.5 后扩容预留注记（原文如实承接）。〕

### 2.34 Bank34（DDS-Y + DSA-Y + 双轴共用复位/更新）

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `DDS_Y_CS` | `IO_25_34` | **U7** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D0` | `IO_L14P_T2_SRCC_34` | **T5** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D1` | `IO_L11N_T1_SRCC_34` | **AA4** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D10` | `IO_0_34` | **T3** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D11` | `IO_L3P_T0_DQS_34` | **R3** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D12` | `IO_L8N_T1_34` | **AB2** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D13` | `IO_L4N_T0_34` | **Y2** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D14` | `IO_L4P_T0_34` | **W2** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D15` | `IO_L2N_T0_34` | **V2** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D2` | `IO_L11P_T1_SRCC_34` | **Y4** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D3` | `IO_L12N_T1_MRCC_34` | **W4** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D4` | `IO_L8P_T1_34` | **AB3** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D5` | `IO_L9N_T1_DQS_34` | **AA3** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D6` | `IO_L9P_T1_DQS_34` | **Y3** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D7` | `IO_L6N_T0_VREF_34` | **V3** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D8` | `IO_L6P_T0_34` | **U3** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_D9` | `IO_L13N_T2_MRCC_34` | **T4** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_DRCTRL` | `IO_L16P_T2_34` | **U6** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_DRHOLD` | `IO_L15P_T2_DQS_34` | **W6** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_DROVER` | `IO_L17N_T2_34` | **T6** | — | 约 22 Ω【意图】 | AD9910-Y | 芯片→FPGA |
| `DDS_Y_F0` | `IO_L16N_T2_34` | **V5** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_F1` | `IO_L14N_T2_SRCC_34` | **U5** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_IO_RESET` | `IO_L19P_T3_34` | **V7** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_OSK` | `IO_L17P_T2_34` | **R6** | 10 kΩ 下拉 → GND【意图·HW06-T1】 | 约 22 Ω【意图·HW06-T1】 | AD9910-Y（Manual OSK，幅度键控） | 默认低=关断射频幅度 |
| `DDS_Y_PDCLK` | `IO_L13P_T2_MRCC_34` | **R4** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_PROFILE0` | `IO_L10N_T1_34` | **AB5** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_PROFILE1` | `IO_L10P_T1_34` | **AA5** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_PROFILE2` | `IO_L15N_T2_DQS_34` | **W5** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_SCLK` | `IO_L20N_T3_34` | **AB6** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_SDIO` | `IO_L18P_T2_34` | **Y6** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DDS_Y_SDO` | `IO_L18N_T2_34` | **AA6** | — | 约 22 Ω【意图】 | AD9910-Y | 芯片→FPGA |
| `DDS_Y_SYNC_SMP_ERR` | `IO_L3N_T0_DQS_34` | **R2** | — | 约 22 Ω【意图】 | AD9910-Y | 芯片→FPGA |
| `DDS_Y_TXENABLE` | `IO_L12P_T1_MRCC_34` | **V4** | — | 约 22 Ω【意图】 | AD9910-Y | FPGA→芯片（并行/SPI/控制） |
| `DSA_Y_C025` | `IO_L19N_T3_VREF_34` | **W7** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-Y（C025） | 高阻时偏置最大衰减码 |
| `DSA_Y_C05` | `IO_L23N_T3_34` | **Y7** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-Y（C05） | 高阻时偏置最大衰减码 |
| `DSA_Y_C1` | `IO_L20P_T3_34` | **AB7** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-Y（C1） | 高阻时偏置最大衰减码 |
| `DSA_Y_C16` | `IO_L22N_T3_34` | **AB8** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-Y（C16） | 高阻时偏置最大衰减码 |
| `DSA_Y_C2` | `IO_L21N_T3_DQS_34` | **V8** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-Y（C2） | 高阻时偏置最大衰减码 |
| `DSA_Y_C4` | `IO_L23P_T3_34` | **Y8** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-Y（C4） | 高阻时偏置最大衰减码 |
| `DSA_Y_C8` | `IO_L22P_T3_34` | **AA8** | 10 kΩ 上拉 → 3V3_DIG | — | HMC1119LP4ME-Y（C8） | 高阻时偏置最大衰减码 |
| `DSA_Y_LE` | `IO_L21P_T3_DQS_34` | **V9** | 10 kΩ 下拉 → GND | — | HMC1119LP4ME-Y（LE，锁存使能） | 平时低；高阻窗不产生误锁存边沿 |
| `IO_UPDATE` | `IO_L24N_T3_34` | **Y9** | — | 约 22 Ω【意图】 | AD9910-X 与 AD9910-Y（IO_UPDATE 两片并联同源） | 双轴共网；长度差意图 ≤±2 mm |
| `MASTER_RESET_DDS` | `IO_L24P_T3_34` | **W9** | — | 约 22 Ω【意图】 | AD9910-X 与 AD9910-Y（MASTER_RESET 两片并联同源） | 双轴共网；长度差意图 ≤±2 mm |
| `NC_AA1` | `IO_L7P_T1_34` | **AA1** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L7P_T1_34；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_AB1` | `IO_L7N_T1_34` | **AB1** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L7N_T1_34；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_T1` | `IO_L1P_T0_34` | **T1** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L1P_T0_34；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_U1` | `IO_L1N_T0_34` | **U1** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L1N_T0_34；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_W1` | `IO_L5P_T0_34` | **W1** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L5P_T0_34；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_Y1` | `IO_L5N_T0_34` | **Y1** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L5N_T0_34；VCCO 仍须供电；禁止当业务脚误锁 |
| `RAM_Y_SWP_OVER` | `IO_L2P_T0_34` | **U2** | — | 约 22 Ω【意图】 | AD9910-Y | 芯片→FPGA |

〔MDR 现行注：本表 DDS 并口族＝MOT 变体消费面（MDR DDS 面随 DDS 册轮对表）；DSA-Y 族/双轴共用 `IO_UPDATE`/`MASTER_RESET_DDS`＝as-built 消费面（DSA 位权 0.30 序）；NC 族＝封装注记。〕

### 2.35 Bank35（邮箱 / 故障 / 驻波 / DFlash / 调试）

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `BUSY_MCU` | `IO_L3N_T0_DQS_AD5N_35` | **D1** | — | 约 22 Ω【意图】 | GD32F303RCT6 PB11 | FPGA→MCU |
| `DDS_1V8_OK` | `IO_L8P_T1_AD14P_35` | **H2** | 开漏线与上拉 2.2～4.7 kΩ → 3V3_DIG；进脚前 10～100 kΩ 弱下拉 | 约 2.2～4.7 kΩ（上拉后串阻） | 三路 TPS7A5201 PG 开漏线与（1V8_CLK/DDS_X/DDS_Y） | 高=三路 1.8 V 电源好 |
| `df_cs_n_o` | `IO_L14N_T2_SRCC_35` | **K3** | — | 约 22 Ω | DFlash GD25Q64ESIGR | 数据闪存 SPI |
| `df_io2_o` | `IO_L19N_T3_VREF_35` | **N3** | 约 10 kΩ 上拉 → 3V3_DIG（可选） | 约 22 Ω | DFlash GD25Q64ESIGR（WP#/HOLD#） | FPGA 输出钉高 |
| `df_io3_o` | `IO_0_35` | **F4** | 约 10 kΩ 上拉 → 3V3_DIG（可选） | 约 22 Ω | DFlash GD25Q64ESIGR（WP#/HOLD#） | FPGA 输出钉高 |
| `df_miso_i` | `IO_L16P_T2_35` | **M3** | — | 约 22 Ω | DFlash GD25Q64ESIGR DO | 闪存出 / FPGA 入 |
| `df_mosi_o` | `IO_L14P_T2_SRCC_35` | **L3** | — | 约 22 Ω | DFlash GD25Q64ESIGR | 数据闪存 SPI |
| `DF_REQ` | `IO_L3P_T0_DQS_AD5P_35` | **E1** | 10 kΩ 下拉 → GND【默认低】 | 约 22 Ω【意图】 | GD32F303RCT6 PB10 | MCU→FPGA；空闲默认低 |
| `df_sck_o` | `IO_L11P_T1_SRCC_35` | **H3** | — | 约 22 Ω | DFlash GD25Q64ESIGR | 数据闪存 SPI |
| `FPGA_FORCE_BOOT` | `IO_L5N_T0_AD13N_35` | **F1** | 10 kΩ 下拉 → GND【默认低】 | 约 22 Ω【意图】 | GD32F303RCT6 PB1 | MCU→FPGA；空闲默认低 |
| `FPGA_MMCM_OK` | `IO_L12N_T1_MRCC_35` | **G4** | — | — | 板内测点/指示（无外部芯片义务） | MMCM 锁定旁证 |
| `FPGA_NRST` | `IO_L1N_T0_AD4N_35` | **A1** | 10 kΩ 下拉 → GND | — | GD32F303RCT6 PA8 | 低有效；脉宽 ≥500 ns；禁兼 USB 上拉 |
| `FUSE_24V_OK_X` | `IO_L4P_T0_35` | **E2** | 10～100 kΩ 弱下拉 → GND | 约 22 Ω【意图】 | SGM8742YMS8G/TR（熔断后有电，通道A） | 推挽直进；未就绪偏低 |
| `FUSE_24V_OK_Y` | `IO_L8N_T1_AD14N_35` | **G2** | 10～100 kΩ 弱下拉 → GND | 约 22 Ω【意图】 | SGM8742YMS8G/TR（熔断后有电，通道B） | 推挽直进；未就绪偏低 |
| `fwd_ok_x_i` | `IO_L6N_T0_VREF_35` | **E3** | —（比较器推挽；可弱下拉【意图】） | 约 22 Ω【意图】 | SGM8742YMS8G/TR（X 轴驻波比较器，前向武装 fwd_ok） | 板上不锁存；硬锁存在 FPGA-FLT |
| `fwd_ok_y_i` | `IO_L11N_T1_SRCC_35` | **G3** | —（比较器推挽；可弱下拉【意图】） | 约 22 Ω【意图】 | SGM8742YMS8G/TR（Y 轴驻波比较器，前向武装 fwd_ok） | 板上不锁存；硬锁存在 FPGA-FLT |
| `LMK_PLL_OK` | `IO_L9N_T1_DQS_AD7N_35` | **J2** | — | 22～33 Ω | LMK04832 Status_LD2（脚 48） | 推挽锁定指示；禁止接到 W18 |
| `MAINT_ACTIVE` | `IO_L20N_T3_35` | **P1** | — | — | 一期不贴 MCU（仅 FPGA 侧/TP） | 维护活动指示；不参与联锁 |
| `MBX_RSVD_1` | `IO_L20P_T3_35` | **R1** | 10 kΩ 下拉 → GND【意图·防浮空】 | — | GD32F303RCT6 对应预留脚（双侧默认输入） | 未赋义前禁止当普通 IO |
| `MBX_RSVD_2` | `IO_L2N_T0_AD12N_35` | **B2** | 10 kΩ 下拉 → GND【意图·防浮空】 | — | GD32F303RCT6 对应预留脚（双侧默认输入） | 未赋义前禁止当普通 IO |
| `MBX_RSVD_3` | `IO_L2P_T0_AD12P_35` | **C2** | 10 kΩ 下拉 → GND【意图·防浮空】 | — | GD32F303RCT6 对应预留脚（双侧默认输入） | 未赋义前禁止当普通 IO |
| `MBX_RSVD_4` | `IO_L4N_T0_35` | **D2** | 10 kΩ 下拉 → GND【意图·防浮空】 | — | GD32F303RCT6 对应预留脚（双侧默认输入） | 未赋义前禁止当普通 IO |
| `NC_H5` | `IO_L10N_T1_AD15N_35` | **H5** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L10N_T1_AD15N_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_J4` | `IO_L13N_T2_MRCC_35` | **J4** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L13N_T2_MRCC_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_J5` | `IO_L10P_T1_AD15P_35` | **J5** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L10P_T1_AD15P_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_J6` | `IO_L17N_T2_35` | **J6** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L17N_T2_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_K4` | `IO_L13P_T2_MRCC_35` | **K4** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L13P_T2_MRCC_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_K6` | `IO_L17P_T2_35` | **K6** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L17P_T2_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_L4` | `IO_L18N_T2_35` | **L4** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L18N_T2_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_L5` | `IO_L18P_T2_35` | **L5** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L18P_T2_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_L6` | `IO_25_35` | **L6** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_25_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_M5` | `IO_L23N_T3_35` | **M5** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L23N_T3_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_M6` | `IO_L23P_T3_35` | **M6** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L23P_T3_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_N4` | `IO_L19P_T3_35` | **N4** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L19P_T3_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_N5` | `IO_L24N_T3_35` | **N5** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L24N_T3_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_P4` | `IO_L21N_T3_DQS_35` | **P4** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L21N_T3_DQS_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_P5` | `IO_L21P_T3_DQS_35` | **P5** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L21P_T3_DQS_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `NC_P6` | `IO_L24P_T3_35` | **P6** | NC 悬空 | — | 未用（APP 不占用） | 封装名 IO_L24P_T3_35；VCCO 仍须供电；禁止当业务脚误锁 |
| `ot_pa_i` | `IO_L16N_T2_35` | **M2** | 100 kΩ 下拉 → GND | — | CJ74LVC2G32BAN（功放过温或门出）← SGM8742×2 | 高=过温；未装比较器时保持低 |
| `ot_split_i` | `IO_L22N_T3_35` | **N2** | 100 kΩ 下拉 → GND | — | CJ74LVC2G32BAN（功分过温或门出）← SGM8742×2 | 高=过温；未装比较器时保持低 |
| `RF_ENABLE` | `IO_L9P_T1_DQS_AD7P_35` | **K2** | 10 kΩ 下拉 → GND【安全默认低】 | 约 22 Ω【意图】 | 板级射频允许网（若采用；见 FPGA-FLT） | FPGA 出；故障/维护态强制低 |
| `RST_DONE` | `IO_L1P_T0_AD4P_35` | **B1** | — | 约 22 Ω【意图】 | GD32F303RCT6 PB0 | FPGA→MCU |
| `SPI_CS_N` | `IO_L15P_T2_DQS_35` | **M1** | 10 kΩ 上拉 → 3V3_DIG【空闲高】 | 约 22 Ω【意图】 | GD32F303RCT6（SPI2 NSS） | 空闲高 |
| `SPI_MISO` | `IO_L15N_T2_DQS_35` | **L1** | — | 约 22 Ω【意图】 | GD32F303RCT6 SPI2 | 一期 7.5 MHz（上限 8 MHz） |
| `SPI_MOSI` | `IO_L7P_T1_AD6P_35` | **K1** | — | 约 22 Ω【意图】 | GD32F303RCT6 SPI2 | 一期 7.5 MHz（上限 8 MHz） |
| `SPI_PATH_SEL` | `IO_L5P_T0_AD13P_35` | **G1** | 10 kΩ 下拉 → GND【默认低】 | 约 22 Ω【意图】 | GD32F303RCT6 PA15 | MCU→FPGA；空闲默认低 |
| `SPI_SCLK` | `IO_L7N_T1_AD6N_35` | **J1** | — | 约 22 Ω【意图】 | GD32F303RCT6 SPI2 | 一期 7.5 MHz（上限 8 MHz） |
| `V18_NC` | `IO_L12P_T1_MRCC_35` | **H4** | — | — | 未用（NC） | 禁止当业务 GPIO；保持悬空或按未用脚策略 |
| `vswr_lat_x_i` | `IO_L22P_T3_35` | **P2** | —（比较器推挽；可弱下拉【意图】） | 约 22 Ω【意图】 | SGM8742YMS8G/TR（X 轴驻波比较器，驻波跳闸瞬时） | 板上不锁存；硬锁存在 FPGA-FLT |
| `vswr_lat_y_i` | `IO_L6P_T0_35` | **F3** | —（比较器推挽；可弱下拉【意图】） | 约 22 Ω【意图】 | SGM8742YMS8G/TR（Y 轴驻波比较器，驻波跳闸瞬时） | 板上不锁存；硬锁存在 FPGA-FLT |

〔MDR 现行注：本表邮箱四线/硬线簇/DFlash/驻波比较器/过温/`DDS_1V8_OK`＝as-built 消费面（ICD-MBX 本仓 v0.15·FPGA-FLT 本仓 05 册·FUSE 交权口径＝MCU 不直采板级硬线·分轴活态读 MBX `0x007F FUSE_SENSE`〔02 册随注〕）；`RF_ENABLE`/`MAINT_ACTIVE`＝随 FPGA-FLT 冻结版消费；球号列随 06-T9 retarget。〕

### 2.216 Bank216（GTP / MGT）〔MOT PCBA 变体消费面〕

> **MDR 现行注 2026-12-12**：本章表＝MOT 变体消费面——本仓 MDR PCBA 变体**不消费 GTP**（NA 票 HW-DD-03 裁定①·06 册 §9.3 Bank216 整组裁·xdc 禁对 GTP 球写有效 `PACKAGE_PIN`）；`MGTAVCC`/`MGTAVTT` 保留轨 as-built 保留（02 册 §13.14b）；`mod_abs_a/b`/`los_a/b` HR 旁证脚＝as-built 保留（J3 笼 747370009 12-11 版 BOM 实装）。as-written 原文逐字承接不改。

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `MGT_REFCLK_N` | `MGTREFCLK0N_216` | **E6** | 片内偏置/端接（约 50 Ω/腿→4/5 MGTAVCC）；禁止板外 VCCO/2 | 交流耦合 10 nF（每腿；外加跨接 100 Ω 默认不贴） | LMK04832 CLKout9（LVDS 125 MHz） | UG482；进 MGTREFCLK0；与 HR FPGA_REF_CLK 接法不同 |
| `MGT_REFCLK_P` | `MGTREFCLK0P_216` | **F6** | 片内偏置/端接（约 50 Ω/腿→4/5 MGTAVCC）；禁止板外 VCCO/2 | 交流耦合 10 nF（每腿；外加跨接 100 Ω 默认不贴） | LMK04832 CLKout9（LVDS 125 MHz） | UG482；进 MGTREFCLK0；与 HR FPGA_REF_CLK 接法不同 |
| `MGTREFCLK1N` | `MGTREFCLK1N_216` | **E10** | NC 悬空 | — | 未用 | 禁止当 GPIO〔11-24 改：U4 DSC1103 备用钟入册·主本 §10.7〕 |
| `MGTREFCLK1P` | `MGTREFCLK1P_216` | **F10** | NC 悬空 | — | 未用 | 禁止当 GPIO〔11-24 改：U4 DSC1103 备用钟入册·主本 §10.7〕 |
| `MGTRREF_216` | `MGTRREF_216` | **F8** | 100 Ω ±1% → **MGTAVTT** | — | 参考电阻 R_MGTRREF_216（UG482 §5） | 紧贴 F8；启用 GTP 时禁接 GND |
| `MOT_GTP_RX_B_N` | `MGTPRXN1_216` | **C11** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道B（一期可只布线+焊盘） RX | GTP 差分；禁止当 GPIO |
| `MOT_GTP_RX_B_P` | `MGTPRXP1_216` | **D11** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道B（一期可只布线+焊盘） RX | GTP 差分；禁止当 GPIO |
| `MOT_GTP_RX_N` | `MGTPRXN0_216` | **A8** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道A（贴满） RX | GTP 差分；禁止当 GPIO |
| `MOT_GTP_RX_P` | `MGTPRXP0_216` | **B8** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道A（贴满） RX | GTP 差分；禁止当 GPIO |
| `MOT_GTP_TX_B_N` | `MGTPTXN1_216` | **C5** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道B（一期可只布线+焊盘） TX | GTP 差分；禁止当 GPIO |
| `MOT_GTP_TX_B_P` | `MGTPTXP1_216` | **D5** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道B（一期可只布线+焊盘） TX | GTP 差分；禁止当 GPIO |
| `MOT_GTP_TX_N` | `MGTPTXN0_216` | **A4** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道A（贴满） TX | GTP 差分；禁止当 GPIO |
| `MOT_GTP_TX_P` | `MGTPTXP0_216` | **B4** | — | —（差分 100 Ω 系统；座侧 TPD4E02B04） | SFP 光模块/笼 通道A（贴满） TX | GTP 差分；禁止当 GPIO |
| `NC_A10` | `MGTPRXN2_216` | **A10** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPRXN2_216；禁止当 GPIO；电源仍随 Quad |
| `NC_A6` | `MGTPTXN2_216` | **A6** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPTXN2_216；禁止当 GPIO；电源仍随 Quad |
| `NC_B10` | `MGTPRXP2_216` | **B10** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPRXP2_216；禁止当 GPIO；电源仍随 Quad |
| `NC_B6` | `MGTPTXP2_216` | **B6** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPTXP2_216；禁止当 GPIO；电源仍随 Quad |
| `NC_C7` | `MGTPTXN3_216` | **C7** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPTXN3_216；禁止当 GPIO；电源仍随 Quad |
| `NC_C9` | `MGTPRXN3_216` | **C9** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPRXN3_216；禁止当 GPIO；电源仍随 Quad |
| `NC_D7` | `MGTPTXP3_216` | **D7** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPTXP3_216；禁止当 GPIO；电源仍随 Quad |
| `NC_D9` | `MGTPRXP3_216` | **D9** | NC 悬空（差分对） | — | 未用 GTP | 封装名 MGTPRXP3_216；禁止当 GPIO；电源仍随 Quad |

### 2.NC 封装 NC 球（无 Bank · 禁止布线）

| 网络名 | FPGA信号名 | 球脚号 | 上下拉电阻 | 串接电阻 | 对端器件 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| `NC_AA10` | `NC` | **AA10** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AA11` | `NC` | **AA11** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AA13` | `NC` | **AA13** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AA14` | `NC` | **AA14** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AA15` | `NC` | **AA15** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AA16` | `NC` | **AA16** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AA9` | `NC` | **AA9** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AB10` | `NC` | **AB10** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AB11` | `NC` | **AB11** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AB12` | `NC` | **AB12** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AB13` | `NC` | **AB13** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AB15` | `NC` | **AB15** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AB16` | `NC` | **AB16** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_AB17` | `NC` | **AB17** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_T14` | `NC` | **T14** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_T15` | `NC` | **T15** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_T16` | `NC` | **T16** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_U15` | `NC` | **U15** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_U16` | `NC` | **U16** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_V10` | `NC` | **V10** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_V13` | `NC` | **V13** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_V14` | `NC` | **V14** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_V15` | `NC` | **V15** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_W10` | `NC` | **W10** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_W11` | `NC` | **W11** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_W12` | `NC` | **W12** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_W14` | `NC` | **W14** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_W15` | `NC` | **W15** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_W16` | `NC` | **W16** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_Y11` | `NC` | **Y11** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_Y12` | `NC` | **Y12** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_Y13` | `NC` | **Y13** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_Y14` | `NC` | **Y14** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_Y16` | `NC` | **Y16** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |
| `NC_Y17` | `NC` | **Y17** | NC 悬空（不布线、不焊阻） | — | 封装无连接球 | UG475 No-Connect；禁止连电源/地/信号 |

〔MDR 现行注：本表＝A50T 封装 NC 球注记 as-written 承接；A35T 封装 NC 球集不同（球脚重排 114 网变脚集·差分册 §2.3）——本仓消费一律以 06 册 §9.2A as-built 球账＋06-T9 重生 XDC 为准，本表不作 A35T 消费依据。〕

---

## 3. 按信号族摘要（便于 BOM 归类）

| 信号族 | 上下拉 | 串阻 | 对端 |
| --- | --- | --- | --- |
| JTAG（TCK/TMS/TDI） | 各 4.7 kΩ → 3V3_DIG | 各 22 Ω | CJT-A1251WV-S-6P + PESD3V3X2UT×2 |
| JTAG_TDO | 无上拉 | 22 Ω | 同上 |
| 模式脚 M[2:0] / CFGBVS | ≤1 kΩ 偏置；CFGBVS 接高 | — | 配置簇 |
| PROGRAM_B / INIT_B / DONE | 各 4.7 kΩ → 3V3_DIG | — | 配置簇 |
| PUDC_B | 0 Ω → GND | — | — |
| PFlash / DFlash SPI | WP#/HOLD# 可选 10 kΩ 上拉 | 数据/钟约 22 Ω | GD25Q64ESIGR×2 |
| DSA LE | 10 kΩ → GND | — | HMC1119LP4ME×2 |
| DSA 码脚 C16…C025 | 各 10 kΩ → 3V3_DIG | — | HMC1119LP4ME×2 |
| Manual OSK | 10 kΩ → GND【意图】 | 约 22 Ω【意图】 | AD9910×2 |
| DDS 并行/SPI/控制 | 一般无强制上下拉 | 约 22 Ω【意图】 | AD9910×2 |
| FPGA 参考钟（HR） | 近脚差分 100 Ω + VCCO/2 偏置 | 交流耦合 100 nF×2 | LMK04832 CLKout7 |
| MGT 参考钟 | 片内偏置/端接；禁板外 VCCO/2 | 交流耦合 **10 nF×2** | LMK04832 CLKout9 |
| MGTRREF_216 | 100 Ω ±1% → **MGTAVTT** | — | 参考电阻（UG482；整列不用才→GND） |
| SFP ABS/LOS | 各 4.7 kΩ → 3V3_DIG | — | SFP 笼 |
| MOT DB44 进出 | 座侧 5 V 域 10 kΩ（见 HW-09） | 座侧串阻布局期 | SN74LVC8T245PWR×4 |
| `FPGA_NRST` | 10 kΩ → GND | — | GD32 PA8 |
| MCU→FPGA 默认低硬线 | 10 kΩ → GND | 约 22 Ω【意图】 | GD32 |
| `SPI_CS_N` | 10 kΩ → 3V3_DIG | 约 22 Ω【意图】 | GD32 SPI2 |
| `DDS_1V8_OK` | 开漏上拉 2.2～4.7 kΩ + 弱下拉 | 同左串阻段 | 三路 1.8 V LDO PG |
| `FUSE_24V_OK_*` | 弱下拉 10～100 kΩ | 约 22 Ω【意图】 | SGM8742（熔断后） |
| `LMK_PLL_OK` | — | 22～33 Ω | LMK04832 LD2 |
| 过温 `ot_*` | 100 kΩ → GND | — | CJ74LVC2G32BAN |
| 驻波比较器出 | 可选弱下拉 | 约 22 Ω【意图】 | SGM8742（驻波） |
| SRAM | 一般无；选项 C 时 CE1 上拉 | — | IS61WV25616×2 |

〔MDR 现行注：Manual OSK/DDS 并行/DB44 进出/MGT 参考钟/MGTRREF/SRAM 族＝MOT 变体消费面；其余族＝as-built 消费面。〕

---

## 4. 修订

| 版本 | 说明 |
| --- | --- |
| **v0.1** | 2026-12-12：**MDR 线改型平移版首发**（票 HW-DD-01 轮 5·随 03 主本同批·自旧仓 **0.1.5** @d06fd7c 改型平移）——结构与结论面逐字承接（旧修订史 0.1.5→0.1 全量 append 于下）；平移头＋MDR retarget 总注（全册球脚号列＝A50T 口径作废→06 册 §9.2A/06-T9）＋Bank216 章 GTP 裁除随注〔NA 票 HW-DD-03 裁定①〕＋MOT/陈旧面消费分野随注（SRAM/DB44/DDS 并口/Manual OSK＝MOT 变体消费面·检波不涉本册）；xlsx/TSV/生成脚本＝旧仓锚工程原件不迁。 |
| **0.1.5** | 2026-10-20：`MGT_REFCLK` 对齐 HW-04 v0.3.28——隔直 **10 nF**、片内端接/偏置、禁板外 VCCO/2。 |
| **0.1.4** | 2026-10-20：球脚号前增加 **FPGA信号名**列（封装 Pin Name / site）。 |
| **0.1.3** | 2026-10-20：纳入封装 NC 球、未分配 HR、未用 GTP；明细与 Excel 按**网络名**排序。 |
| **0.1.2** | 2026-10-20：Markdown 表格无法可靠勾选——**去掉** md 勾选列；勾选改到同目录 xlsx（下拉 ☐/☑，分 Bank 表）。 |
| **0.1.1** | 2026-10-20：曾在 md 表末加 ☐（不可交互，已废）。 |
| **0.1** | 2026-10-20：首版。按 Bank 列出 ROT2 用户脚 + Bank0/JTAG/XADC/未用 MGTREFCLK1；阻值与对端自 HW-02/03/04/05/06/08/09/11 与 ICD-MBX 汇总。标【意图】/【布局期】/【HW06-T1】者开原理图可占位，投板前回填唯一阻值。 |

