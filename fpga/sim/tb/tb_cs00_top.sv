// tb_cs00_top.sv —— CS00 必做用例台（TOP＋u_mbx 真＋六桩·联仿向量 00 册 §1 T1 层拓扑）
// DUT＝aodf_top（MMCM/复位两相门闩/主 FSM/A 层两级消隐/BUSY/闪存 mux 胶合）；
// 桩面＝u_dds/u_chirp/u_syn/u_flt/u_arr/u_cfg（fpga/sim/stubs/）＋DFlash 桩＋MCU SPI 主 BFM；
// 判据真源＝DD_FPGA-00 v0.16 §3/§4/§5/§6/§8＋ICD-MBX §4a/§5 冻行＋CS00 联仿向量用例表
// 快照＝LEG=0 全套（默认 INIT 超时 4 s 不触）／LEG=1 仅 CS00-01 超时腿（INIT_TO_CYC 快窗）
// 桩件纪律：仅 sim/（PLAN §1·禁量产）·force/探针面＝sim 侧注入与观测（申报面逐用例随注）
// 日期：2026-12-11

`timescale 1ns/1ps

module tb_cs00_top;
  import fpga_mbx_pkg::*;
  import tb_util_pkg::*;

  parameter int LEG         = 0;             // 0=全套·1=仅 INIT 超时腿
  parameter int INIT_TO_CYC = 400_000_000;   // 4 s @100 MHz（LEG=1 快照覆盖为快窗）

  // ---- TB 侧采样钟（100 MHz 自由跑·与 MMCM 输出同频异步相位·行为台激励/采样基准）----
  logic clk_sys = 1'b0;
  always #5 clk_sys = ~clk_sys;

  // ---- 参考钟（100 MHz LVDS 对·可停振）＋NRST ----
  logic fpga_refclk_in = 1'b0, fpga_refclk_n = 1'b1;
  bit   clk_run = 1'b1;
  always #5 begin
    if (clk_run) begin
      fpga_refclk_in = ~fpga_refclk_in;
      fpga_refclk_n  = ~fpga_refclk_n;
    end
  end
  logic FPGA_NRST;
  logic pdclk_x = 1'b0, pdclk_y = 1'b0;      // AD9910 SYNC_CLK（桩内不消费·静态电平）

  // ---- MCU 侧硬线 ----
  logic       DF_REQ = 1'b0, FPGA_FORCE_BOOT = 1'b0, SPI_PATH_SEL = 1'b0;
  logic [3:0] MBX_RSVD = 4'h0;
  logic       DDS_SDO = 1'b0;

  // ---- 传感组（缺省安全＝OK 全高）----
  logic VSWR_LAT_X = 1'b0, VSWR_LAT_Y = 1'b0;
  logic FWD_OK_X = 1'b1, FWD_OK_Y = 1'b1;
  logic FUSE_24V_OK_X = 1'b1, FUSE_24V_OK_Y = 1'b1;
  logic DDS_1V8_OK = 1'b1, LMK_PLL_OK = 1'b1;

  // ---- GH 双缆并口（空闲＝归一化无效态·Tier2 注入口）----
  logic [19:0] mdr_x_d = 20'h0, mdr_y_d = 20'h0;
  logic [1:0]  mdr_x_mux = 2'h0, mdr_y_mux = 2'h0;
  logic        mdr_x_latch = 1'b0, mdr_y_latch = 1'b0;
  logic        mdr_x_trig = 1'b1, mdr_y_trig = 1'b1;   // 低有效·空闲＝高（§5.4.2 v0.8）
  logic        mdr_x_sync = 1'b0, mdr_y_sync = 1'b0;   // 高有效·空闲＝低
  logic        mdr_x_blank = 1'b0, mdr_y_blank = 1'b0; // Tier2 外部消隐注入（高有效暂定·06-T10 会签）

  // ---- 出脚面 ----
  logic RST_DONE, BUSY, SPI_MISO, DFLASH_MISO;
  logic DFLASH_SCK, DFLASH_MOSI, DFLASH_CS_N;
  wire  OSK, IO_UPDATE, DSA_LE, RF_ENABLE;
  wire [6:0] DSA_DATA;
  wire  DDS_SCLK, DDS_SDI, DDS_CS_X, DDS_CS_Y;

  // ---- 桩与 BFM ----
  dflash_stub u_df (.sck(DFLASH_SCK), .mosi(DFLASH_MOSI), .cs_n(DFLASH_CS_N), .miso(DFLASH_MISO));
  spi_mcu_if  u_spi ();
  logic [15:0] rv;
  logic [7:0]  rb [0:63];
  logic [7:0]  fb [0:63];

  // ---- DUT（TOP＋u_mbx 真＋六桩）----
  aodf_top #(.P_T_INIT_DONE_CYC(INIT_TO_CYC)) dut (
    .fpga_refclk_in(fpga_refclk_in), .fpga_refclk_n(fpga_refclk_n), .FPGA_NRST(FPGA_NRST),
    .pdclk_x(pdclk_x), .pdclk_y(pdclk_y),
    .RST_DONE(RST_DONE),
    .DF_REQ(DF_REQ), .BUSY(BUSY),
    .FPGA_FORCE_BOOT(FPGA_FORCE_BOOT), .SPI_PATH_SEL(SPI_PATH_SEL),
    .SPI_SCLK(u_spi.sck), .SPI_MOSI(u_spi.mosi), .SPI_MISO(SPI_MISO), .SPI_CS_N(u_spi.cs_n),
    .MBX_RSVD(MBX_RSVD),
    .DFLASH_SCK(DFLASH_SCK), .DFLASH_MOSI(DFLASH_MOSI), .DFLASH_CS_N(DFLASH_CS_N),
    .DFLASH_MISO(DFLASH_MISO),
    .mdr_x_d(mdr_x_d), .mdr_y_d(mdr_y_d),
    .mdr_x_mux(mdr_x_mux), .mdr_y_mux(mdr_y_mux),
    .mdr_x_latch(mdr_x_latch), .mdr_y_latch(mdr_y_latch),
    .mdr_x_trig(mdr_x_trig), .mdr_y_trig(mdr_y_trig),
    .mdr_x_sync(mdr_x_sync), .mdr_y_sync(mdr_y_sync),
    .mdr_x_blank(mdr_x_blank), .mdr_y_blank(mdr_y_blank),
    .OSK(OSK), .IO_UPDATE(IO_UPDATE), .DSA_LE(DSA_LE), .DSA_DATA(DSA_DATA),
    .DDS_SCLK(DDS_SCLK), .DDS_SDI(DDS_SDI), .DDS_SDO(DDS_SDO),
    .DDS_CS_X(DDS_CS_X), .DDS_CS_Y(DDS_CS_Y),
    .SYNC_SMP_ERR_X(1'b0), .SYNC_SMP_ERR_Y(1'b0),
    .RF_ENABLE(RF_ENABLE),
    .VSWR_LAT_X(VSWR_LAT_X), .VSWR_LAT_Y(VSWR_LAT_Y),
    .FWD_OK_X(FWD_OK_X), .FWD_OK_Y(FWD_OK_Y),
    .FUSE_24V_OK_X(FUSE_24V_OK_X), .FUSE_24V_OK_Y(FUSE_24V_OK_Y),
    .DDS_1V8_OK(DDS_1V8_OK), .LMK_PLL_OK(LMK_PLL_OK)
  );

  // ---- 全程监视器：主状态码表禁码（CS00-03 判定·码 1/2/10/11 与未定义码零出现）----
  int mon_state_err = 0;
  always @(posedge clk_sys)
    if (RST_DONE && !(dut.st_q inside {ST_IDLE, ST_MAINT, ST_DFLASH_BORROW,
                                       ST_INIT, ST_FAULT, ST_DEBUG}))
      mon_state_err++;

  // ---- 平台任务 ----
  task automatic wait_clks(int n);
    repeat (n) @(posedge clk_sys);
  endtask

  task automatic do_reset(input int ns = 600);   // ≥500 ns（PLAN §2）
    FPGA_NRST = 1'b0;
    u_spi.cs_n = 1'b1; u_spi.sck = 1'b0; u_spi.mosi = 1'b0;
    #(ns);
    FPGA_NRST = 1'b1;
  endtask

  task automatic wait_boot_idle();
    @(posedge RST_DONE);
    wait (dut.st_q == ST_IDLE);
    wait_clks(4);
  endtask

  task automatic chk_rd16(input logic [15:0] addr, input logic [15:0] exp,
                          string tag, string msg);
    u_spi.rd16(addr, rv);
    chk_eq(rv, exp, 16, tag, $sformatf("%s [0x%04h] got=0x%04h exp=0x%04h", msg, addr, rv, exp));
  endtask

  task automatic mmcm_glitch_1clk();   // ②运行期单拍低毛刺注入（force 桩面·申报）
    force dut.mmcm_locked = 1'b0;
    wait_clks(2);
    release dut.mmcm_locked;
  endtask

  task automatic fault_inject_recover(string tag);   // 毛刺→FAULT→清故障→IDLE 全链
    mmcm_glitch_1clk();
    wait (dut.st_q == ST_FAULT);
    wait_clks(20);
    u_spi.rd16(ADDR_FPGA_STATE, rv);
    chk_eq(rv, ST_FAULT, 8, tag, "毛刺注入→FAULT(6) 寄存器面");
    u_spi.rd16(ADDR_CTRL_CMD, rv);
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_CLEAR_FAULT);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    chk(dut.st_q === ST_IDLE, tag, "清故障＋硬锁存解除→IDLE（§4.1 guard）");
  endtask

  // =====================================================================
  // CS00-01 · BOOT 全时序六步
  // =====================================================================
  task automatic cs00_01();
    realtime t_lock, t_rd;
    section("CS00-01 BOOT 全时序六步");
    do_reset();
    // 步②③：锁相→滞回门闩→RST_DONE（两相释放面）
    wait (dut.mmcm_locked === 1'b1);
    t_lock = $realtime;
    @(posedge RST_DONE);
    t_rd = $realtime;
    chk((t_rd >= t_lock + 32 * 10 - 40), "CS00-01",
        $sformatf("③RST_DONE 门闩后释放（lock→RST_DONE=%0t ns ≥驻留 320 ns）", t_rd - t_lock));
    // 步④：INIT 驻留（探针面·寄存器读判据滞后声明）
    wait_clks(2);
    chk(dut.st_q === ST_INIT, "CS00-01", "④INIT(5) 驻留（探针面）");
    chk(BUSY === 1'b1, "CS00-01", "④INIT 禁态 BUSY 高");
    // 步⑤⑥：自检（dds+arr 桩链）→IDLE
    wait (dut.st_q == ST_IDLE);
    wait_clks(8);
    chk(dut.st_q === ST_IDLE, "CS00-01", "⑥自检过→IDLE(0)");
    chk(BUSY === 1'b0, "CS00-01", "⑥IDLE 期 BUSY 撤");
    u_spi.rd16(ADDR_FPGA_STATE, rv);
    chk_eq(rv, ST_IDLE, 8, "CS00-01", "⑥FPGA_STATE=0 寄存器面");
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_READY], "CS00-01", "MDR_STAT bit0=1（MCU_STAT_1 拉高判据·旁证面）");
  endtask

  // =====================================================================
  // CS00-02 · FORCE 高维护窗往返（APP 面·10 册消费申报）
  // =====================================================================
  task automatic cs00_02();
    section("CS00-02 FORCE 高维护窗往返");
    FPGA_FORCE_BOOT = 1'b1;
    wait_clks(50);
    chk(dut.st_q === ST_IDLE, "CS00-02", "APP 期 FORCE 拨动零效果（FORCE_IGNORE 面）");
    chk(dut.st_q !== ST_GOLDEN_MAINT, "CS00-02", "APP FSM 不产生码 8（GOLDEN_MAINT＝10 册配置路径）");
    FPGA_FORCE_BOOT = 1'b0;
    wait_clks(20);
    chk(dut.st_q === ST_IDLE, "CS00-02", "FORCE 撤后状态保持");
    chk(mon_state_err == 0, "CS00-02", $sformatf("全程禁码监视零违例（%0d）", mon_state_err));
  endtask

  // =====================================================================
  // CS00-03 · 主状态码表与禁码（逐态遍历）
  // =====================================================================
  task automatic cs00_03();
    section("CS00-03 主状态码表与禁码");
    // IDLE→MAINT(3)
    u_spi.wr16(ADDR_MAINT_CMD, 16'd1);
    wait (dut.st_q == ST_MAINT);
    wait_clks(8);
    chk(dut.st_q === ST_MAINT, "CS00-03", "MAINT(3) 进入门");
    u_spi.rd16(ADDR_FPGA_STATE, rv);
    chk_eq(rv, ST_MAINT, 8, "CS00-03", "MAINT 寄存器面");
    // MAINT→DFLASH_BORROW(4)→回 MAINT
    DF_REQ = 1'b1;
    wait (dut.st_q == ST_DFLASH_BORROW);
    wait_clks(8);
    chk(dut.st_q === ST_DFLASH_BORROW, "CS00-03", "DFLASH_BORROW(4) 借道进门");
    DF_REQ = 1'b0;
    wait (dut.st_q == ST_MAINT);
    // MAINT→IDLE
    u_spi.wr16(ADDR_MAINT_CMD, 16'd2);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    chk(dut.st_q === ST_IDLE, "CS00-03", "退维护→IDLE");
    // IDLE→DEBUG(7)（门闩路径＝已消隐面·CTRL 3）
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_MUTE);
    wait_clks(4);
    u_spi.wr16(ADDR_DBG_EN, DBG_EN_KEY);
    wait (dut.st_q == ST_DEBUG);
    wait_clks(8);
    chk(dut.st_q === ST_DEBUG, "CS00-03", "DEBUG(7) 门闩进线");
    u_spi.rd16(ADDR_FPGA_STATE, rv);
    chk_eq(rv, ST_DEBUG, 8, "CS00-03", "DEBUG 寄存器面");
    // 退调试→IDLE
    u_spi.wr16(ADDR_DBG_EN, 16'h0000);
    wait (dut.st_q == ST_IDLE);
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_UNMUTE);
    wait_clks(10);
    chk(dut.st_q === ST_IDLE, "CS00-03", "退调试＋撤消隐→IDLE");
    // FAULT(6)（毛刺桩面）＋恢复
    fault_inject_recover("CS00-03");
    chk(mon_state_err == 0, "CS00-03", $sformatf("全程禁码监视零违例（%0d）", mon_state_err));
  endtask

  // =====================================================================
  // CS00-04 · A 层两级消隐（v0.13 两级口径）
  // =====================================================================
  task automatic cs00_04();
    section("CS00-04 A 层两级消隐");
    // 基线＝非消隐
    wait_clks(4);
    chk(dut.global_mute_q === 1'b0, "CS00-04", "基线非消隐（IDLE 无源）");
    // Tier1 源＝mute_soft
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_MUTE);
    wait_clks(10);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_BLANK_ACT], "CS00-04", "Tier1 mute_soft→blank_act 执行态（MDR bit1）");
    u_spi.rd16(ADDR_STATUS0, rv);
    chk(rv[STAT0_BIT_BLANK], "CS00-04", "STATUS0 bit6 消隐面");
    chk(OSK === 1'b0, "CS00-04", "OSK 关断面（桩缺省关断）");
    chk(DSA_DATA === 7'h7F, "CS00-04", "DSA 不动（最大衰减缺省面）");
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_UNMUTE);
    wait_clks(10);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_BLANK_ACT], "CS00-04", "Tier1 撤源恢复（按源归预算·01 册权威窗实装面）");
    // Tier1 源＝mute_state（进维护）
    u_spi.wr16(ADDR_MAINT_CMD, 16'd1);
    wait (dut.st_q == ST_MAINT);
    wait_clks(10);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_BLANK_ACT], "CS00-04", "Tier1 mute_state（维护禁态）消隐生效");
    u_spi.wr16(ADDR_MAINT_CMD, 16'd2);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_BLANK_ACT], "CS00-04", "禁态撤→消隐撤");
    // Tier2＝外部消隐双缆（clk_play 2FF·高有效暂定）
    mdr_x_blank = 1'b1;
    wait_clks(10);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_BLANK_ACT], "CS00-04", "Tier2 ext_blank_x→blank_act（双重 ≤140 ns 预算＝01 册实装面）");
    chk(DSA_DATA === 7'h7F, "CS00-04", "Tier2 DSA 不动");
    mdr_x_blank = 1'b0;
    wait_clks(10);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_BLANK_ACT], "CS00-04", "Tier2 撤源恢复");
    // Tier1 源＝硬故障锁存（毛刺桩面）
    fault_inject_recover("CS00-04");
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_BLANK_ACT], "CS00-04", "恢复后非消隐基线");
    // P_VSWR_MASK_NS 废止面＝零独立行为（v0.13 两级口径·随注申报）
  endtask

  // =====================================================================
  // CS00-05 · 五层正交（ARCH §7 禁混名抽查）
  // =====================================================================
  task automatic cs00_05();
    section("CS00-05 五层正交");
    // A 层（消隐）单独关断
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_MUTE);
    wait_clks(10);
    chk(OSK === 1'b0, "CS00-05", "A 层关断→无有效射频（OSK 关断面）");
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_UNMUTE);
    wait_clks(10);
    // B 层（RF_ENABLE）单独关断
    u_spi.wr16(ADDR_CTRL_ARG0, 16'h0001);
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_ALLOW_RECOVER);
    wait_clks(10);
    chk(RF_ENABLE === 1'b1, "CS00-05", "B 层使能（allow_recover 面）");
    u_spi.rd16(ADDR_STATUS0, rv);
    chk(rv[STAT0_BIT_RF_EN], "CS00-05", "STATUS0 bit7 跟随 B（E＝镜像 B 面）");
    // C 层（RF_FB_EN 投退寄存器·执行＝05 册实装面）
    u_spi.wr16(ADDR_RF_FB_EN, 16'h0001);
    chk_rd16(ADDR_RF_FB_EN, 16'h0001, "CS00-05", "C 层 RF_FB_EN 写受理");
    u_spi.rd16(ADDR_STATUS0, rv);
    chk(rv[STAT0_BIT_RF_EN], "CS00-05", "E＝镜像 B 非镜像 C（C 变而 bit7 不随）");
    // B 层关断
    u_spi.wr16(ADDR_CTRL_ARG0, 16'h0000);
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_ALLOW_RECOVER);
    wait_clks(10);
    chk(RF_ENABLE === 1'b0, "CS00-05", "B 层关断→RF_ENABLE 落");
    u_spi.rd16(ADDR_STATUS0, rv);
    chk(!rv[STAT0_BIT_RF_EN], "CS00-05", "E 镜像面回落一致");
    u_spi.wr16(ADDR_RF_FB_EN, 16'h0003);
  endtask

  // =====================================================================
  // CS00-06 · BUSY 禁态集（拍板㉙ 两源）
  // =====================================================================
  task automatic cs00_06();
    section("CS00-06 BUSY 禁态集");
    // MAINT 禁态
    u_spi.wr16(ADDR_MAINT_CMD, 16'd1);
    wait (dut.st_q == ST_MAINT);
    wait_clks(8);
    chk(BUSY === 1'b1, "CS00-06", "MAINT 禁态 BUSY 高");
    // 借道期（禁态＋df 两源）
    DF_REQ = 1'b1;
    wait (dut.st_q == ST_DFLASH_BORROW);
    wait_clks(8);
    chk(BUSY === 1'b1, "CS00-06", "借道期 BUSY 高");
    DF_REQ = 1'b0;
    wait (dut.st_q == ST_MAINT);
    // 退维护收尾且 DF 低→撤
    u_spi.wr16(ADDR_MAINT_CMD, 16'd2);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    chk(BUSY === 1'b0, "CS00-06", "退维护收尾＋DF_REQ 低→BUSY 撤");
    // IDLE 期 DF_REQ 高（非法面）→df 源仍 BUSY 高
    DF_REQ = 1'b1;
    wait_clks(12);
    chk(BUSY === 1'b1, "CS00-06", "DF_REQ 高期间 BUSY 高（df 源·拍板㉙）");
    DF_REQ = 1'b0;
    wait_clks(12);
    chk(BUSY === 1'b0, "CS00-06", "DF_REQ 低→BUSY 撤");
    u_spi.wr16(ADDR_ERR_FLAGS, 16'h0000);   // 非法拉高面清（err 粘滞 W0C）
  endtask

  // =====================================================================
  // CS00-07 · 装载期隔离双面（重验④·联 CS04-05/CS07-06）
  // force 桩面＝dds_boot_done 压低持 INIT 窗＋arr_boot_go 顶起跑装载窗（申报）
  // =====================================================================
  task automatic cs00_07();
    section("CS00-07 装载期隔离双面");
    do_reset();
    @(posedge RST_DONE);
    force dut.dds_boot_done = 1'b0;   // INIT 窗保持（dds 桩自举面封停）
    force dut.arr_boot_go   = 1'b1;   // 装载窗在 INIT 内跑（arr 桩·含尾拍私有 strobe）
    wait_clks(10);
    chk(dut.st_q === ST_INIT, "CS00-07", "INIT 窗保持（force 桩面）");
    // ①MCU 从口写（BFM 写帧）→全拒保持前值＋bit5
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'h0005);
    u_spi.wr16(ADDR_MDR_BLANK_TMO_S, 16'd60);
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(rv[FRMST_BIT_SEM_NACK], "CS00-07", $sformatf("①INIT 写拒 bit5（0x%04h）", rv));
    chk_rd16(ADDR_MDR_FM_GAIN, 16'h000C, "CS00-07", "①全拒保持前值（增益）");
    chk_rd16(ADDR_MDR_BLANK_TMO_S, 16'd30, "CS00-07", "①全拒保持前值（TMO）");
    // ②同窗 u_arr 私有回填（装载窗尾拍 strobe·arr 桩）＋bit9 自清
    wait (dut.arr_done === 1'b1);
    wait_clks(6);
    chk_rd16(ADDR_ARR_VER, 16'h0100, "CS00-07", "②ARR_VER 回填成功（arr 桩缺省样值）");
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_ARR_NULL], "CS00-07", "②MDR_STAT bit9 自清可见");
    // 双面收口：出 INIT 后写恢复（排除全局门锁死反模式）
    release dut.arr_boot_go;
    release dut.dds_boot_done;
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'h0009);
    chk_rd16(ADDR_MDR_FM_GAIN, 16'h0009, "CS00-07", "双面收口：出 INIT 后写恢复");
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'h000C);
  endtask

  // =====================================================================
  // CS00-08 · 借道往返五步（联 CS04-03）
  // =====================================================================
  task automatic cs00_08();
    section("CS00-08 借道往返五步");
    // 步①维护确认
    u_spi.wr16(ADDR_MAINT_CMD, 16'd1);
    wait (dut.st_q == ST_MAINT);
    wait_clks(8);
    chk(dut.st_q === ST_MAINT, "CS00-08", "步①维护确认 MAINT(3)");
    // 步②拉 DF_REQ→DFLASH_BORROW
    DF_REQ = 1'b1;
    wait (dut.st_q == ST_DFLASH_BORROW);
    wait_clks(P_T_SETTLE_MUX_CYC + 10);
    chk(dut.st_q === ST_DFLASH_BORROW, "CS00-08", "步②DFLASH_BORROW(4)");
    chk(dut.mbx_mux_sel === OWN_MCU_FLASH, "CS00-08", "步②定向 OWN_MCU_FLASH");
    u_spi.rd16(ADDR_STATUS0, rv);
    chk(rv[STAT0_BIT_FLASH_MAINT], "CS00-08", "STATUS0 bit2 闪存维护面");
    // 步③闪存窗（MCU 停读邮箱·裸钟读 DFlash 桩 0xA5 连流直通面）
    fb[0] = 8'h03; fb[1] = 8'h00; fb[2] = 8'h00; fb[3] = 8'h00;   // READ 命令＋24 位地址
    u_spi.raw_clock(6, fb, rb);
    chk((rb[4] == 8'hA5) && (rb[5] == 8'hA5), "CS00-08",
        $sformatf("步③闪存窗直通面（DO 回读 0x%02x/0x%02x）", rb[4], rb[5]));
    u_spi.rd16(ADDR_MBX_VER, rv);
    chk((rv != P_MBX_VER), "CS00-08",
        $sformatf("步③借道期邮箱不可达属预期（无从机应答·读回 0x%04h≠0x%04h）", rv, P_MBX_VER));
    // 步④置低→读状态→回 MAINT
    DF_REQ = 1'b0;
    wait (dut.st_q == ST_MAINT);
    wait_clks(P_T_SETTLE_MUX_CYC + 10);
    chk(dut.mbx_mux_sel === OWN_MBX, "CS00-08", "步④借道归还 OWN_MBX");
    u_spi.rd16(ADDR_FPGA_STATE, rv);
    chk_eq(rv, ST_MAINT, 8, "CS00-08", "步④读状态=MAINT");
    u_spi.rd16(ADDR_MBX_VER, rv);
    chk((rv == P_MBX_VER), "CS00-08", "步④邮箱恢复可读");
    // 步⑤退维护撤 BUSY
    u_spi.wr16(ADDR_MAINT_CMD, 16'd2);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    chk(dut.st_q === ST_IDLE, "CS00-08", "步⑤退维护 IDLE(0)");
    chk(BUSY === 1'b0, "CS00-08", "步⑤BUSY 撤");
  endtask

  // =====================================================================
  // CS00-09 · 复位两相门闩（联 CS05-03）
  // =====================================================================
  task automatic cs00_09();
    realtime t_nrst, t_rd;
    section("CS00-09 复位两相门闩");
    // ①NRST 再断言→门闩重驻留面（上电毛刺＝MMCM 模型 locked 无注入口·由本判据＋②覆盖·申报）
    t_nrst = $realtime;
    do_reset(200);
    @(posedge RST_DONE);
    t_rd = $realtime;
    chk((t_rd >= t_nrst + 32 * 10 - 40), "CS00-09",
        $sformatf("①NRST 再断言→RST_DONE 重驻留释放（%0t ns）", t_rd - t_nrst));
    wait_boot_idle();
    // ②运行期单拍低毛刺→FLT 单拍直锁粘滞＋global_mute＋域复位压回
    mmcm_glitch_1clk();
    wait (dut.st_q == ST_FAULT);
    wait_clks(20);
    chk(dut.fault_latched_s === 1'b1, "CS00-09", "②FLT 单拍直锁粘滞保持（域复位压回不清）");
    chk(dut.global_mute_q === 1'b1, "CS00-09", "②global_mute 消隐面");
    u_spi.rd16(ADDR_FAULT_LATCH, rv);
    chk_eq(rv, 16'h0100, 16, "CS00-09", "②FAULT_LATCH bit8（mmcm 腿位选·全位选随 05 册对表）");
    chk_rd16(ADDR_FAULT_CODE, 16'd9, "CS00-09", "②FAULT_CODE=9");
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_CLEAR_FAULT);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    // ③停振注入＋恢复重走复位重建（出光面安全＋BOOT 全链重走）
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_UNMUTE);
    wait_clks(6);
    clk_run = 1'b0;                       // 参考钟冻结（clk_sys/clk_play 停·桩面）
    force dut.mmcm_locked = 1'b0;         // 停振 lock 丢失桩面（MMCM 模型停振行为不判·申报）
    #2000;
    chk(OSK === 1'b0, "CS00-09", "③停振期出光面安全（OSK 关断保持）");
    release dut.mmcm_locked;
    clk_run = 1'b1;
    do_reset();
    wait_boot_idle();
    chk(dut.st_q === ST_IDLE, "CS00-09", "③恢复重走复位重建（BOOT 全链→IDLE）");
    chk(mon_state_err == 0, "CS00-09", $sformatf("全程禁码监视零违例（%0d）", mon_state_err));
  endtask

  // =====================================================================
  // CS00-10 · 织物仲裁 MAINT（互斥面）
  // =====================================================================
  task automatic cs00_10();
    section("CS00-10 织物仲裁 MAINT");
    // INIT 期进维护拒（err_maint_reject·仅自 IDLE/FAULT）——INIT 窗保持＝force 桩面（同 CS00-07）
    do_reset();
    @(posedge RST_DONE);
    force dut.dds_boot_done = 1'b0;
    wait_clks(10);
    chk(dut.st_q === ST_INIT, "CS00-10", "INIT 窗保持（force 桩面）");
    u_spi.wr16(ADDR_MAINT_CMD, 16'd1);
    u_spi.rd16(ADDR_ERR_FLAGS, rv);
    chk(rv[ERRFL_BIT_MAINT_REJECT], "CS00-10", "INIT 期进维护拒（err_maint_reject·bit1）");
    release dut.dds_boot_done;
    wait_boot_idle();
    // IDLE→MAINT 进出合规
    u_spi.wr16(ADDR_MAINT_CMD, 16'd1);
    wait (dut.st_q == ST_MAINT);
    wait_clks(8);
    chk(dut.st_q === ST_MAINT, "CS00-10", "IDLE→MAINT 进入门");
    u_spi.wr16(ADDR_MAINT_CMD, 16'd2);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    chk(dut.st_q === ST_IDLE, "CS00-10", "MAINT→IDLE 退出合规");
    // DEBUG 与借道互斥（反序面＝DEBUG 期 DF_REQ→强制退调回 IDLE·不入 BORROW）
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_MUTE);
    wait_clks(4);
    u_spi.wr16(ADDR_DBG_EN, DBG_EN_KEY);
    wait (dut.st_q == ST_DEBUG);
    wait_clks(8);
    DF_REQ = 1'b1;
    wait (dut.st_q == ST_IDLE);
    wait_clks(P_T_SETTLE_MUX_CYC + 10);
    chk(dut.st_q === ST_IDLE, "CS00-10", "DEBUG 期 DF_REQ→强制退调回 IDLE（不入 BORROW·互斥）");
    chk(dut.mbx_mux_sel === OWN_MBX, "CS00-10", "互斥期不定向");
    u_spi.rd16(ADDR_ERR_FLAGS, rv);
    chk(rv[ERRFL_BIT_DF_REQ_ILLEGAL], "CS00-10", "IDLE 期 DF_REQ 非法面（bit0 粘滞）");
    DF_REQ = 1'b0;
    wait_clks(10);
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_UNMUTE);
    wait_clks(6);
    u_spi.wr16(ADDR_ERR_FLAGS, 16'h0000);
    chk(mon_state_err == 0, "CS00-10", $sformatf("全程禁码监视零违例（%0d）", mon_state_err));
  endtask

  // =====================================================================
  // CS00-11 · 工作流级场景（行为级预演·T1 桩面·后仿台同源）
  // =====================================================================
  task automatic cs00_11();
    section("CS00-11 工作流级场景（预演面）");
    // 全链刷新起点＝IDLE
    if (dut.st_q !== ST_IDLE) begin
      do_reset();
      wait_boot_idle();
    end
    // ①BOOT→②装载（CS00-07 双面已验·此处链内复证 ARR_VER 面）
    chk_rd16(ADDR_ARR_VER, 16'h0100, "CS00-11", "①②BOOT→装载（ARR_VER 回填面）");
    // ③编程（软控组写＋软锁存拍·01 册消费面）
    u_spi.wr32(ADDR_SOFT_FTW_X, 32'h000A_B000);
    u_spi.wr16(ADDR_SOFT_ACW_X, 16'h0F00);
    wait_clks(4);
    chk(dut.u_soft_ftw_x === 20'hAB000, "CS00-11", "③软控组 FTW_X 写入（TOP 直通面）");
    u_spi.wr16(ADDR_SOFT_LATCH_CMD, 16'h0001);
    wait_clks(4);
    chk(dut.u_soft_latch_tgl === 1'b1, "CS00-11", "③软锁存拍翻转沿（latch_tgl=1）");
    u_spi.wr16(ADDR_SOFT_LATCH_CMD, 16'h0001);
    wait_clks(4);
    chk(dut.u_soft_latch_tgl === 1'b0, "CS00-11", "③二次锁存拍翻转沿（奇偶翻转面）");
    // ④扫描（CS13＝13 册桩面·观测源缺省零申报）
    chk(dut.st_q === ST_IDLE, "CS00-11", "④扫描阶段零状态卡滞（chirp 桩面）");
    // ⑤故障注入→⑥清故障
    fault_inject_recover("CS00-11");
    // ⑦维护/借道（CS00-08 五步链内复证）
    u_spi.wr16(ADDR_MAINT_CMD, 16'd1);
    wait (dut.st_q == ST_MAINT);
    DF_REQ = 1'b1;
    wait (dut.st_q == ST_DFLASH_BORROW);
    DF_REQ = 1'b0;
    wait (dut.st_q == ST_MAINT);
    u_spi.wr16(ADDR_MAINT_CMD, 16'd2);
    wait (dut.st_q == ST_IDLE);
    wait_clks(10);
    chk(dut.st_q === ST_IDLE, "CS00-11", "⑦维护/借道往返合规");
    // ⑧升级演练（FORCE 拨动零效果·10 册实装面申报）
    FPGA_FORCE_BOOT = 1'b1; wait_clks(30); FPGA_FORCE_BOOT = 1'b0;
    wait_clks(20);
    chk(dut.st_q === ST_IDLE, "CS00-11", "⑧升级演练零效果（FORCE_IGNORE）");
    chk(mon_state_err == 0, "CS00-11", $sformatf("全链禁码监视零违例（%0d·零死锁零卡滞）", mon_state_err));
  endtask

  // =====================================================================
  // 主序列
  // =====================================================================
  initial begin
    $display("==== tb_cs00_top 启动（CS00-01..11·联仿向量 00 册必做·LEG=%0d INIT_TO=%0d）====",
             LEG, INIT_TO_CYC);
    if (LEG == 1) begin
      // 快照二＝仅 CS00-01 超时腿（INIT_TO_CYC 快窗）
      section("CS00-01 超时腿（LEG=1）");
      do_reset();
      @(posedge RST_DONE);
      wait_clks(6);
      chk(dut.st_q === ST_INIT, "CS00-01", "超时腿 INIT 驻留");
      chk(BUSY === 1'b1, "CS00-01", "超时腿 INIT 禁态 BUSY 高");
      wait (dut.st_q == ST_FAULT);
      wait_clks(20);
      chk(dut.st_q === ST_FAULT, "CS00-01", "INIT 超时→FAULT(6)（P_T_INIT_DONE 快窗）");
      u_spi.rd16(ADDR_FPGA_STATE, rv);
      chk_eq(rv, ST_FAULT, 8, "CS00-01", "超时腿 FPGA_STATE=6 寄存器面");
      u_spi.rd16(ADDR_MDR_STAT, rv);
      chk(!rv[MS_BIT_READY], "CS00-01", "超时腿 ready=0");
      $display("------------------------------------------------------------");
      $display("==== tb_cs00_top(LEG=1) 结束：PASS=%0d FAIL=%0d ====", pass_cnt, err_cnt);
      if (err_cnt != 0) $fatal(1, "CS00 超时腿存在失败项");
      $finish;
    end
    cs00_01();
    cs00_02();
    cs00_03();
    cs00_04();
    cs00_05();
    cs00_06();
    cs00_07();
    cs00_08();
    cs00_09();
    cs00_10();
    cs00_11();
    $display("------------------------------------------------------------");
    $display("==== tb_cs00_top 结束：PASS=%0d FAIL=%0d ====", pass_cnt, err_cnt);
    if (err_cnt != 0) $fatal(1, "CS00 用例存在失败项");
    $finish;
  end

  // 看门狗（防死锁挂死）
  initial begin
    if (LEG == 1) #10_000_000;
    else          #200_000_000;
    $display("[FAIL] CS00 · 看门狗超时（状态卡滞嫌疑）");
    $fatal(1, "CS00 watchdog");
  end

  initial begin
    $dumpfile("tb_cs00_top.vcd");
    $dumpvars(0, tb_cs00_top);
  end

endmodule
