// fpga_mbx_spi_slave.sv
// 职责：邮箱 SPI Mode0 从机帧解析（SL_FSM 十一态·DD_FPGA-04 v0.8 §4.1/§7.2 承旧全表）
// 模块主名：fpga_mbx_spi_slave
// MDR 线改型平移（底材＝旧仓 fpga_mbx_spi_slave.sv @d06fd7c·近逐字承旧·改写登记＝治理册 §6 v1.26）：
//   唯一修正＝frame_err_q 帧结束回 IDLE 时清零（旧版永粘无清·致 FRAME_STATUS 写 0 清后
//   无法再观测新帧错；配 reg_file 侧 sl_hdr_valid 沿捕获转存——FRAME_STATUS v0.14 粘滞＋计数闭环）
// 日期：2026-12-11

module fpga_mbx_spi_slave
  import fpga_mbx_pkg::*;
(
  input  logic        clk_sys,
  input  logic        rst_n,
  input  logic        mbx_path_active,
  input  logic        spi_cs_n_s,
  input  logic        spi_sck_s,
  input  logic        spi_mosi_s,
  output logic        spi_miso,
  output logic        spi_miso_oe,
  output logic [7:0]  sl_cmd,
  output logic [15:0] sl_addr,
  output logic [7:0]  sl_len,
  output logic        sl_hdr_valid,
  output logic        sl_wr_strobe,
  output logic [7:0]  sl_wr_data,
  output logic        sl_rd_strobe,
  input  logic [7:0]  sl_rd_data,
  input  logic        sl_access_nack,
  output logic        sl_frame_err,
  output logic [2:0]  sl_err_kind   // 帧错类（粘滞保持至下次置位）：0=非法命令/1=奇·超 LEN/3=撤 CS/4=nack 期·TB 备料轮补
);
  typedef enum logic [3:0] {
    SL_IDLE     = 4'd0,
    SL_CMD      = 4'd1,
    SL_ADDR_HI  = 4'd2,
    SL_ADDR_LO  = 4'd3,
    SL_LEN      = 4'd4,
    SL_TURN     = 4'd5,
    SL_DATA_WR  = 4'd6,
    SL_DATA_RD  = 4'd7,
    SL_DRAIN    = 4'd8,
    SL_WAIT_CS  = 4'd9,
    SL_ABORT    = 4'd10
  } sl_fsm_e;

  sl_fsm_e st_q;
  logic    sck_d;
  logic    sck_rise;
  logic    sck_fall;
  logic    cs_active;
  logic    path_ok;
  logic [2:0] bit_cnt_q;
  logic [7:0] shreg_q;
  logic [7:0] cmd_q;
  logic [15:0] addr_q;
  logic [7:0] len_q;
  logic [7:0] byte_cnt_q;
  logic [7:0] turn_cnt_q;
  logic [7:0] miso_sh_q;
  logic       frame_err_q;
  logic [2:0] err_kind_q;
  logic       stop_commit_q;
  // 读数据由寄存器堆在读选通后一拍给出：选通在前一字节第 4 个上升沿发出，
  // 字节边界后的第一个时钟下降沿装入，其余下降沿移位
  logic       rd_strobe_d;
  logic [7:0] nxt_q;
  logic       load_pend;

  assign cs_active = (spi_cs_n_s == 1'b0);
  assign path_ok   = mbx_path_active;
  assign sck_rise  = (spi_sck_s == 1'b1) && (sck_d == 1'b0);
  assign sck_fall  = (spi_sck_s == 1'b0) && (sck_d == 1'b1);

  assign sl_cmd       = cmd_q;
  assign sl_addr      = addr_q;
  assign sl_len       = len_q;
  assign sl_frame_err = frame_err_q;
  assign sl_err_kind  = err_kind_q;
  assign spi_miso     = miso_sh_q[7];
  assign spi_miso_oe  = mbx_path_active && cs_active &&
                        ((st_q == SL_TURN) || (st_q == SL_DATA_RD) || (st_q == SL_WAIT_CS));

  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      st_q          <= SL_IDLE;
      sck_d         <= 1'b0;
      bit_cnt_q     <= '0;
      shreg_q       <= '0;
      cmd_q         <= '0;
      addr_q        <= '0;
      len_q         <= '0;
      byte_cnt_q    <= '0;
      turn_cnt_q    <= '0;
      miso_sh_q     <= '0;
      frame_err_q   <= 1'b0;
      err_kind_q    <= 3'd3;
      stop_commit_q <= 1'b0;
      sl_hdr_valid  <= 1'b0;
      sl_wr_strobe  <= 1'b0;
      sl_wr_data    <= '0;
      sl_rd_strobe  <= 1'b0;
      rd_strobe_d   <= 1'b0;
      nxt_q         <= '0;
      load_pend     <= 1'b0;
    end else begin
      sck_d        <= spi_sck_s;
      sl_hdr_valid <= 1'b0;
      sl_wr_strobe <= 1'b0;
      sl_rd_strobe <= 1'b0;
      rd_strobe_d  <= sl_rd_strobe;
      if (rd_strobe_d) nxt_q <= sl_rd_data;

      if (!path_ok) begin
        st_q          <= SL_IDLE;
        bit_cnt_q     <= '0;
        stop_commit_q <= 1'b0;
      end else begin
        unique case (st_q)
          SL_IDLE: begin
            bit_cnt_q     <= '0;
            stop_commit_q <= 1'b0;
            load_pend     <= 1'b0;
            if (cs_active) begin
              st_q <= SL_CMD;
            end
          end

          SL_CMD: begin
            if (!cs_active) begin
              st_q        <= SL_ABORT;
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd3;   // 撤 CS 类
            end else if (sck_rise) begin
              shreg_q   <= {shreg_q[6:0], spi_mosi_s};
              bit_cnt_q <= bit_cnt_q + 3'd1;
              if (bit_cnt_q == 3'd7) begin
                cmd_q     <= {shreg_q[6:0], spi_mosi_s};
                bit_cnt_q <= '0;
                st_q      <= SL_ADDR_HI;
              end
            end
          end

          SL_ADDR_HI: begin
            if (!cs_active) begin
              st_q        <= SL_ABORT;
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd3;   // 撤 CS 类
            end else if (sck_rise) begin
              shreg_q   <= {shreg_q[6:0], spi_mosi_s};
              bit_cnt_q <= bit_cnt_q + 3'd1;
              if (bit_cnt_q == 3'd7) begin
                addr_q[15:8] <= {shreg_q[6:0], spi_mosi_s};
                bit_cnt_q    <= '0;
                st_q         <= SL_ADDR_LO;
              end
            end
          end

          SL_ADDR_LO: begin
            if (!cs_active) begin
              st_q        <= SL_ABORT;
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd3;   // 撤 CS 类
            end else if (sck_rise) begin
              shreg_q   <= {shreg_q[6:0], spi_mosi_s};
              bit_cnt_q <= bit_cnt_q + 3'd1;
              if (bit_cnt_q == 3'd7) begin
                addr_q[7:0] <= {shreg_q[6:0], spi_mosi_s};
                bit_cnt_q   <= '0;
                st_q        <= SL_LEN;
              end
            end
          end

          SL_LEN: begin
            if (!cs_active) begin
              st_q        <= SL_ABORT;
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd3;   // 撤 CS 类
            end else if (sck_rise) begin
              shreg_q   <= {shreg_q[6:0], spi_mosi_s};
              bit_cnt_q <= bit_cnt_q + 3'd1;
              if (bit_cnt_q == 3'd7) begin
                automatic logic [7:0] len_w = {shreg_q[6:0], spi_mosi_s};
                automatic logic      bad_cmd;
                automatic logic      bad_len;
                len_q       <= len_w;
                bit_cnt_q   <= '0;
                byte_cnt_q  <= '0;
                turn_cnt_q  <= '0;
                sl_hdr_valid <= 1'b1;
                bad_cmd = !((cmd_q == CMD_NOP) || (cmd_q == CMD_WRITE) || (cmd_q == CMD_READ));
                bad_len = (len_w > P_MBX_MAX_LEN[7:0]) ||
                          (((cmd_q == CMD_WRITE) || (cmd_q == CMD_READ)) && len_w[0]);
                if (bad_cmd || bad_len) begin
                  frame_err_q <= 1'b1;
                  err_kind_q  <= bad_cmd ? 3'd0 : 3'd1;   // 非法命令/奇·超 LEN
                  st_q        <= SL_DRAIN;
                end else if (cmd_q == CMD_READ) begin
                  st_q <= SL_TURN;
                end else if (cmd_q == CMD_WRITE) begin
                  st_q <= (len_w == 8'd0) ? SL_WAIT_CS : SL_DATA_WR;
                end else begin
                  // NOP
                  st_q <= (len_w == 8'd0) ? SL_WAIT_CS : SL_DRAIN;
                end
              end
            end
          end

          SL_TURN: begin
            if (!cs_active) begin
              st_q        <= SL_ABORT;
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd3;   // 撤 CS 类
            end else if (sck_rise) begin
              bit_cnt_q <= bit_cnt_q + 3'd1;
              if ((bit_cnt_q == 3'd3) && (turn_cnt_q + 8'd1 >= P_MBX_TURN_BYTES[7:0])) begin
                sl_rd_strobe <= 1'b1;
              end
              if (bit_cnt_q == 3'd7) begin
                bit_cnt_q  <= '0;
                turn_cnt_q <= turn_cnt_q + 8'd1;
                if (turn_cnt_q + 8'd1 >= P_MBX_TURN_BYTES[7:0]) begin
                  st_q      <= SL_DATA_RD;
                  load_pend <= 1'b1;
                end
              end
            end
            if (sck_fall) begin
              miso_sh_q <= {miso_sh_q[6:0], 1'b0};
            end
          end

          SL_DATA_WR: begin
            if (!cs_active) begin
              st_q        <= SL_ABORT;
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd3;   // 撤 CS 类
            end else if (sck_rise) begin
              shreg_q   <= {shreg_q[6:0], spi_mosi_s};
              bit_cnt_q <= bit_cnt_q + 3'd1;
              if (bit_cnt_q == 3'd7) begin
                bit_cnt_q  <= '0;
                sl_wr_data <= {shreg_q[6:0], spi_mosi_s};
                if (!stop_commit_q) begin
                  sl_wr_strobe <= 1'b1;
                end
                byte_cnt_q <= byte_cnt_q + 8'd1;
                if (byte_cnt_q + 8'd1 >= len_q) begin
                  st_q <= SL_WAIT_CS;
                end
              end
            end
            if (sl_access_nack) begin
              stop_commit_q <= 1'b1;
              frame_err_q   <= 1'b1;
              err_kind_q    <= 3'd4;   // nack 期（细目＝reg_file 即时捕获）
            end
          end

          SL_DATA_RD: begin
            if (!cs_active) begin
              st_q        <= SL_ABORT;
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd3;   // 撤 CS 类
            end else begin
              if (sck_fall) begin
                if (load_pend) begin
                  miso_sh_q <= nxt_q;
                  load_pend <= 1'b0;
                end else begin
                  miso_sh_q <= {miso_sh_q[6:0], 1'b0};
                end
              end
              if (sck_rise) begin
                bit_cnt_q <= bit_cnt_q + 3'd1;
                if ((bit_cnt_q == 3'd3) && (byte_cnt_q + 8'd1 < len_q)) begin
                  sl_rd_strobe <= 1'b1;
                end
                if (bit_cnt_q == 3'd7) begin
                  bit_cnt_q  <= '0;
                  byte_cnt_q <= byte_cnt_q + 8'd1;
                  if (byte_cnt_q + 8'd1 >= len_q) begin
                    st_q <= SL_WAIT_CS;
                  end else begin
                    load_pend <= 1'b1;
                  end
                end
              end
            end
            if (sl_access_nack) begin
              frame_err_q <= 1'b1;
              err_kind_q  <= 3'd4;     // nack 期（细目＝reg_file 即时捕获）
            end
          end

          SL_DRAIN: begin
            if (!cs_active) begin
              st_q        <= SL_IDLE;
              frame_err_q <= 1'b0; // MDR 修正：帧结束清（reg_file 帧头沿捕获已转存）
            end
          end

          SL_WAIT_CS: begin
            if (!cs_active) begin
              st_q        <= SL_IDLE;
              frame_err_q <= 1'b0; // MDR 修正：帧结束清
            end
          end

          SL_ABORT: begin
            st_q        <= SL_IDLE;
            frame_err_q <= 1'b0; // MDR 修正：帧中止收尾清（reg_file 沿捕获于置位拍已 set）
          end

          default: st_q <= SL_IDLE;
        endcase
      end
    end
  end
endmodule
