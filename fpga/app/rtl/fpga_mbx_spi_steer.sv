// fpga_mbx_spi_steer.sv
// 职责：三向 SPI 所有者仲裁（ST_FSM）与装载授权（DD_FPGA-04 v0.8 §4.2/§7.1·七态承旧改主）
// 模块主名：fpga_mbx_spi_steer
// MDR 线改型平移（底材＝旧仓 fpga_mbx_spi_steer.sv @d06fd7c·非字节逐字：
//   ①OWN_DFL/TO_DFL/FROM_DFL→*_ARR 改名·判据 load_busy→arr_busy·授权 dfl_spi_grant→arr_spi_grant〔DD §4.2〕
//   ②DF_REQ 合法窗收缩＝{MAINT(3),DFLASH_BORROW(4)} 两态 NG-1·INIT(5) 期一律非法〔旧含 GOLDEN_MAINT 三态·MDR 态集裁〕
//   ③交接建立窗＝P_T_SETTLE_MUX_CYC 计数（10 册 v0.3 口径 250 ns·旧为 1 拍）
//   改写登记＝治理册 §6 v1.26·票 FPGA-IMPL-01）
// 日期：2026-12-11

module fpga_mbx_spi_steer
  import fpga_mbx_pkg::*;
(
  input  logic       clk_sys,
  input  logic       rst_n,
  input  logic       arr_busy,       // 高＝u_arr boot 装载占用（07 册·steer OWN_ARR 判据）
  input  logic [7:0] fpga_state,
  input  logic       df_req_s,
  input  logic       spi_cs_n_s,
  input  logic       spi_sck_s,
  output logic       mbx_path_active,
  output logic       arr_spi_grant,  // 高＝授权 ARR 作主读（电平）
  output logic [1:0] own_code,
  output logic       flash_cs_n_out,
  output logic       df_req_reject   // 电平＝非法 DF_REQ 拒绝定向（ERR_FLAGS bit0 展宽源·DD §4.2 ③）
);

  typedef enum logic [2:0] {
    ST_OWN_MBX    = 3'd0,
    ST_TO_ARR     = 3'd1,
    ST_OWN_ARR    = 3'd2,
    ST_FROM_ARR   = 3'd3,
    ST_TO_FLASH   = 3'd4,
    ST_OWN_FLASH  = 3'd5,
    ST_FROM_FLASH = 3'd6
  } st_fsm_e;

  st_fsm_e st_q, st_d;
  logic    cs_idle;
  logic    sck_idle;
  logic    df_legal;
  logic    handoff_done_q;
  logic [7:0] settle_cnt_q;

  function automatic logic is_handoff(st_fsm_e s);
    is_handoff = (s == ST_TO_ARR) || (s == ST_FROM_ARR) ||
                 (s == ST_TO_FLASH) || (s == ST_FROM_FLASH);
  endfunction

  assign cs_idle  = (spi_cs_n_s == 1'b1);
  assign sck_idle = (spi_sck_s == 1'b0);
  // NG-1 合法窗（DD §4.2 冻结·两态）＝MAINT(3)/DFLASH_BORROW(4)；INIT(5) 期一律非法（态集外自然成立）
  assign df_legal = (fpga_state == ST_MAINT) || (fpga_state == ST_DFLASH_BORROW);

  always_comb begin
    st_d          = st_q;
    df_req_reject = 1'b0;
    unique case (st_q)
      ST_OWN_MBX: begin
        if (arr_busy) begin
          st_d = ST_TO_ARR;                       // 硬规则①：装载占用优先·不打断
          if (df_req_s) df_req_reject = 1'b1;     // 忙中 DF_REQ 不完成借道＋拒绝记号（DD §4.2 ③）
        end else if (df_req_s && df_legal && cs_idle && sck_idle) begin
          st_d = ST_TO_FLASH;
        end else if (df_req_s) begin
          df_req_reject = 1'b1;                   // 非法窗（含 INIT 期）或脚面不空闲
        end
      end
      ST_TO_ARR: begin
        if (!arr_busy) begin
          st_d = ST_OWN_MBX;                      // 装载窗瞬间收场
        end else if (handoff_done_q) begin
          st_d = ST_OWN_ARR;                      // 片选已安全交接（建立窗计满）
        end
      end
      ST_OWN_ARR: begin
        if (!arr_busy) begin
          st_d = ST_FROM_ARR;
        end
      end
      ST_FROM_ARR: begin
        if (handoff_done_q) begin
          st_d = ST_OWN_MBX;                      // 授权已撤·邮箱路径恢复
        end
      end
      ST_TO_FLASH: begin
        if (arr_busy || !df_req_s || !df_legal) begin
          st_d = ST_OWN_MBX;                      // 受理前提失效即回退·不完成定向
        end else if (handoff_done_q) begin
          st_d = ST_OWN_FLASH;                    // 借道定向完成
        end
      end
      ST_OWN_FLASH: begin
        if (!df_req_s && cs_idle && sck_idle) begin
          st_d = ST_FROM_FLASH;                   // DF_REQ 置低且总线静默
        end
      end
      ST_FROM_FLASH: begin
        if (handoff_done_q) begin
          st_d = ST_OWN_MBX;
        end
      end
      default: st_d = ST_OWN_MBX;
    endcase
  end

  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      st_q           <= ST_OWN_MBX;
      settle_cnt_q   <= 8'd0;
      handoff_done_q <= 1'b0;
    end else begin
      st_q <= st_d;
      if (is_handoff(st_d)) begin
        if (st_q != st_d) begin                   // 刚进入交接态：片选强制高起步
          settle_cnt_q   <= 8'd1;
          handoff_done_q <= (P_T_SETTLE_MUX_CYC <= 1);
        end else if (settle_cnt_q >= P_T_SETTLE_MUX_CYC) begin
          settle_cnt_q   <= settle_cnt_q;         // 饱和停计·done 保持
          handoff_done_q <= 1'b1;
        end else begin
          settle_cnt_q   <= settle_cnt_q + 8'd1;
          handoff_done_q <= ((settle_cnt_q + 8'd1) >= P_T_SETTLE_MUX_CYC);
        end
      end else begin
        settle_cnt_q   <= 8'd0;
        handoff_done_q <= 1'b0;
      end
    end
  end

  // 毛刺禁令（DD §4.2 ④）：交接全程片选保持高·非当前所有者不翻串行钟
  always_comb begin
    mbx_path_active = 1'b0;
    arr_spi_grant   = 1'b0;
    own_code        = OWN_MBX;
    flash_cs_n_out  = 1'b1; // 交接与非闪存向：强制片选高·防窄脉冲
    unique case (st_q)
      ST_OWN_MBX: begin
        mbx_path_active = 1'b1;
        own_code        = OWN_MBX;
        flash_cs_n_out  = 1'b1;
      end
      ST_TO_ARR, ST_FROM_ARR: begin
        own_code       = OWN_ARR;
        flash_cs_n_out = 1'b1;
      end
      ST_OWN_ARR: begin
        arr_spi_grant  = 1'b1;
        own_code       = OWN_ARR;
        flash_cs_n_out = 1'b1; // 装载 CS 由 ARR 侧另线；共享脚保持安全高
      end
      ST_TO_FLASH, ST_FROM_FLASH: begin
        own_code       = OWN_MCU_FLASH;
        flash_cs_n_out = 1'b1;
      end
      ST_OWN_FLASH: begin
        own_code       = OWN_MCU_FLASH;
        flash_cs_n_out = spi_cs_n_s; // 闪存向：片选直通 MCU
      end
      default: begin
        mbx_path_active = 1'b1;
        own_code        = OWN_MBX;
        flash_cs_n_out  = 1'b1;
      end
    endcase
  end
endmodule
