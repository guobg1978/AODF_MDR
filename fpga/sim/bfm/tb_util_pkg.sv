// tb_util_pkg.sv —— 联仿 TB 公共判定工具（CS 编号打印＋错误计数·PLAN §2 结果打印面）
// 桩件纪律：仅 sim/（禁入量产文件集）
// 日期：2026-12-11

package tb_util_pkg;

  int err_cnt  = 0;   // 全局失败计数（$fatal 终态非零退出码面）
  int pass_cnt = 0;   // 全局通过断言计数

  function automatic void chk(bit ok, string tag, string msg);
    if (ok) begin
      pass_cnt++;
      $display("[PASS] %s · %s", tag, msg);
    end else begin
      err_cnt++;
      $display("[FAIL] %s · %s （t=%0t）", tag, msg, $time);
    end
  endfunction

  function automatic void chk_eq(input logic [63:0] got, input logic [63:0] exp,
                                 input int w, string tag, string msg);
    logic [63:0] m;
    m = (w >= 64) ? ~64'h0 : ((64'h1 << w) - 64'h1);
    chk(((got & m) == (exp & m)), tag,
        $sformatf("%s got=0x%0h exp=0x%0h", msg, (got & m), (exp & m)));
  endfunction

  function automatic void section(string tag);
    $display("------------------------------------------------------------");
    $display("==== %s ====", tag);
  endfunction

endpackage
