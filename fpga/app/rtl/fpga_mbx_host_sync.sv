// fpga_mbx_host_sync.sv
// 职责：硬线与 SPI 入脚双触发器同步＋RST_DONE 缓冲（DD_FPGA-04 v0.8 §5/§7.5·承旧结构）
// 模块主名：fpga_mbx_host_sync
// MDR 线改型平移（底材＝旧仓 fpga_mbx_host_sync.sv @d06fd7c·增 rst_done 缓冲口＝DD §5 明派主责·改写登记＝治理册 §6 v1.26）
// 日期：2026-12-11

module fpga_mbx_host_sync (
  input  logic clk_sys,
  input  logic rst_n,
  input  logic df_req_i,
  input  logic spi_sck_i,
  input  logic spi_mosi_i,
  input  logic spi_cs_n_i,
  input  logic rst_done_i,    // 高＝就绪（真源 TOP·出脚寄存 clk_sys 一级·DD §6.1）
  output logic df_req_s,      // 与 df_req_level 同名同源出模块（DD §6.1·借道腿仲裁）
  output logic spi_sck_s,
  output logic spi_mosi_s,
  output logic spi_cs_n_s,
  output logic rst_done_o     // RST_DONE 缓冲→MCU（DD §6.3·复位默认 0）
);
  logic df_req_ff0, spi_sck_ff0, spi_mosi_ff0, spi_cs_n_ff0, rst_done_ff0;

  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      df_req_ff0   <= 1'b0;
      df_req_s     <= 1'b0;
      spi_sck_ff0  <= 1'b0;
      spi_sck_s    <= 1'b0;
      spi_mosi_ff0 <= 1'b0;
      spi_mosi_s   <= 1'b0;
      spi_cs_n_ff0 <= 1'b1;
      spi_cs_n_s   <= 1'b1;
      rst_done_ff0 <= 1'b0;
      rst_done_o   <= 1'b0;
    end else begin
      df_req_ff0   <= df_req_i;
      df_req_s     <= df_req_ff0;
      spi_sck_ff0  <= spi_sck_i;
      spi_sck_s    <= spi_sck_ff0;
      spi_mosi_ff0 <= spi_mosi_i;
      spi_mosi_s   <= spi_mosi_ff0;
      spi_cs_n_ff0 <= spi_cs_n_i;
      spi_cs_n_s   <= spi_cs_n_ff0;
      rst_done_ff0 <= rst_done_i;
      rst_done_o   <= rst_done_ff0;
    end
  end
endmodule
