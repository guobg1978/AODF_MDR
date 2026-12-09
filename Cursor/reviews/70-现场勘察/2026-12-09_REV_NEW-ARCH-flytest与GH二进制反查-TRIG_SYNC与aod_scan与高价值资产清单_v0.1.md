# REV · `H1 flytest 机台` 与 G&H 原厂二进制静态反查纪要（TRIG/SYNC·`/ram/aod_scan.bin`·高价值资产清单）

日期：2026-12-09 · 版本 0.5（文首主号随 v0.5 同步——v0.2/v0.3 仅登记修订表） · 角色：**NA（NEW-ARCH）** · 关联票：**W1-SYS-01** / **MDR-QA-01** / **W2-ARCH-01**
勘察数据来源（旧仓只读现场采集包·原件永不入本仓）：
- G&H 原厂软件四件套：`E:\Project\Laser\AODF\项目\笔记\20261127现场调查\现场收集数据\GHSoftware\Software\`（`BasicDLL_HeaderFile.h`、`GandH_DLL.dll`、`enduser_gui.exe`）＋ `C93（GH 上位机 IL 反解）` 249 参数表
- `H1 flytest 机台` 软件树：`E:\Project\Laser\AODF\项目\笔记\20261127现场调查\现场收集数据\zhimao\flytest_0713\`（及同源压缩包 `flytest1127.rar`）

> **方法声明**：全部结论来自纯静态二进制解析（PE/ECMA-335 `.NET` 元数据与 IL 字节码解码、ASCII/UTF-16 字符串扫描、PDB 符号检查、SQLite 只读查询与文件头解析），未执行任何外部程序。

---

## 1. MDR68 `TRIG` / `SYNC` 二进制反查结论

**总结论：在 G&H 原厂软件与 `H1 flytest 机台` 全套 PC 侧二进制/配置中，均找不到任何关于 MDR68 硬件并口 `TRIG`、`SYNC`（以及 `BLANK`/`RFB`）的定义、驱动或消费证据。**

### 1.1 G&H 原厂软件四件套（0 命中）

| 文件 | 规模/形态 | 反查要点 | 结论 |
| --- | --- | --- | --- |
| `BasicDLL_HeaderFile.h` | 11 KB 头文件 | 导出全部 10 个 `GandH_*` C 接口（参数表读写＋幅度/相位补偿阵上下载） | 零 `TRIG`/`SYNC`/`BLANK`/`LATCH` |
| `GandH_DLL.dll` | 34 KB C++/CLI | 底层经 Windows `DeviceIoControl` 走 USB MSC（SCSI 透传 `"RF Generator    "`） | 零 `TRIG`/`SYNC`/`BLANK` |
| `enduser_gui.exe` ＋ `C93（GH 上位机 IL 反解）` | 136 KB .NET WinForms | 文本侧仅 `SOFT`/`FREQ`/`AMP`/`PHA`/`LATCH 1/2/3`/`?`；ID 1~249 参数槽逐条核查 | 0/249 槽命名含 `TRIG`/`SYNC`/`BLANK`/`RFB`/`CHIRP`（仅存在未展开位域的 `FPGA_SYS_CR1/CR2/STA`、`FPGA_REG_0x06/0x07`、`FPGA_REG_0x1E..0x22`，GUI 只解读了 `FPGA_SYS_CR1 & 0xC` 模拟输入开关） |

### 1.2 `H1 flytest 机台` 全套软件与配置（0 条 AOD 并口命中）

- **已覆盖范围**：`Aod.dll/pdb`、`Controller.dll/pdb`、`Tools\correctionTool\Controller.dll`、`ControllerDll.dll`、`ControllerDllCSharp.dll`、`sControllerDll.dll`、`TestBoard.dll/pdb`、`AxisController.dll/pdb`、`Laser.dll/pdb`、`UVLDS.exe`、全部 `Config\*.config`、`GlobalSettings.json`、`lua_error_code.config`；并核实 `flytest1127.rar` 即同一套 `flytest_0713/` 目录树。
- **排除的 3 处“同名干扰项”（均非 AOD 并口信号）**：
  1. `sControllerDll.dll` / `ControllerDllCSharp.dll` 的 `GetTriggerPolarity_s` / `SetTriggerPolarity_s` / `triggerSourceIndex` → 伴生 `GetLightTriMode`、`SetCameraDelayValue`、`SetColorTemperature_s`，实为**视觉光源控制器／相机频闪触发**；
  2. `Laser.dll` / `UVLDS.exe` / `Config\laser.config` 的 `TriggerModel`、`SetTriggerMode`、`EXT TRIG`、`?QMODE` → 实为 **Talon 紫外激光器本体内外触发模式**；
  3. `UVLDS.exe` 的 `SyncCircleFillParams`、`SyncPwmDutyFromSystemConst`、`EventTrigger` 等 → 实为 C# 软件状态同步与 WPF 界面事件。
- **架构边界**：MDR68 并口为运动控制卡板载 FPGA/卡内固件 ↔ G&H 驱动器板载 FPGA/MCU 固件的硬件直连总线，两端固件均不在 PC 采集包内。`TRIG`/`SYNC` 的确证仍须归口 `MDR-QA-01`（外协硬件回答）与二访现场抓波。

### 1.3 意外收获：机台双缆 `MCU_STAT_1` 配置实证（已落 `SYS-MDR v0.17` `MDR-42`）

- **出处**：
  - `flytest_0713\Config\io_all.config`（`<IN>`）：`Bit="24" Name="AOD0_RDY"`、`Bit="25" Name="AOD1_RDY"`
  - `flytest_0713\Config\base\io_used.config`：`<IO_Module Bit="24" Value="1" Type="IN" IsEnable="true" Name="AOD_CH0" Desc="AOD状态" />` 与 `Bit="25" ... Name="AOD_CH1" Desc="AOD状态"`
- **推论**：运动控制卡侧将 X/Y 双缆的 `MCU_STAT_1` 分别接入两路独立 GPIO 输入并均启用以判读 AOD 状态。
- **审慎边界（用户裁定 2026-12-09）**：配置文件中 `Value="1"` 尚不足以作为物理引脚高有效的充分证据（未证实中间硬件链路是否反相），**暂不采纳高有效判断**，极性/采样率/负载仍待 `MDR-QA-01` 与现场实测收口。

---

## 2. `/ram/aod_scan.bin` 字节级格式与流转链路（IL 反解定稿）

依据：`UVLDS.exe` 中 `AodCalibrateViewView::<btnStart_Click>d__28`、`<btnRead_Click>d__30`、`FactoryServiceExpand::<AodScan>d__14`、`<SysParaToFile>d__19`、`<SysParaToFlash>d__18` IL 字节码直读。

### 2.1 用途与流转（非加工点列）
- `/ram/aod_scan.bin` **不是加工点列**（加工点列为 `.pn0`/`.dat`），而是**运动控制卡执行 `aod_scan()` 后，将其内部“双通道 AOD 频率 × 幅度(PWM) 二维能量扫描校准表（系统参数块）”转储到卡内 RAM 盘的二进制文件**。
- **生成链路**（`btnStart_Click`）：移轴至标定位（`PosX`/`PosZ`）→ 设置振镜/激光参数（`40000`、`Duty`）→ 调运动卡 Lua `return aod_scan(bandWidth)`（超时 `2,700,000 ms`＝45 min）→ 成功后调 `return syspara2flash()` 写入运动卡 Flash。
- **读取链路**（`btnRead_Click`）：调运动卡 Lua `return syspara2file("/ram/aod_scan.bin")`（超时 `1000 ms`）→ 经 `FactoryService.FtpFileDownload` 下载至本地 `/Config/aod_scan.bin`（`PublicSet.AOD_SCAN_FILE_PATH`）→ `File.ReadAllBytes` 解析成 `AodModel(Channel, Freuency, Pwm, Energy)` 列表并绘图（`btnShow_Click`）。

### 2.2 逐字节二进制布局（小端）

| 字节偏移 | 长度（字节） | 内容 | 说明 |
| --- | --- | --- | --- |
| `0x0000 .. 0x004F` | 80 | 系统参数文件头（`s_offset = 80`） | 上位机直接跳过 |
| `0x0050 .. 0x0053` | 4 | Channel 0 子段头（`s_offset + 0..3`） | 跳过 4 字节 |
| `0x0054 .. 0x426B` | 16,920 | **Channel 0（X 轴）8,460 个 `Int16` 能量值（`Energy`）** | `i = 0..8459`，偏移 `80 + 4 + 2*i` |
| `0x426C .. 0x426F` | 4 | Channel 1 子段头（`s_offset + 16924 + 0..3`） | 步距 `16924 = 4 + 16920`，两段紧邻 |
| `0x4270 .. 0x8487` | 16,920 | **Channel 1（Y 轴）8,460 个 `Int16` 能量值（`Energy`）** | `i = 0..8459`，偏移 `80 + 16924 + 4 + 2*i` |

- 两通道数据区＋头合计 **`33,928` 字节**（约 33.1 KB）。
- **网格硬编码常量**：`freq_start = 135.0f` MHz、`freq_interval = 0.5f` MHz、`pwm_start = 40.0f`、`pwm_interval = 1.0f`、内层周期 `60`、`8460 = 141 × 60`：
  - 外层 **141 个频点**：**`135.0 ~ 205.0 MHz`**（步进 `0.5 MHz`；上位机解析公式为 `135.0f + 0.5f * (float)i / 60.0f`）；
  - 内层 **60 个档位**：`40 ~ 99`（步进 `1`，`40.0f + 1.0f * (i % 60)`）。
- **对本项目的参考**：机台控制卡内置 `aod_scan` 扫频域 `135.0 ~ 205.0 MHz` 完全落在我方带内指标 **`130 ~ 210 MHz`** 之内（与 `拍板⑫` 可扩展带内全域标定域一致）。

---

## 3. `H1 flytest 机台` 高价值二进制资产分级清单

全目录共扫出 84 个非第三方自研/工具 EXE/DLL 及 186 个二进制数据/数据库/压缩文件；按对 AODF-MDR 研发（兼容、协议、标定、调试）的工程价值分三级归档：

### S 级：直接关乎契约兼容性与接口防踩坑（W2 接口波／W4 三栈开码波必查）

| # | 资产路径（相对 `flytest_0713\`） | 规模 | 核心内容与工程价值 |
| --- | --- | --- | --- |
| S1 | `Aod.dll` ＋ `Aod.pdb` | 9.7 KB / 32 KB | **机台 USB 虚拟串口消费真源**（`ScanlabAodService`）：精确暴露全部发送字面量（`soft on\n`、`soft off\n`、`soft?\n`、`freq?\n`、`amp?\n`、`pha?\n`、`read {0}\n`、`freq{0},{1}`、`amp{0},{1}`、`pha{0}`）、正则数值抽取（`AodServiceExpand.ToFloat`）与严格回包个数校验（`ReadTemp` 每次须 2 数且 10..14 共 5 槽、`ReadFreq` 须 4 数、`ReadAmp` 须 2 数）。详见 §4 重大发现。 |
| S2 | `UVLDS.exe` ＋ `UpdateEx.zip`（内含 `UVLDS.pdb` 等全套 PDB）＋ `UVLDSolod.exe` | 15.0 MB / 11.8 MB（PDB 5.3 MB）/ 14.9 MB | **机台主程序＋完整符号库**。可静默反解全部业务逻辑：`ReadAodTemp`（唯一调用 `Aod.dll` 的入口，每 2 s 轮询 `ReadTemp`/`ReadFreq`/`ReadAmp` 且超温调 `ExceptionService.Stop()`）、`AodCalibrateViewView`（`aod_scan` / `aod_verify` / 功率验证流程）、`GalFrameGroupBuilder::AppendAodCircleOnlyFile`（`.pn0` 编码器）、`FactoryServiceExpand`（全部运动卡 Lua 接口字典）。注：`UpdateEx.zip` 内含 2026-07-20~23 构建版（含 `UVLDS.pdb`），外层盘面为 2026-07 稍新补丁版；`UVLDSolod.exe` 可做版本演进 diff。 |
| S3 | `TestBoard.dll` ＋ `TestBoard.pdb` | 95 KB / 210 KB | **新版运动控制板 TCP 协议驱动**。核心方法：`PlcRegCtrl::GenAodDataCore` 直接将 `frequency & 0xFFFFF`（20 bit FTW）与 `amplitude & 0x3FFF`（14 bit ACW）打包成 8 字节寄存器帧；`MotionControlDevice::ParseAODParam` 仅解包 `StatusCmdCount`、`IsAodMode`、`Amplitude`（14 bit）、`Frequency`（20 bit）——再次印证运动卡新协议面亦无相位/Chirp/TRIG/SYNC 控制位。 |
| S4 | `Config\AODCallProcessFile\*.pn0` / `.pn1` / `.pn2` / `.pn3`（10 份） | 8 KB ~ 131 KB | **实机 AOD 加工指令流二进制样本**（由 `CreateAodCircleFile` 生成）。结构为小端 32 bit 字流（首字为字数，后接高字节 opcode＋24 bit payload）：`0xB0`＝AOD_X FTW（如 `0x02B851`＝178257≈170 MHz）、`0xB1`＝AOD_X ACW（如 `0x003FFF`＝16383 满幅）、`0xB2`＝AOD_Y FTW、`0xB3`＝AOD_Y ACW、`0xB4`/`0xB5`/`0xB6` 为控制/参数字、`0x30`/`0x31`/`0x32` 为周期轨迹流。可作 `W5（TC 测试波）` / `W6（上板验证波）` 真实激励样本参考。 |

### A 级：现场运行实证、运动卡 Lua 词表与标定台架参考

| # | 资产路径（相对 `flytest_0713\`） | 规模 | 核心内容与工程价值 |
| --- | --- | --- | --- |
| A1 | `Config\uv.1.1.db`（SQLite） | 6.1 MB（22 表） | **2025-07 至 2026-12 实机运行数据库**：含 50,000+ 条系统日志（其中 2,417 条 AOD 相关日志：`return aod_onoff(0)`、`[AOD] X/Y 成功/失败`、`停止Aod矫正`）、356 条功率实测（`tb_PowerMeasure_Record`）、206 条生产统计（`tb_Production_Record*`）与 32 项配置字典（`tb_dictionary`）。可用于核对现场真实工况频次与异常模式。 |
| A2 | `Controller.dll` ＋ `Tools\correctionTool\Controller.dll` | 30 KB / 26 KB | **运动控制卡通信与 Lua 指令集封装**：暴露全部卡端 Lua 入口（`aod_scan`、`aod_verify`、`aod_onoff`、`read_aod_status`、`acw`、`ftw`、`syspara2file`、`syspara2flash`、`laser_pwm_set`、`gal_table_load` 等）及 `CMD_READ/WRITE_SINGLE/BLOCK` 寄存器协议。 |
| A3 | `PowerMeter.dll` ＋ `PowerMonitor.dll` ＋ `TLPM_64.dll` | 5.6 KB / 6.7 KB / 745 KB | **机台功率标定外设驱动**（Thorlabs TLPM USB 功率计封装＋模拟实现 `SimPowerMeterService`＋在线功率监视串口）。可供我方 `H5 headless` 自动扫频标定台架（`MDR-61`）参考接口抽象。 |

### B 级：非 AOD 核心（仅作系统边界与排错留底）

| # | 资产路径 | 规模 | 角色定位 |
| --- | --- | --- | --- |
| B1 | `Tools\correctionTool\{CorrectionTool.exe, CorrectionTool.dll, Connector.exe, Table_0725_F.bin, Table_0725_DF.bin}` | 16 KB ~ 692 KB | 振镜／2D 场畸变离线校准工具与 `DD  ` 魔数头 692 KB 校准表（调用 MATLAB `table_surf`/`interp`）。 |
| B2 | `Config\*.gcl` / `*.gcl2` / `*.tcl` / `*.rcl`、`Config\*.dat`、`output\*.dat` | 262 KB ~ 340 MB | 振镜/2D 平台校正表（固定 1,310,720/1,310,740 B）及大图幅振镜打孔轨迹数据（非 AOD 串口/驱动器消费）。 |
| B3 | `Laser.dll`、`sControllerDll.dll` / `ControllerDllCSharp.dll` / `Light.dll`、`AxisController.dll`、`Plc.dll`、`Coiler.dll`、`AldxLib.dll`、`Config\DXFViewer.exe` | 7 KB ~ 8.7 MB | 紫外激光器串口控制、视觉光源控制器、伺服轴/PLC/收放卷/DXF 预览——与 AOD 驱动器解耦。 |

---

## 4. 本次反查暴露的硬代码兼容约束（2026-12-09 用户已批准并落入 `SYS-MDR v0.18`）

反解 `Aod.dll::ScanlabAodService` 与 `UVLDS.exe::SystemViewModel::ReadAodTemp` 发现 **4 项直接影响 `H1 flytest 机台` 兼容性的硬代码约束**（经用户批准且二次核验 `0.00 ℃` 安全性后，已于 `SYS-MDR v0.18` 落条 `MDR-21` 与 `O5`）：

1. **【高危·已勘正】`read 10..14` 槽位勘正与 `0.00 ℃` 安全占位二次核验**：
   - `Aod.dll::ReadTemp` 固定循环发送 `read 10\n`～`read 14\n` 共 5 槽；`UVLDS.exe::ReadAodTemp` 按序映射：`[0]=read 10 → PA1 Temp 1`、`[1]=read 11 → PA1 Temp 2`、`[2]=read 12 → PA2 Temp 1`、`[3]=read 13 → PA2 Temp 2`、**`[4]=read 14 → Board Temp`（板温）**（与 `C93（GH 上位机 IL 反解）` 249 参数表完全一致）；
   - **解析器切分符与个数强校验（`Aod.dll FieldRVA` 实读）**：`ScanlabAodService::Read` 先执行 `String.Split(new char[] { ',', ':', '\n' }, RemoveEmptyEntries)`（**不含空格！**），再逐段 `Single.TryParse`；`ReadTemp` 强制每槽 `Count == 2`（槽号＋原值，取 `item[1] / 100.0f`）且 5 槽凑齐 `Count == 5`，否则每 2 秒抛 `'Aod温度数据解析异常:'`；
   - **`0`（`0.00 ℃`）安全占位逐指令核验**：
     - 报警判断（`ReadAodTemp` `IL_0197..01be`）：仅执行单边比较 **`fs[i] > AodAlarmTemp.Value`**（IL 指令 `cgt`，超限则调 `ExceptionService.Instance.Stop()` 停机），**无任何低温下限、零值或负值报警分支**；
     - UI 订阅端（`AodCalibrateViewView::Instance_PushAodData`）：仅将 `fs[0..4]` 原样赋值到 ViewModel 属性（`Tem1_Channel1` / `Tem2_Channel1` / `Tem1_Channel2` / `Tem2_Channel2` / `BoardTem`）供界面展示，无任何逻辑判断。
     - 结论：`read 10..13` 回 **`0`（`0.00 ℃`）** 在 `UVLDS.exe` 中 100% 安全，同时规避非数字解析报错与大数哨兵（如 `0x7FFF`＝327.67 ℃）误触发停机；真实板温落 **`read 14`**。
2. **【中危·已落条】`freq?` / `amp?` 强校验回包数字个数与分隔符**：
   - `Aod.dll::ReadFreq` 经 `Split(',', ':', '\n')` 后强制 **`Count == 4`**（两通道 Shadow＋Output 共 4 个频率值）；`ReadAmp` 强制 **`Count == 2`**（两通道幅度值）；`W2（接口波）ICD-HOST` 响应字面须确保数字由 `,`、`:` 或 `\n` 隔开且不含多余数字。
3. **【中危·已落条】`WriteFreq` / `WriteAmp` 发出无空格命令格式**：
   - `Aod.dll::WriteFreq` 拼出 `'freq{0},{1}'`（无空格），`WriteAmp` 拼出 `'amp{0},{1}'`（无空格），`ReadRegister`/`ReadTemp` 带空格 `'read {0}\n'`。我方解析器应对命令词与首参数间容忍 `0..N` 个空格。
4. **【正向实证·已闭环】`UVLDS.exe` 全程序零调用 `WritePha`/`ReadPha`**：
   - 整个 15 MB `UVLDS.exe` 对 `ScanlabAodService` 的唯一调用点为 `ReadAodTemp`（仅调 `ReadTemp`/`ReadFreq`/`ReadAmp`），实证闭环 `拍板⑩` 裁撤 `pha`/`pha?` 对机台零影响。

---

## 5. G&H 全部模拟量接口 × `H1 flytest 机台` 调用与返回值处理穷尽核查

**结论：除 `read 10..14`（5 路温度）外，`H1 flytest 机台` 对 G&H 暴露的其它任何模拟量／状态寄存器均为零调用；其 USB 串口真实消费面已 100% 锁死为 `read 10..14`、`freq?`、`amp?` 三条只读指令。**

### 5.1 穷尽性静态证明（`.NET` 元数据 `AssemblyRef` / `MemberRef` ＋ IL 全扫描）
1. **程序集级**：全 `flytest_0713` 目录 84 个自研 EXE/DLL 中，仅 `UVLDS.exe` 与旧版 `UVLDSolod.exe` 的 `AssemblyRef` 引用了 `Aod.dll`。
2. **方法导入级**：`UVLDS.exe`（及 `UVLDSolod.exe`）的 `MemberRef` 表中从 `Aod.dll` 导入的方法**总共只有 4 项**：
   - `Aod.Service.ScanlabAodService::.ctor`
   - `Aod.Service.ScanlabAodService::ReadTemp`
   - `Aod.Service.ScanlabAodService::ReadFreq`
   - `Aod.Service.ScanlabAodService::ReadAmp`
   > `Aod.dll` 自身虽封装了通用 `ReadRegister(int)`、`Enable`、`DisEnable`、`QueryEnable`、`WriteFreq`、`WriteAmp`、`WritePha`、`ReadPha`，但**全部未进入 `UVLDS.exe` 导入表**（`UVLDS.exe` 中同名 `ReadRegister` 属于 `Controller.Service.ControllerService`，为运动卡寄存器接口）。
3. **无绕过路径**：底层串口字段 `aodConnector` 仅在 `FactoryService::.ctor` 中连接、在 `Dispose` 中断开，零裸写绕过；零引用 `GandH_DLL.dll` 或 Modbus。
4. **手动设置不走串口**：各界面 `SetAod`（`ucLaserPowerMeasurement`、`ucTcpSet`、`AodCalibrateViewView`）全部调用 `TestBoardSpace.TestBoard::SetAodParam` 走网口→运动卡→MDR68 并口。

### 5.2 G&H 全部模拟量／状态接口核查总表（对照 `C93（GH 上位机 IL 反解）` 249 参数表）

| G&H 暴露的模拟量／状态族 | 参数 ID | `H1 flytest 机台` 是否调用 | 返回值处理方式 |
| --- | --- | --- | --- |
| **5 路温度**（`PA1_Temp_1/2`、`PA2_Temp_1/2`、`BRD_Temp`） | `10..14` | **是（唯一被调模拟量）**，`SystemViewModel::ReadAodTemp` 每 2 s 轮询 `ReadTemp()` | ① `Split(',', ':', '\n')` + `Single.TryParse` 要求每槽恰 **2 数**、取 `item[1]/100.0f`、5 槽全齐 `Count==5`；②经 `PushAodData(2, fs)` 赋给 UI 5 个温度框；③单边判上限 `fs[i] > AodAlarmTemp.Value`（`cgt`），超限写 Warn 日志并调 `ExceptionService.Instance.Stop()` 停机（无低温/零值判断）。 |
| **电压全族**（`VIN_Meas`、`6V/5V/3V3/1V8/1V0`、`PA1/2 Vdd/VG1/VG2/2V5`） | `15..25`、`30..32` | **否（零调用）** | 无消费（注：`Aod.dll::ReadRegister(n)` 虽未调用，但若外部调用仍按 `Split(',', ':', '\n')` 要求 `Count==2` 并剥离索引后返回原值） |
| **电流全族**（`PA1/2 ID1/ID2_A1/A2`） | `26..29`、`34..37` | **否（零调用）** | 无消费 |
| **状态与 FPGA ADC**（`PLL_Lock`、`DAC_Reg_Val`、`LED_Status`、`FPGA_SYS_CR1`、`FPGA_ADC_PHASE`、`FPGA_DDS1/2_ADC_VAL`） | `38..40`、`216`、`226`、`229..230` | **否（零调用）** | 无消费 |
| **硬件模拟调制输入**（G&H 模拟版 0–10 V / 0–5 V） | — | **否（本机为 Digital/MUX NGD 并口版）** | 无消费 |

### 5.3 其余两项被调串口指令返回值处理及干扰项排除
- **`ReadFreq()`（`freq?\n`）**：`Split(',', ':', '\n')` 要求 **`Count == 4`** → 经 `PushAodData(0, fs1)` 仅作 `AodCalibrateViewView` UI 显示（`FrequencyChannel1`/`FrequencyChannel2`），**无任何报警或停机逻辑**。
- **`ReadAmp()`（`amp?\n`）**：`Split(',', ':', '\n')` 要求 **`Count == 2`** → 经 `PushAodData(1, fs2)` 仅作 UI 显示（`AmpChannel1`/`AmpChannel2`），**无任何报警或停机逻辑**。
- **排除“ADC”同名干扰项**：`TestBoard.dll::MotionControlDevice::ParseAdcData`（`AD0~AD3`）→ `UVLDS.exe::TcpSetViewModel::UpdateReceiveDataUI`（`AdcValue0~3`）为**运动控制板卡自身板载 4 路 ADC**（经网口 TCP 状态包回报，仅调试页显示），与 G&H 驱动器无关。
- **工程推论**：我方 `MDR-21` 为自家调试扩展的 `read <n>` 自有模拟量槽位（`n=20` `V24_SENSE`、`n=21~24` 4 路检波、`n=25~29` 预留）与 `H1 flytest 机台` **完全零冲突**，可供 `W2（接口波）ICD-HOST` 放心定稿。

---

## 6. `H1 flytest 机台` 功率/频率限幅与标定配合反查（v0.4 追加·`UVLDS.exe` 静态反解＋标定数据件直读）

触发＝正本 v0.22 增补 MDR-55（可配置功率上限与边界分层模型·拍板⑮）的对标依据（用户指令 2026-12-09）。方法＝纯静态解析（PE＋ECMA-335 元数据＋IL 字节码·`python -I`·未执行任何外部程序）；数据件＝`flytest_0713\Config\AodCali.csv` 及历次标定表、`GlobalSettings.json`、`CalibrationMeasure\AOD\`。源文件锚（PDB 路径串）＝`…\UVLDS\Model\AODPowerControl.cs`（`AodController`）与 `…\View\Calibrate\AodCalibrateViewView.xaml.cs`。本节「标定」一律指**机台域 AOD 幅度标定**（正本 MDR-60「机台域＝AodCali 幅度-频率标定·机台所有权」）——非驱动器域补偿阵特征化；flytest 另有振镜/九点/2D/CCD/焦点校正与 AOD 无关，运动卡 `aod_scan` 能量表见 §2 与 §6.6。

### 6.1 总结论

1. flytest **没有独立的功率/频率限值配置**：其「配置上下限」即标定表本身——标定扫过的频率×幅度域就是可用域；设计上下限仅为硬编码常量。
2. 越界一律**静默钳位**（无拒绝、无告警）：功率低于可达下限→输出表的最小幅度；高于可达上限→输出最大幅度；频率落在标定域外→取最近边缘频点的表。
3. 限幅**只在 PC 编译期**执行；运动卡只收 `ftw`／`acw` Lua 命令或回放已编译的 ACW，不做二次限幅；驱动器侧限值功能 flytest 零消费。

### 6.2 边界来源

| 层 | 频率 | 功率/幅度 | 出处 |
| --- | --- | --- | --- |
| 设计层（硬编码） | 中心 170 MHz；偏移＝位移×140 MHz/mm（`CirclePathCalculator.Aod_Trans`＝1/140）；`AodMmToRaw` 转频率字无钳位 | 幅度 % ×163.83 → 14 bit ACW（0–100%）；非标定图形路径用固定幅度字 `LaserDrillDemo.AOD_Altitude`＝163.83×80 | `GalFrameGroupBuilder::AodMmToRaw`(MD5390)、`CirclePathCalculator`、`AodController` |
| 配置层（操作员可设） | 标定扫描范围 `TcpSetViewModel.StepFrequency{min,max,step}`（代码缺省 150–190 MHz/1 MHz）；小圆阈值 `GlobalSettings.AodCircleThresholdUm`（缺省 150 µm） | 标定幅度扫描范围 `StepAmp{min,max,step}`（缺省 30–100%/1%） | `TcpSetViewModel::.ctor`(MD4027)、`SystemConst::.cctor`(MD6449) |
| 运行期值 | 孔半径换算的 FTW20 | 配方功率（单位 W） | `GalFrameGroupBuilder::AppendAodPoint`(MD5300) |

### 6.3 运行期算法（现役 `AodAlgorithm.XY1to1`＝枚举值 4·`SystemConst.aodAlgorithm` 缺省）

`AodController::CalculateAmplitude_All`(MD4827) 按算法七选一分派；现役 `CalculateAmplitude_XY1to1`(MD4802)：

1. `FindNearestFrequencyPoints`(MD4812)：离某标定频点 ≤0.5 MHz → 直接取该频点表（现表步距 1 MHz·等价最近邻不插值）；二分定位落在表域外（index ≤0 或 ≥Count）→ 取 `Keys[0]`／`Keys[Count−1]`（**边缘钳位**）；域内两频点间→`InterpolatePoints`(MD4813) 线性插值。
2. 公共幅度窗＝`Max(两轴首点 Amp)`～`Min(两轴末点 Amp)`（现表 30–100%）。
3. 级联模型 `P(a)＝P_X(a)·P_Y(a)／P_Y(170 MHz,100%)`（`GetPowerAtAmplitude`(MD4810) 逐段线性）→ 该频率可达功率域 `[Plo,Phi]`（170 MHz 处按现表约 0.37–10.6 W）。
4. 请求 ≤Plo → 返回最小幅度；≥Phi → 返回最大幅度（**静默钳位**·请求低于下限反而得最小幅度 30%）；域内二分 30 次；X≡Y 同幅；`Round(amp×163.83)` → ACW。
5. 查表失败（无该轴数据／无表／PWM 占空比不匹配→`FilterByPwmDuty`(MD4814) 返回空）→ (0,0) → 该点 ACW=0 消隐。

其它分支：`Origin`(MD4794)＝效率因子法（Y 取满幅·X 按目标功率÷Y 效率因子反查·`GetEfficiencyFactor`(MD4808)＝P_max(f)／P_max(170)）；`XY1to1_0_100`(MD4828)＝百分比直通。

### 6.4 标定流程与表的派生量

- **标定身份**＝机台域 AOD 幅度标定：测量链＝驱动器＋A3 功放＋声光晶体＋光路→机台功率计（功率测量位）；归机台所有；对应 GH 原器上亦须重做（换驱动器/换晶体/换机台即失准）。
- 流程（`AodCalibrateViewView::<btnAodStart_Click>d__37::MoveNext`(MD7304)）：AOD 复位（双轴 170 MHz/幅度 0）→轴移至功率测量位→PWM 预设（内控/外控）→`SampAndFit` 采样建拟合表（`AodFit*.csv`·SourceData/Power 两列）→逐轴（`AOD_Param`：X=0／Y=1）：**另一轴（`1−param`）固定 170 MHz/幅度 100%**，按 `freqMin..freqMax/step1` × `ampMin..ampMax/step2` 网格 `TestAndRecordData`（置本轴 (f,a)→延时→功率计 `Measure`）逐点测功率→`SaveToCsv` 写 `Config\AodCali.csv`（单表覆盖）→`SaveAodTablesAndMapping`（历史表带日期另存＋`PwmAodMapping.csv` 记 PWM 频率/占空比↔表）→`AodController.LoadCsv`(MD4790) **即时重载生效**。
- 派生量（`LoadCsv` 内）：`BaseAmp`＝全表最大幅度（否则 100）；`_x/_yBasePower170_100`＝170 MHz·`BaseAmp` 处功率（归一化基准·`GetBasePower`(MD4792)）；`MaxPower`＝全表最大功率（`RecalcMaxPower`(MD4788)·现表 10.929 W）。
- 占空比维度：表带 `PwmDuty` 标签，运行期按当前激光 PWM 占空比筛子集（`SyncPwmDutyFromSystemConst`(MD4787)·`SetPwmDuty`(MD4786)）；占空比无匹配→空表→ACW=0。
- 「全频段等功率计算」（`btnCalcCommonPower_Click`(MD996)）：输入孔半径范围→`MmToFreqMHz` 换算频率范围→`GetCommonMaxPower`(MD4823) 取网格上 `GetMaxPowerAtFreq`(MD4817) 的最小值＝该频带处处可达的「最大等同功率」——**仅提示显示·不落盘不强制**。
- 功率验证（`<btnPowerVerify_Click>d__58`(MD7316)）：按 `StepFrequency` 范围逐频点、目标功率 ≤共同最大功率逐点比对目标/实测并记录（`PowerVerifyResult`·`AOD_POWER_VERIFY_RESULTS_PATH`）；查表无数据的目标跳过。
- 配方编辑框「输入功率 > MaxPower」判断（`ucRecipe::IconTextBox_PreviewKeyUp`(MD775)）编译后两分支汇合——**死代码·不拦截**。

### 6.5 标定域演变（数据件实测）

| 表 | 频率域（步距） | 幅度域（步距） | 表最大功率 | 备注 |
| --- | --- | --- | --- | --- |
| AodCali_20260530 | 155–185 MHz（1 MHz） | 15–100%（1%） | 7.61 W | 旧格式·Y 轴幅度仅 2 点（表不完整） |
| AodCali_20260721 | 150–190 MHz（1 MHz） | 30–100%（2%） | 8.65 W | ＝代码缺省扫描范围 |
| AodCali_20260730／0731 | 150–190 MHz（2 MHz） | 30–100%（2%） | 0.40／18.36 W | |
| AodCali_20260803 | 160–180 MHz（1 MHz） | 30–100%（2%） | 4.54 W | |
| **AodCali_20260804（现役·＝Config\AodCali.csv·md5 b97c35bdf87d）** | **160–180 MHz（1 MHz·21 点）** | **30–100%（2%·36 点）** | **10.93 W** | X 1.628–10.616 W／Y 1.711–10.929 W |

几何对应（推断）：小圆阈值 150 µm↔半径 75 µm↔±10.5 MHz↔159.5–180.5 MHz，与现役标定域 160–180 MHz 吻合（标定域系按工艺窗口收窄）；上限随每次重标漂移＝「配置域＝标定域」的直接后果。

### 6.6 限幅执行点与未决项

- 执行点＝PC 编译期（`AppendAodPoint`／`ShapeMotionController::BuildCircleAod`(MD5894)）与手动设置路径（`<SetAod>d__35`：`Round(amp×163.83)` → `TestBoard::SetAodParam`）。
- 运动卡接口＝`FactoryServiceExpand` Lua 字面量：`return ftw({0},{1})`(MD8505)／`return acw({0},{1})`(MD8502)／`return aod_onoff({0})`(MD8508)／`return aod_scan({0})`(MD8469)／`return aod_verify({0})`(MD8472)／`return syspara2flash()`(MD8526)／`return syspara2file("…")`(MD8523)；`TestBoard.dll::PlcRegCtrl::GenAodDataCore`(MD346) 打包 `(amp&0x3FFF)<<24 | (freq&0xFFFFF)`。
- **未决①**：运动卡自带 `aod_scan` 能量表（§2·135–205 MHz×60 档）在卡内是否用于修正回放幅值——上位机只触发/转存/绘图，采集包无卡固件，**无法判定**（候选二访问题）。
- **未决②**：`TestBoard.dll::<SetAodParam>d__154::MoveNext`(MD445) 发幅值前有 `conv.u1`（单字节截断）——疑点未展开（新协议板路径·非现役 Lua 路径）。

### 6.7 反汇编工具勘误

旧脚本 `ilparse.py` 的索引宽度计算用字符串键查行数（恒 0）→ 编码索引恒按 2 字节读——在 `UVLDS.exe`（MethodDef 10000 行 ≥8192·Field 11680 行 ≥2048）上致 MemberRef／MethodSpec／TypeSpec 表错位、外部调用名读歪。修正版 `netx.py`（暂存目录·不入库）按真实行数定宽（表尾偏移与 `#~` 流长对账 641150/641152·余 2 字节对齐）。**影响面**：C96b/C96c 的主要结论基于 MethodDef 名与常量，不受影响；凡依赖 `UVLDS.exe` 外部调用名的旧结论建议以修正版复核。

### 6.8 对本仓的落点

正本 v0.22 新增 MDR-55（可配置功率上限与边界分层模型·拍板⑮）＋ARCH-MDR v0.2 承接：①上限独立于标定（flytest 上限随重标漂移为反例）；②运行期越功率上限＝钳位＋越限计数＋状态位（flytest 读不到越限信息·拒绝与钳位对机台同等不可见·钳位确定且有界；频率越窗维持拍板③拒绝）；③机台标定耦合维护义务（下调上限/重灌补偿阵后重做机台域 AOD 校正）；频率侧不调整（flytest 硬编码 170 MHz 中心·与我方默认基址一致·现役仅用 160–180 MHz）。

---

## 7. QA-01 首轮回收与 chirp 定谳轮（v0.5 追加·2026-12-09·拍板⑯）

触发＝外协 QA 回复工作簿送达（旧仓 `E:\Project\Laser\AODF\项目\运动控制卡与NGD6000Driver接口QA_20261209.xlsx`·Sheet1 A1:C19·8 问 8 答行·嵌 4 PNG·只读勘察·原件不入库）＋用户确认「客户已经确认 chirp 模式有在用」。方法＝openpyxl 只读＋Windows OCR（词级包围盒）＋PIL 像素分类（本会话图像解码通道不可用·§7.7）。

### 7.1 回复逐问读法（8 问＝1 实答／2 半答／5 未答）

| 问 | 回复原文 | 读法与落点 |
| --- | --- | --- |
| ① pin62 IN_1_RFB 作用与卡是否消费 | 「有连接，不清楚怎么用的」 | 卡侧已接·用途未答→MDR-40 维持占位 |
| ② 双缆 MCU_STAT 处理 | 「分别连接和管理MCU_STRA」 | **拓扑定谳＝分别独立接入·各缆各判（非扇出）**→MDR-42 转冻；极性/负载未答（O8） |
| ③ TRIG/SYNC 扇出与处理 | 「分别连接和管理，需要控制Trig和Sync」 | 非扇出＋**卡确会主动驱动两线**——「捕获不消费」布防下＝触发类扫描模式功能缺失风险面；驱动器内部消费语义未答→MDR-41 维持占位 |
| ④ Chirp/CPW 使用 | 「某些扫描模式下会有用到」 | **在用性确认**→chirp 进基线（拍板⑯·MDR-43 占位→冻）；模式/参数/编排未答→§7.6 残余追问 |
| ⑤ Phase/PCW 使用 | 「实际上没有用到，有预留功能」 | 未用实证在案→相位腿维持暂缓（不升格「明确不做」） |
| ⑥ Spare1/3/4 用途 | 「均连接到运动控制卡IO，如何控制使用不清楚」 | 已接·用途未答→MDR-44 维持占位 |
| ⑦ 脚32/33/34/66/67/68 留空/接地 | 「预留控制线接口」 | 未答→MDR-44 维持占位（奇地相容推论维持） |
| ⑧ PIN1 红/蓝方位 | 「见下面图纸」＋附图三张 | **未直接答**：三图经像素级检视（§7.7）无任何红/蓝标记（实物照片＋两张 3M 风格机械图）→BR-7 双端锁死路径维持 |

### 7.2 G&H Rev8.3 针位图 OCR 定谳（p3/p6/p9/p18·300 dpi 渲染＋坐标 OCR）

| 脚 | 图面标注 | 定谳 |
| --- | --- | --- |
| 22/24 | MUX 1 / MUX 0 | 与协议表一致（佐证） |
| 26 | SPARE 4 | 与 6000 P1 对座一致（佐证） |
| 28 | TRIG IN | TRIG＝pin28 终证（原由属性表一致推定·图证闭合） |
| **30** | **SYNC 1** | **SYNC＝pin30 一手定谳**（正本 v0.10「脚位未载」开口闭合；C97 X.30 as-built `SYNC_IN` pin30 布防命中） |
| 56/58 | SPARE 1 / SPARE 3 | 佐证 |
| 60 | LATCH INPUT | 佐证 |
| **62** | **IN 1 RFB** | **IN 1 RFB＝G&H 自家信号名**（勘正正本 v0.7「IN_1 像机台 I/O 网名惯例」推断——名从主人；消费语义仍待 G&H 答＝MDR-40） |
| 64 | MCU STAT 1 | 佐证 |
| 32/34/66/68 | （无标注） | 四脚仍未定义（QA⑦「预留控制线接口」） |

两条登记勘正：①SYNC 脚位定谳（MDR-10/40/41 同轮回填）；②IN 1 RFB 信号名归属勘正（MDR-40 勘正）。

### 7.3 flytest 上位机指令码枚举（chirp 在用性证据边界）

`UVLDS.exe` `InstructionType` 枚举 44 字段（含 `value__`）＝**43 个指令码**；AOD 每点族＝19 `AOD_Freq_X`／20 `AOD_Altitude_X`／21 `AOD_Freq_Y`／22 `AOD_Altitude_Y`（＋23 `Laser_OnOff`）——**零 chirp/TRIG/SYNC/相位码**。结论：「某些扫描模式在用 chirp」的编排者＝**运动控制卡固件内部**（PC 侧只发每点 FTW/ACW 与 0xB4/0xB5/0xB6 控制字〔§3 S4·消费语义未知〕）；驱动器侧唯一 chirp 入口＝MDR68 并口 CPW（Rev8.3 P14-19）。此证据边界＝MDR-43「并口 CPW 语义承载」的架构依据。

### 7.4 Rev8.3 Table 2 勘误（文本层列序假象·用户指正）

`pdftotext` 文本层对 Table 2（p4）按**列主序**吐出「0 1 0 1」——曾误读为「CPW 写参数 MUX=(0,1)」并与正文/时序图矛盾（误报「文档自相矛盾」·**用户指正 Table 2 无矛盾**）。300 dpi 渲染＋坐标 OCR 复核：Bit1 列 x≈1672／Bit0 列 x≈1863；Chirp Program 行（y≈1882）＝0,0；Chirp Enable 行（y≈1944）＝1,1。**正读＝CPW 装填拍 MUX(0,0)〔Pin54=High〕；起扫 MUX(1,1)〔Pin54=Low·本频带 FTW[19] 恒 0 所致〕**——与正文 p15/p17 与时序图 p19 三处一致。误报仅存在于会话讨论·未入仓。

### 7.5 GH chirp 未定义清单（八条·拍板⑯证据底座）

①无「扫到哪停」定义（无停止频率字·带边行为零定义）；②起扫/终止延迟仅 typ（~185 ns·无 min/max）；③无可读 chirp 状态（活动/完成/当前频点零可观测）；④扫中 FTW 再锁行为未载；⑤补偿阵索引是否随扫频步进未载；⑥dwell×步进双重量化叠加误差未声明；⑦X/Y 跨单元同步无指标；⑧CPW 码 0 语义未定义（dwell/步进禁 0 仅为参数域下限推定）。

### 7.6 拍板⑯ 裁定与残余追问清单

**裁定十项**（用户 2026-12-09·全文见拍板纪要 §1）：Table 2 正读单一实现；一次装填只扫一次（终点＝有效频窗〔配置窗∩FM 覆窗〕·GH 原器实测开口 **O14**）；越窗＝停止步进＋保持末频＋告警＋计数＋状态位；chirp 活动位/进度观测不做（HOST 轮询速率不达成）；补偿阵索引随步进频点实时更新（锁定 FPGA 直通路径自步进·AD9910 片内 DRG 路线出局）；扫中 FTW 再锁＝载入新频率并继续步进；X/Y 起扫互差 ≤8 ns；chirp 进基线按必做（MDR-43 优先级 L→M·占位→冻）。随批 MDR-42 占位→冻。

**残余追问三清单**（随二访/外协走）：
- **供应商（运动控制卡端·经用户）**：哪些扫描模式用 chirp（模式清单/参数/生产使用面）；起扫延迟是否有软件补偿；TRIG/SYNC 消费语义；pin62 用途；Spare1/3/4 用途；六未定义脚留空/接地；PIN1 红蓝方位。
- **G&H（原厂）**：RFB 定义与消费行为；TRIG/SYNC 驱动器内部行为；chirp 编码确认（Table 2 正读双向印证）；BLANK 脚位。
- **现场抓波（GH 样机＝O14 台架）**：各扫描模式下 MUX/LATCH/pin54(TRIG)/SYNC 实测时序；一次装填实扫行为；185 ns 延迟分布。

### 7.7 图片代读方法注记

本会话 Read 工具图像解码不可用（PNG/JPEG 多格式探针均失败）→ 以 Windows.Media.Ocr（zh-Hans-CN·词级包围盒）＋PIL 像素分类（色类统计/BBOX）代读：QA 附图三张（PIN1 问）＝无红蓝标记（色类计数零 R/B）；Rev8.3 针位图脚名＝OCR＋坐标聚类。脚本暂存 `%TEMP%\na_c91\`（不入库·勘察工具件纪律）。

---

## 8. 修订

| 版本 | 说明 |
| --- | --- |
| 0.1 | 2026-12-09（NA）：首版入库——汇总 TRIG/SYNC 跨双边 PC 二进制反查、`/ram/aod_scan.bin` 逐字节 IL 反解、`H1 flytest 机台` 全目录高价值二进制分级清单（S/A/B 三级）及 4 项 `Aod.dll`/`UVLDS.exe` 兼容硬约束警示（供 `W1（SYS 需求波）` 勘正与 `W2（接口波）ICD-HOST` 消费）。 |
| 0.2 | 2026-12-09（NA）：补充 `ReadAodTemp` `IL_0197..01be`（`cgt` 仅判上限）、`Instance_PushAodData`（仅 UI 显示）对 `0.00 ℃` 安全占位的逐指令核验，以及 `Aod.dll FieldRVA` 精确切分符 `(',', ':', '\n')`（不含空格）；全部 4 项硬约束已获用户批准并落入 `SYS-MDR v0.18`（`MDR-21`/`O5`）及拍板纪要 `v0.10`。 |
| 0.3 | 2026-12-09（NA）：新增 §5「G&H 全部模拟量接口 × `H1 flytest 机台` 调用与返回值处理穷尽核查」（用户批准加入）——以 `AssemblyRef`/`MemberRef`/IL 穷尽证明机台除 `read 10..14` 外零调用任何 G&H 模拟量，完整记录 `ReadFreq`/`ReadAmp` 返回值仅作 UI 显示、排除 `TestBoard.dll` 板载 `AD0~AD3` 同名干扰项，确认我方 `MDR-21` `n=20~29` 扩展与机台零冲突。 |
| 0.4 | 2026-12-09（NA·用户批准·随正本 v0.22 同轮）：新增 §6「`H1 flytest 机台` 功率/频率限幅与标定配合反查」——`UVLDS.exe` 静态反解（`AodController` 七算法分派／现役 XY1to1 级联模型查表钳位／机台域 AOD 幅度标定流程与表派生量／全频段等功率计算／功率验证）＋历次标定表域实测（155–185→150–190→160–180 MHz·上限 18.4→4.5→10.9 W 漂移）＋限幅执行点与两项未决＋反汇编工具勘误＋对本仓落点；原 §6 修订表顺移为 §7；文首主号同步升至 0.4；关联票增 W2-ARCH-01。 |
| 0.5 | 2026-12-09（NA·拍板⑯·随正本 v0.23 同轮·A4.16）：新增 §7「QA-01 首轮回收与 chirp 定谳轮」——7.1 逐问读法（1 实答/2 半答/5 未答·PIN1 附图无红蓝标记）；7.2 Rev8.3 针位图 OCR 定谳（**SYNC＝pin30**／**IN 1 RFB＝G&H 自家信号名**〔勘正〕＋pin28/64 图证）；7.3 flytest 43 指令码枚举（零 chirp/TRIG/SYNC 码→chirp 由卡固件内部编排）；7.4 Table 2 文本层列序勘误（正读＝CPW 装填 MUX(0,0)／起扫 MUX(1,1)·用户指正）；7.5 GH chirp 未定义八条；7.6 拍板⑯ 十项裁定＋残余追问三清单（供应商/G&H/抓波）；7.7 图片代读方法注记。原 §7 修订表顺移为 §8；文首主号同步升至 0.5。落点＝正本 v0.23（MDR-42/43 转冻＋O14 新增）＋FMEA v0.6＋ARCH v0.3＋纪要 v0.16。 |
