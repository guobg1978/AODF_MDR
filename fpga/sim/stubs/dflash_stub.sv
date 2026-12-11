// dflash_stub.sv —— DFlash（GD25Q64E 映像裁面）最小行为桩
// 桩件纪律：仅 sim/（联仿向量 00/04 册桩件表＋PLAN §1·禁入量产文件集）
// 缺省行为＝CS 低期间以固定字节 0xA5 连流（Mode 0：上升沿采样 MOSI·下降沿更新 MISO·MSB 先行）；
//   借道直通面（CS00-08 步③/CS04-11 不可达 1000 次）＝通路存活判据，命令/地址译码不裁判
// 申报面：桩面＝最小注入面非契约·07/10 册开码轮按 DFlash 模型（GD25Q64E 映像）实装替换
// 日期：2026-12-11

module dflash_stub (
  input  logic sck,
  input  logic mosi,
  input  logic cs_n,
  output logic miso
);
  localparam logic [7:0] P_PATTERN = 8'hA5;

  logic [2:0] bit_q;

  always @(negedge sck or posedge cs_n) begin
    if (cs_n) bit_q <= 3'd0;
    else      bit_q <= bit_q + 3'd1;
  end

  assign miso = cs_n ? 1'b1 : P_PATTERN[~bit_q];   // MSB 先行连流
endmodule
