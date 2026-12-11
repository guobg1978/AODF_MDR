// fpga_mbx_reg_file.sv
// 职责：MDR 地图寄存器文件——译码/INIT 从口写拒/静态域校验/命令副作用/位图汇编/u_arr 私有 strobe 口/DBG 窗受理
//       （DD_FPGA-04 v0.8 §4.3 全章＋§7.3 提交序五步·字节真源＝ICD-MBX v0.14 §5/§6）
// 模块主名：fpga_mbx_reg_file
// MDR 线全新写（底材＝旧仓 fpga_mbx_reg_file.sv @d06fd7c MOT 宽表仅作结构参照·非逐字·登记＝治理册 §6 v1.26）
// 结构承旧分工：DBG 窗寄存器＋门闩受理在本件·执行 FSM（DG_FSM＋超时）在 fpga_dds_dbg_proxy（dbg_* 握手）
// 默认值常量（构建参数·真源锚）：BASE_FTW=0x2B852000〔01 册 P_FTW_BOOT 定谳·170 MHz 吸附〕；
//   包络 130/210 MHz 码＝round(f×2^20/1e9)＝0x2147B/0x35C29〔round-to-nearest 实锤＝01 册 178258 格〕；
//   FM_GAIN=12/PWR_MAX=0x3FFF/BLANK_TMO_S=30（开发构建·量产 600＝MDR-02 矩阵构建参数）
// 申报面（集成轮对表）：MAINT_STATE 粗映射值表／CTRL 终拒回馈口／FRAME_STATUS 细目归并（slave 单线）
// 日期：2026-12-11

module fpga_mbx_reg_file
  import fpga_mbx_pkg::*;
(
  input  logic        clk_sys,
  input  logic        rst_n,
  // ---- 从口字节接口（spi_slave 承旧清单）----
  input  logic        sl_hdr_valid,
  input  logic [7:0]  sl_cmd,
  input  logic [15:0] sl_addr,
  input  logic [7:0]  sl_len,
  input  logic        sl_wr_strobe,
  input  logic [7:0]  sl_wr_data,
  input  logic        sl_rd_strobe,
  output logic [7:0]  sl_rd_data,
  output logic        sl_access_nack,
  input  logic        sl_frame_err,          // slave 帧错电平（帧边界自清·本件沿捕获）
  input  logic [2:0]  sl_err_kind_i,         // 帧错类：0=非法命令/1=奇·超 LEN/3=撤 CS/4=nack 期（细目即时捕获）·TB 备料轮补
  // ---- TOP 镜像入（DD §6.1）----
  input  logic [7:0]  fpga_state,
  input  logic        global_mute,
  input  logic        busy_force,
  input  logic        ready,
  input  logic        df_req_level,
  input  logic [1:0]  own_code,
  // ---- FLT 镜像（DD §6.2）----
  input  logic [15:0] fault_latch_bits,
  input  logic [15:0] fault_code,
  input  logic        rf_enable,
  input  logic [1:0]  fuse_sense_i,          // 0x007F 值源（FLT·ICD §5）
  // ---- MDR_STAT/CNT 源（01/13 册·每位置唯一来源口·DD §4.3.4）----
  input  logic        stat_blank_act,        // bit1 电平（01 册）
  input  logic        stat_freq_rej,         // bit2 事件脉冲（01 册）
  input  logic        stat_pwr_clamp,        // bit3 事件脉冲（01 册）
  input  logic        stat_chirp_oow,        // bit4 事件脉冲（13 册）
  input  logic        stat_cpw_code0,        // bit5 事件脉冲（13 册）
  input  logic        stat_trig_act,         // bit6 电平（01 册归一化有效态）
  input  logic        stat_sync_act,         // bit7 电平
  input  logic        stat_chirp_act,        // bit8 事件脉冲（13 册·粘滞）
  input  logic        cnt_chirp_oow_inc,     // CNT_CHIRP_OOW 计数脉冲（13 册）
  input  logic        cnt_cpw_code0_inc,     // CNT_CPW_CODE0 计数脉冲
  input  logic [19:0] last_ftw_x, last_ftw_y, // LAST_FTW 影子（01 册 hold-last）
  input  logic [13:0] last_acw_x, last_acw_y, // LAST_ACW 影子
  // ---- u_arr 私有 strobe（DD §4.3.5·绕门链·物理分叉）----
  input  logic        arr_ver_strobe,        // ARR_VER/ARR_CRC 回填＋bit9 自清
  input  logic [15:0] arr_ver_data,
  input  logic [15:0] arr_crc_data,
  input  logic        arr_cfg_strobe,        // PART_CFG 回装/回默认（校验败→全默认＋bit10）
  input  logic        cfg_part_default,      // 校验败/擦除态指示（STOR §4）
  input  logic [15:0] cfg_blank_tmo,
  input  logic [31:0] cfg_base_ftw_x, cfg_base_ftw_y,
  input  logic [3:0]  cfg_fm_gain,
  input  logic [31:0] cfg_freq_min, cfg_freq_max,
  input  logic [13:0] cfg_pwr_max_x, cfg_pwr_max_y,
  // ---- 会话镜像入（寄存器面值源·u_mbx 互联·申报补口）----
  input  logic [15:0] maint_err_i,           // MAINT_ERR(0x0022) 值源
  input  logic [15:0] notify_status_i,       // NOTIFY_STATUS(0x0024) 值源
  // ---- 错误事件展宽入（ERR_FLAGS 置位源·DD §4.2 ③/§4.3.3/§4.4）----
  input  logic        evt_df_req_illegal,    // steer df_req_reject（互联展宽）
  input  logic        evt_maint_reject,      // TOP 终拒回馈（互联展宽·本地预判另计）
  input  logic        evt_debug_reject,      // dbg_proxy 拒绝（互联展宽）
  // ---- DBG 执行握手（承旧分工·dbg_proxy 对接）----
  output logic        dbg_req_o,
  output logic        dbg_wr_o,
  output logic        dbg_iou_o,
  output logic [15:0] dbg_target_o,
  output logic [15:0] dbg_addr_hi_o,
  output logic [15:0] dbg_addr_lo_o,
  output logic [15:0] dbg_len_o,
  output logic [15:0] dbg_d0_o, dbg_d1_o, dbg_d2_o, dbg_d3_o,
  input  logic        dbg_done_i,
  input  logic        dbg_ok_i,
  input  logic [15:0] dbg_err_i,
  input  logic [63:0] dbg_rdata_i,
  output logic        dbg_active_o,          // 门闩生效电平（dbg_en_q·dbg_proxy 强制退调监视＋01 册 dbg_en 直通）
  // ---- 命令请求出（DD §6.1）----
  output logic        req_maint,
  output logic        allow_recover,
  output logic        mute_soft,
  output logic        fault_clear_req,
  // ---- 软控组出→01 册（整组锁存·翻转沿＝锁存事件）----
  output logic        mdr_ctrl_mode,
  output logic [19:0] soft_ftw_x, soft_ftw_y,
  output logic [13:0] soft_acw_x, soft_acw_y,
  output logic        soft_latch_tgl,
  // ---- 配置包络组出→01 册（原子对提交后更新·BASE＝吸附值）----
  output logic [31:0] mdr_base_ftw_x, mdr_base_ftw_y,
  output logic [3:0]  mdr_fm_gain,
  output logic [31:0] mdr_freq_min, mdr_freq_max,
  output logic [13:0] mdr_pwr_max_x, mdr_pwr_max_y,
  output logic [15:0] mdr_blank_tmo_s,
  // ---- 投退面出（互联消费＝FLT 门控〔05 册〕·申报补口）----
  output logic [15:0] prot_en_o,
  output logic [15:0] rf_fb_en_o
);

  // ------------------------------------------------------------------
  // 构建默认常量（本地·pkg 不预置防双真源）
  // ------------------------------------------------------------------
  localparam logic [31:0] P_BASE_FTW_RST  = 32'h2B85_2000; // 01 册 P_FTW_BOOT（170 MHz 吸附·178258 格）
  localparam logic [31:0] P_ENV_MIN_CODE  = 32'h0002_147B; // 130 MHz round 码（136315 格）
  localparam logic [31:0] P_ENV_MAX_CODE  = 32'h0003_5C29; // 210 MHz round 码（220201 格）
  localparam logic [3:0]  P_FM_GAIN_RST   = 4'd12;
  localparam logic [13:0] P_PWR_MAX_RST   = 14'h3FFF;
  localparam logic [15:0] P_BLANK_TMO_RST = 16'd30;        // 开发构建；量产 release 构建＝600

  // CTW32 名义值→2^12 格吸附（round-to-nearest＝01 册 178258 格实锤·吸附值回读同源）
  function automatic logic [31:0] ctw_snap(input logic [31:0] v);
    ctw_snap = {v[31:12], 12'h0} + ((v[11]) ? 32'h0000_1000 : 32'h0);
  endfunction

  // ------------------------------------------------------------------
  // 工作寄存器
  // ------------------------------------------------------------------
  logic [15:0] ctrl_arg0_q, ctrl_status_q;
  logic [15:0] maint_cmd_q;
  logic [15:0] rf_fb_en_q, prot_en_q;
  logic        ctrl_mode_q;
  logic [31:0] soft_ftw_x_q, soft_ftw_y_q;
  logic [15:0] soft_acw_x_q, soft_acw_y_q;
  logic        latch_tgl_q;
  logic [31:0] base_ftw_x_q, base_ftw_y_q;
  logic [3:0]  fm_gain_q;
  logic [31:0] freq_min_q, freq_max_q;
  logic [15:0] pwr_max_x_q, pwr_max_y_q;
  logic [15:0] blank_tmo_q;
  logic [15:0] arr_crc_q, arr_ver_q;
  logic [15:0] frame_status_q;   // [7:0] 粘滞标志·[15:8] 帧错计数（饱和）
  logic [15:0] err_flags_q;
  logic [15:0] notify_cmd_q;
  logic        arr_null_q;        // MDR_STAT bit9（复位 1·ARR_VER strobe 清）
  logic        part_cfg_def_q;    // bit10 粘滞
  logic        st_freq_rej_q, st_pwr_clamp_q, st_chirp_oow_q, st_cpw_code0_q, st_chirp_act_q;
  logic [15:0] cnt_freq_rej_q, cnt_pwr_clamp_q, cnt_chirp_oow_q, cnt_cpw_code0_q;
  logic [15:0] hb_cnt_q;
  logic [1:0]  fuse_sense_q;
  // DBG 窗
  logic [15:0] dbg_target_q, dbg_addr_hi_q, dbg_addr_lo_q, dbg_len_q;
  logic [15:0] dbg_status_q, dbg_err_q;
  logic        dbg_en_q;
  logic        dbg_rej_q;    // 拒绝进入粘滞（ICD D-03·DBG_STATE=2 承旧语义）
  logic [15:0] dbg_data_q [0:31]; // DBG_DATA 32×u16 窗（0x0050..0x006F·旧 ICD「09」冻行·04 册 §9.1 DBG_DATA[0..31]）
  integer      di;               // 窗复位循环索引
  // 写路径 FSM
  logic [15:0] wr_addr_q;
  logic        wr_phase_q;   // 0=待低字节 1=待高字节（每寄存器小端·低字节先）
  logic        wr_ready_q;   // 一字拼齐·次拍生效（生效拍 addr 未递增·域校验用真实地址）
  logic [15:0] wr_word_q;
  logic        wr_cmd_rd_q, wr_cmd_wr_q;
  // u32 对装暂存（DD §7.3 ⑤）
  logic [15:0] pair_lo_q;
  logic        pair_pend_q;
  // 读路径
  logic [15:0] rd_addr_q;
  logic        rd_phase_q;
  logic        rd_active_q;
  // 命令缓冲
  logic        clr_fault_pend_q;
  logic        frame_err_seen;

  // ------------------------------------------------------------------
  // 从口写路径 FSM：低字节拍→高字节拍→一字生效拍（生效拍用未递增地址判与分发）
  // ------------------------------------------------------------------
  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      wr_addr_q <= 16'h0; wr_phase_q <= 1'b0; wr_ready_q <= 1'b0; wr_word_q <= 16'h0;
      wr_cmd_rd_q <= 1'b0; wr_cmd_wr_q <= 1'b0;
    end else begin
      if (sl_hdr_valid) begin
        wr_addr_q  <= sl_addr;
        wr_phase_q <= 1'b0;
        wr_ready_q <= 1'b0;
        wr_cmd_rd_q  <= (sl_cmd == CMD_READ);
        wr_cmd_wr_q  <= (sl_cmd == CMD_WRITE);
      end else if (sl_wr_strobe) begin
        if (!wr_phase_q) begin
          wr_word_q[7:0] <= sl_wr_data;
          wr_phase_q     <= 1'b1;
        end else begin
          wr_word_q[15:8] <= sl_wr_data;
          wr_ready_q      <= 1'b1;               // 次拍生效·addr 相位均不动
        end
      end else if (wr_ready_q) begin
        wr_addr_q  <= wr_addr_q + 16'd1;         // 生效拍尾递增到下一字
        wr_phase_q <= 1'b0;
        wr_ready_q <= 1'b0;
      end
    end
  end

  // 一字生效拍标志（wr_ready_q 采样拍·与主寄存器块同步消费）
  wire wr_word_v = wr_ready_q;

  // ------------------------------------------------------------------
  // 域校验＋门链判定（组合·针对生效拍 wr_addr_q/wr_word_q）
  // u32 低/高字判＝显式地址比较（SOFT_FTW 奇起·BASE/FREQ 偶起·禁奇偶推算）
  // ------------------------------------------------------------------
  logic [15:0] wa;
  logic [15:0] ww;
  assign wa = wr_addr_q;
  assign ww = wr_word_q;
  logic [31:0] pair_full;
  assign pair_full = {ww, pair_lo_q};

  logic dom_ok, gate_ok, wr_target_w, is_u32_lo, is_u32_hi;
  always_comb begin
    dom_ok = 1'b1; gate_ok = 1'b1; wr_target_w = 1'b0;
    is_u32_lo = 1'b0; is_u32_hi = 1'b0;
    unique case (wa)
      ADDR_CTRL_ARG0, ADDR_NOTIFY_CMD: wr_target_w = 1'b1;
      ADDR_MAINT_CMD:                  wr_target_w = 1'b1;
      ADDR_CTRL_CMD:                   wr_target_w = 1'b1;
      ADDR_RF_FB_EN: begin
        wr_target_w = 1'b1;
        if ((fpga_state == ST_MAINT) || (fpga_state == ST_DFLASH_BORROW)) gate_ok = 1'b0; // 会话中写拒
        if ((ww & ~16'h0003) != 16'h0) dom_ok = 1'b0;                                     // 值域 0..3
      end
      ADDR_MDR_CTRL_MODE: begin
        wr_target_w = 1'b1;
        if ((ww != 16'h0000) && (ww != 16'h0001)) dom_ok = 1'b0;   // 仅 0/1
        if (ctrl_mode_q && (ww == 16'h0000)) dom_ok = 1'b0;        // 1→0 拒（仅断电）
      end
      ADDR_SOFT_FTW_X: begin wr_target_w = 1'b1; is_u32_lo = 1'b1; end        // 0x0101 低字→仅暂存
      (ADDR_SOFT_FTW_X+16'd1): begin
        wr_target_w = 1'b1; is_u32_hi = 1'b1;                                  // 0x0102 高字→对装校验提交
        // 域判挂 pair_pend（TB 备料轮勘正＝暂存失效面〔新帧作废〕静默不误报·§7.3⑤）
        if (pair_pend_q && ((pair_full & ~P_FTW20_MASK) != 32'h0)) dom_ok = 1'b0;  // 高 12 位须 0（拍板㉛⑤）
      end
      ADDR_SOFT_FTW_Y: begin wr_target_w = 1'b1; is_u32_lo = 1'b1; end        // 0x0103
      (ADDR_SOFT_FTW_Y+16'd1): begin
        wr_target_w = 1'b1; is_u32_hi = 1'b1;                                  // 0x0104
        if (pair_pend_q && ((pair_full & ~P_FTW20_MASK) != 32'h0)) dom_ok = 1'b0;
      end
      ADDR_SOFT_ACW_X, ADDR_SOFT_ACW_Y: begin
        wr_target_w = 1'b1;
        if ((ww & ~P_ACW14_MASK) != 16'h0) dom_ok = 1'b0;                      // [15:14] 须 00
      end
      ADDR_SOFT_LATCH_CMD: wr_target_w = 1'b1;                                 // 写 1 触发·自复位
      ADDR_MDR_BASE_FTW_X: begin wr_target_w = 1'b1; is_u32_lo = 1'b1; end     // 0x0108
      (ADDR_MDR_BASE_FTW_X+16'd1): begin wr_target_w = 1'b1; is_u32_hi = 1'b1; end // 0x0109·CTW32 全宽
      ADDR_MDR_BASE_FTW_Y: begin wr_target_w = 1'b1; is_u32_lo = 1'b1; end     // 0x010A
      (ADDR_MDR_BASE_FTW_Y+16'd1): begin wr_target_w = 1'b1; is_u32_hi = 1'b1; end // 0x010B
      ADDR_MDR_FM_GAIN: begin
        wr_target_w = 1'b1;
        if ((ww & ~16'h000F) != 16'h0) dom_ok = 1'b0;                          // 0..15
      end
      ADDR_MDR_FREQ_MIN: begin wr_target_w = 1'b1; is_u32_lo = 1'b1; end       // 0x0111 低字仅暂存
      (ADDR_MDR_FREQ_MIN+16'd1): begin
        wr_target_w = 1'b1; is_u32_hi = 1'b1;                                  // 0x0112 对装校验
        if (pair_pend_q && (((pair_full < P_ENV_MIN_CODE) || (pair_full > P_ENV_MAX_CODE)) ||
                            (pair_full >= freq_max_q))) dom_ok = 1'b0;         // 域＋MIN<MAX（对已提交值判·暂存失效面静默）
      end
      ADDR_MDR_FREQ_MAX: begin wr_target_w = 1'b1; is_u32_lo = 1'b1; end       // 0x0113
      (ADDR_MDR_FREQ_MAX+16'd1): begin
        wr_target_w = 1'b1; is_u32_hi = 1'b1;                                  // 0x0114
        if (pair_pend_q && (((pair_full < P_ENV_MIN_CODE) || (pair_full > P_ENV_MAX_CODE)) ||
                            (pair_full <= freq_min_q))) dom_ok = 1'b0;         // 域＋MAX>MIN
      end
      ADDR_MDR_PWR_MAX_X, ADDR_MDR_PWR_MAX_Y: begin
        wr_target_w = 1'b1;
        if ((ww & ~P_ACW14_MASK) != 16'h0) dom_ok = 1'b0;                      // ACW14 [15:14] 须 00
      end
      ADDR_MDR_BLANK_TMO_S: begin
        wr_target_w = 1'b1;
        if ((ww < P_BLANK_TMO_MIN[15:0]) || (ww > P_BLANK_TMO_MAX[15:0])) dom_ok = 1'b0;
      end
      ADDR_PROT_EN: begin
        wr_target_w = 1'b1;
        if ((ww & ~P_PROT_EN_MASK) != 16'h0) dom_ok = 1'b0;                    // [15:3] 非 0 拒
      end
      ADDR_FRAME_STATUS, ADDR_ERR_FLAGS: wr_target_w = 1'b1;                   // W0C 写 0 清
      ADDR_MDR_STAT, ADDR_CNT_FREQ_REJ, ADDR_CNT_PWR_CLAMP,
      ADDR_CNT_CHIRP_OOW, ADDR_CNT_CPW_CODE0:
        wr_target_w = 1'b1;                                                    // W0C 写 0 清（ICD §6·TB 备料轮勘正补臂）
      ADDR_DBG_EN, ADDR_DBG_TARGET, ADDR_DBG_ADDR_HI, ADDR_DBG_ADDR_LO, ADDR_DBG_LEN,
      ADDR_DBG_CMD:
        wr_target_w = 1'b1;                                                    // DBG 窗（受理条件在副作用段）
      default: wr_target_w = 1'b0;                                             // RSV/只读/裁址
    endcase
    // DBG_DATA 32×u16 窗（0x0050..0x006F）：范围段可写（case 显式枚举外·xvlog 勘正轮补；
    //   TB 备料轮勘正＝判址改用生效字地址 wa〔原 sl_addr 帧首址——跨窗多字写帧会把窗外字误放行/窗内字误拒〕）
    if ((wa >= ADDR_DBG_DATA0) && (wa <= ADDR_DBG_DATA_LAST)) wr_target_w = 1'b1;
  end

  // INIT 从口写拒辖域（DD §8 ⑤·从口写事务仅·私有 strobe 旁路）
  logic init_wr_reject;
  assign init_wr_reject = (fpga_state == ST_INIT);

  // 门链裁决（DD §7.3 ①序：INIT 写拒→域校验→专用门控→RSV/只读）
  logic wr_exec, wr_dom_rej, wr_nack;
  always_comb begin
    wr_exec    = 1'b0;
    wr_dom_rej = 1'b0;
    wr_nack    = 1'b0;
    if (wr_word_v) begin
      if (init_wr_reject)   wr_nack    = 1'b1;  // INIT 从口写拒·保持前值（语义 nack·bit5）
      else if (!wr_target_w) wr_nack   = 1'b1;  // RSV/只读/图外越界·语义拒（bit5）
      else if (!dom_ok)      wr_dom_rej = 1'b1; // 域外拒·保持前值（bit4）
      else if (!gate_ok)     wr_dom_rej = 1'b1; // 专用门控拒（RF_FB_EN 会话窗）·同域外回错面
      else                   wr_exec    = 1'b1;
    end
  end

  // 读越界判（图＝0x0000..0x0080＋0x0100..0x013F·图内未枚举＝RSV 读 0 不 nack·图外＝越界）
  function automatic logic addr_in_map(input logic [15:0] a);
    addr_in_map = (a <= 16'h0080) || ((a >= 16'h0100) && (a <= 16'h013F));
  endfunction

  // ------------------------------------------------------------------
  // 位图汇编（每位置唯一来源口·DD §4.3.4）
  // ------------------------------------------------------------------
  logic [15:0] status0_asm;
  logic [15:0] mdr_stat_asm;
  always_comb begin
    status0_asm = 16'h0;
    status0_asm[STAT0_BIT_FLASH_MAINT] = (fpga_state == ST_DFLASH_BORROW) || (own_code == OWN_MCU_FLASH);
    status0_asm[STAT0_BIT_BUSY]        = busy_force;
    status0_asm[STAT0_BIT_BLANK]       = global_mute;
    status0_asm[STAT0_BIT_RF_EN]       = rf_enable;
    status0_asm[STAT0_BIT_DF_GRANT]    = df_req_level;
    status0_asm[STAT0_BIT_MAINT_SESS]  = (fpga_state == ST_MAINT) || (fpga_state == ST_DFLASH_BORROW) ||
                                         (fpga_state == ST_DEBUG);
    mdr_stat_asm = 16'h0;
    mdr_stat_asm[MS_BIT_READY]      = ready;
    mdr_stat_asm[MS_BIT_BLANK_ACT]  = stat_blank_act;
    mdr_stat_asm[MS_BIT_FREQ_REJ]   = st_freq_rej_q;
    mdr_stat_asm[MS_BIT_PWR_CLAMP]  = st_pwr_clamp_q;
    mdr_stat_asm[MS_BIT_CHIRP_OOW]  = st_chirp_oow_q;
    mdr_stat_asm[MS_BIT_CPW_CODE0]  = st_cpw_code0_q;
    mdr_stat_asm[MS_BIT_TRIG_ACT]   = stat_trig_act;
    mdr_stat_asm[MS_BIT_SYNC_ACT]   = stat_sync_act;
    mdr_stat_asm[MS_BIT_CHIRP_ACT]  = st_chirp_act_q;
    mdr_stat_asm[MS_BIT_ARR_NULL]   = arr_null_q;
    mdr_stat_asm[MS_BIT_PART_CFG_D] = part_cfg_def_q;
  end

  // MAINT_STATE 会话粗映射（值表随 u_mbx 集成轮与 00 册对表·申报面）
  function automatic logic [15:0] maint_state_map();
    if (fpga_state == ST_MAINT)              maint_state_map = 16'd1;
    else if (fpga_state == ST_DFLASH_BORROW) maint_state_map = 16'd2;
    else                                     maint_state_map = 16'd0;
  endfunction

  // ------------------------------------------------------------------
  // 读字选择（分级译码·地址段小表；图内未枚举＝RSV 读 0·图外＝越界）
  // ------------------------------------------------------------------
  logic [15:0] rd_word;
  logic        rd_oob;
  always_comb begin
    rd_oob = 1'b0;
    unique case (rd_addr_q)
      ADDR_MBX_VER:            rd_word = P_MBX_VER;
      ADDR_MBX_MAGIC:          rd_word = P_MBX_MAGIC;
      ADDR_FPGA_STATE:         rd_word = {8'h0, fpga_state};
      ADDR_STATUS0:            rd_word = status0_asm;
      ADDR_FAULT_LATCH:        rd_word = fault_latch_bits;
      ADDR_FAULT_CODE:         rd_word = fault_code;
      ADDR_PRODUCT_ID:         rd_word = P_PRODUCT_ID;
      ADDR_HB_CNT:             rd_word = hb_cnt_q;
      ADDR_FRAME_STATUS:       rd_word = frame_status_q;
      ADDR_ERR_FLAGS:          rd_word = err_flags_q;
      ADDR_CTRL_CMD:           rd_word = 16'h0;                  // 写后自清·读 0
      ADDR_CTRL_ARG0:          rd_word = ctrl_arg0_q;
      ADDR_CTRL_STATUS:        rd_word = ctrl_status_q;
      ADDR_MAINT_CMD:          rd_word = maint_cmd_q;
      ADDR_MAINT_STATE:        rd_word = maint_state_map();
      ADDR_MAINT_ERR:          rd_word = maint_err_i;
      ADDR_NOTIFY_CMD:         rd_word = notify_cmd_q;
      ADDR_NOTIFY_STATUS:      rd_word = notify_status_i;
      ADDR_RF_FB_EN:           rd_word = rf_fb_en_q;
      ADDR_FUSE_SENSE:         rd_word = {14'h0, fuse_sense_q};
      ADDR_MDR_CTRL_MODE:      rd_word = {15'h0, ctrl_mode_q};
      ADDR_SOFT_FTW_X:         rd_word = soft_ftw_x_q[15:0];
      (ADDR_SOFT_FTW_X+16'd1): rd_word = soft_ftw_x_q[31:16];
      ADDR_SOFT_FTW_Y:         rd_word = soft_ftw_y_q[15:0];
      (ADDR_SOFT_FTW_Y+16'd1): rd_word = soft_ftw_y_q[31:16];
      ADDR_SOFT_ACW_X:         rd_word = soft_acw_x_q;
      ADDR_SOFT_ACW_Y:         rd_word = soft_acw_y_q;
      ADDR_SOFT_LATCH_CMD:     rd_word = 16'h0;                  // 自复位·读 0
      ADDR_MDR_BASE_FTW_X:     rd_word = base_ftw_x_q[15:0];     // 吸附值回读同源
      (ADDR_MDR_BASE_FTW_X+16'd1): rd_word = base_ftw_x_q[31:16];
      ADDR_MDR_BASE_FTW_Y:     rd_word = base_ftw_y_q[15:0];
      (ADDR_MDR_BASE_FTW_Y+16'd1): rd_word = base_ftw_y_q[31:16];
      ADDR_MDR_FM_GAIN:        rd_word = {12'h0, fm_gain_q};
      ADDR_MDR_FREQ_MIN:       rd_word = freq_min_q[15:0];
      (ADDR_MDR_FREQ_MIN+16'd1): rd_word = freq_min_q[31:16];
      ADDR_MDR_FREQ_MAX:       rd_word = freq_max_q[15:0];
      (ADDR_MDR_FREQ_MAX+16'd1): rd_word = freq_max_q[31:16];
      ADDR_MDR_PWR_MAX_X:      rd_word = pwr_max_x_q;
      ADDR_MDR_PWR_MAX_Y:      rd_word = pwr_max_y_q;
      ADDR_MDR_BLANK_TMO_S:    rd_word = blank_tmo_q;
      ADDR_PROT_EN:            rd_word = prot_en_q;
      ADDR_ARR_CRC:            rd_word = arr_crc_q;
      ADDR_ARR_VER:            rd_word = arr_ver_q;
      ADDR_MDR_LAST_FTW_X:     rd_word = {12'h0, last_ftw_x};
      (ADDR_MDR_LAST_FTW_X+16'd1): rd_word = 16'h0;              // FTW20 u32 高字读 0（影子 20 位）
      ADDR_MDR_LAST_FTW_Y:     rd_word = {12'h0, last_ftw_y};
      (ADDR_MDR_LAST_FTW_Y+16'd1): rd_word = 16'h0;
      ADDR_MDR_LAST_ACW_X:     rd_word = {2'h0, last_acw_x};
      ADDR_MDR_LAST_ACW_Y:     rd_word = {2'h0, last_acw_y};
      ADDR_MDR_STAT:           rd_word = mdr_stat_asm;
      ADDR_CNT_FREQ_REJ:       rd_word = cnt_freq_rej_q;
      ADDR_CNT_PWR_CLAMP:      rd_word = cnt_pwr_clamp_q;
      ADDR_CNT_CHIRP_OOW:      rd_word = cnt_chirp_oow_q;
      ADDR_CNT_CPW_CODE0:      rd_word = cnt_cpw_code0_q;
      ADDR_DBG_EN:             rd_word = {15'h0, dbg_en_q};
      ADDR_DBG_STATE:          rd_word = dbg_en_q ? 16'd1 : (dbg_rej_q ? 16'd2 : 16'd0); // ICD 四值编码·忙 3 沿旧未实现（STATUS=1 承担执行中指示·申报面）
      ADDR_DBG_TARGET:         rd_word = dbg_target_q;
      ADDR_DBG_ADDR_HI:        rd_word = dbg_addr_hi_q;
      ADDR_DBG_ADDR_LO:        rd_word = dbg_addr_lo_q;
      ADDR_DBG_LEN:            rd_word = dbg_len_q;
      ADDR_DBG_CMD:            rd_word = 16'h0;
      ADDR_DBG_STATUS:         rd_word = dbg_status_q;
      ADDR_DBG_ERR:            rd_word = dbg_err_q;
      ADDR_DBG_CAPS:           rd_word = DBG_CAPS_WORD;
      default: rd_word = 16'h0;                                  // RSV/裁址读 0（ICD §5/§6）
    endcase
    // DBG_DATA 32×u16 窗读（0x0050..0x006F·减基址索引·承旧 D-15 布局·xvlog 勘正轮补）
    if ((rd_addr_q >= ADDR_DBG_DATA0) && (rd_addr_q <= ADDR_DBG_DATA_LAST))
      rd_word = dbg_data_q[rd_addr_q - ADDR_DBG_DATA0];
    if (!addr_in_map(rd_addr_q)) rd_oob = 1'b1;                  // 图外越界（读侧 nack→slave 记错）
  end

  // 读指针推进（strobe 拍＝请求下一字节·组合输出基于本拍相位值）
  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      rd_addr_q <= 16'h0; rd_phase_q <= 1'b0; rd_active_q <= 1'b0;
    end else begin
      if (sl_hdr_valid) begin
        rd_addr_q    <= sl_addr;
        rd_phase_q   <= 1'b0;
        rd_active_q  <= (sl_cmd == CMD_READ);
      end else if (sl_rd_strobe && rd_active_q) begin
        rd_phase_q <= ~rd_phase_q;
        if (!rd_phase_q) rd_addr_q <= rd_addr_q + 16'd1;         // 低字节 strobe 拍递进字
      end
    end
  end

  // 字节选择：低相位送低字节（小端）·读 strobe 在字节第 4 上升沿发出·slave 次拍装载
  assign sl_rd_data = rd_phase_q ? rd_word[15:8] : rd_word[7:0];
  // nack 合并：写门链语义拒＋读越界
  logic rd_oob_strobe;
  assign rd_oob_strobe = sl_rd_strobe && rd_oob && rd_active_q;
  assign sl_access_nack = wr_nack || rd_oob_strobe;

  // ------------------------------------------------------------------
  // 帧错沿捕获（slave 帧边界自清·本件 sticky 转存→FRAME_STATUS 细目）
  // ------------------------------------------------------------------
  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) frame_err_seen <= 1'b0;
    else if (sl_frame_err)      frame_err_seen <= 1'b1;
    else if (sl_hdr_valid)      frame_err_seen <= 1'b0;
  end

  // ------------------------------------------------------------------
  // 主寄存器块（写分发＋副作用＋strobe 通路＋DBG 受理）
  // ------------------------------------------------------------------
  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      ctrl_arg0_q <= 16'h0; ctrl_status_q <= 16'h0; maint_cmd_q <= 16'h0;
      rf_fb_en_q <= 16'h0003; prot_en_q <= 16'h0; ctrl_mode_q <= 1'b0;
      soft_ftw_x_q <= 32'h0; soft_ftw_y_q <= 32'h0;
      soft_acw_x_q <= 16'h0; soft_acw_y_q <= 16'h0;
      latch_tgl_q <= 1'b0;
      base_ftw_x_q <= P_BASE_FTW_RST; base_ftw_y_q <= P_BASE_FTW_RST;
      fm_gain_q <= P_FM_GAIN_RST;
      freq_min_q <= P_ENV_MIN_CODE; freq_max_q <= P_ENV_MAX_CODE;
      pwr_max_x_q <= P_PWR_MAX_RST; pwr_max_y_q <= P_PWR_MAX_RST;
      blank_tmo_q <= P_BLANK_TMO_RST;
      arr_crc_q <= 16'h0; arr_ver_q <= 16'h0;
      frame_status_q <= 16'h0; err_flags_q <= 16'h0;
      notify_cmd_q <= 16'h0;
      arr_null_q <= 1'b1; part_cfg_def_q <= 1'b0;
      st_freq_rej_q <= 1'b0; st_pwr_clamp_q <= 1'b0;
      st_chirp_oow_q <= 1'b0; st_cpw_code0_q <= 1'b0; st_chirp_act_q <= 1'b0;
      cnt_freq_rej_q <= 16'h0; cnt_pwr_clamp_q <= 16'h0;
      cnt_chirp_oow_q <= 16'h0; cnt_cpw_code0_q <= 16'h0;
      hb_cnt_q <= 16'h0; fuse_sense_q <= 2'b00;
      dbg_target_q <= 16'h0; dbg_addr_hi_q <= 16'h0; dbg_addr_lo_q <= 16'h0;
      dbg_len_q <= 16'h0; dbg_status_q <= 16'h0; dbg_err_q <= 16'h0; dbg_en_q <= 1'b0;
      dbg_rej_q <= 1'b0;
      for (di = 0; di < 32; di = di + 1) dbg_data_q[di] <= 16'h0;
      pair_lo_q <= 16'h0; pair_pend_q <= 1'b0;
      clr_fault_pend_q <= 1'b0;
      req_maint <= 1'b0; allow_recover <= 1'b0; mute_soft <= 1'b0;
      fault_clear_req <= 1'b0;
      dbg_req_o <= 1'b0; dbg_wr_o <= 1'b0; dbg_iou_o <= 1'b0;
      dbg_target_o <= 16'h0; dbg_addr_hi_o <= 16'h0; dbg_addr_lo_o <= 16'h0; dbg_len_o <= 16'h0;
      dbg_d0_o <= 16'h0; dbg_d1_o <= 16'h0; dbg_d2_o <= 16'h0; dbg_d3_o <= 16'h0;
    end else begin
      // ---- 独立事件面（不受门链辖·DD §4.3.5 精神＝私有通路物理分叉）----
      hb_cnt_q <= hb_cnt_q + 16'd1;
      fuse_sense_q <= fuse_sense_i;
      fault_clear_req <= 1'b0;
      dbg_req_o <= 1'b0; dbg_wr_o <= 1'b0; dbg_iou_o <= 1'b0;

      // MDR_STAT 粘滞事件＋CNT 计数（饱和不回绕·拍板㉛⑥）
      if (stat_freq_rej)  begin st_freq_rej_q <= 1'b1;  if (cnt_freq_rej_q  != 16'hFFFF) cnt_freq_rej_q  <= cnt_freq_rej_q  + 16'd1; end
      if (stat_pwr_clamp) begin st_pwr_clamp_q <= 1'b1; if (cnt_pwr_clamp_q != 16'hFFFF) cnt_pwr_clamp_q <= cnt_pwr_clamp_q + 16'd1; end
      if (stat_chirp_oow) st_chirp_oow_q <= 1'b1;
      if (stat_cpw_code0) st_cpw_code0_q <= 1'b1;
      if (stat_chirp_act) st_chirp_act_q <= 1'b1;
      if (cnt_chirp_oow_inc && (cnt_chirp_oow_q != 16'hFFFF)) cnt_chirp_oow_q <= cnt_chirp_oow_q + 16'd1;
      if (cnt_cpw_code0_inc && (cnt_cpw_code0_q != 16'hFFFF)) cnt_cpw_code0_q <= cnt_cpw_code0_q + 16'd1;

      // ERR_FLAGS 事件置位（粘滞 W0C）
      if (evt_df_req_illegal) err_flags_q[ERRFL_BIT_DF_REQ_ILLEGAL] <= 1'b1;
      if (evt_maint_reject)   err_flags_q[ERRFL_BIT_MAINT_REJECT]   <= 1'b1;
      if (evt_debug_reject)   err_flags_q[ERRFL_BIT_DEBUG_REJECT]   <= 1'b1;

      // 私有 strobe 通路（DD §4.3.5·绕门链直写·禁 INIT 全局封写）
      if (arr_ver_strobe) begin
        arr_ver_q  <= arr_ver_data;
        arr_crc_q  <= arr_crc_data;
        arr_null_q <= 1'b0;                                      // bit9 清除锚＝ARR_VER 写入（拍板⑳）
      end
      if (arr_cfg_strobe) begin
        if (cfg_part_default) begin
          // 校验败/擦除态→全字段回固件构建默认（安全侧·不复写 RSV）＋bit10 粘滞（拍板㉛②）
          blank_tmo_q   <= P_BLANK_TMO_RST;
          base_ftw_x_q  <= P_BASE_FTW_RST;  base_ftw_y_q <= P_BASE_FTW_RST;
          fm_gain_q     <= P_FM_GAIN_RST;
          freq_min_q    <= P_ENV_MIN_CODE;  freq_max_q  <= P_ENV_MAX_CODE;
          pwr_max_x_q   <= P_PWR_MAX_RST;   pwr_max_y_q <= P_PWR_MAX_RST;
          part_cfg_def_q <= 1'b1;
        end else begin
          blank_tmo_q   <= cfg_blank_tmo;
          base_ftw_x_q  <= cfg_base_ftw_x;  base_ftw_y_q <= cfg_base_ftw_y;
          fm_gain_q     <= cfg_fm_gain;
          freq_min_q    <= cfg_freq_min;    freq_max_q  <= cfg_freq_max;
          pwr_max_x_q   <= cfg_pwr_max_x;   pwr_max_y_q <= cfg_pwr_max_y;
        end
      end

      // 帧错转存（沿捕获结算·细目归并＝slave 类别线＋门链即时面·TB 备料轮收口——CS04-01②③④ 判据面）
      if (sl_hdr_valid && frame_err_seen) begin
        unique case (sl_err_kind_i)
          3'd0:    frame_status_q[FRMST_BIT_ILLEGAL_CMD] <= 1'b1;
          3'd1:    frame_status_q[FRMST_BIT_ODD_LEN]     <= 1'b1;
          3'd3:    frame_status_q[FRMST_BIT_CS_DROP]     <= 1'b1;
          default: ;   // 3'd4＝nack 期帧错·细目已由门链/读越界即时捕获（本帧仅计数）
        endcase
        if (frame_status_q[15:8] != 8'hFF) frame_status_q[15:8] <= frame_status_q[15:8] + 8'd1;
      end
      if (wr_word_v && wr_dom_rej) frame_status_q[FRMST_BIT_DOMAIN_REJ] <= 1'b1; // 域外拒（CS04-06）
      if (wr_word_v && wr_nack)    frame_status_q[FRMST_BIT_SEM_NACK]   <= 1'b1; // 语义 nack（INIT/RSV/只读·CS04-05/10）
      if (rd_oob_strobe)           frame_status_q[FRMST_BIT_ADDR_OOB]   <= 1'b1; // 读越界（CS04-01③）

      // u32 对装暂存跟踪（§7.3 ⑤：低字仅暂存不提交·新帧作废未提交暂存）
      if (wr_word_v && wr_exec && is_u32_lo) begin
        pair_lo_q <= ww; pair_pend_q <= 1'b1;
      end else if (wr_word_v && wr_exec && is_u32_hi) begin
        pair_pend_q <= 1'b0;
      end else if (sl_hdr_valid) begin
        pair_pend_q <= 1'b0;
      end

      // ---- 门链通过寄存器写分发（DD §7.3 ①②③）----
      if (wr_word_v && wr_exec) begin
        unique case (wa)
          ADDR_CTRL_ARG0:    ctrl_arg0_q <= ww;
          ADDR_NOTIFY_CMD:   notify_cmd_q <= ww;
          ADDR_MAINT_CMD:    maint_cmd_q <= ww;
          ADDR_RF_FB_EN:     rf_fb_en_q <= {14'h0, ww[1:0]};       // PROT_EN bit0 联动＝FLT 侧消费
          ADDR_MDR_CTRL_MODE: ctrl_mode_q <= ww[0];
          // u32 对装提交＝暂存有效前提（pair_pend·新帧作废面静默零提交·TB 备料轮勘正）
          ADDR_SOFT_FTW_X:   if (is_u32_hi && pair_pend_q) soft_ftw_x_q <= pair_full;
          ADDR_SOFT_FTW_Y:   if (is_u32_hi && pair_pend_q) soft_ftw_y_q <= pair_full;
          ADDR_SOFT_ACW_X:   soft_acw_x_q <= ww & P_ACW14_MASK;
          ADDR_SOFT_ACW_Y:   soft_acw_y_q <= ww & P_ACW14_MASK;
          ADDR_SOFT_LATCH_CMD: if (ww[0]) latch_tgl_q <= ~latch_tgl_q; // 翻转电平保持（§6.2 翻转沿）
          ADDR_MDR_BASE_FTW_X: if (is_u32_hi && pair_pend_q) base_ftw_x_q <= ctw_snap(pair_full);
          ADDR_MDR_BASE_FTW_Y: if (is_u32_hi && pair_pend_q) base_ftw_y_q <= ctw_snap(pair_full);
          ADDR_MDR_FM_GAIN:  fm_gain_q <= ww[3:0];
          ADDR_MDR_FREQ_MIN: if (is_u32_hi && pair_pend_q) freq_min_q <= pair_full;
          ADDR_MDR_FREQ_MAX: if (is_u32_hi && pair_pend_q) freq_max_q <= pair_full;
          ADDR_MDR_PWR_MAX_X: pwr_max_x_q <= ww & P_ACW14_MASK;
          ADDR_MDR_PWR_MAX_Y: pwr_max_y_q <= ww & P_ACW14_MASK;
          ADDR_MDR_BLANK_TMO_S: blank_tmo_q <= ww;
          ADDR_PROT_EN:      prot_en_q <= ww & P_PROT_EN_MASK;
          ADDR_FRAME_STATUS: begin
            // W0C：粘滞位写 0 清·写 1 保持；计数高 8 位写 0 清零·写非 0 忽略（ICD v0.14）
            frame_status_q[7:0] <= frame_status_q[7:0] & ww[7:0];
            if (ww[15:8] == 8'h00) frame_status_q[15:8] <= 8'h00;
          end
          ADDR_ERR_FLAGS:    err_flags_q <= err_flags_q & ww;    // W0C 三位
          ADDR_MDR_STAT: begin
            // W0C 特则（DD §4.3.2）：粘滞组 bit2..5/8/10 写 0 清·只读位（0/1/6/7/9）写值忽略零 nack
            //   （防误 nack·CS04-09 死锁对抗面·TB 备料轮勘正补）
            st_freq_rej_q  <= st_freq_rej_q  & ww[MS_BIT_FREQ_REJ];
            st_pwr_clamp_q <= st_pwr_clamp_q & ww[MS_BIT_PWR_CLAMP];
            st_chirp_oow_q <= st_chirp_oow_q & ww[MS_BIT_CHIRP_OOW];
            st_cpw_code0_q <= st_cpw_code0_q & ww[MS_BIT_CPW_CODE0];
            st_chirp_act_q <= st_chirp_act_q & ww[MS_BIT_CHIRP_ACT];
            part_cfg_def_q <= part_cfg_def_q & ww[MS_BIT_PART_CFG_D];
          end
          ADDR_CNT_FREQ_REJ:  if (ww == 16'h0) cnt_freq_rej_q  <= 16'h0;   // 写 0 清·写非 0 忽略
          ADDR_CNT_PWR_CLAMP: if (ww == 16'h0) cnt_pwr_clamp_q <= 16'h0;
          ADDR_CNT_CHIRP_OOW: if (ww == 16'h0) cnt_chirp_oow_q <= 16'h0;
          ADDR_CNT_CPW_CODE0: if (ww == 16'h0) cnt_cpw_code0_q <= 16'h0;
          ADDR_DBG_EN: begin
            if (ww == DBG_EN_KEY) begin
              // 进调试门闩（DD §4.4＋00 册 §4.1 D-02）：门闩字＋已消隐＋DF_REQ 低＋非借道占用；
              //   态域＝IDLE 进入门（00 册 §4.1 状态图唯一进线 IDLE-->DEBUG·联锁＝D-02 条件集本身·
              //   不必经维护）∨DEBUG 复键幂等；MAINT/DFLASH_BORROW/INIT/FAULT 拒（与 MAINT 互斥）。
              //   TB 备料轮勘正＝原「仅 DEBUG 态」态前置与 00 册进线构成循环死态（DEBUG 不可达）；
              //   04 册 §4.4「仅 DEBUG 态生效」读法＝会话生效面（DBG_CMD/调试窗总线仅 DEBUG 期）·申报面 NA 知悉
              if ((fpga_state == ST_IDLE || fpga_state == ST_DEBUG) &&
                  global_mute && !df_req_level && (own_code != OWN_MCU_FLASH)) begin
                dbg_en_q  <= 1'b1;
                dbg_rej_q <= 1'b0;
              end else begin
                dbg_en_q  <= 1'b0;
                dbg_rej_q <= 1'b1;                               // 拒绝进入（ICD D-03·DBG_STATE=2·承旧）
                err_flags_q[ERRFL_BIT_DEBUG_REJECT] <= 1'b1;
              end
            end else begin
              dbg_en_q  <= 1'b0;                                 // 非门闩字写＝退出调试
              dbg_rej_q <= 1'b0;
            end
          end
          ADDR_DBG_TARGET:  dbg_target_q <= ww;
          ADDR_DBG_ADDR_HI: dbg_addr_hi_q <= ww;
          ADDR_DBG_ADDR_LO: dbg_addr_lo_q <= ww;
          ADDR_DBG_LEN:     dbg_len_q <= ww;
          ADDR_DBG_CMD: begin
            // DBG_CMD 仅 DBG_STATE=已使能受理（DD §4.4·MDR 无播出态·DEBUG 内读写均按白名单）
            if (dbg_en_q && (fpga_state == ST_DEBUG)) begin
              dbg_req_o     <= 1'b1;
              dbg_wr_o      <= (ww == DBG_CMD_WRITE);
              dbg_iou_o     <= (ww == DBG_CMD_IOU);
              dbg_target_o  <= dbg_target_q;
              dbg_addr_hi_o <= dbg_addr_hi_q;
              dbg_addr_lo_o <= dbg_addr_lo_q;
              dbg_len_o     <= dbg_len_q;
              dbg_d0_o <= dbg_data_q[0]; dbg_d1_o <= dbg_data_q[1];
              dbg_d2_o <= dbg_data_q[2]; dbg_d3_o <= dbg_data_q[3];
              dbg_status_q <= DBG_STATUS_BUSY;
            end else begin
              dbg_status_q <= DBG_STATUS_FAIL;
              dbg_err_q    <= DBG_ERR_NOT_EN;
            end
          end
          default: ;
        endcase
        // DBG_DATA 32×u16 窗写（0x0050..0x006F·减基址索引·xvlog 勘正轮补）
        if ((wa >= ADDR_DBG_DATA0) && (wa <= ADDR_DBG_DATA_LAST))
          dbg_data_q[wa - ADDR_DBG_DATA0] <= ww;

        // CTRL_CMD 副作用（码表收缩 1/3/4/7·写后下一拍自清·DD §4.3.3）
        if (wa == ADDR_CTRL_CMD) begin
          unique case (ww)
            CTRL_CMD_CLEAR_FAULT: begin
              clr_fault_pend_q <= 1'b1;
              ctrl_status_q <= CTRL_STATUS_EXEC;
            end
            CTRL_CMD_MUTE: begin
              mute_soft <= 1'b1;
              ctrl_status_q <= CTRL_STATUS_EXEC;
            end
            CTRL_CMD_UNMUTE: begin
              mute_soft <= 1'b0;                               // 不能清 mute_hw/mute_hard_fault（TOP §5.2）
              ctrl_status_q <= CTRL_STATUS_EXEC;
            end
            CTRL_CMD_ALLOW_RECOVER: begin
              allow_recover <= ctrl_arg0_q[0];                 // ARG0=1 断言/0 撤销
              ctrl_status_q <= CTRL_STATUS_EXEC;
            end
            default: ctrl_status_q <= CTRL_STATUS_REJ;         // 2/5/6/8..12 拒（防旧固件误发可观察）
          endcase
        end
        // MAINT_CMD 副作用（本地预判窗＝仅自 IDLE/FAULT·终裁决 TOP·DD §4.3.3）
        if (wa == ADDR_MAINT_CMD) begin
          if (ww == 16'd1) begin
            if ((fpga_state == ST_IDLE) || (fpga_state == ST_FAULT)) req_maint <= 1'b1;
            else err_flags_q[ERRFL_BIT_MAINT_REJECT] <= 1'b1;
          end else if (ww == 16'd2) begin
            req_maint <= 1'b0;                                 // 退维护请求（收尾 BUSY 保持归 TOP）
          end
        end
      end

      // CTRL_STATUS 一拍执行窗→成功（终拒回馈面＝申报口·随集成轮对表）
      if (ctrl_status_q == CTRL_STATUS_EXEC) ctrl_status_q <= CTRL_STATUS_OK;
      if (clr_fault_pend_q) begin
        fault_clear_req <= 1'b1;
        clr_fault_pend_q <= 1'b0;
      end

      // dbg 执行回写（done 握手）
      if (dbg_done_i) begin
        dbg_status_q <= dbg_ok_i ? 16'd2 : DBG_STATUS_FAIL;
        if (!dbg_ok_i) dbg_err_q <= dbg_err_i;
        dbg_data_q[0] <= dbg_rdata_i[15:0];
        dbg_data_q[1] <= dbg_rdata_i[31:16];
        dbg_data_q[2] <= dbg_rdata_i[47:32];
        dbg_data_q[3] <= dbg_rdata_i[63:48];
      end

      // 强制退调试（DD §4.4）：DF_REQ 高／OWN_MCU_FLASH
      if (dbg_en_q && (df_req_level || (own_code == OWN_MCU_FLASH))) begin
        dbg_en_q  <= 1'b0;                                   // 强制退调试（DD §4.4·互斥硬规则）
        dbg_rej_q <= 1'b0;
      end
    end
  end

  // ---- 输出组（工作寄存器直通 assign·组内同拍同源零撕裂）----
  assign dbg_active_o   = dbg_en_q;
  assign mdr_ctrl_mode  = ctrl_mode_q;
  assign soft_ftw_x     = soft_ftw_x_q[19:0];
  assign soft_ftw_y     = soft_ftw_y_q[19:0];
  assign soft_acw_x     = soft_acw_x_q[13:0];
  assign soft_acw_y     = soft_acw_y_q[13:0];
  assign soft_latch_tgl = latch_tgl_q;
  assign mdr_base_ftw_x = base_ftw_x_q;
  assign mdr_base_ftw_y = base_ftw_y_q;
  assign mdr_fm_gain    = fm_gain_q;
  assign mdr_freq_min   = freq_min_q;
  assign mdr_freq_max   = freq_max_q;
  assign mdr_pwr_max_x  = pwr_max_x_q;
  assign mdr_pwr_max_y  = pwr_max_y_q;
  assign mdr_blank_tmo_s = blank_tmo_q;
  assign prot_en_o      = prot_en_q;
  assign rf_fb_en_o     = rf_fb_en_q;

endmodule
