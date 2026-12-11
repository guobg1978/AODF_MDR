// aodf_cfg_stub.sv —— 10 册（FPGA-CFG 配置 Flash 与 MultiBoot）APP stub
// 桩件纪律：仅 sim/（禁入量产文件集）
// 00 册 §5.0 定谳：APP 仅 stub/NC 硬线——FORCE_BOOT 仅 BOOT 决策窗采样（配置控制器硬 MultiBoot·
//   非 APP RTL 面）；SPI_PATH_SEL 仅 Golden 维护译码（独立比特流·两份比特流不同时运行）
// 缺省行为＝无（NC 面原样收进·零输出）
// 日期：2026-12-11

module aodf_cfg (
  input  logic fpga_force_boot,   // APP 阶段 NC
  input  logic spi_path_sel       // APP 阶段 NC
);
  // APP stub＝零逻辑（NC）
endmodule
