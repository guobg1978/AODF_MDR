// aodf_syn_stub.sv —— 02 册（FPGA-SYN 同步与 IO_UPDATE）最小行为桩
// 桩件纪律：仅 sim/（禁入量产文件集）
// 缺省行为＝ioupd_allow 常高放行·ioupd_req 透传为 IO_UPDATE 电平（02 册 IOB 单寄存实装）
// 申报面：桩端口面＝最小注入面非契约·02 册开码轮按其 DD §9.5/§11.3 实口清单替换
// 日期：2026-12-11

module aodf_syn (
  input  logic clk_play,
  input  logic rst_play,
  input  logic ioupd_req,           // 01 册调试/重写授权腿
  input  logic ioupd_cfg_req,       // 配置重写腿（10/02 册）
  input  logic sync_smp_err_x,      // 器件侧同步采样错脚（02 册双 FF 消费）
  input  logic sync_smp_err_y,
  output logic ioupd_o,             // 双片同源 IO_UPDATE（桩＝req∨cfg 直通电平）
  output logic ioupd_allow
);
  logic err_x_a, err_x_b, err_y_a, err_y_b;
  always_ff @(posedge clk_play or posedge rst_play) begin
    if (rst_play) begin
      err_x_a <= 1'b0; err_x_b <= 1'b0; err_y_a <= 1'b0; err_y_b <= 1'b0;
    end else begin
      err_x_a <= sync_smp_err_x; err_x_b <= err_x_a;
      err_y_a <= sync_smp_err_y; err_y_b <= err_y_a;
    end
  end
  assign ioupd_o     = ioupd_req | ioupd_cfg_req;
  assign ioupd_allow = 1'b1;
endmodule
