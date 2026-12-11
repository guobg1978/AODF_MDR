// aodf_mbx.sv
// 职责：FPGA-MBX 顶层集成（例化名 u_mbx·DD_FPGA-04 v0.8 §0/§5 五子块）——
//       host_sync（硬线双触发器＋RST_DONE 缓冲）／spi_steer（三向所有者 ST_FSM）／
//       spi_slave（邮箱从机 SL_FSM）／reg_file（MDR 地图·写拒执行点）／dbg_proxy（DG_FSM 两态＋超时）
// 模块主名：aodf_mbx（DD §0 建议源文件名）
// 时钟/复位：clk_sys 100 MHz / rst_n（低有效异步·复位树归 TOP 00 册）
// 集成互联注：
//   ①evt_df_req_illegal＝steer df_req_reject 直联（ERR_FLAGS bit0 展宽·DD §4.2 ③）
//   ②evt_maint_reject＝TOP 终拒回馈入口（申报补口·reg_file 本地预判另计）
//   ③evt_debug_reject 沿申报面保留：进调试拒由 reg_file 门闩本地置位（§4.4）·本入口集成轮确认
//   ④调试窗总线出→01 册 dbg_exec（01 册 TOP §11「dbg_*」行同构：en/target/addr_hi/addr_lo/len/
//     cmd/wdata/req→busy/done/err/rdata）——cmd 行映射＝{dbg_wr,dbg_iou} 两语义位
//    （cmd2→wr·cmd4→iou·cmd3＝退调在 reg_file 门闩面已消化·申报面集成轮对表 01 册实口）
//   ⑤mux_sel＝own_code 直映射（0=MBX/1=ARR/2=MCU 直通·DD §6.3）；物理闪存 SPI 借道期
//     SCK/MOSI 同源同步直通（host_sync 2FF 匹配延迟·7.5 MHz 下 skew≈0）
//   ⑥SPI_MISO_OE＝三态使能申报补口（MISO 网与闪存 DO 共铜·Vivado 禁内部三态→OE 交 00 册
//     片脚 OBUFT·DD §6.3「借道/装载时改接」的实现承载）
// 日期：2026-12-11

module aodf_mbx
  import fpga_mbx_pkg::*;
(
  // ---- §6.3 与 MCU / SPI / DFlash ----
  input  logic        DF_REQ,            // 异步→host_sync 双触发器
  input  logic        SPI_SCK,
  input  logic        SPI_MOSI,
  input  logic        SPI_CS_N,
  output logic        SPI_MISO,          // Mode 0 下降沿更新·仅 OWN_MBX 驱动（OBUFT 使能＝SPI_MISO_OE·00 册片脚三态）
  output logic        SPI_MISO_OE,       // 高＝u_mbx 驱动 MISO 网（与闪存 DO 共铜·申报补口：三态使能承载 DD §6.3「借道/装载时改接」）
  output logic        RST_DONE,          // 缓冲 rst_done_i（真源 TOP·复位默认 0）
  output logic [1:0]  mux_sel,           // 0=MBX/1=ARR/2=MCU 直通
  output logic        flash_sck_out,     // 物理闪存 SPI（借道期直通·余态保持 Mode0 空闲）
  output logic        flash_mosi_out,
  output logic        flash_cs_n_out,    // 交接全程保持高（毛刺禁令·steer 内）
  // ---- §6.1 与 TOP ----
  input  logic [7:0]  fpga_state,        // 码表 MBX §5（steer 合法窗/reg_file 写拒/DBG 门三消费）
  input  logic        global_mute,       // 高=消隐（复位默认 1·STATUS0 bit6）
  input  logic        busy_force,        // 高=禁态忙（复位默认 1·STATUS0 bit5）
  input  logic        ready,             // 高=INIT 自检过（MDR_STAT bit0）
  input  logic        rst_done_i,
  output logic        df_req_level,      // 双触发器后电平（与内部 df_req_s 同名同源）
  output logic        req_maint,         // 写 MAINT_CMD 后（电平）
  output logic        req_debug,         // 门闩生效（电平）
  output logic        allow_recover,     // CTRL_CMD=7
  output logic        mute_soft,         // CTRL_CMD=3/4
  output logic        fault_clear_req,   // CTRL_CMD=1 受理·单周期脉冲
  input  logic        evt_maint_reject,  // TOP 终拒回馈（ERR_FLAGS bit1 展宽·申报补口②）
  // ---- §6.2 与 ARR ----
  input  logic        arr_busy,          // 高=装载占用（07 册）
  output logic        arr_spi_grant,     // 高=授权 ARR 作主读
  input  logic        arr_ver_strobe,    // ARR_VER/ARR_CRC 私有通路（§4.3.5）
  input  logic [15:0] arr_ver_data,
  input  logic [15:0] arr_crc_data,
  input  logic        arr_cfg_strobe,    // PART_CFG 回装/回默认
  input  logic        cfg_part_default,  // 校验败/擦除态指示（STOR §4）
  input  logic [15:0] cfg_blank_tmo,
  input  logic [31:0] cfg_base_ftw_x, cfg_base_ftw_y,
  input  logic [3:0]  cfg_fm_gain,
  input  logic [31:0] cfg_freq_min, cfg_freq_max,
  input  logic [13:0] cfg_pwr_max_x, cfg_pwr_max_y,
  // ---- §6.2 MDR_STAT/CNT 源（01/13 册·每位置唯一来源口）----
  input  logic        stat_blank_act,        // bit1 电平（01 册）
  input  logic        stat_freq_rej,         // bit2 事件（01 册）
  input  logic        stat_pwr_clamp,        // bit3 事件（01 册）
  input  logic        stat_chirp_oow,        // bit4 事件（13 册）
  input  logic        stat_cpw_code0,        // bit5 事件（13 册）
  input  logic        stat_trig_act,         // bit6 电平（归一化有效态·01 册）
  input  logic        stat_sync_act,         // bit7 电平
  input  logic        stat_chirp_act,        // bit8 事件粘滞（13 册）
  input  logic        cnt_chirp_oow_inc,     // CNT_CHIRP_OOW（13 册）
  input  logic        cnt_cpw_code0_inc,
  input  logic [19:0] last_ftw_x, last_ftw_y,   // LAST 影子（01 册 hold-last）
  input  logic [13:0] last_acw_x, last_acw_y,
  // ---- §6.2 FLT / 会话镜像 ----
  input  logic [15:0] fault_latch_bits,
  input  logic [15:0] fault_code,
  input  logic        rf_enable,
  input  logic [1:0]  fuse_sense,        // 0x007F 值源（FLT·申报补口）
  input  logic [15:0] maint_err,         // MAINT_ERR 值源（申报补口）
  input  logic [15:0] notify_status,     // NOTIFY_STATUS 值源（申报补口）
  // ---- §6.2 软控组/包络组出→01 册 ----
  output logic        mdr_ctrl_mode,
  output logic [19:0] soft_ftw_x, soft_ftw_y,
  output logic [13:0] soft_acw_x, soft_acw_y,
  output logic        soft_latch_tgl,
  output logic [31:0] mdr_base_ftw_x, mdr_base_ftw_y,
  output logic [3:0]  mdr_fm_gain,
  output logic [31:0] mdr_freq_min, mdr_freq_max,
  output logic [13:0] mdr_pwr_max_x, mdr_pwr_max_y,
  output logic [15:0] mdr_blank_tmo_s,
  // ---- §6.2 投退面出（FLT 门控消费·申报补口）----
  output logic [15:0] prot_en_o,
  output logic [15:0] rf_fb_en_o,
  // ---- §6.2 调试窗总线出→01 册 dbg_exec（01 册 TOP §11 同构面·申报注④）----
  output logic        dbg_en,
  output logic        dbg_wr,
  output logic        dbg_iou,
  output logic [15:0] dbg_target,
  output logic [15:0] dbg_addr_hi,
  output logic [15:0] dbg_addr_lo,
  output logic [15:0] dbg_len,
  output logic [63:0] dbg_wdata,
  output logic        dbg_req,
  input  logic        dbg_busy,
  input  logic        dbg_done,
  input  logic [15:0] dbg_err,
  input  logic [63:0] dbg_rdata
);

  // ---- host_sync：硬线双触发器同步＋RST_DONE 缓冲 ----
  logic df_req_s;
  logic spi_sck_s, spi_mosi_s, spi_cs_n_s;
  logic rst_done_buf;

  fpga_mbx_host_sync u_host_sync (
    .clk_sys    (clk_sys),
    .rst_n      (rst_n),
    .df_req_i   (DF_REQ),
    .spi_sck_i  (SPI_SCK),
    .spi_mosi_i (SPI_MOSI),
    .spi_cs_n_i (SPI_CS_N),
    .rst_done_i (rst_done_i),
    .df_req_s   (df_req_s),
    .spi_sck_s  (spi_sck_s),
    .spi_mosi_s (spi_mosi_s),
    .spi_cs_n_s (spi_cs_n_s),
    .rst_done_o (rst_done_buf)
  );

  assign df_req_level = df_req_s;   // 同名同源出模块（DD §6.1）
  assign RST_DONE     = rst_done_buf;

  // ---- spi_steer：三向所有者（ST_FSM）----
  logic mbx_path_active;
  logic steer_df_req_reject;
  logic [1:0] own_code;

  fpga_mbx_spi_steer u_steer (
    .clk_sys        (clk_sys),
    .rst_n          (rst_n),
    .arr_busy       (arr_busy),
    .fpga_state     (fpga_state),
    .df_req_s       (df_req_s),
    .spi_cs_n_s     (spi_cs_n_s),
    .spi_sck_s      (spi_sck_s),
    .mbx_path_active(mbx_path_active),
    .arr_spi_grant  (arr_spi_grant),
    .own_code       (own_code),
    .flash_cs_n_out (flash_cs_n_out),
    .df_req_reject  (steer_df_req_reject)
  );

  assign mux_sel = own_code;   // 0=MBX/1=ARR/2=MCU 直通（DD §6.3）

  // 借道期物理闪存 SPI 直通（SCK/MOSI 同源 2FF·匹配延迟）；余态 Mode0 空闲电平
  assign flash_sck_out  = (own_code == OWN_MCU_FLASH) ? spi_sck_s  : 1'b0;
  assign flash_mosi_out = (own_code == OWN_MCU_FLASH) ? spi_mosi_s : 1'b0;

  // ---- spi_slave：邮箱从机（SL_FSM）----
  logic [7:0]  sl_cmd;
  logic [15:0] sl_addr;
  logic [7:0]  sl_len;
  logic        sl_hdr_valid, sl_wr_strobe, sl_rd_strobe, sl_access_nack, sl_frame_err;
  logic [2:0]  sl_err_kind;
  logic [7:0]  sl_wr_data, sl_rd_data;
  logic        spi_miso, spi_miso_oe;

  fpga_mbx_spi_slave u_slave (
    .clk_sys        (clk_sys),
    .rst_n          (rst_n),
    .mbx_path_active(mbx_path_active),
    .spi_cs_n_s     (spi_cs_n_s),
    .spi_sck_s      (spi_sck_s),
    .spi_mosi_s     (spi_mosi_s),
    .spi_miso       (spi_miso),
    .spi_miso_oe    (spi_miso_oe),
    .sl_cmd         (sl_cmd),
    .sl_addr        (sl_addr),
    .sl_len         (sl_len),
    .sl_hdr_valid   (sl_hdr_valid),
    .sl_wr_strobe   (sl_wr_strobe),
    .sl_wr_data     (sl_wr_data),
    .sl_rd_strobe   (sl_rd_strobe),
    .sl_rd_data     (sl_rd_data),
    .sl_access_nack (sl_access_nack),
    .sl_frame_err   (sl_frame_err),
    .sl_err_kind    (sl_err_kind)
  );

  // SPI_MISO：仅 OWN_MBX 驱动——OE 出口交 00 册片脚 OBUFT（Vivado 禁内部三态·MISO 网与闪存 DO 共铜）
  assign SPI_MISO    = spi_miso;
  assign SPI_MISO_OE = spi_miso_oe;

  // ---- reg_file：MDR 地图（写拒执行点）----
  logic        rf_dbg_done, rf_dbg_ok, rf_dbg_active;
  logic [15:0] rf_dbg_err;
  logic [63:0] rf_dbg_rdata;
  logic        rf_dbg_req, rf_dbg_wr, rf_dbg_iou;
  logic [15:0] rf_dbg_target, rf_dbg_addr_hi, rf_dbg_addr_lo, rf_dbg_len;
  logic [15:0] rf_dbg_d0, rf_dbg_d1, rf_dbg_d2, rf_dbg_d3;

  fpga_mbx_reg_file u_reg_file (
    .clk_sys          (clk_sys),
    .rst_n            (rst_n),
    .sl_hdr_valid     (sl_hdr_valid),
    .sl_cmd           (sl_cmd),
    .sl_addr          (sl_addr),
    .sl_len           (sl_len),
    .sl_wr_strobe     (sl_wr_strobe),
    .sl_wr_data       (sl_wr_data),
    .sl_rd_strobe     (sl_rd_strobe),
    .sl_rd_data       (sl_rd_data),
    .sl_access_nack   (sl_access_nack),
    .sl_frame_err     (sl_frame_err),
    .sl_err_kind_i    (sl_err_kind),
    .fpga_state       (fpga_state),
    .global_mute      (global_mute),
    .busy_force       (busy_force),
    .ready            (ready),
    .df_req_level     (df_req_s),
    .own_code         (own_code),
    .fault_latch_bits (fault_latch_bits),
    .fault_code       (fault_code),
    .rf_enable        (rf_enable),
    .fuse_sense_i     (fuse_sense),
    .stat_blank_act   (stat_blank_act),
    .stat_freq_rej    (stat_freq_rej),
    .stat_pwr_clamp   (stat_pwr_clamp),
    .stat_chirp_oow   (stat_chirp_oow),
    .stat_cpw_code0   (stat_cpw_code0),
    .stat_trig_act    (stat_trig_act),
    .stat_sync_act    (stat_sync_act),
    .stat_chirp_act   (stat_chirp_act),
    .cnt_chirp_oow_inc(cnt_chirp_oow_inc),
    .cnt_cpw_code0_inc(cnt_cpw_code0_inc),
    .last_ftw_x       (last_ftw_x),
    .last_ftw_y       (last_ftw_y),
    .last_acw_x       (last_acw_x),
    .last_acw_y       (last_acw_y),
    .arr_ver_strobe   (arr_ver_strobe),
    .arr_ver_data     (arr_ver_data),
    .arr_crc_data     (arr_crc_data),
    .arr_cfg_strobe   (arr_cfg_strobe),
    .cfg_part_default (cfg_part_default),
    .cfg_blank_tmo    (cfg_blank_tmo),
    .cfg_base_ftw_x   (cfg_base_ftw_x),
    .cfg_base_ftw_y   (cfg_base_ftw_y),
    .cfg_fm_gain      (cfg_fm_gain),
    .cfg_freq_min     (cfg_freq_min),
    .cfg_freq_max     (cfg_freq_max),
    .cfg_pwr_max_x    (cfg_pwr_max_x),
    .cfg_pwr_max_y    (cfg_pwr_max_y),
    .maint_err_i      (maint_err),
    .notify_status_i  (notify_status),
    .evt_df_req_illegal(steer_df_req_reject), // ①ERR_FLAGS bit0 展宽直联
    .evt_maint_reject (evt_maint_reject),       // ②TOP 终拒回馈入口
    .evt_debug_reject (1'b0),                   // ③进调试拒 reg_file 本地置位·入口集成轮确认
    .dbg_req_o        (rf_dbg_req),
    .dbg_wr_o         (rf_dbg_wr),
    .dbg_iou_o        (rf_dbg_iou),
    .dbg_target_o     (rf_dbg_target),
    .dbg_addr_hi_o    (rf_dbg_addr_hi),
    .dbg_addr_lo_o    (rf_dbg_addr_lo),
    .dbg_len_o        (rf_dbg_len),
    .dbg_d0_o         (rf_dbg_d0),
    .dbg_d1_o         (rf_dbg_d1),
    .dbg_d2_o         (rf_dbg_d2),
    .dbg_d3_o         (rf_dbg_d3),
    .dbg_done_i       (rf_dbg_done),
    .dbg_ok_i         (rf_dbg_ok),
    .dbg_err_i        (rf_dbg_err),
    .dbg_rdata_i      (rf_dbg_rdata),
    .dbg_active_o     (rf_dbg_active),
    .req_maint        (req_maint),
    .allow_recover    (allow_recover),
    .mute_soft        (mute_soft),
    .fault_clear_req  (fault_clear_req),
    .mdr_ctrl_mode    (mdr_ctrl_mode),
    .soft_ftw_x       (soft_ftw_x),
    .soft_ftw_y       (soft_ftw_y),
    .soft_acw_x       (soft_acw_x),
    .soft_acw_y       (soft_acw_y),
    .soft_latch_tgl   (soft_latch_tgl),
    .mdr_base_ftw_x   (mdr_base_ftw_x),
    .mdr_base_ftw_y   (mdr_base_ftw_y),
    .mdr_fm_gain      (mdr_fm_gain),
    .mdr_freq_min     (mdr_freq_min),
    .mdr_freq_max     (mdr_freq_max),
    .mdr_pwr_max_x    (mdr_pwr_max_x),
    .mdr_pwr_max_y    (mdr_pwr_max_y),
    .mdr_blank_tmo_s  (mdr_blank_tmo_s),
    .prot_en_o        (prot_en_o),
    .rf_fb_en_o       (rf_fb_en_o)
  );

  assign req_debug = rf_dbg_active;   // 门闩生效电平（DD §6.1）

  // ---- dbg_proxy：DG_FSM 两态＋超时（叶级握手→01 册 dbg_exec）----
  fpga_mbx_dbg_proxy u_dbg_proxy (
    .clk_sys   (clk_sys),
    .rst_n     (rst_n),
    .dbg_active(rf_dbg_active),
    .dbg_req   (rf_dbg_req),
    .dbg_wr    (rf_dbg_wr),
    .dbg_iou   (rf_dbg_iou),
    .dbg_target(rf_dbg_target),
    .dbg_addr_hi(rf_dbg_addr_hi),
    .dbg_addr_lo(rf_dbg_addr_lo),
    .dbg_len   (rf_dbg_len),
    .dbg_d0    (rf_dbg_d0),
    .dbg_d1    (rf_dbg_d1),
    .dbg_d2    (rf_dbg_d2),
    .dbg_d3    (rf_dbg_d3),
    .dbg_done  (rf_dbg_done),
    .dbg_ok    (rf_dbg_ok),
    .dbg_err   (rf_dbg_err),
    .dbg_rdata (rf_dbg_rdata),
    .x_req     (dbg_req),
    .x_en      (dbg_en),
    .x_wr      (dbg_wr),
    .x_iou     (dbg_iou),
    .x_target  (dbg_target),
    .x_addr_hi (dbg_addr_hi),
    .x_addr_lo (dbg_addr_lo),
    .x_len     (dbg_len),
    .x_wdata   (dbg_wdata),
    .x_busy    (dbg_busy),
    .x_done    (dbg_done),
    .x_err     (dbg_err),
    .x_rdata   (dbg_rdata)
  );

endmodule
