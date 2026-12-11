// tb_cs04_mbx.sv —— CS04 必做用例台（u_mbx 五子块全真·联仿向量 04 册 §1 模块台拓扑）
// DUT＝aodf_mbx（steer/slave/reg_file/dbg_proxy/host_sync）；
// 桩面＝主状态/会话镜像 TB 直驱＋u_arr strobe 注入＋dbg 叶级自动应答（TB 内）；
// 判据真源＝DD_FPGA-04 v0.8 §4/§7/§8/§9＋ICD-MBX v0.14 冻行（禁对照实现写 TC——判据面逐条对 DD/ICD 文面）
// 覆盖＝CS04-01..11（CS04-12＝第三刀联 01 真 RTL·本轮不跑）
// 桩件纪律：仅 sim/（PLAN §1·禁量产）
// 日期：2026-12-11

`timescale 1ns/1ps

module tb_cs04_mbx;
  import fpga_mbx_pkg::*;
  import tb_util_pkg::*;

  // ---- 时钟与复位 ----
  logic clk_sys = 1'b0;
  always #5 clk_sys = ~clk_sys;                       // 100 MHz（PLAN §2 平台最小件）
  logic rst_n;
  logic rst_done_i;

  // ---- 主状态/会话镜像注入面（模块台＝TB 直驱·00 册 §4 状态码真源消费）----
  logic [7:0] st_drv  = ST_INIT;
  logic       gmute   = 1'b1;                         // 已消隐（A 层·复位默认 1）
  logic       bforce  = 1'b1;
  logic       ready_i = 1'b0;
  logic       df_req  = 1'b0;
  logic       arr_busy = 1'b0;

  // ---- u_arr strobe 注入面（CS04-05②/CS04-10）----
  logic        a_ver_str = 1'b0, a_cfg_str = 1'b0;
  logic [15:0] a_ver_d = 16'h0, a_crc_d = 16'h0;
  logic        cfg_def = 1'b0;
  logic [15:0] cfg_blank = 16'd45;
  logic [31:0] cfg_bx = 32'h2B85_3000, cfg_by = 32'h2B85_3000;
  logic [3:0]  cfg_gain = 4'd7;
  logic [31:0] cfg_fmin = 32'h0002_147B, cfg_fmax = 32'h0003_5C29;
  logic [13:0] cfg_px = 14'h2000, cfg_py = 14'h2000;

  // ---- MDR_STAT/CNT 源与镜像注入面 ----
  logic        s_blank=1'b0, s_freq=1'b0, s_pwr=1'b0, s_oow=1'b0, s_cpw=1'b0;
  logic        s_trig=1'b0, s_sync=1'b0, s_act=1'b0, c_oow=1'b0, c_cpw=1'b0;
  logic [19:0] lfx = 20'h3210A, lfy = 20'h65432;
  logic [13:0] lax = 14'h1234, lay = 14'h2ABC;
  logic [15:0] f_latch = 16'h0, f_code = 16'h0;
  logic        rf_en = 1'b0;
  logic [1:0]  fuse = 2'b10;
  logic [15:0] merr = 16'h0, nstat = 16'hABCD;

  // ---- dbg 叶级自动应答桩（TB 内·受理后 4 拍 done·ok·固定样值）----
  logic        dbg_busy, dbg_done;
  logic [15:0] dbg_err;
  logic [63:0] dbg_rdata;
  logic [2:0]  dbg_cnt_q;
  logic        dbg_wait_q;
  always_ff @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
      dbg_wait_q <= 1'b0; dbg_cnt_q <= 3'd0;
      dbg_busy <= 1'b0; dbg_done <= 1'b0; dbg_err <= 16'h0; dbg_rdata <= 64'h0;
    end else begin
      dbg_done <= 1'b0;
      if (dut.dbg_req && !dbg_wait_q) begin
        dbg_wait_q <= 1'b1; dbg_cnt_q <= 3'd0; dbg_busy <= 1'b1;
      end else if (dbg_wait_q) begin
        dbg_cnt_q <= dbg_cnt_q + 3'd1;
        if (dbg_cnt_q == 3'd3) begin
          dbg_wait_q <= 1'b0; dbg_busy <= 1'b0; dbg_done <= 1'b1;
          dbg_err <= 16'h0; dbg_rdata <= 64'hDEAD_BEEF_1234_5678;
        end
      end
    end
  end

  // ---- MCU SPI 主 BFM ----
  spi_mcu_if u_spi ();
  logic [15:0] rv;
  logic [7:0]  rb [0:63];

  // ---- DUT ----
  aodf_mbx dut (
    .DF_REQ(df_req), .SPI_SCK(u_spi.sck), .SPI_MOSI(u_spi.mosi), .SPI_CS_N(u_spi.cs_n),
    .SPI_MISO(u_spi.miso), .SPI_MISO_OE(),
    .RST_DONE(), .mux_sel(),
    .flash_sck_out(), .flash_mosi_out(), .flash_cs_n_out(),
    .fpga_state(st_drv), .global_mute(gmute), .busy_force(bforce), .ready(ready_i),
    .rst_done_i(rst_done_i),
    .df_req_level(), .req_maint(), .req_debug(), .allow_recover(), .mute_soft(),
    .fault_clear_req(), .evt_maint_reject(1'b0),
    .arr_busy(arr_busy), .arr_spi_grant(),
    .arr_ver_strobe(a_ver_str), .arr_ver_data(a_ver_d), .arr_crc_data(a_crc_d),
    .arr_cfg_strobe(a_cfg_str), .cfg_part_default(cfg_def), .cfg_blank_tmo(cfg_blank),
    .cfg_base_ftw_x(cfg_bx), .cfg_base_ftw_y(cfg_by), .cfg_fm_gain(cfg_gain),
    .cfg_freq_min(cfg_fmin), .cfg_freq_max(cfg_fmax),
    .cfg_pwr_max_x(cfg_px), .cfg_pwr_max_y(cfg_py),
    .stat_blank_act(s_blank), .stat_freq_rej(s_freq), .stat_pwr_clamp(s_pwr),
    .stat_chirp_oow(s_oow), .stat_cpw_code0(s_cpw),
    .stat_trig_act(s_trig), .stat_sync_act(s_sync), .stat_chirp_act(s_act),
    .cnt_chirp_oow_inc(c_oow), .cnt_cpw_code0_inc(c_cpw),
    .last_ftw_x(lfx), .last_ftw_y(lfy), .last_acw_x(lax), .last_acw_y(lay),
    .fault_latch_bits(f_latch), .fault_code(f_code), .rf_enable(rf_en),
    .fuse_sense(fuse), .maint_err(merr), .notify_status(nstat),
    .mdr_ctrl_mode(), .soft_ftw_x(), .soft_ftw_y(), .soft_acw_x(), .soft_acw_y(),
    .soft_latch_tgl(), .mdr_base_ftw_x(), .mdr_base_ftw_y(), .mdr_fm_gain(),
    .mdr_freq_min(), .mdr_freq_max(), .mdr_pwr_max_x(), .mdr_pwr_max_y(),
    .mdr_blank_tmo_s(), .prot_en_o(), .rf_fb_en_o(),
    .dbg_en(), .dbg_wr(), .dbg_iou(), .dbg_target(), .dbg_addr_hi(), .dbg_addr_lo(),
    .dbg_len(), .dbg_wdata(), .dbg_req(),
    .dbg_busy(dbg_busy), .dbg_done(dbg_done), .dbg_err(dbg_err), .dbg_rdata(dbg_rdata)
  );

  // ---- 监视器（CS04-02 毛刺禁令·DD §4.2 ④）----
  int mon_cs_err = 0;
  always @(negedge dut.flash_cs_n_out)
    if (dut.mux_sel != OWN_MCU_FLASH) mon_cs_err++;
  int mon_oe_err = 0;
  always @(posedge clk_sys)
    if ((u_spi.cs_n == 1'b0) && (dut.mux_sel == OWN_MCU_FLASH) &&
        (dut.spi_miso_oe === 1'b1)) mon_oe_err++;

  // ---- 命令脉冲捕获（CS04-08 清故障面）----
  logic clr_seen = 1'b0;
  always @(posedge dut.fault_clear_req) clr_seen <= 1'b1;

  // ---- 平台任务 ----
  string tag_scope = "CS04";

  task automatic wait_clks(int n);
    repeat (n) @(posedge clk_sys);
  endtask

  task automatic go_state(logic [7:0] s);
    st_drv = s;
    wait_clks(4);
  endtask

  task automatic do_reset();
    rst_n = 1'b0; rst_done_i = 1'b0;
    u_spi.cs_n = 1'b1; u_spi.sck = 1'b0; u_spi.mosi = 1'b0;
    wait_clks(10);
    rst_n = 1'b1; rst_done_i = 1'b1;
    wait_clks(10);
  endtask

  task automatic chk_rd16(input logic [15:0] addr, input logic [15:0] exp,
                          string tag, string msg);
    u_spi.rd16(addr, rv);
    chk_eq(rv, exp, 16, tag, $sformatf("%s [0x%04h] got=0x%04h exp=0x%04h", msg, addr, rv, exp));
  endtask

  // 帧错沿捕获结算＋读 FRAME_STATUS（细目/计数判据面）
  task automatic rd_frmst_after(output logic [15:0] v);
    u_spi.nop_frame();                       // 下一帧头＝沿捕获结算点
    u_spi.rd16(ADDR_FRAME_STATUS, v);
  endtask

  task automatic clear_frmst_err();
    logic [15:0] v;
    u_spi.wr16(ADDR_FRAME_STATUS, 16'h0000); // W0C 全清（本帧头亦结算上帧残余）
    u_spi.rd16(ADDR_FRAME_STATUS, v);
    chk((v == 16'h0), tag_scope, $sformatf("FRAME_STATUS 全清可见 got=0x%04h", v));
  endtask

  // =====================================================================
  // CS04-01 · 帧层黄金向量
  // =====================================================================
  task automatic cs04_01();
    logic [15:0] v;
    section("CS04-01 帧层黄金向量");
    go_state(ST_IDLE);
    clear_frmst_err();

    // ① 合法写/读·字小端逐字节对表
    u_spi.wr16x2(ADDR_SOFT_ACW_X, 16'h1234, 16'h5678);
    u_spi.rd_bytes(ADDR_SOFT_ACW_X, 2, rb);
    chk((rb[0] == 8'h34) && (rb[1] == 8'h12), "CS04-01",
        "①写帧字小端逐字节对表（0x0105 低字节在前 got=0x34/0x12）");
    chk_rd16(ADDR_SOFT_ACW_X, 16'h1234, "CS04-01", "①合法写读回 ACW_X");
    chk_rd16(ADDR_SOFT_ACW_Y, 16'h5678, "CS04-01", "①同帧第二字 ACW_Y");
    chk_rd16(ADDR_MBX_VER, P_MBX_VER, "CS04-01", "①读黄金 MBX_VER");
    chk_rd16(ADDR_MBX_MAGIC, P_MBX_MAGIC, "CS04-01", "①读黄金 MBX_MAGIC");
    chk_rd16(ADDR_PRODUCT_ID, P_PRODUCT_ID, "CS04-01", "①读黄金 PRODUCT_ID（MDR 构建）");
    chk_rd16(ADDR_DBG_CAPS, DBG_CAPS_WORD, "CS04-01", "①读黄金 DBG_CAPS（SRAM 裁 bit0=0）");

    // ⑤ 头后 1 空字节周转（读帧数据无错位＝周转字节占位正确）
    u_spi.rd_bytes(ADDR_MBX_VER, 2, rb);
    chk((rb[0] == 8'h00) && (rb[1] == 8'h01), "CS04-01",
        "⑤头后 1 空字节周转·读数据零错位");

    // ② 奇 LEN → FRAME_STATUS bit1＋不改保持寄存器
    u_spi.wr_odd_len(ADDR_MDR_FM_GAIN, 8'd3);
    rd_frmst_after(v);
    chk(v[FRMST_BIT_ODD_LEN], "CS04-01", $sformatf("②奇 LEN 帧错 bit1=1（0x%04h）", v));
    chk_rd16(ADDR_MDR_FM_GAIN, 16'h000C, "CS04-01", "②不改保持寄存器（增益保持复位值 12）");
    clear_frmst_err();

    // ③ 地址越界读 → bit2＋越界读记错
    u_spi.rd16(16'h0200, rv);
    chk((rv == 16'h0), "CS04-01", "③图外越界读数据为 0");
    rd_frmst_after(v);
    chk(v[FRMST_BIT_ADDR_OOB], "CS04-01", $sformatf("③越界读 bit2=1（0x%04h）", v));
    clear_frmst_err();

    // ④ 帧未完成撤 CS → bit3＋已提交字保留/未提交缓冲丢弃
    u_spi.abort_after_header(CMD_WRITE, ADDR_MDR_FM_GAIN);
    rd_frmst_after(v);
    chk(v[FRMST_BIT_CS_DROP], "CS04-01", $sformatf("④撤 CS bit3=1＋计数=0x%02x（高 8 位）", v[15:8]));
    chk_rd16(ADDR_MDR_FM_GAIN, 16'h000C, "CS04-01", "④头后撤 CS 零脏写");
    u_spi.abort_partial_word(ADDR_SOFT_ACW_X, 16'h0A11, 8'h22);
    chk_rd16(ADDR_SOFT_ACW_X, 16'h0A11, "CS04-01", "④已按完整字提交的写保留");
    chk_rd16(ADDR_SOFT_ACW_Y, 16'h5678, "CS04-01", "④未提交缓冲丢弃（ACW_Y 保持）");
    clear_frmst_err();

    // ④补 非法命令（0x03 WRITE_READ 裁）→ bit0
    u_spi.bad_cmd_frame(8'h03, ADDR_MDR_FM_GAIN);
    rd_frmst_after(v);
    chk(v[FRMST_BIT_ILLEGAL_CMD], "CS04-01", "④补非法命令 bit0=1");
    clear_frmst_err();

    // 空闲面 MISO OE=0（仅周转/读数据/帧尾段驱动）
    wait_clks(4);
    chk(dut.spi_miso_oe === 1'b0, "CS04-01", "空闲段 SPI_MISO_OE=0");
  endtask

  // =====================================================================
  // CS04-02 · 三向所有者切换 ≥1000 次（定向代替满·FMEA 推荐措施）
  // =====================================================================
  task automatic cs04_02();
    logic [15:0] g;
    section("CS04-02 三向所有者切换 ≥1000 次");
    go_state(ST_IDLE);
    clear_frmst_err();
    g = 8;
    for (int i = 0; i < 1000; i++) begin
      case ($urandom_range(0, 2))
        0: begin // ARR 装载窗往返（grant 时序＝settle 建立窗先行）
          arr_busy = 1'b1;
          wait_clks(P_T_SETTLE_MUX_CYC + 6);
          if (dut.arr_spi_grant !== 1'b1) chk(1'b0, "CS04-02",
              $sformatf("第%0d 次：busy 后 grant 未在建立窗满置起", i));
          arr_busy = 1'b0;
          wait_clks(P_T_SETTLE_MUX_CYC + 6);
          if ((dut.arr_spi_grant !== 1'b0) || (dut.mux_sel !== OWN_MBX))
            chk(1'b0, "CS04-02", $sformatf("第%0d 次：交回未回 OWN_MBX", i));
        end
        1: begin // 合法借道窗往返（MAINT 期 DF_REQ→OWN_FLASH→归还）
          go_state(ST_MAINT);
          df_req = 1'b1;
          wait_clks(P_T_SETTLE_MUX_CYC + 8);
          if (dut.mux_sel !== OWN_MCU_FLASH)
            chk(1'b0, "CS04-02", $sformatf("第%0d 次：合法借道未定向 OWN_FLASH", i));
          df_req = 1'b0;
          wait_clks(P_T_SETTLE_MUX_CYC + 8);
          if (dut.mux_sel !== OWN_MBX)
            chk(1'b0, "CS04-02", $sformatf("第%0d 次：借道归还未回 OWN_MBX", i));
          go_state(ST_IDLE);
        end
        default: begin // 邮箱事务 roundtrip（切换间隙读写一致性）
          g = 4'($urandom_range(0, 15));
          u_spi.wr16(ADDR_MDR_FM_GAIN, {12'h0, g});
          u_spi.rd16(ADDR_MDR_FM_GAIN, rv);
          if (rv[3:0] !== g) chk(1'b0, "CS04-02",
              $sformatf("第%0d 次：邮箱事务读失配 got=0x%04h exp=0x%04h", i, rv[3:0], g));
        end
      endcase
    end
    chk(mon_cs_err == 0, "CS04-02",
        $sformatf("1000 次交叠切换：CS 零窄脉冲低（非闪存向违规=%0d）", mon_cs_err));
    chk(mon_oe_err == 0, "CS04-02",
        $sformatf("借道期从机零 MISO 驱动（违规=%0d）", mon_oe_err));
    chk_rd16(ADDR_MDR_FM_GAIN, {12'h0, g}, "CS04-02", "终态邮箱可读一致");
  endtask

  // =====================================================================
  // CS04-03 · 装载授权与交回（联 CS00-08）
  // =====================================================================
  task automatic cs04_03();
    section("CS04-03 装载授权与交回");
    go_state(ST_INIT);
    clear_frmst_err();
    arr_busy = 1'b1;
    wait_clks(P_T_SETTLE_MUX_CYC + 6);
    chk(dut.arr_spi_grant === 1'b1, "CS04-03", "busy 高→grant 高");
    chk(dut.mux_sel === OWN_ARR, "CS04-03", "总线切 OWN_ARR");
    // 忙中拉 DF_REQ：装载占用优先·不完成借道＋拒绝记号（DD §4.2 规则①③）
    df_req = 1'b1;
    wait_clks(20);
    chk(dut.mux_sel === OWN_ARR, "CS04-03", "忙中 DF_REQ 不完成借道（装载占用优先）");
    u_spi.rd16(ADDR_ERR_FLAGS, rv);
    chk(rv[ERRFL_BIT_DF_REQ_ILLEGAL], "CS04-03",
        $sformatf("忙中 DF_REQ 拒绝记号 err_df_req_illegal 可读（0x%04h）", rv));
    df_req = 1'b0;
    arr_busy = 1'b0;
    wait_clks(P_T_SETTLE_MUX_CYC + 6);
    chk(dut.arr_spi_grant === 1'b0, "CS04-03", "busy 低→grant 低");
    chk(dut.mux_sel === OWN_MBX, "CS04-03", "交回 OWN_MBX");
    u_spi.rd16(ADDR_MBX_VER, rv);
    chk((rv == P_MBX_VER), "CS04-03", "交回后邮箱恢复可读");
    u_spi.wr16(ADDR_ERR_FLAGS, 16'h0000);
  endtask

  // =====================================================================
  // CS04-04 · 非法 DF_REQ（DD §4.2 规则②·联 CS07-07）
  // =====================================================================
  task automatic cs04_04();
    section("CS04-04 非法 DF_REQ");
    go_state(ST_IDLE);
    clear_frmst_err();
    df_req = 1'b1;
    wait_clks(20);
    chk(dut.mux_sel === OWN_MBX, "CS04-04", "非法窗不完成定向");
    u_spi.rd16(ADDR_ERR_FLAGS, rv);
    chk(rv[ERRFL_BIT_DF_REQ_ILLEGAL], "CS04-04",
        $sformatf("err_df_req_illegal 粘滞可读（0x%04h）", rv));
    u_spi.rd16(ADDR_STATUS0, rv);
    chk(!rv[STAT0_BIT_DF_GRANT], "CS04-04", "STATUS0 bit8（df_grant）侧证");
    df_req = 1'b0;
    wait_clks(10);
    u_spi.rd16(ADDR_MBX_VER, rv);
    chk((rv == P_MBX_VER), "CS04-04", "置低后邮箱恢复可读");
    u_spi.wr16(ADDR_ERR_FLAGS, 16'h0000);
    u_spi.rd16(ADDR_ERR_FLAGS, rv);
    chk((rv == 16'h0), "CS04-04", "W0C 清除可见");
  endtask

  // =====================================================================
  // CS04-05 · INIT 写拒双面（重验④·禁全局写使能拦截的反模式证明）
  // =====================================================================
  task automatic cs04_05();
    section("CS04-05 INIT 写拒双面");
    go_state(ST_INIT);
    ready_i = 1'b0;
    clear_frmst_err();
    // ①从口写事务逐地址段全拒·保持前值＋bit5 语义 nack
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'h0005);
    u_spi.wr16(ADDR_MDR_BLANK_TMO_S, 16'd60);
    u_spi.wr16(ADDR_MDR_CTRL_MODE, 16'h0001);
    u_spi.wr16(ADDR_PROT_EN, 16'h0007);
    u_spi.wr16(16'h0050, 16'hBEEF);           // DBG_DATA 窗段
    u_spi.wr16(ADDR_CTRL_CMD, 16'h0003);      // 命令段（副作用不得执行）
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(rv[FRMST_BIT_SEM_NACK], "CS04-05", $sformatf("①INIT 写拒 bit5 语义 nack（0x%04h）", rv));
    chk_rd16(ADDR_MDR_FM_GAIN, 16'h000C, "CS04-05", "①保持前值（增益）");
    chk_rd16(ADDR_MDR_BLANK_TMO_S, 16'd30, "CS04-05", "①保持前值（BLANK_TMO）");
    chk_rd16(ADDR_MDR_CTRL_MODE, 16'h0000, "CS04-05", "①保持前值（CTRL_MODE）");
    chk_rd16(ADDR_PROT_EN, 16'h0000, "CS04-05", "①保持前值（PROT_EN）");
    chk_rd16(16'h0050, 16'h0000, "CS04-05", "①DBG_DATA 窗段写拒保持");
    u_spi.rd16(ADDR_CTRL_STATUS, rv);
    chk((rv == CTRL_STATUS_IDLE), "CS04-05", "①CTRL_CMD 副作用未执行（STATUS 保持 0）");
    clear_frmst_err();
    // ②同窗 u_arr 私有 strobe 回填成功（绕门链·物理分叉）
    a_ver_d = 16'hABCD; a_crc_d = 16'h1234;
    a_ver_str = 1'b1; wait_clks(2); a_ver_str = 1'b0; wait_clks(4);
    chk_rd16(ADDR_ARR_VER, 16'hABCD, "CS04-05", "②ARR_VER 私有回填成功");
    chk_rd16(ADDR_ARR_CRC, 16'h1234, "CS04-05", "②ARR_CRC 私有回填成功");
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_ARR_NULL], "CS04-05", "②MDR_STAT bit9 自清可见");
    // 双面收口：出 INIT 后从口写恢复（排除全局门锁死反模式）
    go_state(ST_IDLE);
    ready_i = 1'b1;
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'h0009);
    chk_rd16(ADDR_MDR_FM_GAIN, 16'h0009, "CS04-05", "双面收口：出 INIT 后写恢复");
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'h000C);
  endtask

  // =====================================================================
  // CS04-06 · 域校验矩阵（T04-21 必做）
  // =====================================================================
  task automatic cs04_06();
    section("CS04-06 域校验矩阵");
    go_state(ST_IDLE);
    clear_frmst_err();
    u_spi.wr32(ADDR_MDR_FREQ_MIN, 32'h0002_8000);   // 域内合法预置（MIN<MAX 面）
    // 逐族域外注入
    u_spi.wr32(ADDR_MDR_FREQ_MIN, 32'h0001_0000);   // MIN < 130 MHz 下沿
    u_spi.wr32(ADDR_MDR_FREQ_MAX, 32'h0040_0000);   // MAX > 210 MHz 上沿
    u_spi.wr32(ADDR_MDR_FREQ_MAX, 32'h0002_8000);   // MAX == MIN（MAX>MIN 违例）
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'd16);           // GAIN > 15
    u_spi.wr16(ADDR_MDR_BLANK_TMO_S, 16'd29);       // TMO < 30
    u_spi.wr16(ADDR_MDR_BLANK_TMO_S, 16'd3601);     // TMO > 3600
    u_spi.wr16(ADDR_MDR_PWR_MAX_X, 16'h4000);       // [15:14] 非 0
    u_spi.wr16(ADDR_SOFT_ACW_X, 16'hC000);          // [15:14] 非 0
    u_spi.wr32(ADDR_SOFT_FTW_X, 32'h0010_0000);     // 高 12 位非 0（拍板㉛⑤）
    u_spi.wr16(ADDR_PROT_EN, 16'h0008);             // [15:3] 非 0
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(rv[FRMST_BIT_DOMAIN_REJ], "CS04-06", $sformatf("逐族域外拒 bit4 粘滞可见（0x%04h）", rv));
    chk_rd16(ADDR_MDR_FREQ_MIN, 16'h8000, "CS04-06", "FREQ_MIN 保持前值（低字 0x8000）");
    chk_rd16(ADDR_MDR_FREQ_MAX, 16'h5C29, "CS04-06", "FREQ_MAX 保持前值（低字 0x5C29）");
    chk_rd16(ADDR_MDR_FM_GAIN, 16'h000C, "CS04-06", "GAIN 保持复位值");
    chk_rd16(ADDR_MDR_BLANK_TMO_S, 16'd30, "CS04-06", "BLANK_TMO 保持复位值");
    chk_rd16(ADDR_MDR_PWR_MAX_X, 16'h3FFF, "CS04-06", "PWR_MAX_X 保持复位值");
    chk_rd16(ADDR_SOFT_ACW_X, 16'h0000, "CS04-06", "SOFT_ACW_X 保持前值");
    // CTRL_MODE 1→0 仅断电位拒绝
    u_spi.wr16(ADDR_MDR_CTRL_MODE, 16'h0001);
    chk_rd16(ADDR_MDR_CTRL_MODE, 16'h0001, "CS06-06", "CTRL_MODE 0→1 受理");
    u_spi.wr16(ADDR_MDR_CTRL_MODE, 16'h0000);
    chk_rd16(ADDR_MDR_CTRL_MODE, 16'h0001, "CS04-06", "CTRL_MODE 1→0 拒绝保持");
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(rv[FRMST_BIT_DOMAIN_REJ], "CS04-06", "1→0 断电位拒绝记 bit4");
    // 域内写正常提交
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'd8);
    u_spi.wr32(ADDR_MDR_FREQ_MIN, 32'h0002_8000);
    chk_rd16(ADDR_MDR_FM_GAIN, 16'd8, "CS04-06", "域内写提交（GAIN）");
    chk_rd16(ADDR_MDR_FREQ_MIN, 16'h8000, "CS04-06", "域内写提交（MIN 低字）");
    u_spi.wr16(ADDR_MDR_CTRL_MODE, 16'h0000); // 1→0 仍拒——恢复走复位面（CTRL_MODE 无 1→0 回退）
    // 复位态恢复 CTRL_MODE=0（模块台直驱复位）
    do_reset();
    chk_rd16(ADDR_MDR_CTRL_MODE, 16'h0000, "CS04-06", "复位面回 HW 模式");
    u_spi.wr16(ADDR_MDR_FM_GAIN, 16'h000C);
    u_spi.wr16(ADDR_MDR_BLANK_TMO_S, 16'd30);
  endtask

  // =====================================================================
  // CS04-07 · u32 对装原子提交（v0.4 勘正③·T04-09）
  // 提交纪律＝单帧 2 字事务（低→高·MCU 多字注纪律）；跨帧高字＝暂存已作废→静默零提交零报错
  // =====================================================================
  task automatic cs04_07();
    section("CS04-07 u32 对装原子提交");
    go_state(ST_IDLE);
    clear_frmst_err();
    // 低字先写单写→工作寄存器不变（仅暂存·§7.3⑤）
    u_spi.wr16(ADDR_SOFT_FTW_X, 16'h2345);
    wait_clks(8);
    chk(dut.soft_ftw_x === 20'h0, "CS04-07", "低字单写：soft_ftw_x 工作寄存器不变（仅暂存）");
    // 单帧对装（低→高写齐）→32 位原子提交
    u_spi.wr32(ADDR_SOFT_FTW_X, 32'h0001_2345);   // 高 12 位 0
    wait_clks(8);
    chk(dut.soft_ftw_x === 20'h12345, "CS04-07", "帧内对装原子提交（soft_ftw_x=0x12345）");
    // 域外对装（高 12 位非 0）拒绝
    u_spi.wr32(ADDR_SOFT_FTW_X, 32'h00F1_2345);
    wait_clks(8);
    chk(dut.soft_ftw_x === 20'h12345, "CS04-07", "高 12 位非 0 对装拒（保持）");
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(rv[FRMST_BIT_DOMAIN_REJ], "CS04-07", "对装域外拒 bit4 可见");
    clear_frmst_err();
    // 半帧中止零撕裂（工作寄存器不现「新低＋旧高」）
    u_spi.abort_partial_word(ADDR_SOFT_FTW_Y, 16'h1111, 8'h22);
    wait_clks(8);
    chk(dut.soft_ftw_y === 20'h0, "CS04-07", "半帧中止：soft_ftw_y 不现新低半字");
    // BASE_FTW CTW32 吸附（round-to-nearest＝01 册 178258 格实锤）
    u_spi.wr32(ADDR_MDR_BASE_FTW_X, 32'h2B85_2800);
    chk_rd16(ADDR_MDR_BASE_FTW_X, 16'h3000, "CS04-07", "BASE 吸附向上（v[11]=1 → 0x2B853000）");
    chk_rd16(ADDR_MDR_BASE_FTW_X+1, 16'h2B85, "CS04-07", "BASE 吸附高字");
    u_spi.wr32(ADDR_MDR_BASE_FTW_Y, 32'h2B85_2400);
    chk_rd16(ADDR_MDR_BASE_FTW_Y, 16'h2000, "CS04-07", "BASE 吸附向下（v[11]=0 → 0x2B852000）");
    // MIN 单帧对装提交（显式地址判·MIN<MAX 对已提交值判）
    u_spi.wr32(ADDR_MDR_FREQ_MIN, 32'h0002_8000);
    chk_rd16(ADDR_MDR_FREQ_MIN,   16'h8000, "CS04-07", "MIN 对装提交低字（0x0002_8000）");
    chk_rd16(ADDR_MDR_FREQ_MIN+1, 16'h0002, "CS04-07", "MIN 对装提交高字");
    // 跨帧暂存作废面：低字暂存→新帧→高字＝静默零提交零报错（§7.3⑤）
    u_spi.wr16(ADDR_SOFT_FTW_Y, 16'h0AAA);
    wait_clks(8);
    chk(dut.soft_ftw_y === 20'h0, "CS04-07", "低字暂存面：工作寄存器不变");
    u_spi.nop_frame();                             // 新帧＝暂存作废点
    u_spi.wr16(ADDR_SOFT_FTW_Y+1, 16'h0000);       // 跨帧高字
    wait_clks(8);
    chk(dut.soft_ftw_y === 20'h0, "CS04-07", "跨帧暂存作废：高字零提交");
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(!rv[FRMST_BIT_DOMAIN_REJ] && !rv[FRMST_BIT_SEM_NACK], "CS04-07",
        $sformatf("跨帧高字静默面（无新错·0x%04h）", rv));
  endtask

  // =====================================================================
  // CS04-08 · CTRL_CMD 收缩与先 7 后 1
  // =====================================================================
  task automatic cs04_08();
    section("CS04-08 CTRL_CMD 收缩与先 7 后 1");
    go_state(ST_IDLE);
    clear_frmst_err();
    // 先 7 后 1 顺序用例（清故障前置面）
    u_spi.wr16(ADDR_CTRL_ARG0, 16'h0001);
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_ALLOW_RECOVER);
    wait_clks(4);
    chk(dut.allow_recover === 1'b1, "CS04-08", "先 7：allow_recover 断言（ARG0=1）");
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_CLEAR_FAULT);
    wait_clks(4);
    chk(clr_seen, "CS04-08", "后 1：fault_clear_req 脉冲面");
    u_spi.rd16(ADDR_CTRL_STATUS, rv);
    chk((rv == CTRL_STATUS_OK), "CS04-08", "受理码 STATUS=OK(2)（一拍执行窗后）");
    u_spi.rd16(ADDR_CTRL_CMD, rv);
    chk((rv == 16'h0), "CS04-08", "CTRL_CMD 写后自清回 0");
    // 3/4 副作用
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_MUTE);
    wait_clks(4);
    chk(dut.mute_soft === 1'b1, "CS04-08", "码 3：mute_soft 断言");
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_UNMUTE);
    wait_clks(4);
    chk(dut.mute_soft === 1'b0, "CS04-08", "码 4：mute_soft 撤销");
    // 其余码注入→REJ
    foreach_invalid(16'd2);
    foreach_invalid(16'd5);
    foreach_invalid(16'd6);
    foreach_invalid(16'd8);
    foreach_invalid(16'd12);
    u_spi.wr16(ADDR_CTRL_ARG0, 16'h0000);
    u_spi.wr16(ADDR_CTRL_CMD, CTRL_CMD_ALLOW_RECOVER);
    wait_clks(4);
    chk(dut.allow_recover === 1'b0, "CS04-08", "ARG0=0 撤销面");
  endtask

  task automatic foreach_invalid(input logic [15:0] code);
    u_spi.wr16(ADDR_CTRL_CMD, code);
    u_spi.rd16(ADDR_CTRL_STATUS, rv);
    chk((rv == CTRL_STATUS_REJ), "CS04-08", $sformatf("码 %0d 拒→STATUS=REJ(3)", code));
  endtask

  // =====================================================================
  // CS04-09 · MDR_STAT 汇编＋W0C 特则
  // =====================================================================
  task automatic cs04_09();
    section("CS04-09 MDR_STAT 汇编＋W0C 特则");
    go_state(ST_IDLE);
    clear_frmst_err();
    // 复位面：bit9（未装阵防护）＝1·ready=0
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_ARR_NULL], "CS04-09", "复位面 bit9=1（未装阵防护）");
    chk(!rv[MS_BIT_READY], "CS04-09", "复位面 bit0=0（ready 注入面）");
    // 粘滞组逐位＋CNT 计数
    s_freq = 1'b1; wait_clks(1); s_freq = 1'b0; wait_clks(1);
    s_pwr  = 1'b1; wait_clks(1); s_pwr  = 1'b0; wait_clks(1);
    s_oow  = 1'b1; wait_clks(1); s_oow  = 1'b0; wait_clks(1);
    s_cpw  = 1'b1; wait_clks(1); s_cpw  = 1'b0; wait_clks(1);
    s_act  = 1'b1; wait_clks(1); s_act  = 1'b0; wait_clks(1);
    c_oow  = 1'b1; wait_clks(1); c_oow  = 1'b0; wait_clks(1);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_FREQ_REJ] && rv[MS_BIT_PWR_CLAMP] && rv[MS_BIT_CHIRP_OOW] &&
        rv[MS_BIT_CPW_CODE0] && rv[MS_BIT_CHIRP_ACT], "CS04-09",
        $sformatf("粘滞组 bit2..5/8 逐位置位（0x%04h）", rv));
    chk_rd16(ADDR_CNT_FREQ_REJ, 16'h0001, "CS04-09", "CNT_FREQ_REJ 计数 1");
    chk_rd16(ADDR_CNT_PWR_CLAMP, 16'h0001, "CS04-09", "CNT_PWR_CLAMP 计数 1");
    chk_rd16(ADDR_CNT_CHIRP_OOW, 16'h0001, "CS04-09", "CNT_CHIRP_OOW 计数 1");
    // 归一化有效态 live 位（bit6/7·非粘滞）
    s_trig = 1'b1; s_sync = 1'b1; wait_clks(2);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_TRIG_ACT] && rv[MS_BIT_SYNC_ACT], "CS04-09", "bit6/7 live 置位（归一化镜像）");
    s_trig = 1'b0; s_sync = 1'b0; wait_clks(2);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_TRIG_ACT] && !rv[MS_BIT_SYNC_ACT], "CS04-09", "bit6/7 撤源即落（非粘滞）");
    // 只读位写值忽略（bit0/1/6/7/9）
    u_spi.wr16(ADDR_MDR_STAT, 16'hFFFF);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(rv[MS_BIT_FREQ_REJ] && rv[MS_BIT_ARR_NULL] && !rv[MS_BIT_READY],
        "CS04-09", $sformatf("只读位写 1 忽略（粘滞保持·0x%04h）", rv));
    // W0C 特则死锁对抗：写 0xFEFF 清 bit8 不被只读位 nack 拒
    u_spi.wr16(ADDR_MDR_STAT, 16'hFEFF);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_CHIRP_ACT], "CS04-09", $sformatf("写 0xFEFF 清 bit8（0x%04h）", rv));
    chk(rv[MS_BIT_FREQ_REJ] && rv[MS_BIT_PWR_CLAMP], "CS04-09", "低字节写 1 粘滞保持");
    chk(rv[MS_BIT_ARR_NULL], "CS04-09", "只读位 bit9 不受写值扰");
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(!rv[FRMST_BIT_SEM_NACK], "CS04-09", "MDR_STAT 写零 nack（死锁对抗）");
    // W0C 清粘滞＋CNT 写 0 清
    u_spi.wr16(ADDR_MDR_STAT, 16'h0000);
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk((rv & 16'h073C) == 16'h0, "CS04-09", $sformatf("粘滞组写 0 清（0x%04h）", rv));
    u_spi.wr16(ADDR_CNT_FREQ_REJ, 16'h0000);
    chk_rd16(ADDR_CNT_FREQ_REJ, 16'h0000, "CS04-09", "CNT 写 0 清");
  endtask

  // =====================================================================
  // CS04-10 · ARR_VER/CRC 只读面
  // =====================================================================
  task automatic cs04_10();
    section("CS04-10 ARR_VER/CRC 只读面");
    go_state(ST_IDLE);
    clear_frmst_err();
    u_spi.wr16(ADDR_ARR_VER, 16'h1234);
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(rv[FRMST_BIT_SEM_NACK], "CS04-10", "IDLE 态写 ARR_VER→nack（bit5）");
    chk_rd16(ADDR_ARR_VER, 16'h0000, "CS04-10", "ARR_VER 保持（未回填前 0）");
    clear_frmst_err();
    go_state(ST_MAINT);
    u_spi.wr16(ADDR_ARR_CRC, 16'h5678);
    u_spi.rd16(ADDR_FRAME_STATUS, rv);
    chk(rv[FRMST_BIT_SEM_NACK], "CS04-10", "MAINT 态写 ARR_CRC→nack 全态一致");
    clear_frmst_err();
    go_state(ST_IDLE);
    // 桩注入 strobe→值更新＋bit9 清除可见
    a_ver_d = 16'h0111; a_crc_d = 16'h0222;
    a_ver_str = 1'b1; wait_clks(2); a_ver_str = 1'b0; wait_clks(4);
    chk_rd16(ADDR_ARR_VER, 16'h0111, "CS04-10", "strobe 后 ARR_VER 更新");
    chk_rd16(ADDR_ARR_CRC, 16'h0222, "CS04-10", "strobe 后 ARR_CRC 更新");
    u_spi.rd16(ADDR_MDR_STAT, rv);
    chk(!rv[MS_BIT_ARR_NULL], "CS04-10", "MDR_STAT bit9 清除可见");
  endtask

  // =====================================================================
  // CS04-11 · 调试窗与借道不可达
  // =====================================================================
  task automatic cs04_11();
    logic [15:0] vst;
    section("CS04-11 调试窗与借道不可达");
    go_state(ST_IDLE);
    clear_frmst_err();
    // 条件不足进调试窗→拒绝（已消隐缺面）
    gmute = 1'b0;
    u_spi.wr16(ADDR_DBG_EN, DBG_EN_KEY);
    u_spi.rd16(ADDR_DBG_STATE, rv);
    chk((rv == 16'd2), "CS04-11", $sformatf("条件不足→DBG_STATE=拒绝(2)（0x%04h）", rv));
    u_spi.rd16(ADDR_ERR_FLAGS, rv);
    chk(rv[ERRFL_BIT_DEBUG_REJECT], "CS04-11", "err_debug_reject 面（bit2）");
    gmute = 1'b1;
    // DBG_CMD 未使能受理→FAIL＋NOT_EN
    u_spi.wr16(ADDR_DBG_CMD, DBG_CMD_READ);
    chk_rd16(ADDR_DBG_STATUS, DBG_STATUS_FAIL, "CS04-11", "门闩外 DBG_CMD→STATUS=FAIL");
    chk_rd16(ADDR_DBG_ERR, DBG_ERR_NOT_EN, "CS04-11", "DBG_ERR=NOT_EN(1)");
    // 与 MAINT 互斥面
    go_state(ST_MAINT);
    u_spi.wr16(ADDR_DBG_EN, DBG_EN_KEY);
    u_spi.rd16(ADDR_DBG_STATE, rv);
    chk((rv == 16'd2), "CS04-11", "MAINT 期门闩拒（互斥）");
    go_state(ST_IDLE);
    clear_frmst_err();
    // 进入门（IDLE＋已消隐＋DF_REQ 低）→已使能
    u_spi.wr16(ADDR_DBG_EN, DBG_EN_KEY);
    wait_clks(4);
    chk(dut.req_debug === 1'b1, "CS04-11", "门闩生效 req_debug=1");
    u_spi.rd16(ADDR_DBG_STATE, rv);
    chk((rv == 16'd1), "CS04-11", "DBG_STATE=已使能(1)");
    go_state(ST_DEBUG);                       // 模块台直驱对齐 TOP 进线
    // 白名单外目标（SRAM 裁·DBG_CAPS bit0=0）→BAD_TARGET
    u_spi.wr16(ADDR_DBG_TARGET, DBG_TGT_SRAM);
    u_spi.wr16(ADDR_DBG_ADDR_HI, DBG_AXIS_X);
    u_spi.wr16(ADDR_DBG_ADDR_LO, 16'h0000);
    u_spi.wr16(ADDR_DBG_LEN, 16'd2);
    u_spi.wr16(ADDR_DBG_CMD, DBG_CMD_READ);
    wait_clks(20);
    chk_rd16(ADDR_DBG_STATUS, DBG_STATUS_FAIL, "CS04-11", "白名单外 STATUS=FAIL");
    chk_rd16(ADDR_DBG_ERR, DBG_ERR_BAD_TARGET, "CS04-11", "白名单外 ERR=BAD_TARGET(2)");
    // DSA 码域违例（d0 高 9 位非 0）→LEN(6)（D-07 承旧）
    u_spi.wr16(ADDR_DBG_TARGET, DBG_TGT_DSA);
    u_spi.wr16(ADDR_DBG_ADDR_HI, DBG_AXIS_XY);
    u_spi.wr16(16'h0050, 16'h0180);           // 数据窗 d0·高 9 位非 0
    u_spi.wr16(ADDR_DBG_CMD, DBG_CMD_WRITE);
    wait_clks(20);
    chk_rd16(ADDR_DBG_ERR, DBG_ERR_LEN, "CS04-11", "DSA 码域违例 ERR=LEN(6)");
    // 正常读（BRAM 体·叶级应答固定样值回填窗前 4 字）
    u_spi.wr16(ADDR_DBG_TARGET, DBG_TGT_BRAM);
    u_spi.wr16(ADDR_DBG_ADDR_HI, DBG_AXIS_X);
    u_spi.wr16(16'h0050, 16'h0000);           // 清窗样值
    u_spi.wr16(16'h0051, 16'h0000);
    u_spi.wr16(16'h0052, 16'h0000);
    u_spi.wr16(16'h0053, 16'h0000);
    u_spi.wr16(ADDR_DBG_CMD, DBG_CMD_READ);
    wait_clks(40);
    chk_rd16(ADDR_DBG_STATUS, 16'd2, "CS04-11", "正常读 STATUS=OK(2)");
    chk_rd16(16'h0050, 16'h5678, "CS04-11", "回填窗 d0=0x5678（rdata 低字小端前）");
    chk_rd16(16'h0051, 16'h1234, "CS04-11", "回填窗 d1=0x1234");
    chk_rd16(16'h0052, 16'hBEEF, "CS04-11", "回填窗 d2=0xBEEF");
    chk_rd16(16'h0053, 16'hDEAD, "CS04-11", "回填窗 d3=0xDEAD");
    // 退出不保持（写非门闩字退调·会话面零残留）
    u_spi.wr16(ADDR_DBG_EN, 16'h0000);
    wait_clks(4);
    chk(dut.req_debug === 1'b0, "CS04-11", "退调 req_debug=0");
    chk(dut.dbg_req === 1'b0, "CS04-11", "调试窗总线零残留（req 闲）");
    u_spi.rd16(ADDR_DBG_STATE, rv);
    chk((rv == 16'd0), "CS04-11", "DBG_STATE=关(0)");
    go_state(ST_IDLE);
    // 强制退调（DF_REQ 高·互斥硬规则）
    u_spi.wr16(ADDR_DBG_EN, DBG_EN_KEY);
    wait_clks(4);
    go_state(ST_DEBUG);
    chk(dut.req_debug === 1'b1, "CS04-11", "二次进门（复键幂等）");
    df_req = 1'b1;
    wait_clks(8);
    u_spi.rd16(ADDR_DBG_STATE, rv);
    chk((rv == 16'd0), "CS04-11", "强制退调（DF_REQ 高）门闩塌");
    chk(dut.req_debug === 1'b0, "CS04-11", "强制退调 req_debug=0");
    df_req = 1'b0;
    wait_clks(10);
    // 借道期从机不响应片选（1000 次激励·DD §9 借道不可达行）
    go_state(ST_MAINT);
    df_req = 1'b1;
    wait_clks(P_T_SETTLE_MUX_CYC + 10);
    chk(dut.mux_sel === OWN_MCU_FLASH, "CS04-11", "借道定向完成");
    mon_oe_err = 0;
    for (int i = 0; i < 1000; i++) u_spi.rd16(ADDR_MBX_VER, rv);
    chk(mon_oe_err == 0, "CS04-11",
        $sformatf("借道期 1000 次从机访问零 MISO 驱动（违规=%0d）", mon_oe_err));
    df_req = 1'b0;
    wait_clks(P_T_SETTLE_MUX_CYC + 10);
    chk(dut.mux_sel === OWN_MBX, "CS04-11", "借道归还");
    go_state(ST_IDLE);
    u_spi.rd16(ADDR_MBX_VER, rv);
    chk((rv == P_MBX_VER), "CS04-11", "归还后邮箱恢复可读");
  endtask

  // =====================================================================
  // 主序列
  // =====================================================================
  initial begin
    $display("==== tb_cs04_mbx 启动（CS04-01..11·联仿向量 04 册必做）====");
    do_reset();
    cs04_01();
    cs04_03();
    cs04_04();
    cs04_05();
    cs04_06();
    cs04_07();
    cs04_08();
    cs04_09();
    cs04_10();
    cs04_11();
    go_state(ST_IDLE);
    cs04_02();       // 1000 次随机交叠（收尾压轴·时长面）
    $display("------------------------------------------------------------");
    $display("==== tb_cs04_mbx 结束：PASS=%0d FAIL=%0d ====", pass_cnt, err_cnt);
    if (err_cnt != 0) $fatal(1, "CS04 用例存在失败项");
    $finish;
  end

  // 看门狗（防死锁挂死·PLAN §2 一键面）
  initial begin
    #80_000_000;   // 80 ms 行为窗（含 CS04-02 千次）
    $display("[FAIL] CS04 · 看门狗超时（状态卡滞嫌疑）");
    $fatal(1, "CS04 watchdog");
  end

  // 波形（可选·-debugdb 面注释）
  initial begin
    $dumpfile("tb_cs04_mbx.vcd");
    $dumpvars(0, tb_cs04_mbx);
  end

endmodule
