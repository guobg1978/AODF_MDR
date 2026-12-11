# REV · FPGA-IMPL · FPGA-IMPL-01 第一刀（04 册）RTL 源码勘察与平移定性纪要

**版本**：v0.1（2026-12-11，FPGA-IMPL 执笔）。
**票面**：FPGA-IMPL-01（FPGA 开码）之**第一刀 04+00** 执行前置轮——领票回执预申报面之一「旧仓 RTL 源勘察」。
**勘察对象**：旧仓 `E:\Project\Laser\AODF\fpga\app\rtl\` @d06fd7c MBX 传输族五件（只读锚·零改动）。

## 1. 勘察方法与可读性

python -I 逐件读取（stdout 直出·中间数据零落盘）：五件全明文（Esafenet cipher=False）·零外部依赖（仅 `import fpga_mbx_pkg::*`）·顶层依赖封闭。字节数/行数/实例化清单机械扫描＋全文逐行审读。

## 2. 逐件审计结论（五件全非字节逐字·平移定性＝**改型平移**）

| 旧仓件 | 规模 | 与 04 册 DD v0.8 对照 | MDR 处置 |
| --- | --- | --- | --- |
| `fpga_mbx_pkg.sv` | 8714 B/151 行 | **MOT 旧地图残留大面积**：状态码族含 `ST_PLAY/ST_SWITCH/ST_ARM/ST_PAUSE/ST_GOLDEN_MAINT`（MDR 码表收缩后不存在）；`OWN_DFL`（DD §4.2 改名 `OWN_ARR`）；裁除地址族 `ADDR_LOAD_STATUS/SRC_IMAGE_CRC_HI·LO/PLAY_CTX_*五址/T_*八址(0x0070..0x0077)/MOT_IF_TYPE/MOT_GTP_*/LIVE_BMIDX/EXT_SRAM_SIZE_KIB/CUR_GROUP/WIN_LEVEL/HB_CNT/NOTIFY_*/SOFT_CTRL0/CTRL_CMD 5·6·9·10·11·12/REC_TY_*/MOT_STAT_*` 全在 DD §10 单形态纯化裁除清单；**地址冲突**＝`ADDR_FRAME_STATUS=0x00FE`（MDR ICD-MBX v0.14＝`0x000D`＋`ERR_FLAGS=0x000E`〔拍板㉛①③〕）；`DBG_CAPS_WORD=0x000F`（bit0 SRAM·MDR SRAM 裁＝bit0=0〔DD §7.4〕）；`P_MBX_VER=0x001F` 锚旧 ICD v1.26（MDR 锚 v0.14 现版）；**MDR 页 `0x0100..0x012F` 全族零存在**（SOFT_FTW/PROT_EN/ARR_CRC/ARR_VER/MDR_STAT/CNT_* 等无一在册） | **按 ICD-MBX v0.14 重写**（MDR 版 pkg） |
| `fpga_mbx_host_sync.sv` | 1143 B/42 行 | 2FF 结构与 DD §7.5 承旧面一致（df_req/spi 三线双触发器·复位值正确）；**缺 DD §5 明派主责「`RST_DONE` 缓冲」**（§6.3 `RST_DONE`＝缓冲 `rst_done_i`·真源 TOP）——旧件无 rst_done 口 | **改写**（＋RST_DONE 缓冲口） |
| `fpga_mbx_spi_steer.sv` | 4405 B/154 行 | 七态结构与 DD §7.1 全表一致（交接相位/毛刺禁令骨架承旧）；**三改名**＝`ST_TO_DFL/OWN_DFL/FROM_DFL→*_ARR`·`load_busy→arr_busy`·`dfl_spi_grant→arr_spi_grant`；**合法窗实质差异**＝旧 `df_legal＝MAINT∨ST_FLASH∨ST_GOLDEN_MAINT`（三态）vs MDR 冻结＝**{`MAINT(3)`,`DFLASH_BORROW(4)`} 两态·`INIT(5)` 期一律非法**（DD §4.2 NG-1·MDR 态集无 GOLDEN_MAINT 主 FSM 态）；`ST_OWN_MBX` 内 `df_req_s && load_busy` 拒绝分支系死分支（前分支已截获）——重写时按 DD 硬规则①②整理 | **改写**（ARR 三改名＋两态 NG-1 窗＋死分支清理） |
| `fpga_mbx_spi_slave.sv` | 9925 B/304 行 | **最接近承旧件**：SL_FSM 十一态全表与 DD §7.2 逐态一致（含 SL_LEN 三分支/SL_TURN 周转/SL_ABORT 半帧丢弃）；零地址常量消费（译码全在 reg_file·本件纯帧层）；无 MOT 残留；字节接口 `sl_cmd/sl_addr/sl_len/sl_wr_strobe/sl_wr_data/sl_rd_strobe/sl_rd_data/sl_access_nack/sl_frame_err` 与 DD §7.2 承旧清单一致（另有 `sl_hdr_valid` 旁证口·承旧保留）；消费 pkg 常量仅 `P_MBX_TURN_BYTES/P_MBX_MAX_LEN`（MDR pkg 保留同名同值·DD §4.1 冻结值一致） | **承旧改写**（pkg 名对齐·近逐字·以 CS04 帧层黄金向量回归收口） |
| `fpga_mbx.sv`（旧顶层） | 9952 B/287 行 | **仅例化 4 子块**（host_sync/steer/slave/reg_file·`dbg_proxy` 旧仓由 app_top 直挂不在内）——MDR DD §5 五子块全在 `u_mbx` 内（dbg_proxy 列席）→ 例化清单对不上；且 reg_file 将被 MDR 新版替换 | **不平移·新写 `aodf_mbx.sv`**（DD §0 建议名·五子块集成） |

**另有底材两件**（本轮一并勘察·随改写轮消费）：`fpga_mbx_reg_file.sv`（36535 B/807 行·MOT 宽表——reg_file 参照底材·MDR 全新重写）·`fpga_dds_dbg_proxy.sv`（8179 B/189 行·两态＋超时骨架承旧——SRAM 目标裁＋白名单真源 01 册〔禁抄 ICD 示意地址〕·并入 u_mbx）。

## 3. 关键定谳

1. **「传输层 100% 复用」（ICD-MBX 登记行语）＝ICD 契约面口径**（帧格式/硬线/借道协议面），**不等于 RTL 字节级逐字**——五件实审全非逐字。平移定性按实况登记为**改型平移**（治理册 §6 本轮登记行·登记与落码同批原则：本行登记先行·RTL 落码随第一刀执行轮）。
2. **无登记不落新树已执行**：勘察中试作的五件字节副本已从工作树删除（未登记资产不留新树）；后续改写参照一律读旧仓只读锚 @d06fd7c。
3. **第一刀执行序**（随下轮起）：①`fpga_mbx_pkg.sv` MDR 地图重写（ICD-MBX v0.14 全图＋码表收缩＋OWN_ARR＋FRAME_STATUS 0x000D/ERR_FLAGS 0x000E＋MDR 页族）→②`host_sync`（＋RST_DONE）→③`spi_steer`（ARR＋NG-1 两态窗）→④`spi_slave` 承旧对齐审→⑤`reg_file` MDR 全新写（DD §4.3/§7.3 全章·写拒门链/域校验/W0C 特则/u32 对装原子提交/私有 strobe 两通路）→⑥`dbg_proxy` 改写（SRAM 裁·白名单对 01 册）→⑦顶层 `aodf_mbx.sv` 五子块集成。合流门＝CS04 联仿向量十二必做用例＋CS00 总台联用例（TEST 判据·用户控制台回传·总册 §3.7）。
4. **模块命名**：子块模块名沿旧 `fpga_mbx_*` 前缀（DD §5 子块名对齐）；顶层主件沿 DD §0 建议名 `aodf_mbx.sv`（例化 `u_mbx`）。

## 4. 管道根入口豁免申请（挂票 MDR-GOV-02）

`fpga/` 系治理册 §2 规划树根（「三栈代码 W4 起 fork 平移」在册），但落库管道 `_na_land.py` GATE-4（101 行）断言根入口集与父提交全等（注释「NA landings never add root entries」）——本仓历轮落库全在 `Cursor/`/`tools/` 既存根内，`fpga/` 将成**首个新根**，管道必拦。管道属 NA 宪章工具（幻影 M 零触碰纪律），本角色不改；已挂票 **MDR-GOV-02**（FPGA-IMPL→NA）申请根入口 allowlist 扩展（`fpga/` 一项）或 NA 代执行首批落库。申请批准前 RTL 改写产物驻工作树不入库（零仓库事实变更）。

## 5. 修订

| 版本 | 说明 |
| --- | --- |
| v0.1 | 2026-12-11：首版（五件逐件审计＋平移定性改型平移＋第一刀执行序＋MDR-GOV-02 挂票面） |
