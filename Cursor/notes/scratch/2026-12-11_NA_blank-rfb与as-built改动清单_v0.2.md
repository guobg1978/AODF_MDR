# NA 底稿 · blank/RFB 两级消隐与 as-built 勘正批改动清单（v0.2·工作树已落·零落库）

日期：2026-12-11 · 角色：NA（new-arch） · 票：W4-FPGA-01 附属轮 · 性质：**合并文改批（工作树）·落库推送待用户「入库」令**

## 0. 用户裁定四项（本轮真源）

1. **两级消隐执行口径**：Tier1＝A 层 `global_mute` 四源（硬故障/状态/软控级）→完整三重消隐 ACW=0＋OSK=0＋DSA 置最大衰减 0x7F、恢复 ~400 ns；Tier2＝外部硬件门控级 `mute_ext`（pin62 BLANK）→快速双重消隐 ACW=0＋OSK=0（DSA 现行运行静态档不动）、恢复 ≤140 ns（14 `clk_play` 拍预算·与直通管线完全同速）。
2. **极性高有效暂定**（IPU 拔缆即消隐 fail-safe）。
3. **暂定态入册**：SYS MDR-40 占位→**开·暂定**；ICD-GHMDR 走变更票「暂定定谳·待 G&H 会签终谳」（06 册 06-T10 终谳门）。
4. **推迟入库**：本轮只改工作树；BOARD 修订行（骑 19fc19b 回执）＋memo v0.56＋变更票登记文＋落库＋推送链待「入库」令一并执行。
5. 附裁决（A3 翻转）：捕获模型维持 06 册 §7.3.2 LATCH 边沿捕获原样（create_clock 40 ns＋input delay max 5.0/−10.0）；PPTX「捕获用本地时钟」不采纳为约束口径（装贴等长工程注记）——已落 06 册 §7.3.2 勘误注。
6. 附裁决（RF_ENABLE 未答按推荐执行）：真值照算照出（八项公式零改）＋as-built 注（球 K2＋RP9 10K 下拉＋TP39 观测点＝板级无功率消费者；PA 供电使能＝MCU `PA_PSU_RC`→Q5；SYS-24 备注列跨栈分工显式登记）。

## 1. 证据链要点（V20 原理图网表＋BOM·勘察原件不入库）

- 勘察件：`hw/PCBA/MB/V20/work/AODF_MB_V20-202612111019.asc`＋`.BOM`（工作树实体·零 git 跟踪；python -I 解析）。
- BLANK 布防：X 缆（J24）pin62→板网 `SRAM_D4`→球 G22；Y 缆（J22）pin62→板网 `MOT_IN_RSV`→球 E17；**X 侧无板级拉→片内 PULLUP 背停**（板级拉包 RP29/31/33/34/35→V_MOT 仅盖 pin2..20/36..54）；Y 侧板级 10K 上拉 RP16（「10 kΩ 下拉」占位假设作废·as-built 上拉/背停与高有效同向 fail-safe）。
- 同名重合定谳：A35T-FGG484 与 A50T-FGG484 同族封装同球位——旧锚 K18/K19（refclk·源 U65 DSC1103-100M·C517/C518 实装；LMK 路 C5/C6 NC 预留）、E2/G2/H2/J2（传感组）、J19/B17（LATCH SRCC）与 as-built 同名＝网表实证重定谳；「旧球号作废」程序性宣告仍有效（装贴态复核 W3）。
- SYNC_SMP_ERR：AD9910 IO 域 3.3 V 直入无缓冲（U32.12→N17/U36.12→R2）——「1.8 V 岛经缓冲」旧口径作废（岛内核不穿出规则不变）。
- BUSY 双网拆分：`BUSY_MCU`（U30.30→D1）＝MBX 消费腿；`BUSY`（Y 缆 pin34 经 U19→H13）＝机台腿·MDR 不消费。
- RF_ENABLE＝球 K2（RP9 10K 下拉＋TP39·无消费者）；PROFILE 六球实接 FPGA（V20/W20/AA20·AB5/AA5/W5）非板级绑低（06 册 §9.3 勘正）。
- 66 球全账＝06 册 §9.2A（X/Y 缆各 33 行＋其余组分组账）。

## 2. 各文件改动清单（全部已落工作树）

### A. 06 册 v0.1→v0.2（`2026-12-11_DD_FPGA-06-IO电压域与约束_v0.1.md`·上批已毕）
§3 三处勘正（GH 缓冲/SYNC_SMP_ERR 直入/refclk 源 U65＋K18/K19）＋MMCM_OK G4/U4 GTP 死源；§4；§7.1（refclk/latch 球号实证）；§7.3.2 勘误注（LATCH 维持·PPTX 不采纳）；§7.3.3 ioupd Y9/busy D1·H13；§7.5 三处；§8 全表（行注球号＋blank 行插入＋合计 17 网/19 脚）；§9.2 全表＋标题注；**NEW §9.2A as-built 球号总账**；§9.3 十一行 as-built 对账（含 PROFILE 勘正）；§10.1/10.2/10.3 PULLTYPE/10.4 ⑦；§12 电压域；§13（06-T4/T7 更新＋**06-T10 新增**）；§15 rev 0.2；卷首 0.2。

### B. 00 册 v0.12→v0.13（`2026-12-10_DD_FPGA-00-顶层架构与主状态机_v0.1.md`）
- 卷首 0.13＋正本关联（SYS v0.31·ICD-GHMDR v0.7 变更票）。
- §5.2 拆两级：Tier1 四源表不动；新增 **Tier2 `mute_ext`＝`ext_blank_x_f`∨`ext_blank_y_f`**（双缆各 2FF @clk_play＋极性归一化·高有效暂定）；**两级口径表**（Tier1 三重 ~400 ns／Tier2 双重 ≤140 ns·DSA 不动）；硬规则改两级＋MDR-50 权威层独立不变＋Tier2 不产生/不清除硬锁存。
- §5.4.2：BLANK 腿补登（pin62·Tier2·板网/球号）＋RTL 网名组补 `mdr_x/y_blank`＋D[19:0] 脚位 as-built 定谳（「W3 回填」销账→06 册 §9.2A）。
- §5.4.3：SYNC_SMP_ERR 直入勘正（U32.12→N17/U36.12→R2）。
- §5.4.5：E2/G2/H2/J2 同名重合定谳＋RF_ENABLE as-built 注（K2/RP9/TP39/无消费者/PA=MCU 面）。
- §5.6 综合网补 `mute_ext`；§10 rev 0.13 行。

### C. 01 册 v0.7→v0.8（`2026-12-11_DD_FPGA-01-DDS直通与消隐_v0.1.md`）
- 卷首 0.8＋正本关联（SYS v0.31/ICD-GHMDR v0.7/00 册 v0.13）。
- §6.1 mermaid 增 Tier2 节点＋执行表增 Tier2 行（快速双重·≤140 ns·不产生/不清除硬锁存）＋A 层行注收窄 Tier1。
- §7.3 `blank_act` 组成＝**Tier1∨Tier2∨超时**；§10 CDC `pad→clk_play` 行补 BLANK 2FF 面。
- §11.4 端口表增 `mute_ext` 入脚（←TOP）＋`global_mute` 行注 Tier1＋`blank_act` 行组成注。
- §16 01-T10 随更（pin62 已消费＝BLANK Tier2·二访＝06-T10 联动）；§18 rev 0.8。

### D. 05 册 v0.3→v0.4（`2026-12-11_DD_FPGA-05-故障与射频保护_v0.1.md`）
- 卷首 0.4；§4.5 屏蔽源行＝Tier1∨Tier2∨超时（采信条件形式不变）。
- §4.4 RF_ENABLE as-built 注（K2/RP9/TP39/无消费者/PA_PSU_RC→Q5/八项零改）；§7.4 随注；§6.5 表三锚同名重合定谳＋RF_ENABLE 球 K2 行。
- §15 rev 0.4。

### E. SYS v0.30→v0.31（`2026-12-08_SYS_MDR系统需求清单.md`·G1 冻结·备注/状态注轮·A4.16 最小触发）
- 卷首 0.31＋版本链 v0.31 段＋冻结声明段 v0.31 变更票轮句；图例增 **开·暂定** 定义；总数行（冻 79／开 3 含暂定 1／占位 3）。
- **MDR-40 全行重写**：占位→**开·暂定**（BLANK Tier2 消费·高有效暂定·不入 MDR-50 权威层·as-built 布防·「10 kΩ 下拉」勘正·假设链转历史记录·终谳＝G&H 会签/06-T10）。
- MDR-10 随注（BLANK 脚位＝pin62 暂定定谳）；SYS-24 备注列 RF_ENABLE as-built 注（跨栈分工显式登记）；修订日期随更；§12 rev 0.31。

### F. ICD-GHMDR v0.6→v0.7（`2026-12-10_SUB_ICD-GHMDR-GH并口协议_v0.1.md`·G2 冻结·**变更票通道**·冻结标量零改写）
- 文首 0.7＋冻结块变更票登记注；正本关联 SYS v0.31。
- §2 pin62 行＝BLANK 暂定定谳（Tier2 消费全口径）；§2 D[18:0] 未载行销账（as-built 定谳→06 册 §9.2A）＋BLANK pin62＋STATUS=pin64；§1 勘正④ 残余收口（仅余 STATUS 等同性）；§14 布防行改写（as-built 布防＋暂定承诺面＋10 kΩ 勘正）；§17 rev 0.7。

## 3. W3 待钉死清单（后续轮）

1. 装贴态逐球复核（06 册 §9.2A 全账·B1..B5 波次）。
2. BLANK 二访 G&H 会签（官方名/极性/时序→06-T10 终谳→SYS MDR-40 转冻＋ICD 参数化 `P_*`）。
3. tSU/tH 板级实测＋LATCH 空缆浮钟背停检查（06-T7）。
4. STATUS≡MCU_STAT_1 等同性 G&H 一句确认（ICD §1 勘正④ 唯一残余）。
5. RF_ENABLE 板改补功率链消费者与否（在册显式登记·公式八项照供）。

## 4. 推迟批（待用户「入库」令一并执行）

BOARD 0.85（修订行＋骑 19fc19b 推送回执）＋裁定 memo v0.56＋ICD-GHMDR 变更票登记文（挂票板）＋`_na_land.py` 落库（留言件已预写＝`_na_msg_w4blank_rfb.txt`）＋推送链（audit 0 命中→na_push→ls-remote→repo_health）。

## 5. 复核增补（用户五点评审·2026-12-11 第二轮·同批并入未落库 v0.2）

1. **§9.2A GHMDR 功能列按 GH 规格书网名重列（防漂移）**：X/Y 两表 33 行×2 全部重列——逐脚 `D0..D19`（位序＝偶脚 2..20 偶位升序＋偶脚 36..54 奇位升序；锚＝Rev8.3「D19＝pin54」定谳＋User guide FTW[e]/FTW[o] 奇偶分组＋X 缆 `SRAM_A0..A19` 升序链互证）＋**MUX 1＝pin22/MUX 0＝pin24 勘正**（初笔反标·对齐 ICD-GHMDR §2）＋SPARE 4/1/3（pin26/56/58）＋TRIG IN/SYNC 1/LATCH INPUT/IN 1 RFB 名；表下新增位序定谳注（§9.2A）。
2. **G_CFG 配置簇 pf_clk＝L12 钉死**（三处：§9.2 G_CFG 行/§9.2A DFLASH 行/§10.4 ⑥）＝L12 为 Bank 0 专用 `CCLK_0` 脚——`mdr_io.xdc` **禁直接写 `PACKAGE_PIN L12`**，须经 STARTUPE2 原语（USRCCLKO）驱动，防 Vivado 报错。
3. **J19 勘正 MRCC**（初笔误标 SRCC·五处：§7.1 latch 行/§7.3.2 勘误注/§9.2A X 表 pin60/§10.2 B1/06-T7；Y 侧 B17=SRCC 维持）——与封装引脚定义/SYS MDR-10 备注列一致。
4. **LATCH 捕获钟网钉＝BUFG 禁 BUFR**（§7.1 latch 行/§7.3.2 正文/§7.5 行/06-T7 增项③＋**01 册 §4.1 步 1 联签随注**）：as-built 揭露 X 缆 LATCH（J19·Bank15）与数据组跨 Bank 14/15/16、Y 缆 LATCH（B17·Bank16）与数据组跨 Bank 15/16——7 系 BUFR 严禁跨 Bank 驱动他 Bank IOB 触发器（Place 30-68 布局失败）；MRCC/SRCC 均可合法驱动同半片 BUFG；40 ns 拍距下 STA 富余；数据脚 IDELAYE2 可选微调（Bank 14/15/16 均支持）。Bank 归属逐球复核 W3。
5. **§8 合计勘正＝13 行/逐脚网名 20 条/脚位 20**（初笔「17 网/19 脚」漏计误写；展开＝1 位行×6＋双腿行×7＝6＋14＝20）。
6. §15 rev 0.2 行增「④复核增补」clause 记录以上全部（v0.2 未落库·同批并入不另开修订行）。

## 6. 复核增补二（用户「致命陷阱」三点评审·2026-12-11 第三轮·同批并入未落库 v0.2）

1. **A1 窗 multicycle 3/2 裁除＝并口单周期（4 ns）严格验收（致命陷阱勘正）**：旧 MOT 点列承袭的 `set_multicycle_path 3 -setup/2 -hold` 在 MDR chirp 定位调度（01 册 O4 槽 0 频偏/槽 1 幅度·余槽幂等）与拍流受理下系**致命误判面**——`pd_d_*`/`pd_f_*` 每 1 个 pdclk 周期（4 ns）翻转，multicycle 3＝STA 按 12 ns 验收、实际走线偏斜 6 ns 仍报 Timing Met。落点：§7.3.1 主段重写（单周期严格验收·禁 multicycle）＋`P_N_PD_SETUP_CYC` 参数**废止**（A1 窗稳 3 拍保留＝01 册 §5.7 O6 RTL 管线内部面·非 STA 放宽）＋§7.3.4 验收行＋§10.5 MDR-S06（无 multicycle 放宽）/MDR-S12（并口 pdclk 域出现任何 multicycle＝fail）＋§14 平移登记（承旧零重验清单除名＋改型 ⑧）＋01 册 01-T4 行随更。串口 multicycle（DDS 10/9·DFLASH 4/3）维持（位周期钟语义不同）。
2. **组内 `set_max_skew` 兜底＋板级 pin-delay 总等长**（§7.3.1 新增段）：同轴 `pd_d_*＋pd_f_*＋txenable_*` 组内封装飞行＋走线总偏斜对账 `P_T_BD_PD_SKEW`≤0.50 ns；FGG484 封装引脚延迟差最大 ~0.4–0.6 ns 须由 PCB **Package Pin Delay 表导出做 pin-to-die 总等长**补偿（W3/HW-DD 面·06-T4 板级面新增）；组内等长以本轴 pdclk（X=Y18/Y=R4）为基准 **±150 mil（≈±25 ps）**＋**禁跨分割平面**。
3. **GH 面 hold 风险与 IDELAYE2 预留**（§7.3.2 认知注＋§7.1 新增 `idelay_refclk_200m` 行＋06-T7 增项④＋01 册 §4.1 随注）：BUFG 插入延迟 ~2.5–3.2 ns 已入源同步 STA clock-path 自动对账（对 setup 有利）；外部实际 tH 因缆长/缓冲链略小于额定 10 ns 时＝hold 违例风险——`mdr_x/y_d/mux` 数据腿预留 IDELAYE2＋200 MHz IDELAYCTRL（clk_sys 同源 MMCM 倍频·全片 HR Bank 共用）；板级实测 LATCH vs 数据偏斜经 `IDELAY_VALUE` 抽头（78 ps/tap·最大 2.4 ns）拉回眼图中央＝免改 PCB 对策。GH 板级等长口径＝**±500 mil（≈±0.08 ns）免苛刻蛇形**（防串扰·SYS MDR-12 门限同口径·§7.3.2 板级面）。

## 7. PDCLK 闭环时序评估与后备阶梯定谳（2026-12-11 第四轮·用户拍板「落册」·同批并入未落库 06 v0.3＋01 v0.9）

1. **BUFIO/BUFR 可行性判定（成立·两轴）**：pdclk 需求集合＝每轴 **19 球**（pd_d 16＋pd_f 2＋txenable 1·osk/cs/drctl/drhold/串口/DSA 组不在 pdclk 域）；X＝pdclk_x `Y18`＝Bank 14·**MRCC P**·19 球发射组全落 Bank 14；Y＝pdclk_y `R4`＝Bank 34·**MRCC P**·19 球全落 Bank 34 → **BUFIO（IOB 发射 FF）＋BUFR（本区 fabric）双例化成立**（BUFIO 够不到 fabric·双例化缺一不可）·**BUFG 明令禁**（插入 2.5–3.2 ns 全灭·预算内部线 1.75 ns）。定谳源＝HW-03 ROT2 冻结针表注记「MRCC P（PLIO-9）」（旧 `aodf_io.xdc` 行 129·273——Y18 对脚 `Y19`/R4 对脚 `T4` 均作单端数据脚＝CC 对拆用合法惯例）＋A35T 板厂旁证（Numato Tagus `V19`＝IO_L14P_T2_SRCC_14·ALINX AX7A035 R4/T4＝Bank34 MRCC）；**A35T 器件文件逐球复核＝06-T4⑤ 成立门**。
2. **闭环窗模型＋hold 结构免疫**：A＝t_clk_board＋t_FPGA_clkpath＋t_clkQ＋t_board_data ∈ [4k, 4k＋3.0]（真值 tDS=1.0/tDH=0.0·窗宽 3.0 系结构不变量）；A 系正项和恒 ≥0 → tDH=0 结构满足·−0.500 min＝模型保护带非真约束·余量全注 setup；余量二元分解＝位置＋对齐；**拉长 PDCLK＝假余量禁令**（唯一物理正向＝走线最短化 ~6 ps/mm）；输出侧零电子旋钮定谳＝**UG471「ODELAY—Not Available in HR Banks」·Artix-7 全 HR＝器件级零 ODELAY**（ODELAYE2 仅 HP Bank 器件〔UG953〕——方案 1 提案据此出局·逐位抹平唯一手段＝PCB pin-to-die）。
3. **`P_T_PD_SETUP_DEV` 出处勘正**＝Rev.E Table 1 Min 实为 **1.0 ns**（1.75＝旧线 +0.75 保守化·隐性垫明账）——验收线 max 2.250 维持至 06-T2 实测；output-delay 公式勘正＝max＝tSU＋SKEW／min＝−(tH＋SKEW)。
4. **后备阶梯 L0..L4＋器件功能保险档入册**（06 册 §7.3.1 新段·用户拍板收编）：L1 真值化（1.75→1.0·+0.75 显性化·实测背书＋变更票）／L2 实现纪律／L2.4 negedge（合法域平移 [2,5.0]·**仅实测 A>2 选档**·SYNC_CLK DCD 封顶·A3 改发射边沿开票通道）／L2.5 MMCM 相位（1.6°/步·CLKOUT0→BUFIO＋CLKOUT1→BUFR 同相·含 DCD 重建·只解共模·**前提＝Bank14/34 区空闲 MMCM·06-T4⑥ 必核**）／L3 板级走线（投板状态生死）／L3.5 跨窗 k=1／L4 SYSCLK 体系级；保险档＝**静态 F 调度**（**01 册 §5.6 v0.2 借拍机理回退预案在册＝文本基础**·O14 触发·**01-T11 新开**·PH_FSM 禁复用不涉）。
5. **06-T2/06-T4 增项**：T2＋BUFIO/BUFR 实测插入出账＋DCD 硬数核查＋slow corner/眼图双门；T4＋⑤逐球 Bank/CC 维持性复核＋⑥两区空闲 MMCM 存在性＋⑦W3 两问（pin-to-die 入版与否＋投板状态＝L3 生死）。
6. 风险定级＝**有条件中低风险**（账面 slack +0.1~+0.4·真值右沿裕量 0.6–1.0·三未知数〔Vivado 实测插入/PCB 补偿入版/DCD 硬数〕全可回板前前置消除·STA 绿灯≠实证＝W6/O14 眼图双门）。
7. 文改落点：**06 册 v0.2→v0.3**（卷首/§7.1 pdclk×2 行/§7.3.1 参数表两行＋公式勘正＋闭环窗段＋后备阶梯段/§7.3.4/§7.5/§9.2/§10.2 B1/§10.5 标题＋S06＋**NEW S19**/§12 19 项/§13 06-T2·06-T4 增项/§15 rev 0.3）；**01 册 v0.8→v0.9**（卷首/§5.7 O2 发射钟网＋negedge 禁预设注/01-T4 残余/**01-T11 新开**/§18 rev 0.9）。冻结卷零触碰（A4.16 不触发）。

## 8. 07 卷开卷批（2026-12-11 第五轮·用户令「下一卷＝07」·同批工作树零落库）

1. **新卷落树**＝`Cursor/specs/20-模块详细设计/FPGA/07-补偿阵装载/2026-12-11_DD_FPGA-07-补偿阵装载_v0.1.md`（W4 第八件·README 起草序 00→04→01→13→02→05→06→**07**→10）——`fpga_arr_load` 精简复用平移（拍板⑳·旧仓锚 `d06fd7c`·旧 DFL 册文内 v0.30·967 行＋断言清单 `A07-*`＋FMEA `T07-01..18`＝三件套素材锚·登记 11 行）。
2. 行为主真源＝**ICD-STOR v0.7 §3 拣选五步直映射**（只消费不自立流程变体·拍板⑲）：`AL_FSM` 十态（IDLE/HDR/AHDR/BODY/VERIFY/CFG/VER/SCRUB/NULL/DONE）＋`hdr_crc32`/`hdr_crc16`/`body_crc16`/高 14 位判 0/表驱动 PARR 定位（结构性核验＝§3①语义内）；CRC 双引擎位串行（STOR §7 参数逐字·零查表零 BRAM·32×吞吐裕量）；指令白名单＝{03h·9Fh}**结构性无写**（旧 wr_gate 裁·擦写全归 MCU 借道腿）。
3. **二态不变式（本卷定谳）**＝生效 BRAM∈{**全 0**∨**完整已验阵体**}——部分已写后失败路径统一 `AL_SCRUB` 全 0 回写（≈41 µs·幂等）→消隐安全不依赖 bit9/SYS-10 链（01 册 §8 Null 双保险兑现·读侧零假设）＝01 册 §8「CRC 败时 BRAM 内容＝boot 侧行为」悬项收口。
4. **`arr_wr_*` 端口细表（01-T6 收口·07 册 §7）**＝`addr[9:0]`/`data[17:0]`/`en`/`ch` 四口·域 `clk_play`（Port A 分时共享·boot 写/运行读一次性静态切换·永不热切换〔拍板⑥a/⑳〕）；CDC＝u_arr 内异步 FIFO（clk_sys→clk_play·深度 32·16×裕量）；01 册 v0.9→**v0.10**（§11.4 行细化＋01-T6 收口＋rev 0.10）。
5. **×4 quad 裁定（06-T8 半收口·07 册 §11）**＝一期不启用（单 bit 25 MHz 装载 ≈2.7 ms 无收益）；`df_io2/io3`＝WP#/HOLD# 释放态直通·FPGA 不驱动·约束档保留（防未来变更票缺档）；借道桥钟 waivers 残项并 06-T2；06 册 v0.3→**v0.4**（§7.1 G_DFLASH 定谳＋06-T8 行＋rev 0.4）。
6. 重验③④承载＝**07-T2**（boot 主切换时序：L0..L4 交接序＋CS 零毛刺＋装载窗邮箱不可达 ≈2.7 ms 上账＋04 册联签）/ **07-T3**（从口写拒双层〔OWN_ARR 物理隔离＋INIT reg_file 门链〕＋私有 strobe 绕门链反模式证明＋规则①②③竞态向量＋04 册联签）。
7. 预算账＝装载 ≈2.71 ms（148B＋32B＋8192B＋64B＋开销）≪ `P_T_LD_TO` 1 s ≪ STOR ≪1 s ≪ `P_T_INIT_DONE` 4 s（四级 100×+ 裕量）；资源 ≈500–700 LUT/≈600 FF/**0 BRAM**；`P_T_LD_TO` 收窄挂 W6/O14（07-T6）。
8. **`arr_calibrated` 新口**＝flags bit0 透传电平（装而限功·SYS-10）——MBX 无新位（冻结卷零触碰）·消费口＝TOP→01 册 C 层钳位链＝**07-T5**（并入 01-T9 的 00 册随注轮：00 §5.5 u_arr 行补 clk_play 第二钟＋00 §5.7 补 arr_calibrated 行）。
9. 开口面＝**07-T1..T6**（T1 三件套素材过筛回填/T4 co-sim 向量包＋STOR §6a 对账＋arr_ver 单调性消费边界〔生产侧纪律不裁决〕/T6 W6/O14 实件）；冻结卷零触碰（STOR/MBX/GHMDR/SYS/ARCH·A4.16 不触发）。
10. **复核增补（用户两点评审·同批并入未落库 v0.1）**：①§4.1 状态图（mermaid note）＋状态表后新段补**看门狗全局强制转移**＝`P_T_LD_TO` 对任一活动态〔AL_HDR..AL_VER〕超时→AL_SCRUB→AL_NULL（统一强路径·含零写入态幂等）＋`P_T_RD_TO` 覆盖全部 SPI 事务（HDR/AHDR/BODY/CFG）＝当步败→§4.3 矩阵——两看门狗不可屏蔽＝DFlash 掉线/停摆**无条件跳出等待**→清 BRAM→busy↓ 归还总线（无死锁出口）；§4.5 两行＋§14 验收行随更；②§8.1 `freq_min`/`freq_max` 位宽对齐注＝u32 全宽传输（寄存器镜像＝STOR §4 存储态）·FTW20 载低 20 位·**[31:20]==0 高位零校验＝04 册 §7.3⑤ 既有链（拍板㉛⑤）·回装载荷同链**（违例＝整组回默认＋bit10·不新增检查器）·MBX 输出侧 20 bit（01 册 §11.4 20×2 行）两端自洽；`base_ftw_x/y`＝CTW32 真全宽不受辖。两处均记入 §17 rev 0.1 复核增补 clause。

## 9. 10 卷开卷批（2026-12-11 第五轮·用户令「下一卷＝10」·同批工作树零落库）

1. **新卷落树**＝`Cursor/specs/20-模块详细设计/FPGA/10-配置Flash与MultiBoot/2026-12-11_DD_FPGA-10-配置Flash与MultiBoot_v0.1.md`（W4 第九件·**起草序末卷** 00→04→01→13→02→05→06→07→**10**）——**平移**（README 行 10）自旧 CFG 卷文内 v1.10（1151 行·**CFG-T1/T2/T3 全闭·无未闭债迁入**）＋断言清单 `A10-*`＋FMEA `T10-*`＝三件套素材锚（10-T1）；登记 11 行。
2. **全量承值**＝FORCE 五态（T2-F1..F5）／MUX 五态＋定向真值表（＝ICD 18.1·MBX v0.14 §2「逐字复用」承载）／GRD_FSM 八态＋命令分流＋原因码 0..5＋MBX-PF-01..04（3 µs 间隙·粘滞首次码保留）/`P_PF_*` 六常量＋T3-A1..A5（金区仅 JTAG）/`MB_FSM` 四态＋ICAPE2＋CFG-T1 工程属性（WBSTAR=0x0040_0000/IPROG/Fallback/加密 eFUSE/XAPP1239）/GIO-1..7（含 DSA keeper `0x7F` 周期重打 100/10/100 000 拍）/CFG-APP-STUB；资源 ≈600–1310 LUT/395–790 FF/0 BRAM（A35T 2.9–6.3%）；摆动项禁令（窗判比较器禁微码 BRAM）。
3. **新线定谳三笔**：①**`LM_STATE`@`0x0007` 新增**＝MBX v0.14 §4a ②「Golden 轻量邮箱可短暂报 9=CFG·勿依赖轮询」唯一呈现口兑现（9=CFG→8=GOLDEN_MAINT·跳转后随 Golden 消失）＋`LM_MAGIC=0x4647`/`LM_VER=0x0100` 钉值（旧「实现自定」兑现）＋**同址不同义对例表**（0x0002 LM_VER↔FPGA_STATE·0x0003 RSV↔STATUS0·0x0004 LM_GUARD_CODE↔FAULT_LATCH·0x0007 LM_STATE↔RSV）；②**`P_T_SETTLE_MUX` 口径勘正**＝旧「SCK 25 MHz（DFL 装载主）→2 SCK=80 ns」语境作废→MDR 共享 SPI 7.5/上限 8 MHz（MCU 主）→2 SCK=**250 ns**（max 规则与 100 ns 下限不变）；③**MDR-70① 安全态承载声明**＝Golden 白名单（无射频逻辑）＋GIO-2 安全电平（osk/txenable/rf_enable=0）＋GIO-7 DSA keeper——三件套对齐 MDR-53。
4. **升级机制七步序（§13·STOR §5「提交/搬运＝W4 MDR-70」指针兑现）**：①APP 期借道暂存 PART_UPG（ICD-HOST §5 区 F）→②NRST+FORCE 预置→③GOLDEN_MAINT(8)→④DFlash 向读容器（`map_ver==0x0201`/product_id 兼容校验＝MCU 侧·不符中止防跨线误刷〔拍板㉒-d〕）→⑤PFlash 向擦写全经守卫（逐块擦后＋提交前 LM 0x0004/0x0005 轮询·粘滞 1＝不得报成功）→⑥提交→FORCE 低→②a 跳 APP→⑦INIT 自检＋阵 CRC 自检（ARCH 升级流⑤）——**FPGA 零容器解析**（守卫只看地址窗与命令白名单）。
5. **跨册轻碰＝04 册 v0.4→v0.5**（「归 10 册」指针收口：LM 图定谳引注＋APP 不译码 SEL/FORCE 边界兑现核＋升级机制面指针·§12 rev 0.5）；06 册零私改（10-T2＝GIO-6 联签义务在册待执行轮）；00/01/05/06/07 册零触碰。
6. 开口面＝**10-T1..T6**（T2＝Golden 工程与 06 册联签〔GIO-6·mdr_golden xdc＋as-built 对账＋mdr-v20 Golden 构建目标〕/T4＝A35T 本地钟复核〔并 MDR-FPGA-01·MBX v0.14 §4 冻结声明〕/T5＝W6/O14 真升级演练〔SYS-64~67 升级注入试验挂 W5 TC〕/T6＝as-built 复核〔GD25Q64E×2/DSA 拉阻/PUDC_B/A35T 比特流容量〕）；冻结卷零触碰（MBX/STOR/HOST/SYS/ARCH·A4.16 不触发）。
7. **复核增补（用户一点评审·同批并入未落库 v0.1）**＝§10.1 **寻址口径定谳**：轻量邮箱与业务邮箱同一帧层（CMD+ADDR16+LEN+DATA·偶 LEN·16-bit 字搬运·MBX §3/04 册「本页全 16-bit 字」同构）→**16-bit 字地址寻址**（地址步进＝1 字·单字节载荷＝低字节有效高字节读 0·`0x0000`/`0x0002` 单地址 16-bit 不占 `0x0001`/`0x0003`·防 RTL 按字节拆址；**旧卷「字节地址」表头＝旧线含混措辞作废**）；连带**`0x0004` 并字定谳**＝低字节原因码＋次字节粘滞（＝MBX-PF-04「读地址 0x0004：低字节…次字节…」逐字面·旧 0x0004/0x0005 双行拆分随废·W1C 语义不变）＋**`LM_STATE` 落址 0x0007→0x0006**＋RSV 字补行；§7.1 checkpoint（0x0004 单字轮询）／§13 步⑤／§17 LM 验收／§10.2 对例表（0x0005 FLAGS↔FAULT_CODE·0x0006 STATE↔PRODUCT_ID）随更——记入 §20 rev 0.1 复核增补 clause。


