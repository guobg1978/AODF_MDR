// aodf_arr_stub.sv —— 07 册（FPGA-ARR 补偿阵装载）最小行为桩
// 桩件纪律：仅 sim/（禁入量产文件集）
// 缺省行为＝arr_boot_go 上升后进入 busy 装载窗 P_LOAD_CYC 拍：窗内尾拍先打私有 strobe
//   （ARR_VER/ARR_CRC 回填＋PART_CFG 构建默认回装·CS00-07②「INIT 窗内私有回填」可跑），
//   随后 busy 落＋arr_done 置（CS00-01 INIT→IDLE 门）；Null=0/已标定=1 缺省
// 注入面＝TB 层次 force（busy 保持可注入·CS04-03 装载授权交互）
// 申报面：桩端口面＝最小注入面非契约·07 册开码轮按其 DD 实装替换
// 日期：2026-12-11

module aodf_arr (
  input  logic        clk_sys,
  input  logic        rst_sys,
  input  logic        arr_boot_go,       // INIT ∧ dds_boot_done（TOP·§5.7）
  input  logic        arr_spi_grant,     // steer 授权（电平）
  input  logic        dflash_miso,       // 作主读面（桩不消费）
  output logic        arr_busy,
  output logic        arr_done,
  output logic        arr_null,
  output logic        arr_calibrated,
  output logic        arr_ver_strobe,    // 私有 strobe（绕门链·§4.3.5）
  output logic [15:0] arr_ver_data,
  output logic [15:0] arr_crc_data,
  output logic        arr_cfg_strobe,
  output logic        cfg_part_default,
  output logic [15:0] cfg_blank_tmo,
  output logic [31:0] cfg_base_ftw_x, cfg_base_ftw_y,
  output logic [3:0]  cfg_fm_gain,
  output logic [31:0] cfg_freq_min, cfg_freq_max,
  output logic [13:0] cfg_pwr_max_x, cfg_pwr_max_y,
  output logic        a_sck, a_mosi, a_cs_n   // 作主 SPI 面（桩缺省空闲）
);
  localparam int unsigned P_LOAD_CYC = 200;

  logic       busy_q;
  logic [8:0] cnt_q;

  always_ff @(posedge clk_sys or posedge rst_sys) begin
    if (rst_sys) begin
      busy_q   <= 1'b0;
      cnt_q    <= '0;
      arr_done <= 1'b0;
    end else begin
      if (arr_boot_go && !busy_q && !arr_done) begin
        busy_q <= 1'b1;
        cnt_q  <= '0;
      end else if (busy_q) begin
        cnt_q <= cnt_q + 9'd1;
        if (cnt_q >= 9'(P_LOAD_CYC)) begin
          busy_q   <= 1'b0;
          arr_done <= 1'b1;
        end
      end
    end
  end

  // 装载窗尾拍私有 strobe（仍 INIT 窗内·arr_done 未置）
  logic strobe_q;
  always_ff @(posedge clk_sys or posedge rst_sys) begin
    if (rst_sys) strobe_q <= 1'b0;
    else         strobe_q <= busy_q && (cnt_q == 9'(P_LOAD_CYC - 1));
  end

  assign arr_busy        = busy_q;
  assign arr_ver_strobe  = strobe_q;
  assign arr_ver_data    = 16'h0100;        // 缺省样值（回填面实装归 07 册）
  assign arr_crc_data    = 16'hCAFE;
  assign arr_cfg_strobe  = strobe_q;
  assign cfg_part_default= 1'b0;            // PART_CFG 正常回装（缺省面）
  assign cfg_blank_tmo   = 16'd30;
  assign cfg_base_ftw_x  = 32'h2B85_2000;   // 01 册 P_FTW_BOOT（与 reg_file 默认同源）
  assign cfg_base_ftw_y  = 32'h2B85_2000;
  assign cfg_fm_gain     = 4'd12;
  assign cfg_freq_min    = 32'h0002_147B;   // 130 MHz round 码
  assign cfg_freq_max    = 32'h0003_5C29;   // 210 MHz round 码
  assign cfg_pwr_max_x   = 14'h3FFF;
  assign cfg_pwr_max_y   = 14'h3FFF;
  assign arr_null        = 1'b0;
  assign arr_calibrated  = arr_done;
  assign a_sck           = 1'b0;
  assign a_mosi          = 1'b0;
  assign a_cs_n          = 1'b1;
endmodule
