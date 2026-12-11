// aodf_chirp_stub.sv —— 13 册（FPGA-CHIRP chirp 自步进引擎）最小行为桩
// 桩件纪律：仅 sim/（禁入量产文件集）·观测源缺省零（CS00 链不消费步进面）
// 申报面：桩端口面＝最小注入面非契约·13 册开码轮按其 DD 端口表实装替换
// 日期：2026-12-11

module aodf_chirp (
  input  logic pdclk,               // 步进发射主域（桩内不消费）
  input  logic rst_play_pd,         // pdclk 域复位（00 册 §5.5 钉名 rst_play_pd_x/y·桩共用）
  input  logic clk_play,            // 配置面
  input  logic rst_play,
  output logic stat_chirp_oow,      // bit4 事件脉冲（缺省零）
  output logic stat_cpw_code0,      // bit5 事件脉冲（缺省零）
  output logic stat_chirp_act,      // bit8 事件粘滞（缺省零）
  output logic cnt_chirp_oow_inc,   // CNT_CHIRP_OOW 计数脉冲
  output logic cnt_cpw_code0_inc    // CNT_CPW_CODE0 计数脉冲
);
  assign stat_chirp_oow     = 1'b0;
  assign stat_cpw_code0     = 1'b0;
  assign stat_chirp_act     = 1'b0;
  assign cnt_chirp_oow_inc  = 1'b0;
  assign cnt_cpw_code0_inc  = 1'b0;
endmodule
