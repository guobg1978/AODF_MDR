// spi_mcu_if.sv —— MCU SPI 主 BFM（Mode 0/MSB 先行/字小端·帧层任务库）
// 桩件纪律：仅 sim/（联仿向量 04 册 §1 桩件表＋PLAN §1·禁入量产文件集）
// 帧协议（ICD-MBX §3 承旧·DD_FPGA-04 §4.1）：
//   帧头＝CMD(01 写/02 读/00 NOP)＋ADDR_HI＋ADDR_LO＋LEN(数据字节数·偶·≤64)
//   写帧＝头＋LEN 数据字节（寄存器 16 bit 字小端＝低字节在前·地址逐字自增）
//   读帧＝头＋1 空周转字节（P_MBX_TURN_BYTES=1）＋LEN 数据字节（从机下降沿更新·主机上升沿采样）
// 时序面＝Mode 0：MOSI 在 SCK 低电平建立·上升沿从机采样；MISO 上升沿主机采样
// 日期：2026-12-11

interface spi_mcu_if #(
  parameter real TH  = 40.0,   // SCK 半相位 ns（≈4.2 MHz·对 clk_sys 100 MHz 边沿采样 ≥4 拍余量）
  parameter real TCS = 100.0   // 片选建立/保持 ns
)();
  import fpga_mbx_pkg::*;
  logic sck  = 1'b0;
  logic mosi = 1'b0;
  logic cs_n = 1'b1;
  logic miso;                  // DUT 驱动侧

  // ---- 单字节交换（Mode 0·MSB 先行）----
  task automatic xfer_byte(input logic [7:0] tx, output logic [7:0] rx);
    for (int i = 7; i >= 0; i--) begin
      mosi = tx[i];
      #(TH);
      sck = 1'b1;
      #(TH);
      rx[i] = miso;
      sck = 1'b0;
      #(TH);
    end
  endtask

  // ---- 原始帧引擎：头＋（读周转）＋数据字节；n_tx_data 限定发送的数据字节数（部分中止面）----
  task automatic frame_bytes(
    input  logic [7:0]  cmd,
    input  logic [15:0] addr,
    input  logic [7:0]  len,
    input  logic [7:0]  txq [0:63],
    output logic [7:0]  rxq [0:63],
    input  int          n_tx_data = -1
  );
    logic [7:0] d;
    int n_data;
    n_data = (n_tx_data < 0) ? len : n_tx_data;
    cs_n = 1'b0;
    #(TCS);
    xfer_byte(cmd, d);
    xfer_byte(addr[15:8], d);
    xfer_byte(addr[7:0], d);
    xfer_byte(len, d);
    if (cmd == CMD_READ) xfer_byte(8'h00, d);   // 头后 1 空字节周转（P_MBX_TURN_BYTES）
    for (int k = 0; k < n_data; k++) begin
      xfer_byte(txq[k], rxq[k]);
    end
    cs_n = 1'b1;
    sck  = 1'b0;
    mosi = 1'b0;
    #(TCS);
  endtask

  // ---- 帧任务库 ----
  task automatic wr16(input logic [15:0] addr, input logic [15:0] w);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    tx[0] = w[7:0]; tx[1] = w[15:8];           // 字小端＝低字节在前
    frame_bytes(CMD_WRITE, addr, 8'd2, tx, rx);
  endtask

  task automatic wr16x2(input logic [15:0] addr, input logic [15:0] w0, input logic [15:0] w1);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    tx[0] = w0[7:0];  tx[1] = w0[15:8];
    tx[2] = w1[7:0];  tx[3] = w1[15:8];
    frame_bytes(CMD_WRITE, addr, 8'd4, tx, rx);
  endtask

  task automatic wr32(input logic [15:0] addr_lo, input logic [31:0] v);
    wr16x2(addr_lo, v[15:0], v[31:16]);
  endtask

  // u32 两帧分写（低字单独写面·CS04-07）
  task automatic wr32_split(input logic [15:0] addr_lo, input logic [15:0] lo, input logic [15:0] hi);
    wr16(addr_lo,     lo);
    wr16(addr_lo+1,   hi);
  endtask

  task automatic rd16(input logic [15:0] addr, output logic [15:0] w);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    frame_bytes(CMD_READ, addr, 8'd2, tx, rx);
    w = {rx[1], rx[0]};
  endtask

  task automatic rd32(input logic [15:0] addr_lo, output logic [31:0] v);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    frame_bytes(CMD_READ, addr_lo, 8'd4, tx, rx);
    v = {rx[3], rx[2], rx[1], rx[0]};
  endtask

  task automatic rd_bytes(input logic [15:0] addr, input int nbytes, output logic [7:0] rxq [0:63]);
    logic [7:0] tx [0:63];
    frame_bytes(CMD_READ, addr, nbytes[7:0], tx, rxq);
  endtask

  task automatic wr_bytes(input logic [15:0] addr, input int nbytes, input logic [7:0] txq [0:63]);
    logic [7:0] rx [0:63];
    frame_bytes(CMD_WRITE, addr, nbytes[7:0], txq, rx);
  endtask

  // 奇 LEN 注错帧（CS04-01②）
  task automatic wr_odd_len(input logic [15:0] addr, input logic [7:0] odd_len);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    frame_bytes(CMD_WRITE, addr, odd_len, tx, rx);
  endtask

  // 非法命令帧（0x03 WRITE_READ 裁＋任意野码·CS04-01）
  task automatic bad_cmd_frame(input logic [7:0] cmd, input logic [15:0] addr);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    frame_bytes(cmd, addr, 8'd2, tx, rx);
  endtask

  // 头后即撤 CS（CS04-01④·LEN 后零数据拍）
  task automatic abort_after_header(input logic [7:0] cmd, input logic [15:0] addr);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    frame_bytes(cmd, addr, 8'd4, tx, rx, 0);
  endtask

  // 写帧部分中止＝word0 完整（2 B）＋word1 半字（1 B）撤 CS（CS04-01④ 已提交保留/未提交丢弃面）
  task automatic abort_partial_word(input logic [15:0] addr,
                                    input logic [15:0] w0, input logic [7:0] w1_lo);
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    tx[0] = w0[7:0]; tx[1] = w0[15:8]; tx[2] = w1_lo;
    frame_bytes(CMD_WRITE, addr, 8'd4, tx, rx, 3);
  endtask

  // NOP 帧（len=0·帧错沿捕获结算触发面）
  task automatic nop_frame();
    logic [7:0] tx [0:63];
    logic [7:0] rx [0:63];
    frame_bytes(CMD_NOP, 16'h0000, 8'd0, tx, rx);
  endtask

  // ---- 裸钟任务（非邮箱协议面＝借道期闪存读等·CS00-08 步③）----
  task automatic raw_clock(input int nbytes, input logic [7:0] txq [0:63],
                           output logic [7:0] rxq [0:63]);
    logic [7:0] d;
    cs_n = 1'b0;
    #(TCS);
    for (int k = 0; k < nbytes; k++) begin
      xfer_byte(txq[k], rxq[k]);
    end
    cs_n = 1'b1;
    sck  = 1'b0;
    mosi = 1'b0;
    #(TCS);
  endtask

endinterface
