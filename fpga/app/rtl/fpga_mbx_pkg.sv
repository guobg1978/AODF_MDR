// fpga_mbx_pkg.sv
// 职责：FPGA-MBX 常量与主状态码（字节级真源＝本仓 ICD-MBX v0.14 §5/§6·G2 冻结＋拍板㉛ 变更票；行为面＝DD_FPGA-04 v0.8 G4 冻结）
// 模块主名：fpga_mbx_pkg
// MDR 线改型平移（底材＝旧仓 fpga_mbx_pkg.sv @d06fd7c·非字节逐字·改写登记＝治理册 §6 v1.26·票 FPGA-IMPL-01）
// 日期：2026-12-11

package fpga_mbx_pkg;

  // ------------------------------------------------------------------
  // 图版本与连通性（ICD-MBX v0.14 §5 冻行）
  // ------------------------------------------------------------------
  localparam logic [15:0] P_MBX_VER    = 16'h0100; // MBX_VER 复位值＝MDR 链换链首版（§5 0x0000·与旧 v1.x 断链）
  localparam logic [15:0] P_MBX_MAGIC  = 16'h4D42; // "MB" 连通性探测（§5 0x0001）
  localparam logic [15:0] P_PRODUCT_ID = 16'h4D44; // "MD"＝mdr 构建（§5 0x0006·防错刷比特流机器可检验面 MDR-02；mot 构建＝0x4D4F）

  // ------------------------------------------------------------------
  // 邮箱 SPI 帧协议（ICD §3 逐字承旧·DD_FPGA-04 §4.1）
  // ------------------------------------------------------------------
  localparam int unsigned P_MBX_TURN_BYTES = 1;  // 读周转空字节数（ICD「实现取 1」）
  localparam int unsigned P_MBX_MAX_LEN    = 64; // LEN＝DATA 字节数 0..64·须偶数（F-02）

  // SPI 命令码（0x03 WRITE_READ 一期不实现＝按非法命令记帧错·拍板㉛④·DD §4.1——故意不定义防误用）
  localparam logic [7:0] CMD_NOP   = 8'h00;
  localparam logic [7:0] CMD_WRITE = 8'h01;
  localparam logic [7:0] CMD_READ  = 8'h02;

  // ------------------------------------------------------------------
  // FPGA_STATE 粗枚举（ICD §5 0x0002·MDR 码表；BOOT 全时序＝ICD §4a）
  // ------------------------------------------------------------------
  localparam logic [7:0] ST_IDLE          = 8'd0;
  localparam logic [7:0] ST_MAINT         = 8'd3;
  localparam logic [7:0] ST_DFLASH_BORROW = 8'd4; // v0.4 改名（旧标签 FLASH·码值不变＝运行期 DFlash 借道·不入 BOOT）
  localparam logic [7:0] ST_INIT          = 8'd5; // v0.2 重定义＝APP boot 初始化（非旧 SRAM 装载）
  localparam logic [7:0] ST_FAULT         = 8'd6;
  localparam logic [7:0] ST_DEBUG         = 8'd7;
  // 8=GOLDEN_MAINT/9=CFG 系 Golden 镜像呈现态（ICD §4a ②——两比特流不同时运行·主 FSM 不产生；
  // APP reg_file 镜像透传顶层 fpga_state 值域·常量供 10 册轻量邮箱与观测消费）
  localparam logic [7:0] ST_GOLDEN_MAINT  = 8'd8;
  localparam logic [7:0] ST_CFG           = 8'd9;
  // 旧码 1 PLAY/2 SWITCH/10 ARM/11 PAUSE 裁（读到未定义码按 FAULT·ICD §5——故意不定义防误用）

  // ------------------------------------------------------------------
  // 三向所有者 own_code（ICD §2/§4·DD §4.2·OWN_DFL→OWN_ARR 改名码值不变）
  // ------------------------------------------------------------------
  localparam logic [1:0] OWN_MBX       = 2'd0;
  localparam logic [1:0] OWN_ARR       = 2'd1; // boot 装载主＝u_arr（07 册 fpga_arr_load·FPGA 作主例外 25 MHz）
  localparam logic [1:0] OWN_MCU_FLASH = 2'd2; // 运行期 DFlash 借道（NG-1 合法窗·DD §4.2）

  // ------------------------------------------------------------------
  // 公共底座字地址（ICD §5 逐址·0x0000..0x00FF）
  // ------------------------------------------------------------------
  localparam logic [15:0] ADDR_MBX_VER      = 16'h0000;
  localparam logic [15:0] ADDR_MBX_MAGIC    = 16'h0001;
  localparam logic [15:0] ADDR_FPGA_STATE   = 16'h0002;
  localparam logic [15:0] ADDR_STATUS0      = 16'h0003;
  localparam logic [15:0] ADDR_FAULT_LATCH  = 16'h0004;
  localparam logic [15:0] ADDR_FAULT_CODE   = 16'h0005;
  localparam logic [15:0] ADDR_PRODUCT_ID   = 16'h0006;
  localparam logic [15:0] ADDR_HB_CNT       = 16'h0009;
  localparam logic [15:0] ADDR_FRAME_STATUS = 16'h000D; // v0.14 细目回填（拍板㉛③·旧线 0x00FE 地址作废）
  localparam logic [15:0] ADDR_ERR_FLAGS    = 16'h000E; // v0.14 RSV 槽启用（拍板㉛①·0x000F 保持 RSV）
  localparam logic [15:0] ADDR_CTRL_CMD     = 16'h0010;
  localparam logic [15:0] ADDR_CTRL_ARG0    = 16'h0011;
  localparam logic [15:0] ADDR_CTRL_STATUS  = 16'h0012;
  localparam logic [15:0] ADDR_MAINT_CMD    = 16'h0020;
  localparam logic [15:0] ADDR_MAINT_STATE  = 16'h0021;
  localparam logic [15:0] ADDR_MAINT_ERR    = 16'h0022;
  localparam logic [15:0] ADDR_NOTIFY_CMD   = 16'h0023;
  localparam logic [15:0] ADDR_NOTIFY_STATUS = 16'h0024;
  localparam logic [15:0] ADDR_RF_FB_EN     = 16'h0078; // 复位 0x0003·维护会话中写拒（DD §4.3.2）
  localparam logic [15:0] ADDR_FUSE_SENSE   = 16'h007F; // bit0/1＝fuse_ok_x/y（真源 FLT·非锁存）
  // 裁除地址（读 0/写拒·ICD §0/§5 裁行——reg_file 按 RSV 处置·pkg 不定义常量防误用）：
  //   0x0007/0x0008（WIN_LEVEL/LOAD_STATUS）·0x000A..0x000C（EXT_SRAM_SIZE/SRC_IMAGE_CRC）
  //   0x000F（RSV）·0x0013..0x0018（PLAY_CTX_*/ERR_PLAY）·0x0030..0x003F（SOFT_CTRL0 等）
  //   0x0070..0x0077（四项时间 T_*）·0x0079..0x007E/0x0080（MOT_IF_TYPE/SYNC/TRIG_SRC/MOT_GTP_*/LIVE_BMIDX）

  // FRAME_STATUS(0x000D) 细目（v0.14 拍板㉛③·低 8 位粘滞标志＋高 8 位帧错计数 u8 饱和·写 0 清）
  localparam int unsigned FRMST_BIT_ILLEGAL_CMD = 0; // 非法命令
  localparam int unsigned FRMST_BIT_ODD_LEN     = 1; // 奇 LEN
  localparam int unsigned FRMST_BIT_ADDR_OOB    = 2; // 地址越界
  localparam int unsigned FRMST_BIT_CS_DROP     = 3; // 中途撤 CS
  localparam int unsigned FRMST_BIT_DOMAIN_REJ  = 4; // 配置域外拒写（含高位格式违例）
  localparam int unsigned FRMST_BIT_SEM_NACK    = 5; // 语义 nack（含 INIT 从口写拒·RSV 写拒）

  // ERR_FLAGS(0x000E)（v0.14 拍板㉛①·写 0 清）
  localparam int unsigned ERRFL_BIT_DF_REQ_ILLEGAL = 0; // 非法 DF_REQ 拒绝定向
  localparam int unsigned ERRFL_BIT_MAINT_REJECT   = 1; // 进维护被拒
  localparam int unsigned ERRFL_BIT_DEBUG_REJECT   = 2; // 进调试被拒

  // CTRL_CMD 码表（收缩·ICD §5 0x0010——1/3/4/7 受理·2/5/6/8..12 拒＝CTRL_STATUS 3）
  localparam logic [15:0] CTRL_CMD_CLEAR_FAULT  = 16'd1;
  localparam logic [15:0] CTRL_CMD_MUTE         = 16'd3;
  localparam logic [15:0] CTRL_CMD_UNMUTE       = 16'd4;
  localparam logic [15:0] CTRL_CMD_ALLOW_RECOVER = 16'd7;
  // CTRL_STATUS（ICD §5 0x0012）
  localparam logic [15:0] CTRL_STATUS_IDLE = 16'd0;
  localparam logic [15:0] CTRL_STATUS_EXEC = 16'd1;
  localparam logic [15:0] CTRL_STATUS_OK   = 16'd2;
  localparam logic [15:0] CTRL_STATUS_REJ  = 16'd3;

  // STATUS0(0x0003) 位图（重定义·ICD §5——bit0/1/3/4 裁读 0·bit10..15＝MCU 写入位族·FPGA 不消费）
  localparam int unsigned STAT0_BIT_FLASH_MAINT = 2;  // fpga_state==DFLASH_BORROW ∨ own_code==OWN_MCU_FLASH
  localparam int unsigned STAT0_BIT_BUSY        = 5;  // busy_force（TOP·两源落法）
  localparam int unsigned STAT0_BIT_BLANK       = 6;  // global_mute（A 层执行态）
  localparam int unsigned STAT0_BIT_RF_EN       = 7;  // rf_enable（E＝镜像 B·禁与 C 混名）
  localparam int unsigned STAT0_BIT_DF_GRANT    = 8;  // df_req_level（与 df_req_s 同源）
  localparam int unsigned STAT0_BIT_MAINT_SESS  = 9;  // fpga_state∈{MAINT,DFLASH_BORROW,DEBUG}

  // FAULT_LATCH(0x0004) 位（剪位·ICD §5——bit8 失步裁·激光失步腿不继承）
  localparam int unsigned FL_BIT_VSWR_X     = 0;
  localparam int unsigned FL_BIT_VSWR_Y     = 1;
  localparam int unsigned FL_BIT_OT_PA      = 2;
  localparam int unsigned FL_BIT_OT_SPLIT   = 3;
  localparam int unsigned FL_BIT_PWR_24V_X  = 4;
  localparam int unsigned FL_BIT_PWR_DIG    = 5;
  localparam int unsigned FL_BIT_SYNC_FAIL  = 6;
  localparam int unsigned FL_BIT_CFG_FAIL   = 7;
  // bit8 失步裁（读 0）
  localparam int unsigned FL_BIT_LMK_UNLOCK = 13;
  localparam int unsigned FL_BIT_PWR_24V_Y  = 14;
  // FAULT_CODE(0x0005)：码 1..8 对应 bit0..7·14=LMK·15=pwr_24v_y（码 9 失步裁）

  // ------------------------------------------------------------------
  // MDR 页字地址（ICD §6 逐址定谳·0x0100..0x013F·u32 值一律占 2 字小端＝低址低 16 位）
  // ------------------------------------------------------------------
  localparam logic [15:0] ADDR_MDR_CTRL_MODE  = 16'h0100; // 两态 0=HW（复位默认）/1=SW·1→0 仅断电（拍板㉔撤 ENG）
  localparam logic [15:0] ADDR_SOFT_FTW_X     = 16'h0101; // ..0x0102（u32·FTW20 低 20 位·高 12 位写 0）
  localparam logic [15:0] ADDR_SOFT_FTW_Y     = 16'h0103; // ..0x0104（u32·同上）
  localparam logic [15:0] ADDR_SOFT_ACW_X     = 16'h0105; // ACW14（u16·[15:14] 须 00）
  localparam logic [15:0] ADDR_SOFT_ACW_Y     = 16'h0106;
  localparam logic [15:0] ADDR_SOFT_LATCH_CMD = 16'h0107; // 写 1＝软锁存拍·自复位（消费 SOFT_* 影子）
  localparam logic [15:0] ADDR_MDR_BASE_FTW_X = 16'h0108; // ..0x0109（u32 CTW32 全宽·名义写/吸附读〔2^12 格〕）
  localparam logic [15:0] ADDR_MDR_BASE_FTW_Y = 16'h010A; // ..0x010B（v0.14 表行勘误＝2 字法·拍板㉛⑦）
  localparam logic [15:0] ADDR_MDR_FM_GAIN    = 16'h0110; // g 0..15（复位 12）
  localparam logic [15:0] ADDR_MDR_FREQ_MIN   = 16'h0111; // ..0x0112（u32 FTW20 码·域校验 130–210 MHz 且 <MAX）
  localparam logic [15:0] ADDR_MDR_FREQ_MAX   = 16'h0113; // ..0x0114
  localparam logic [15:0] ADDR_MDR_PWR_MAX_X  = 16'h0115; // ACW14 码（复位 0x3FFF＝满码）
  localparam logic [15:0] ADDR_MDR_PWR_MAX_Y  = 16'h0116;
  localparam logic [15:0] ADDR_MDR_BLANK_TMO_S = 16'h0117; // u16 秒·域 30..3600（复位＝构建常量 30/600）
  localparam logic [15:0] ADDR_PROT_EN        = 16'h0118; // bit0 驻波·bit1 过温·bit2 电压类·[15:3] 非 0 拒写·默认全关
  localparam logic [15:0] ADDR_ARR_CRC        = 16'h011C; // R·FPGA boot 装载自算（STOR §2 body_crc16 单一真源）
  localparam logic [15:0] ADDR_ARR_VER        = 16'h011D; // R·boot 验证通过自写（MDR_STAT bit9 清除锚·拍板⑳）
  localparam logic [15:0] ADDR_MDR_LAST_FTW_X = 16'h0120; // ..0x0121（u32 FTW20·hold-last 影子）
  localparam logic [15:0] ADDR_MDR_LAST_FTW_Y = 16'h0122; // ..0x0123
  localparam logic [15:0] ADDR_MDR_LAST_ACW_X = 16'h0124; // ACW14 影子
  localparam logic [15:0] ADDR_MDR_LAST_ACW_Y = 16'h0125;
  localparam logic [15:0] ADDR_MDR_STAT       = 16'h0126; // W0C 混合寄存器（特则 DD §4.3.2）
  localparam logic [15:0] ADDR_CNT_FREQ_REJ   = 16'h0127; // u16 饱和不回绕（拍板㉛⑥）·写 0 清
  localparam logic [15:0] ADDR_CNT_PWR_CLAMP  = 16'h0128;
  localparam logic [15:0] ADDR_CNT_CHIRP_OOW  = 16'h0129;
  localparam logic [15:0] ADDR_CNT_CPW_CODE0  = 16'h012A;
  // RSV/裁地址（读 0/写拒·reg_file 按 RSV 处置·pkg 不定义常量防误用）：
  //   0x010C..0x010F（BASE 勘误余址）·0x0119（RSV）·0x011A/0x011B（ARR_CTRL/ARR_STATUS·v0.8 裁）
  //   0x011E/0x011F（ARR_ADDR·v0.9 裁）·0x012B..0x012F（RSV）·0x0130..0x013F（ARR_DATA·v0.9 裁）

  // MDR_STAT(0x0126) 位（ICD §6·粘滞组 bit2..5/8/10 写 0 清·只读位 bit0/1/6/7/9 与 RSV 位写值忽略）
  localparam int unsigned MS_BIT_READY      = 0;  // 就绪（联动 MCU_STAT_1·MDR-53）
  localparam int unsigned MS_BIT_BLANK_ACT  = 1;  // 超时消隐生效中（01 册）
  localparam int unsigned MS_BIT_FREQ_REJ   = 2;  // 频窗拒写粘滞（01 册）
  localparam int unsigned MS_BIT_PWR_CLAMP  = 3;  // 功率钳位粘滞（01 册）
  localparam int unsigned MS_BIT_CHIRP_OOW  = 4;  // chirp 越窗停步粘滞（13 册）
  localparam int unsigned MS_BIT_CPW_CODE0  = 5;  // CPW 码 0 拒绝粘滞（13 册）
  localparam int unsigned MS_BIT_TRIG_ACT   = 6;  // TRIG 归一化有效态镜像 X∨Y（拍板㉚④·顶层 §5.4.2）
  localparam int unsigned MS_BIT_SYNC_ACT   = 7;  // SYNC 归一化有效态镜像 X∨Y
  localparam int unsigned MS_BIT_CHIRP_ACT  = 8;  // chirp 活动粘滞（事后审计面·13 册）
  localparam int unsigned MS_BIT_ARR_NULL   = 9;  // 未装阵/Null 防护（复位 1·ARR_VER 写入自清·拍板⑳）
  localparam int unsigned MS_BIT_PART_CFG_D = 10; // part_cfg_default 粘滞（v0.14 拍板㉛②·arr_cfg_strobe 路径）

  // PROT_EN(0x0118) 位（拍板㉔-一1·三保护独立投退）
  localparam int unsigned PE_BIT_VSWR   = 0; // 联动 RF_FB_EN
  localparam int unsigned PE_BIT_OT     = 1;
  localparam int unsigned PE_BIT_VOLT   = 2; // 电压类（母线欠压＋过压）

  // ------------------------------------------------------------------
  // 域校验常量（DD §4.3.2 冻结·reg_file 写门链与联仿断言共用）
  // ------------------------------------------------------------------
  localparam logic [31:0] P_FTW20_MASK  = 32'h000F_FFFF; // FTW20 载于 u32 低 20 位·高 12 位须 0（拍板㉛⑤）
  localparam logic [15:0] P_ACW14_MASK  = 16'h3FFF;      // ACW14 码域 [15:14] 须 00（ICD §6「ACW14 码」）
  localparam logic [15:0] P_PROT_EN_MASK = 16'h0007;     // PROT_EN 仅 [2:0] 定义·[15:3] 非 0 拒写
  localparam int unsigned P_GAIN_MAX       = 15;   // MDR_FM_GAIN 0..15
  localparam int unsigned P_BLANK_TMO_MIN  = 30;   // MDR_BLANK_TMO_S 域下沿（秒）
  localparam int unsigned P_BLANK_TMO_MAX  = 3600; // 域上沿

  // ------------------------------------------------------------------
  // 调试窗（ICD §7＝D-01..D-15 逐字承旧·地址族 0x0040..0x005F·目标 1 SRAM 裁）
  // ------------------------------------------------------------------
  localparam logic [15:0] ADDR_DBG_EN        = 16'h0040;
  localparam logic [15:0] ADDR_DBG_STATE     = 16'h0041;
  localparam logic [15:0] ADDR_DBG_TARGET    = 16'h0042;
  localparam logic [15:0] ADDR_DBG_ADDR_HI   = 16'h0043;
  localparam logic [15:0] ADDR_DBG_ADDR_LO   = 16'h0044;
  localparam logic [15:0] ADDR_DBG_LEN       = 16'h0045;
  localparam logic [15:0] ADDR_DBG_CMD       = 16'h0046;
  localparam logic [15:0] ADDR_DBG_STATUS    = 16'h0047;
  localparam logic [15:0] ADDR_DBG_ERR       = 16'h0048;
  localparam logic [15:0] ADDR_DBG_CAPS      = 16'h0049;
  localparam logic [15:0] ADDR_DBG_DATA0     = 16'h0050; // DBG_DATA 连续块首址（承旧 D-15 布局）
  localparam logic [15:0] ADDR_DBG_DATA_LAST = 16'h006F; // 窗末＝32×u16＝64 B（0x0050..0x006F·旧 ICD「09」冻行＋04 册 §9.1 DBG_DATA[0..31]·xvlog 编译轮勘正补）
  localparam logic [15:0] DBG_EN_KEY         = 16'hA55A; // 门闩字（承旧 D-01）
  // DBG_TARGET（承旧·目标 1 SRAM 裁＝DBG_CAPS bit0=0·白名单外拒绝；目标 2 区号细表＝01 册定谳点）
  localparam logic [15:0] DBG_TGT_SRAM   = 16'd1; // 裁（保留码值仅作拒绝判据·DD §7.4）
  localparam logic [15:0] DBG_TGT_BRAM   = 16'd2; // 补偿阵 X/Y 体窥视
  localparam logic [15:0] DBG_TGT_AD9910 = 16'd3; // 仅白名单寄存器（地址与字节长度真源＝01 册·禁抄示意地址）
  localparam logic [15:0] DBG_TGT_DSA    = 16'd4; // 衰减码 7 bit（0x7F 最大衰减）
  localparam logic [15:0] DBG_CAPS_WORD  = 16'h000E; // bit0 SRAM=0（裁）·bit1 BRAM·bit2 AD9910·bit3 DSA
  // 通道选在 ADDR_HI（禁止把轴塞进 TARGET·承旧）
  localparam logic [15:0] DBG_AXIS_X  = 16'd1;
  localparam logic [15:0] DBG_AXIS_Y  = 16'd2;
  localparam logic [15:0] DBG_AXIS_XY = 16'd3; // 仅 DSA·AD9910 禁止
  // DBG_CMD（承旧 D 族）
  localparam logic [15:0] DBG_CMD_READ  = 16'd1;
  localparam logic [15:0] DBG_CMD_WRITE = 16'd2;
  localparam logic [15:0] DBG_CMD_ABORT = 16'd3;
  localparam logic [15:0] DBG_CMD_IOU   = 16'd4; // 公共同源 IO_UPDATE（D-11）
  localparam logic [15:0] DBG_STATUS_BUSY = 16'd1;
  localparam logic [15:0] DBG_STATUS_FAIL = 16'd3;
  // DBG_ERR（承旧 ICD「09」码族）
  localparam logic [15:0] DBG_ERR_NOT_EN     = 16'd1;
  localparam logic [15:0] DBG_ERR_BAD_TARGET = 16'd2;
  localparam logic [15:0] DBG_ERR_OOB        = 16'd3;
  localparam logic [15:0] DBG_ERR_BUSY       = 16'd4;
  localparam logic [15:0] DBG_ERR_DDS_TO     = 16'd5;
  localparam logic [15:0] DBG_ERR_LEN        = 16'd6;

  // ------------------------------------------------------------------
  // 定向交接建立窗（DD §4.2 P_T_SETTLE_MUX·10 册 v0.3 口径 250 ns——2 SCK@8 MHz 与 250 ns 取大）
  // ------------------------------------------------------------------
  localparam int unsigned P_T_SETTLE_MUX_CYC = 25; // @clk_sys 100 MHz＝250 ns

endpackage
