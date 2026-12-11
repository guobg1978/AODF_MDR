@echo off
rem =====================================================================
rem run_cs00_top.bat —— CS00 必做回归一键入口（PLAN §2·退出码区分失败）
rem 台面＝tb_cs00_top（TOP＋u_mbx 真＋六桩＋DFlash 桩·CS00-01..11）
rem 双快照＝snap_cs00 全套＋snap_cs00_to（LEG=1·INIT 超时快窗腿）
rem 用法：直接双击或控制台调用；退出码 0＝全绿，非 0＝存在失败项
rem =====================================================================
setlocal
set "VIV=D:\AmdDesignTool\2026.1\Vivado\bin"
set "APP=E:\Project\Laser\AODF_MDR\fpga\app\rtl"
set "SIM=E:\Project\Laser\AODF_MDR\fpga\sim"
set "GLB=D:\AmdDesignTool\2026.1\Vivado\data\verilog\src\glbl.v"
set "WRK=%SIM%\_work_cs00"

if not exist "%WRK%" mkdir "%WRK%"
cd /d "%WRK%"

echo ---- xvlog（00/04 册族＋桩＋BFM＋TB）----
call "%VIV%\xvlog.bat" -sv ^
  "%APP%\fpga_mbx_pkg.sv" ^
  "%APP%\fpga_mbx_host_sync.sv" ^
  "%APP%\fpga_mbx_spi_steer.sv" ^
  "%APP%\fpga_mbx_spi_slave.sv" ^
  "%APP%\fpga_mbx_reg_file.sv" ^
  "%APP%\fpga_mbx_dbg_proxy.sv" ^
  "%APP%\aodf_mbx.sv" ^
  "%APP%\aodf_top.sv" ^
  "%SIM%\stubs\aodf_dds_stub.sv" ^
  "%SIM%\stubs\aodf_chirp_stub.sv" ^
  "%SIM%\stubs\aodf_syn_stub.sv" ^
  "%SIM%\stubs\aodf_flt_stub.sv" ^
  "%SIM%\stubs\aodf_arr_stub.sv" ^
  "%SIM%\stubs\aodf_cfg_stub.sv" ^
  "%SIM%\stubs\dflash_stub.sv" ^
  "%SIM%\bfm\tb_util_pkg.sv" ^
  "%SIM%\bfm\spi_mcu_if.sv" ^
  "%SIM%\tb\tb_cs00_top.sv" ^
  "%GLB%"
if errorlevel 1 ( echo [CS00] xvlog FAIL & exit /b 1 )

echo ---- xelab＋运行快照一（snap_cs00·全套 LEG=0）----
call "%VIV%\xelab.bat" work.tb_cs00_top work.glbl -L unisims_ver -s snap_cs00 -R
if errorlevel 1 ( echo [CS00] snap_cs00 FAIL & exit /b 1 )

echo ---- xelab＋运行快照二（snap_cs00_to·LEG=1 INIT 超时快窗·参数面走响应文件）----
copy /y "%SIM%\scripts\elab_cs00_to.f" .
call "%VIV%\xelab.bat" -f elab_cs00_to.f -R
if errorlevel 1 ( echo [CS00] snap_cs00_to FAIL & exit /b 1 )

echo ===== CS00 REGRESSION GREEN（两快照） =====
exit /b 0
