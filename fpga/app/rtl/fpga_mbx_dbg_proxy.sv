// fpga_mbx_dbg_proxy.sv
// 职责：调试窗代理（DG_FSM 两态＋超时·DD_FPGA-04 v0.8 §4.4/§5/§7.4/§8）——目标译码与禁态拒绝，
//       叶级握手转发执行面（01 册 dbg_exec·窗总线 01 册 TOP §11「dbg_*」行同构）
// 模块主名：fpga_mbx_dbg_proxy
// 分工边界（DD 定谳·禁越界）：
//   本件＝门闩后目标合法性译码（SRAM 裁/未知目标拒）＋DSA 7 bit 码域错（§7.4 行 4）＋
//        超时预算监视（BRAM ≤1 ms／AD9910 ≤10 ms·§7.4·ICD §7 无另载）＋强制退调试中止；
//   01 册 dbg_exec（第三刀）＝AD9910 只读白名单（地址与字节长度真源＝01 册·禁抄 ICD 示意地址）、
//        TARGET 2 区号细表（addr_hi 1=X/2=Y·0..1023）、TARGET 4 灌码＋LE＋退出强制最大并锁存、
//        执行超时 P_T_DBG_TO=2 ms、CFG_FSM∈C_OK 二次门。
// 承旧对照（旧仓 fpga_dds_dbg_proxy @d06fd7c·非字节平移＝分工重划）：旧 P_IDLE 本地执行的
//   AD9910 地址/字节长校验与 DSA LEN 校验随执行面移 01 册；本件保留目标集译码＋DSA 码域
//   （d0/d1 高 9 位非 0→DBG_ERR=6·D-07 承旧）。
// 申报面（集成轮对表）：①窗总线宽度取 ICD 寄存器面 16 bit／数据 64 bit（{d3,d2,d1,d0} 低字在前）
//   ②执行面忙时再写 DBG_CMD 被吞（单事务在途·沿旧 reg_file/dbg_proxy 行为·强制退调试兜底）
//   ③强制退调中止回报 DBG_ERR=NOT_EN（门闩已塌·冻结码表内最近码）④DBG_STATE「忙 3」沿旧未实现。
// 日期：2026-12-11

module fpga_mbx_dbg_proxy
  import fpga_mbx_pkg::*;
(
  input  logic        clk_sys,
  input  logic        rst_n,
  // 门闩面（reg_file dbg_active_o 直通·强制退调真源在 reg_file：DF_REQ/OWN_MCU_FLASH→门闩塌）
  input  logic        dbg_active,       // 高＝DBG_STATE=已使能
  // reg_file 窗（已过门闩受理的单拍 strobe＋字段保持）
  input  logic        dbg_req,
  input  logic        dbg_wr,
  input  logic        dbg_iou,          // DBG_CMD=4：仅公共同源 IO_UPDATE（D-11·不经 SPI）
  input  logic [15:0] dbg_target,
  input  logic [15:0] dbg_addr_hi,
  input  logic [15:0] dbg_addr_lo,
  input  logic [15:0] dbg_len,
  input  logic [15:0] dbg_d0, dbg_d1, dbg_d2, dbg_d3,
  // 回 reg_file（done 单拍·ok＝err==0 合成·reg_file 侧写 STATUS/ERR/DATA0..3）
  output logic        dbg_done,
  output logic        dbg_ok,
  output logic [15:0] dbg_err,
  output logic [63:0] dbg_rdata,
  // 叶级握手→01 册 dbg_exec（01 册 TOP §11 dbg_* 窗总线：req→busy/done/err/rdata）
  output logic        x_req,
  output logic        x_en,             // dbg_active 直通（01 册门＝dbg_en＋C_OK·退出撤销归 01 册）
  output logic        x_wr,
  output logic        x_iou,
  output logic [15:0] x_target,
  output logic [15:0] x_addr_hi,
  output logic [15:0] x_addr_lo,
  output logic [15:0] x_len,
  output logic [63:0] x_wdata,
  input  logic        x_busy,           // 执行面占线（新请求即拒·DBG_ERR_BUSY）
  input  logic        x_done,           // 单拍完成脉冲
  input  logic [15:0] x_err,            // 0＝成功（ICD DBG_ERR 码族）
  input  logic [63:0] x_rdata
);
  // 超时预算（04 册 §7.4·@100 MHz；DSA/IOU 无 DD 预算→不限·强制退调试兜底）
  localparam logic [31:0] P_T_DBG_TO_BRAM_CYC = 32'd100_000;   // BRAM ≤1 ms
  localparam logic [31:0] P_T_DBG_TO_DDS_CYC  = 32'd1_000_000; // AD9910 ≤10 ms
  localparam logic [31:0] P_T_DBG_TO_NONE     = 32'hFFFF_FFFF;

  typedef enum logic {DG_IDLE, DG_WAIT} dg_e;
  dg_e          st_q;
  logic [15:0]  tgt_q;
  logic [31:0]  to_cnt_q;
  logic [31:0]  to_lim_q;
  logic         req_acc_q;   // 执行面已受理（busy/done 任一观测）·x_req 即撤

  function automatic logic [31:0] to_budget(input logic [15:0] t);
    unique case (t)
      DBG_TGT_BRAM:   return P_T_DBG_TO_BRAM_CYC;
      DBG_TGT_AD9910: return P_T_DBG_TO_DDS_CYC;
      default:        return P_T_DBG_TO_NONE; // DSA/IOU：无预算·强制退调试兜底
    endcase
  endfunction

  assign x_en     = dbg_active;
  assign dbg_rdata = x_rdata;

  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      st_q     <= DG_IDLE;
      tgt_q    <= 16'h0;
      to_cnt_q <= 32'h0;
      to_lim_q <= P_T_DBG_TO_NONE;
      req_acc_q<= 1'b0;
      dbg_done <= 1'b0;
      dbg_ok   <= 1'b0;
      dbg_err  <= 16'h0;
      x_req    <= 1'b0;
      x_wr     <= 1'b0;
      x_iou    <= 1'b0;
      x_target <= 16'h0;
      x_addr_hi<= 16'h0;
      x_addr_lo<= 16'h0;
      x_len    <= 16'h0;
      x_wdata  <= 64'h0;
    end else begin
      dbg_done <= 1'b0;   // 单拍脉冲
      unique case (st_q)
        DG_IDLE: begin
          if (dbg_req) begin
            // 禁态拒绝（§4.4/§7.4）：门闩防塌；目标 1（SRAM 裁·DBG_CAPS bit0=0）与未知目标拒；
            // 执行面忙拒（BUSY）；DSA 写码域错（d0/d1 高 9 位非 0→ERR=6·D-07 承旧）
            if (!dbg_active) begin
              dbg_done <= 1'b1; dbg_ok <= 1'b0; dbg_err <= DBG_ERR_NOT_EN;
            end else if (x_busy) begin
              dbg_done <= 1'b1; dbg_ok <= 1'b0; dbg_err <= DBG_ERR_BUSY;
            end else if ((dbg_target != DBG_TGT_BRAM) && (dbg_target != DBG_TGT_AD9910) &&
                         (dbg_target != DBG_TGT_DSA)) begin
              dbg_done <= 1'b1; dbg_ok <= 1'b0; dbg_err <= DBG_ERR_BAD_TARGET; // 含 SRAM 裁
            end else if (dbg_wr && (dbg_target == DBG_TGT_DSA) &&
                         ((dbg_d0[15:7] != 9'h0) ||
                          ((dbg_addr_hi == DBG_AXIS_XY) && (dbg_d1[15:7] != 9'h0)))) begin
              dbg_done <= 1'b1; dbg_ok <= 1'b0; dbg_err <= DBG_ERR_LEN;
            end else begin
              // 叶级转发（地址/长度/白名单校验＝01 册 dbg_exec·DD §7.4 真源分派）
              x_wr      <= dbg_wr;
              x_iou     <= dbg_iou;
              x_target  <= dbg_target;
              x_addr_hi <= dbg_addr_hi;
              x_addr_lo <= dbg_addr_lo;
              x_len     <= dbg_len;
              x_wdata   <= {dbg_d3, dbg_d2, dbg_d1, dbg_d0};
              tgt_q     <= dbg_target;
              to_lim_q  <= to_budget(dbg_target);
              to_cnt_q  <= 32'h0;
              req_acc_q <= 1'b0;
              x_req     <= 1'b1;
              st_q      <= DG_WAIT;
            end
          end
        end

        DG_WAIT: begin
          if (!dbg_active) begin
            // 强制退调试（§4.4：DF_REQ 高/OWN_MCU_FLASH→reg_file 门闩塌→本件中止事务）
            x_req    <= 1'b0;
            dbg_done <= 1'b1; dbg_ok <= 1'b0; dbg_err <= DBG_ERR_NOT_EN; // 申报面③
            st_q     <= DG_IDLE;
          end else if (x_done) begin
            x_req    <= 1'b0;
            dbg_done <= 1'b1;
            dbg_ok   <= (x_err == 16'h0);
            dbg_err  <= x_err;
            st_q     <= DG_IDLE;
          end else begin
            if (x_busy) req_acc_q <= 1'b1;
            if (req_acc_q) x_req <= 1'b0;          // 受理即撤请求
            if (to_lim_q != P_T_DBG_TO_NONE) begin
              if (to_cnt_q + 32'd1 >= to_lim_q) begin
                x_req    <= 1'b0;
                dbg_done <= 1'b1; dbg_ok <= 1'b0; dbg_err <= DBG_ERR_DDS_TO;
                st_q     <= DG_IDLE;
              end else begin
                to_cnt_q <= to_cnt_q + 32'd1;
              end
            end
            // 忙期再写 DBG_CMD＝吞（单事务在途·申报面②·强制退调试兜底）
          end
        end

        default: st_q <= DG_IDLE;
      endcase
    end
  end
endmodule
