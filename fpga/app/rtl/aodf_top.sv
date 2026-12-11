// aodf_top.sv
// 职责：FPGA-TOP（u_top·DD_FPGA-00 v0.16 §0/§2/§3/§4/§5/§6）——时钟与复位（两相门闩）、
//       主状态机（FPGA_STATE 唯一驱动）、A 层 Mute 四源汇聚＋Tier2 mute_ext、BUSY 两源、
//       五层门控层间接线、模块互连与闪存物理面 mux 胶合
// 模块主名：aodf_top（DD §0 源文件建议名）
// 域：clk_sys/clk_play 双 100 MHz（同一 MMCM fpga_clk_mmcm·名义同频视为两域·§3.3）；
//     pdclk_x/y＝AD9910 SYNC_CLK 入（≈250 MHz·01/02 册消费·管脚组名随 01/02 册联签对表·申报面）
// 冻结面兑现：
//   §3.5 复位两相＝上电释放相滞回门闩（mmcm_locked 2FF＋P_T_LOCK_DWELL=32 参考钟驻留才参与
//        释放·防 LOCKED 边界毛刺）＋运行相掉锁域复位照旧（同步压回·不变量）；零去抖单拍直锁
//        粘滞归 FLT 05 册（其锁存位复位脸仅 FPGA_NRST/显式清故障——本树不清它）；异步断言·分域同步释放
//   §3.5 RST_DONE＝clk_sys 唯一一级出脚寄存（承旧 v3.43）；BUSY 同（§5.3 出脚寄一拍）
//   §4  主 FSM＝APP 六态 {INIT,IDLE,MAINT,DFLASH_BORROW,FAULT,DEBUG}·码表 pkg ST_*（ICD §5）；
//        8/9 配置路径态不在 APP FSM；非法码出脚安全 mux→FAULT（未定义码按 FAULT·申报面）；
//        INIT 超时 P_T_INIT_DONE=4 s→FAULT；FAULT→IDLE guard＝清故障已发∧硬锁存已解除（§4.1）；
//        就绪 ready＝INIT→IDLE 置位粘滞（MDR_STAT bit0 真源·FAULT 不清·申报面）
//   §5.2 Tier1 global_mute＝mute_hw∨mute_soft∨mute_state∨fault_latched（寄一拍·§8.1·复位默认 1）；
//        Tier2 mute_ext＝双缆 BLANK 各 2FF @clk_play＋高有效暂定归一（§5.2 v0.13·极性 06-T10 会签随改）
//   §5.3 BUSY＝busy_force∨df_req_level（拍板㉙ 两源）
//   §5.6 综合网唯一驱动＝fpga_state/global_mute/busy_force/mute_ext（子模块零回驱）
//   §5.7 接线义务＝SOFT_*/C 层/包络组/stat 源/last_*/调试窗总线/arr 面/boot 面/FLT 镜像全互联
//   §5.8 共享主责＝闪存物理 mux＝TOP 胶合（arr_busy 选 u_arr 作主 / 否则 u_mbx 借道直通）；
//        SPI_MISO 出脚＝oe 门控·借道期回送闪存 DO·装载/空闲安全高（纯 mux 零三态）
// 桩件纪律（联仿向量 00 册 §1 T1 层＋PLAN §1）：u_dds/u_chirp/u_syn/u_flt/u_arr/u_cfg＝
//   最小行为桩·仅 `fpga/sim/stubs/`（禁入量产文件集）·桩端口面＝最小注入面·随各卷开码轮
//   按各册 DD 端口表实装替换（申报面：桩面＝集成对表项非契约）
// 日期：2026-12-11

module aodf_top
  import fpga_mbx_pkg::*;
(
  // ---- 时钟与复位（§3）----
  input  logic        fpga_refclk_in,    // 100 MHz LVDS P（IBUFDS 内成对·06 册球号）
  input  logic        fpga_refclk_n,     // 100 MHz LVDS N
  input  logic        FPGA_NRST,         // 低有效·≥500 ns（异步断言·§3.5）
  input  logic        pdclk_x,           // AD9910 SYNC_CLK 入（≈250 MHz·01/13 册消费·申报面）
  input  logic        pdclk_y,           // Y 缆侧（13 册分缆·本刀桩件仅接 X 面示例）
  output logic        RST_DONE,          // 高＝配置/复位完成就绪（clk_sys 一级出脚寄存）
  // ---- MCU 硬线与共享 SPI（ICD-MBX §1）----
  input  logic        DF_REQ,
  output logic        BUSY,
  input  logic        FPGA_FORCE_BOOT,   // 仅 BOOT 决策窗采样·APP 阶段 NC
  input  logic        SPI_PATH_SEL,      // 仅 Golden 维护译码·APP 阶段 NC（u_cfg stub）
  input  logic        SPI_SCLK,
  input  logic        SPI_MOSI,
  output logic        SPI_MISO,
  input  logic        SPI_CS_N,
  input  logic [3:0]  MBX_RSVD,          // 预留 GPIO（NC）
  // ---- DFlash 物理面（与共享 SPI 同源·TOP mux 胶合·§5.4.4）----
  output logic        DFLASH_SCK,
  output logic        DFLASH_MOSI,
  output logic        DFLASH_CS_N,
  input  logic        DFLASH_MISO,       // 闪存 DO（独立球·borrow 期回送 MCU MISO 面）
  // ---- GH 双缆并口组（ICD-GHMDR·01 册消费·§5.4.2 网名规范）----
  input  logic [19:0] mdr_x_d, mdr_y_d,
  input  logic [1:0]  mdr_x_mux, mdr_y_mux,
  input  logic        mdr_x_latch, mdr_y_latch,
  input  logic        mdr_x_trig, mdr_y_trig,
  input  logic        mdr_x_sync, mdr_y_sync,
  input  logic        mdr_x_blank, mdr_y_blank,
  // ---- 射频链路（01/02 册执行·顶层列语义 §5.4.3）----
  output logic        OSK,
  output logic        IO_UPDATE,         // 双片同源（02 册 IOB 单寄存·本刀＝桩件电平）
  output logic        DSA_LE,
  output logic [6:0]  DSA_DATA,
  output logic        DDS_SCLK, DDS_SDI,
  input  logic        DDS_SDO,
  output logic        DDS_CS_X, DDS_CS_Y,
  input  logic        SYNC_SMP_ERR_X, SYNC_SMP_ERR_Y,   // 02 册双 FF 消费
  output logic        RF_ENABLE,         // B 层（05 册 rf_en_drv 寄 1 拍·复位默认 0）
  // ---- 保护传感组（05 册消费·§5.4.5）----
  input  logic        VSWR_LAT_X, VSWR_LAT_Y,
  input  logic        FWD_OK_X, FWD_OK_Y,
  input  logic        FUSE_24V_OK_X, FUSE_24V_OK_Y,
  input  logic        DDS_1V8_OK,
  input  logic        LMK_PLL_OK
);
  // ------------------------------------------------------------------
  // 参数（§5.9 顶层索引）
  // ------------------------------------------------------------------
  localparam int unsigned P_T_LOCK_DWELL    = 32;           // 锁滞回驻留（参考钟拍·域 16..64）
  parameter int unsigned  P_T_INIT_DONE_CYC = 400_000_000;  // 4 s @100 MHz（承旧 B1..B3·联仿超时腿快照覆盖面）

  // ------------------------------------------------------------------
  // 片内互连网（顶层综合唯一驱动面·§5.6）
  // ------------------------------------------------------------------
  logic       clk_sys;                 // TOP 生成（MMCM→BUFG）
  logic       clk_play;
  logic       ioupd_req, ioupd_allow;  // u_dds→u_syn 授权门两线（02 册三源门余腿）
  // 软控组/包络组（u_mbx→u_dds 直通面）
  logic       u_mdr_ctrl_mode;
  logic [19:0] u_soft_ftw_x, u_soft_ftw_y;
  logic [13:0] u_soft_acw_x, u_soft_acw_y;
  logic        u_soft_latch_tgl;
  logic [31:0] u_base_x, u_base_y;
  logic [3:0]  u_fm_gain;
  logic [31:0] u_fmin, u_fmax;
  logic [13:0] u_pwrx, u_pwry;
  logic [15:0] u_blank_tmo;
  // u_mbx 面网
  logic [7:0]  mbx_fpga_state;
  logic       mbx_global_mute, mbx_busy_force, mbx_ready, mbx_df_req_level;
  logic       mbx_req_maint, mbx_req_debug, mbx_allow_recover, mbx_mute_soft, mbx_fault_clear;
  logic       mbx_rst_done;
  logic       mbx_arr_grant;
  logic       mbx_arr_ver_str, mbx_arr_cfg_str, mbx_cfg_part_def;
  logic [15:0] mbx_arr_ver_d, mbx_arr_crc_d, mbx_cfg_blank_tmo;
  logic [31:0] mbx_cfg_base_x, mbx_cfg_base_y;
  logic [3:0]  mbx_cfg_gain;
  logic [31:0] mbx_cfg_fmin, mbx_cfg_fmax;
  logic [13:0] mbx_cfg_pwrx, mbx_cfg_pwry;
  logic [15:0] mbx_prot_en, mbx_rf_fb_en;
  logic [15:0] mbx_fault_latch, mbx_fault_code;
  logic        mbx_rf_en;
  logic [1:0]  mbx_fuse_sense, mbx_mux_sel;
  logic        mbx_miso, mbx_miso_oe;
  logic        mbx_flash_sck, mbx_flash_mosi, mbx_flash_cs_n;
  logic        dbg_en, dbg_wr, dbg_iou, dbg_req, dbg_busy, dbg_done;
  logic [15:0] dbg_target, dbg_addr_hi, dbg_addr_lo, dbg_len, dbg_err;
  logic [63:0] dbg_wdata, dbg_rdata;
  // boot 链与观测源面（u_dds/u_arr/u_chirp 桩）
  logic        dds_boot_done, dds_boot_fail;
  logic        arr_busy, arr_done, arr_null, arr_calibrated;
  logic        arr_sck, arr_mosi, arr_cs_n;
  logic        st_blank_act, st_freq_rej, st_pwr_clamp, st_trig_act, st_sync_act;
  logic        ch_oow, ch_code0, ch_act, cnt_oow_inc, cnt_code0_inc;
  logic [19:0] last_ftw_x, last_ftw_y;
  logic [13:0] last_acw_x, last_acw_y;
  // FLT 面（u_flt 内 2FF·本域直用）
  logic        mute_hw, fault_latched_s;

  // ------------------------------------------------------------------
  // 时钟树（§3.3：IBUFDS→MMCME2_BASE ×10/÷10→双 BUFG）
  // ------------------------------------------------------------------
  logic refclk_single;
  logic mmcm_fb, mmcm_fb_buf, mmcm_locked;
  logic clk_sys_unbuf, clk_play_unbuf;

  IBUFDS u_ibufds_ref (.I(fpga_refclk_in), .IB(fpga_refclk_n), .O(refclk_single));

  MMCME2_BASE #(
    .BANDWIDTH("OPTIMIZED"),
    .CLKIN1_PERIOD(10.0),
    .CLKFBOUT_MULT_F(10.000),
    .DIVCLK_DIVIDE(1),
    .CLKOUT0_DIVIDE_F(10.000),          // clk_sys 100 MHz
    .CLKOUT1_DIVIDE(10),                // clk_play 100 MHz
    .STARTUP_WAIT("FALSE")
  ) u_fpga_clk_mmcm (
    .CLKIN1(refclk_single), .CLKFBIN(mmcm_fb_buf), .CLKFBOUT(mmcm_fb),
    .CLKOUT0(clk_sys_unbuf), .CLKOUT1(clk_play_unbuf),
    .LOCKED(mmcm_locked), .PWRDWN(1'b0), .RST(1'b0)
  );

  BUFG u_bufg_fb   (.I(mmcm_fb),        .O(mmcm_fb_buf));
  BUFG u_bufg_sys  (.I(clk_sys_unbuf),  .O(clk_sys));
  BUFG u_bufg_play (.I(clk_play_unbuf), .O(clk_play));

  // ------------------------------------------------------------------
  // 复位树（§3.5 两相门闩·分域各自独立：NRST 异步断言＋locked 2FF＋驻留计数＋同步释放）
  // ------------------------------------------------------------------
  logic nrst_sys_a, nrst_sys_b;
  logic lock_sys_a, lock_sys_b, lock_ok_sys;
  logic [5:0] lock_dwell_sys;
  logic rst_sys;

  always_ff @(posedge clk_sys or negedge FPGA_NRST) begin
    if (!FPGA_NRST) begin
      nrst_sys_a <= 1'b1; nrst_sys_b <= 1'b1;      // 异步断言（NRST 低）
    end else begin
      nrst_sys_a <= 1'b0;                          // 释放沿同步移出
      nrst_sys_b <= nrst_sys_a | ~lock_ok_sys;     // 未过门闩保持压回
    end
  end
  always_ff @(posedge clk_sys or negedge FPGA_NRST) begin
    if (!FPGA_NRST) begin
      lock_sys_a <= 1'b0; lock_sys_b <= 1'b0;
      lock_dwell_sys <= 6'd0; lock_ok_sys <= 1'b0;
    end else begin
      lock_sys_a <= mmcm_locked;
      lock_sys_b <= lock_sys_a;
      if (!lock_sys_b) begin
        lock_dwell_sys <= 6'd0;
        lock_ok_sys    <= 1'b0;                    // 运行相掉锁→照旧压回（不变量）
      end else if (!lock_ok_sys) begin
        if (lock_dwell_sys >= 6'(P_T_LOCK_DWELL - 1)) lock_ok_sys <= 1'b1;  // 驻留满放行
        else                                          lock_dwell_sys <= lock_dwell_sys + 6'd1;
      end
    end
  end
  assign rst_sys = nrst_sys_b;

  // clk_play 域同构复制（域内自洽·零跨域复位线）
  logic nrst_play_a, nrst_play_b;
  logic lock_play_a, lock_play_b, lock_ok_play;
  logic [5:0] lock_dwell_play;
  logic rst_play;

  always_ff @(posedge clk_play or negedge FPGA_NRST) begin
    if (!FPGA_NRST) begin
      nrst_play_a <= 1'b1; nrst_play_b <= 1'b1;
    end else begin
      nrst_play_a <= 1'b0;
      nrst_play_b <= nrst_play_a | ~lock_ok_play;
    end
  end
  always_ff @(posedge clk_play or negedge FPGA_NRST) begin
    if (!FPGA_NRST) begin
      lock_play_a <= 1'b0; lock_play_b <= 1'b0;
      lock_dwell_play <= 6'd0; lock_ok_play <= 1'b0;
    end else begin
      lock_play_a <= mmcm_locked;
      lock_play_b <= lock_play_a;
      if (!lock_play_b) begin
        lock_dwell_play <= 6'd0;
        lock_ok_play    <= 1'b0;
      end else if (!lock_ok_play) begin
        if (lock_dwell_play >= 6'(P_T_LOCK_DWELL - 1)) lock_ok_play <= 1'b1;
        else                                           lock_dwell_play <= lock_dwell_play + 6'd1;
      end
    end
  end
  assign rst_play = nrst_play_b;

  // RST_DONE：clk_sys 唯一一级出脚寄存（复位释放即就绪·§3.5；u_mbx 内 host_sync 另作缓冲面）
  logic rst_done_q;
  always_ff @(posedge clk_sys or negedge FPGA_NRST) begin
    if (!FPGA_NRST) rst_done_q <= 1'b0;
    else            rst_done_q <= !rst_sys;
  end
  assign RST_DONE = rst_done_q;

  // ------------------------------------------------------------------
  // u_mbx（真件·04 册族）
  // ------------------------------------------------------------------
  aodf_mbx u_mbx (
    .DF_REQ(DF_REQ), .SPI_SCK(SPI_SCLK), .SPI_MOSI(SPI_MOSI), .SPI_CS_N(SPI_CS_N),
    .SPI_MISO(mbx_miso), .SPI_MISO_OE(mbx_miso_oe),
    .RST_DONE(mbx_rst_done),            // u_mbx 缓冲面（TOP 出脚走本文件 rst_done_q·§5.8 真源 TOP）
    .mux_sel(mbx_mux_sel),
    .flash_sck_out(mbx_flash_sck), .flash_mosi_out(mbx_flash_mosi), .flash_cs_n_out(mbx_flash_cs_n),
    .fpga_state(mbx_fpga_state),
    .global_mute(mbx_global_mute), .busy_force(mbx_busy_force), .ready(mbx_ready),
    .rst_done_i(rst_done_q),
    .df_req_level(mbx_df_req_level),
    .req_maint(mbx_req_maint), .req_debug(mbx_req_debug),
    .allow_recover(mbx_allow_recover), .mute_soft(mbx_mute_soft),
    .fault_clear_req(mbx_fault_clear),
    .evt_maint_reject(1'b0),            // TOP 终拒回馈＝reg_file 预判窗已覆盖（申报面）
    .arr_busy(arr_busy), .arr_spi_grant(mbx_arr_grant),
    .arr_ver_strobe(mbx_arr_ver_str), .arr_ver_data(mbx_arr_ver_d), .arr_crc_data(mbx_arr_crc_d),
    .arr_cfg_strobe(mbx_arr_cfg_str), .cfg_part_default(mbx_cfg_part_def),
    .cfg_blank_tmo(mbx_cfg_blank_tmo),
    .cfg_base_ftw_x(mbx_cfg_base_x), .cfg_base_ftw_y(mbx_cfg_base_y),
    .cfg_fm_gain(mbx_cfg_gain), .cfg_freq_min(mbx_cfg_fmin), .cfg_freq_max(mbx_cfg_fmax),
    .cfg_pwr_max_x(mbx_cfg_pwrx), .cfg_pwr_max_y(mbx_cfg_pwry),
    .stat_blank_act(st_blank_act), .stat_freq_rej(st_freq_rej), .stat_pwr_clamp(st_pwr_clamp),
    .stat_chirp_oow(ch_oow), .stat_cpw_code0(ch_code0),
    .stat_trig_act(st_trig_act), .stat_sync_act(st_sync_act), .stat_chirp_act(ch_act),
    .cnt_chirp_oow_inc(cnt_oow_inc), .cnt_cpw_code0_inc(cnt_code0_inc),
    .last_ftw_x(last_ftw_x), .last_ftw_y(last_ftw_y),
    .last_acw_x(last_acw_x), .last_acw_y(last_acw_y),
    .fault_latch_bits(mbx_fault_latch), .fault_code(mbx_fault_code), .rf_enable(mbx_rf_en),
    .fuse_sense(mbx_fuse_sense),
    .maint_err(16'h0), .notify_status(16'h0),   // 会话镜像值源＝后续卷（申报面·缺省 0）
    .mdr_ctrl_mode(u_mdr_ctrl_mode),
    .soft_ftw_x(u_soft_ftw_x), .soft_ftw_y(u_soft_ftw_y),
    .soft_acw_x(u_soft_acw_x), .soft_acw_y(u_soft_acw_y),
    .soft_latch_tgl(u_soft_latch_tgl),
    .mdr_base_ftw_x(u_base_x), .mdr_base_ftw_y(u_base_y),
    .mdr_fm_gain(u_fm_gain), .mdr_freq_min(u_fmin), .mdr_freq_max(u_fmax),
    .mdr_pwr_max_x(u_pwrx), .mdr_pwr_max_y(u_pwry), .mdr_blank_tmo_s(u_blank_tmo),
    .prot_en_o(mbx_prot_en), .rf_fb_en_o(mbx_rf_fb_en),
    .dbg_en(dbg_en), .dbg_wr(dbg_wr), .dbg_iou(dbg_iou),
    .dbg_target(dbg_target), .dbg_addr_hi(dbg_addr_hi), .dbg_addr_lo(dbg_addr_lo),
    .dbg_len(dbg_len), .dbg_wdata(dbg_wdata), .dbg_req(dbg_req),
    .dbg_busy(dbg_busy), .dbg_done(dbg_done), .dbg_err(dbg_err), .dbg_rdata(dbg_rdata)
  );

  // SPI_MISO 出脚：邮箱 oe 门控；借道期回送闪存 DO（组合直通·MCU 自钟采样）；余态安全高
  assign SPI_MISO = mbx_miso_oe ? mbx_miso :
                    mbx_df_req_level ? DFLASH_MISO : 1'b1;

  // ------------------------------------------------------------------
  // 主状态机（§4·APP 六态·码表 pkg·INIT 超时 4 s）
  // ------------------------------------------------------------------
  logic [7:0]  st_q;
  logic        init_to, clr_seen_q;
  logic [31:0] init_cnt_q;
  logic        ready_q;

  // INIT 超时（§5.12 P_T_INIT_DONE→FAULT·饱和停计）
  always_ff @(posedge clk_sys, posedge rst_sys) begin
    if (rst_sys) begin
      init_cnt_q <= 32'h0;
      init_to    <= 1'b0;
    end else if (st_q == ST_INIT) begin
      if (init_cnt_q >= P_T_INIT_DONE_CYC) init_to <= 1'b1;
      else                                 init_cnt_q <= init_cnt_q + 32'd1;
    end else begin
      init_cnt_q <= 32'h0;
      init_to    <= 1'b0;
    end
  end

  // 清故障沿记号（FAULT→IDLE guard 触发腿＝清故障已发·§4.1）
  always_ff @(posedge clk_sys, posedge rst_sys) begin
    if (rst_sys)              clr_seen_q <= 1'b0;
    else if (mbx_fault_clear) clr_seen_q <= 1'b1;
    else if (st_q != ST_FAULT) clr_seen_q <= 1'b0;
  end

  always_ff @(posedge clk_sys, posedge rst_sys) begin
    if (rst_sys) begin
      st_q    <= ST_INIT;                              // 上电必经 INIT（§6④）
      ready_q <= 1'b0;
    end else begin
      unique case (st_q)
        ST_INIT: begin
          if (fault_latched_s || dds_boot_fail || init_to) begin
            st_q <= ST_FAULT;
          end else if (dds_boot_done && arr_done) begin
            st_q    <= ST_IDLE;                        // 自检通过→IDLE
            ready_q <= 1'b1;                           // 就绪粘滞（申报面：FAULT 不清）
          end
        end
        ST_IDLE: begin
          if (fault_latched_s)    st_q <= ST_FAULT;
          else if (mbx_req_debug) st_q <= ST_DEBUG;
          else if (mbx_req_maint) st_q <= ST_MAINT;
        end
        ST_FAULT: begin
          if (mbx_req_maint)                         st_q <= ST_MAINT;   // 救砖下载
          else if (clr_seen_q && !fault_latched_s)   st_q <= ST_IDLE;    // 清故障＋硬锁存已解除
        end
        ST_MAINT: begin
          if (fault_latched_s) st_q <= ST_FAULT;
          else if (mbx_df_req_level && (mbx_mux_sel == OWN_MCU_FLASH)) st_q <= ST_DFLASH_BORROW;
          else if (!mbx_req_maint) st_q <= ST_IDLE;  // 退维护（借道残余由 BUSY 两源兜住·§5.3）
        end
        ST_DFLASH_BORROW: begin
          if (fault_latched_s) st_q <= ST_FAULT;
          else if (!mbx_df_req_level && (mbx_mux_sel == OWN_MBX)) st_q <= ST_MAINT;
        end
        ST_DEBUG: begin
          if (fault_latched_s)     st_q <= ST_FAULT;
          else if (!mbx_req_debug) st_q <= ST_IDLE;  // 退调试（强制退调由 reg_file 塌门闩）
        end
        default: st_q <= ST_FAULT;                   // 非法码安全网
      endcase
    end
  end

  // 出脚安全 mux：非法码按 FAULT（ICD §5 读到未定义码按 FAULT·申报面）
  function automatic logic [7:0] state_safe(input logic [7:0] s);
    unique case (s)
      ST_IDLE, ST_MAINT, ST_DFLASH_BORROW, ST_INIT, ST_FAULT, ST_DEBUG: state_safe = s;
      default: state_safe = ST_FAULT;
    endcase
  endfunction

  assign mbx_fpga_state = state_safe(st_q);
  assign mbx_ready      = ready_q;                    // MDR_STAT bit0 真源（MCU_STAT_1 由 MCU 驱动·v0.9）

  // arr_boot_go（07 册消费＝INIT ∧ dds_boot_done·§5.7）
  wire arr_boot_go = (st_q == ST_INIT) && dds_boot_done;

  // ------------------------------------------------------------------
  // A 层 Mute（Tier1 四源·§5.2）＋busy_force＋BUSY（§5.3）
  // ------------------------------------------------------------------
  logic mute_state, global_mute_c, global_mute_q, busy_force_q, busy_q;

  assign mute_state    = (st_q == ST_INIT) || (st_q == ST_MAINT) ||
                         (st_q == ST_DFLASH_BORROW) || (st_q == ST_DEBUG);
  assign global_mute_c = mute_hw || mbx_mute_soft || mute_state || fault_latched_s;

  always_ff @(posedge clk_sys, posedge rst_sys) begin
    if (rst_sys) begin
      global_mute_q <= 1'b1;      // 复位默认消隐（§2 安全默认）
      busy_force_q  <= 1'b1;      // 复位默认禁态忙（INIT 起步）
      busy_q        <= 1'b1;
    end else begin
      global_mute_q <= global_mute_c;
      busy_force_q  <= mute_state;
      busy_q        <= busy_force_q | mbx_df_req_level;
    end
  end
  assign BUSY = busy_q;

  assign mbx_global_mute = global_mute_q;
  assign mbx_busy_force  = busy_force_q;

  // Tier2 mute_ext（§5.2 v0.13）：双缆 BLANK 各 2FF @clk_play＋高有效暂定归一（复位默认消隐 fail-safe）
  logic blank_x_a, blank_x_b, blank_y_a, blank_y_b;
  logic mute_ext;
  always_ff @(posedge clk_play, posedge rst_play) begin
    if (rst_play) begin
      blank_x_a <= 1'b1; blank_x_b <= 1'b1;
      blank_y_a <= 1'b1; blank_y_b <= 1'b1;
    end else begin
      blank_x_a <= mdr_x_blank; blank_x_b <= blank_x_a;
      blank_y_a <= mdr_y_blank; blank_y_b <= blank_y_a;
    end
  end
  assign mute_ext = blank_x_b | blank_y_b;   // 高有效暂定（06-T10 会签随改极性参数）

  // global_mute 跨域→u_dds（clk_sys→clk_play 单比特 2FF·§3.4）
  logic gm_play_a, gm_play_b;
  always_ff @(posedge clk_play, posedge rst_play) begin
    if (rst_play) {gm_play_b, gm_play_a} <= 2'b11;
    else          {gm_play_b, gm_play_a} <= {gm_play_a, global_mute_q};
  end

  // ------------------------------------------------------------------
  // 子模块例化（真件＝u_mbx；其余＝sim 桩件·fpga/sim/stubs/·按刀次替换）
  // ------------------------------------------------------------------
  // ---- u_dds 桩（01 册直通核＋消隐门＋AD9910 自举＋调试执行面）----
  aodf_dds u_dds (
    .clk_play(clk_play), .rst_play(rst_play), .pdclk(pdclk_x),
    .global_mute_p(gm_play_b), .mute_ext(mute_ext),
    .mdr_x_d(mdr_x_d), .mdr_y_d(mdr_y_d),
    .mdr_x_mux(mdr_x_mux), .mdr_y_mux(mdr_y_mux),
    .mdr_x_latch(mdr_x_latch), .mdr_y_latch(mdr_y_latch),
    .mdr_x_trig(mdr_x_trig), .mdr_y_trig(mdr_y_trig),
    .mdr_x_sync(mdr_x_sync), .mdr_y_sync(mdr_y_sync),
    .mdr_ctrl_mode(u_mdr_ctrl_mode),
    .soft_ftw_x(u_soft_ftw_x), .soft_ftw_y(u_soft_ftw_y),
    .soft_acw_x(u_soft_acw_x), .soft_acw_y(u_soft_acw_y),
    .soft_latch_tgl(u_soft_latch_tgl),
    .base_ftw_x(u_base_x), .base_ftw_y(u_base_y), .fm_gain(u_fm_gain),
    .freq_min(u_fmin), .freq_max(u_fmax), .pwr_max_x(u_pwrx), .pwr_max_y(u_pwry),
    .blank_tmo_s(u_blank_tmo),
    .stat_blank_act(st_blank_act), .stat_freq_rej(st_freq_rej), .stat_pwr_clamp(st_pwr_clamp),
    .stat_trig_act(st_trig_act), .stat_sync_act(st_sync_act),
    .last_ftw_x(last_ftw_x), .last_ftw_y(last_ftw_y),
    .last_acw_x(last_acw_x), .last_acw_y(last_acw_y),
    .dbg_en(dbg_en), .dbg_wr(dbg_wr), .dbg_iou(dbg_iou),
    .dbg_target(dbg_target), .dbg_addr_hi(dbg_addr_hi), .dbg_addr_lo(dbg_addr_lo),
    .dbg_len(dbg_len), .dbg_wdata(dbg_wdata), .dbg_req(dbg_req),
    .dbg_busy(dbg_busy), .dbg_done(dbg_done), .dbg_err(dbg_err), .dbg_rdata(dbg_rdata),
    .ioupd_req(ioupd_req),
    .dds_boot_done(dds_boot_done), .dds_boot_fail(dds_boot_fail),
    .osk(OSK), .dsa_le(DSA_LE), .dsa_data(DSA_DATA),
    .dds_sclk(DDS_SCLK), .dds_sdi(DDS_SDI), .dds_sdo(DDS_SDO),
    .dds_cs_x(DDS_CS_X), .dds_cs_y(DDS_CS_Y)
  );

  // ---- u_chirp 桩（13 册步进引擎·观测源零缺省）----
  aodf_chirp u_chirp (
    .pdclk(pdclk_x), .rst_play_pd(rst_play),
    .clk_play(clk_play), .rst_play(rst_play),
    .stat_chirp_oow(ch_oow), .stat_cpw_code0(ch_code0), .stat_chirp_act(ch_act),
    .cnt_chirp_oow_inc(cnt_oow_inc), .cnt_cpw_code0_inc(cnt_code0_inc)
  );

  // ---- u_syn 桩（02 册同步/IO_UPDATE·缺省放行）----
  aodf_syn u_syn (
    .clk_play(clk_play), .rst_play(rst_play),
    .ioupd_req(ioupd_req), .ioupd_cfg_req(1'b0),
    .sync_smp_err_x(SYNC_SMP_ERR_X), .sync_smp_err_y(SYNC_SMP_ERR_Y),
    .ioupd_o(IO_UPDATE), .ioupd_allow(ioupd_allow)
  );

  // ---- u_flt 桩（05 册保护面·mmcm 双消费独立 2FF 在桩内）----
  aodf_flt u_flt (
    .clk_sys(clk_sys), .rst_sys(rst_sys),
    .rst_flt_pin(FPGA_NRST),            // 解耦复位脸（§3.5·粘滞锁存不受域复位清零）
    .mmcm_locked(mmcm_locked),
    .vswr_lat_x(VSWR_LAT_X), .vswr_lat_y(VSWR_LAT_Y),
    .fwd_ok_x(FWD_OK_X), .fwd_ok_y(FWD_OK_Y),
    .fuse_24v_ok_x(FUSE_24V_OK_X), .fuse_24v_ok_y(FUSE_24V_OK_Y),
    .dds_1v8_ok(DDS_1V8_OK), .lmk_pll_ok(LMK_PLL_OK),
    .fault_clear_req(mbx_fault_clear), .allow_recover(mbx_allow_recover),
    .prot_en(mbx_prot_en), .rf_fb_en(mbx_rf_fb_en),
    .mute_force(mute_hw), .fault_latched(fault_latched_s),
    .fault_latch_bits(mbx_fault_latch), .fault_code(mbx_fault_code),
    .rf_enable(RF_ENABLE), .rf_en_mbx(mbx_rf_en),
    .fuse_sense(mbx_fuse_sense)
  );

  // ---- u_arr 桩（07 册补偿阵装载·boot 作主面＋私有 strobe 注入面）----
  aodf_arr u_arr (
    .clk_sys(clk_sys), .rst_sys(rst_sys),
    .arr_boot_go(arr_boot_go), .arr_spi_grant(mbx_arr_grant),
    .dflash_miso(DFLASH_MISO),
    .arr_busy(arr_busy), .arr_done(arr_done),
    .arr_null(arr_null), .arr_calibrated(arr_calibrated),   // SYS-10 限功率联动消费＝05/07 联签（申报面）
    .arr_ver_strobe(mbx_arr_ver_str), .arr_ver_data(mbx_arr_ver_d),
    .arr_crc_data(mbx_arr_crc_d),
    .arr_cfg_strobe(mbx_arr_cfg_str), .cfg_part_default(mbx_cfg_part_def),
    .cfg_blank_tmo(mbx_cfg_blank_tmo),
    .cfg_base_ftw_x(mbx_cfg_base_x), .cfg_base_ftw_y(mbx_cfg_base_y),
    .cfg_fm_gain(mbx_cfg_gain),
    .cfg_freq_min(mbx_cfg_fmin), .cfg_freq_max(mbx_cfg_fmax),
    .cfg_pwr_max_x(mbx_cfg_pwrx), .cfg_pwr_max_y(mbx_cfg_pwry),
    .a_sck(arr_sck), .a_mosi(arr_mosi), .a_cs_n(arr_cs_n)
  );

  // ---- u_cfg 桩（10 册·APP stub·FORCE/PATH_SEL NC）----
  aodf_cfg u_cfg (
    .fpga_force_boot(FPGA_FORCE_BOOT), .spi_path_sel(SPI_PATH_SEL)
  );

  // ---- 闪存物理面 mux（TOP 胶合·§5.8：boot 期 u_arr 唯一电主 / 否则 u_mbx 借道直通）----
  assign DFLASH_SCK  = arr_busy ? arr_sck        : mbx_flash_sck;
  assign DFLASH_MOSI = arr_busy ? arr_mosi       : mbx_flash_mosi;
  assign DFLASH_CS_N = arr_busy ? arr_cs_n       : mbx_flash_cs_n;

endmodule
