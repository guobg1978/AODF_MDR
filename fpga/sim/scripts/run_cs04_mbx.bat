@echo off
rem =====================================================================
rem run_cs04_mbx.bat —— CS04 必做回归一键入口（PLAN §2·退出码区分失败）
rem 台面＝tb_cs04_mbx（u_mbx 五子块全真·CS04-01..11）
rem 用法：直接双击或控制台调用；退出码 0＝全绿，非 0＝存在失败项
rem =====================================================================
setlocal
set "VIV=D:\AmdDesignTool\2026.1\Vivado\bin"
set "APP=E:\Project\Laser\AODF_MDR\fpga\app\rtl"
set "SIM=E:\Project\Laser\AODF_MDR\fpga\sim"
set "WRK=%SIM%\_work_cs04"

if not exist "%WRK%" mkdir "%WRK%"
cd /d "%WRK%"

echo ---- xvlog（04 册族＋BFM＋TB）----
call "%VIV%\xvlog.bat" -sv ^
  "%APP%\fpga_mbx_pkg.sv" ^
  "%APP%\fpga_mbx_host_sync.sv" ^
  "%APP%\fpga_mbx_spi_steer.sv" ^
  "%APP%\fpga_mbx_spi_slave.sv" ^
  "%APP%\fpga_mbx_reg_file.sv" ^
  "%APP%\fpga_mbx_dbg_proxy.sv" ^
  "%APP%\aodf_mbx.sv" ^
  "%SIM%\bfm\tb_util_pkg.sv" ^
  "%SIM%\bfm\spi_mcu_if.sv" ^
  "%SIM%\tb\tb_cs04_mbx.sv"
if errorlevel 1 ( echo [CS04] xvlog FAIL & exit /b 1 )

echo ---- xelab＋运行（snap_cs04）----
call "%VIV%\xelab.bat" work.tb_cs04_mbx -s snap_cs04 -R
if errorlevel 1 ( echo [CS04] xsim FAIL & exit /b 1 )

echo ===== CS04 REGRESSION GREEN =====
exit /b 0
