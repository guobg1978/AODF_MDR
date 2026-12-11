// aodf_flt_stub.sv —— 05 册（FPGA-FLT 故障与射频保护）最小行为桩
// 桩件纪律：仅 sim/（禁入量产文件集）
// 缺省行为＝传感器不判故（mute_force=0）；**mmcm 掉锁单拍直锁粘滞腿实装**（00 册 §3.5 v0.11：
//   同步后 ~locked 下降沿零去抖单 clk_sys 拍即锁存→fault_latched 粘滞·CS00-09② 可跑）；
//   粘滞清＝fault_clear_req 脉冲（stub 简化·05 册实装含锁存链/清锁路径/复位脸解耦 rst_flt_pin）
// 位选申报＝FAULT_LATCH bit8/FAULT_CODE 码 9 系 00 册 v0.12 mmcm 腿位选·全位选随 05 册实装对表
// 申报面：桩端口面＝最小注入面非契约·05 册开码轮按其 DD §7 实装替换
// 日期：2026-12-11

module aodf_flt (
  input  logic        clk_sys,
  input  logic        rst_sys,
  input  logic        rst_flt_pin,       // 解耦复位脸＝FPGA_NRST（§3.5·粘滞锁存位不受运行相域复位清零·CS00-09②）
  input  logic        mmcm_locked,       // 双消费独立 2FF（TOP 复位树另有同构链·§5.4.5）
  input  logic        vswr_lat_x, vswr_lat_y,
  input  logic        fwd_ok_x, fwd_ok_y,
  input  logic        fuse_24v_ok_x, fuse_24v_ok_y,
  input  logic        dds_1v8_ok, lmk_pll_ok,
  input  logic        fault_clear_req,   // CTRL_CMD=1（单拍）
  input  logic        allow_recover,     // CTRL_CMD=7
  input  logic [15:0] prot_en, rf_fb_en,
  output logic        mute_force,        // 硬保护锁存（A 层源·缺省零）
  output logic        fault_latched,     // 硬故障锁存（→FAULT＋mute_hard_fault 源）
  output logic [15:0] fault_latch_bits,  // FAULT_LATCH(0x0004) 镜像
  output logic [15:0] fault_code,        // FAULT_CODE(0x0021) 镜像
  output logic        rf_enable,         // B 层（寄 1 拍·复位默认 0）
  output logic        rf_en_mbx,         // 镜像 B（STATUS0 bit7＝镜像 B 禁混名 C）
  output logic [1:0]  fuse_sense         // FUSE_SENSE(0x007F) 值源
);
  // mmcm 独立 2FF＋单拍直锁粘滞（§3.5 v0.11·复位脸＝rst_flt_pin 解耦域——粘滞位不受运行相
  //   掉锁压回的域复位清零·TB 备料轮勘正；05 册实装按其 DD §7 复位表）
  logic lk_a, lk_b, mmcm_sticky;
  always_ff @(posedge clk_sys or posedge rst_flt_pin) begin
    if (rst_flt_pin) begin
      lk_a <= 1'b0; lk_b <= 1'b0; mmcm_sticky <= 1'b0;
    end else begin
      lk_a <= mmcm_locked;
      lk_b <= lk_a;
      if (lk_b && !lk_a) mmcm_sticky <= 1'b1;               // 下降沿零去抖单拍锁存
      else if (fault_clear_req) mmcm_sticky <= 1'b0;        // 显式清故障（stub 简化·无条件链）
    end
  end

  // 传感面 2FF（判故链缺省不判·05 册实装）
  logic [1:0] fuse_q;
  always_ff @(posedge clk_sys or posedge rst_sys) begin
    if (rst_sys) fuse_q <= 2'b00;
    else         fuse_q <= {fuse_24v_ok_x, fuse_24v_ok_y};
  end

  assign fault_latched   = mmcm_sticky;                   // 桩面唯一故障源＝mmcm 掉锁腿
  assign mute_force      = 1'b0;                          // 传感判故缺省零（CS00 链不注故）
  assign fault_latch_bits = mmcm_sticky ? (16'h1 << 8) : 16'h0;
  assign fault_code      = mmcm_sticky ? 16'd9 : 16'h0;
  assign rf_enable       = allow_recover && !mmcm_sticky; // stub 简化（05 册 rf_en_drv 实装）
  assign rf_en_mbx       = rf_enable;                     // E＝镜像 B（§8 禁混名抽查面）
  assign fuse_sense      = fuse_q;
endmodule
