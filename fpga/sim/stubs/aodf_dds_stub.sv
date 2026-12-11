// aodf_dds_stub.sv —— 01 册（FPGA-DDS 直通核与消隐门）最小行为桩
// 桩件纪律：仅 sim/（联仿向量 00 册 §1 T1 层·PLAN §1·禁入量产文件集）
// 缺省行为＝可跑 CS00-01 BOOT 链：rst_play 释放后 P_BOOT_CYC 拍置 dds_boot_done；
//   消费观测：stat_blank_act＝Tier1∨Tier2 执行态电平（对表 CS00-04）；TRIG/SYNC 归一化直通
//   （bit6 低有效聚合·bit7 高有效聚合·§5.4.2 v0.8 极性）；调试执行面＝4 拍自动 done（err=0）
// 注入面＝TB 层次 force（dds_boot_fail 可注入·CS00-01 超时第二遍）
// 申报面：桩端口面＝最小注入面非契约·01 册开码轮按其 DD §11 端口表实装替换
// 日期：2026-12-11

module aodf_dds (
  input  logic        clk_play,
  input  logic        rst_play,
  input  logic        pdclk,           // 桩内不消费（01 册 pdclk 出脚子域实装）
  input  logic        global_mute_p,   // Tier1（clk_sys→clk_play 2FF 后电平·TOP 供）
  input  logic        mute_ext,        // Tier2（§5.2 v0.13）
  input  logic [19:0] mdr_x_d, mdr_y_d,
  input  logic [1:0]  mdr_x_mux, mdr_y_mux,
  input  logic        mdr_x_latch, mdr_y_latch,
  input  logic        mdr_x_trig, mdr_y_trig,
  input  logic        mdr_x_sync, mdr_y_sync,
  input  logic        mdr_ctrl_mode,
  input  logic [19:0] soft_ftw_x, soft_ftw_y,
  input  logic [13:0] soft_acw_x, soft_acw_y,
  input  logic        soft_latch_tgl,
  input  logic [31:0] base_ftw_x, base_ftw_y,
  input  logic [3:0]  fm_gain,
  input  logic [31:0] freq_min, freq_max,
  input  logic [13:0] pwr_max_x, pwr_max_y,
  input  logic [15:0] blank_tmo_s,
  output logic        stat_blank_act,
  output logic        stat_freq_rej,      // 事件脉冲（缺省零）
  output logic        stat_pwr_clamp,     // 事件脉冲（缺省零）
  output logic        stat_trig_act,      // bit6 归一化有效态（TRIG IPU 低有效）
  output logic        stat_sync_act,      // bit7 归一化有效态（SYNC IPD 高有效）
  output logic [19:0] last_ftw_x, last_ftw_y,
  output logic [13:0] last_acw_x, last_acw_y,
  input  logic        dbg_en, dbg_wr, dbg_iou, dbg_req,
  input  logic [15:0] dbg_target, dbg_addr_hi, dbg_addr_lo, dbg_len,
  input  logic [63:0] dbg_wdata,
  output logic        dbg_busy, dbg_done,
  output logic [15:0] dbg_err,
  output logic [63:0] dbg_rdata,
  output logic        ioupd_req,
  output logic        dds_boot_done,
  output logic        dds_boot_fail,
  output logic        osk,                // 低＝关断（复位默认关断·§5.4.3）
  output logic        dsa_le,
  output logic [6:0]  dsa_data,           // 复位默认最大衰减 0x7F（安全）
  output logic        dds_sclk, dds_sdi,
  input  logic        dds_sdo,
  output logic        dds_cs_x, dds_cs_y
);
  localparam int unsigned P_BOOT_CYC = 50;

  logic [6:0] boot_cnt;
  logic [2:0] dbg_cnt;
  logic       dbg_wait;

  always_ff @(posedge clk_play or posedge rst_play) begin
    if (rst_play) begin
      boot_cnt      <= '0;
      dds_boot_done <= 1'b0;
      dds_boot_fail <= 1'b0;
      dbg_wait      <= 1'b0;
      dbg_cnt       <= '0;
      dbg_done      <= 1'b0;
      dbg_busy      <= 1'b0;
      dbg_err       <= 16'h0;
      dbg_rdata     <= 64'h0;
      stat_freq_rej <= 1'b0;
      stat_pwr_clamp<= 1'b0;
    end else begin
      // 自举链缺省：P_BOOT_CYC 后 done（CS00-01 INIT→IDLE 门）
      if (!dds_boot_done) begin
        if (boot_cnt >= 7'(P_BOOT_CYC)) dds_boot_done <= 1'b1;
        else                            boot_cnt <= boot_cnt + 7'd1;
      end
      // 调试执行面缺省：受理后 4 拍 done·ok（TARGET 白名单实装归 01 册 dbg_exec）
      dbg_done <= 1'b0;
      if (dbg_req && !dbg_wait) begin
        dbg_wait <= 1'b1;
        dbg_cnt  <= '0;
        dbg_busy <= 1'b1;
      end else if (dbg_wait) begin
        dbg_cnt <= dbg_cnt + 3'd1;
        if (dbg_cnt == 3'd3) begin
          dbg_wait <= 1'b0;
          dbg_busy <= 1'b0;
          dbg_done <= 1'b1;
          dbg_err  <= 16'h0;
          dbg_rdata<= 64'h0;
        end
      end
    end
  end

  // 执行态电平（CS00-04 对表面·blank_act＝01 册 §7.3 组成缺省近似＝Tier1∨Tier2）
  assign stat_blank_act = global_mute_p | mute_ext;
  // TRIG/SYNC 归一化有效态聚合（§5.4.2 v0.8：TRIG 低有效·SYNC 高有效）
  assign stat_trig_act  = (~mdr_x_trig) | (~mdr_y_trig);
  assign stat_sync_act  = mdr_x_sync | mdr_y_sync;
  assign last_ftw_x = 20'h0; assign last_ftw_y = 20'h0;
  assign last_acw_x = 14'h0; assign last_acw_y = 14'h0;
  assign ioupd_req  = 1'b0;
  // 出脚安全缺省：OSK 关断＋DSA 最大衰减
  assign osk      = 1'b0;
  assign dsa_le   = 1'b0;
  assign dsa_data = 7'h7F;
  assign dds_sclk = 1'b0;
  assign dds_sdi  = 1'b0;
  assign dds_cs_x = 1'b1;
  assign dds_cs_y = 1'b1;
endmodule
