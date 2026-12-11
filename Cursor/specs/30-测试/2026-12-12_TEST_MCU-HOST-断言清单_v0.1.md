# TEST · MCU-HOST 断言清单（AHOST·MDR 流模式）

日期：2026-12-12 · **版本 0.1** · 类型：`TEST` / 断言清单（模块级）  
对象：[MCU-HOST DD v0.2](../20-模块详细设计/MCU/03-主机协议/2026-12-12_DD_MCU-HOST-主机协议_v0.1.md)（G4 冻结版·改型平移自旧仓文内 v1.31＋GH 人格新写章·RS485 腿裁〔拍板⑦〕）  
FMEA：[MCU-HOST 设计 FMEA v0.1](../20-模块详细设计/MCU/03-主机协议/2026-12-12_DD_MCU-HOST-设计FMEA_v0.1.md)（THOST-01..24＋RF1..03 承接改写＋THOST-25..28 新线·16 留空号）  
**TC 真源制（硬）**：本清单生成依据＝**SYS v0.32／ARCH v0.10／ICD-HOST v0.7／ICD-STOR v0.7／ICD-MBX v0.15／DD_MCU-HOST v0.2（G4 冻结版）／FMEA v0.1**——禁止对照代码或实现写 TC；TC 与实现冲突走变更票、禁改 TC 贴实现。  
消费：W5-TEST-01 回归矩阵分母（MCU 栈·本卷落树即入分母）· mcu-impl 开码宿主测例映射（L1/L2）· W5 串口兼容用例（GH 子集·O5）· W6 板级（L3）

## 0. 编号与门闩

- 编号 `AHOST-xx`（MCU 栈断言族·与 ABL/AHL/ABRD/AMBX/AMON/AARR 同族）。
- 层次：L1 单元（分路判据/词表封闭集合/FC 引擎/拒绝码矩阵/门闩矩阵）·L2 桩集成（假 MBX/假 ARR/假 UPG＋三脸会话仲裁＋传输窗全流程·中断注入）·L3 板级（USB 复合枚举/H1 flytest 兼容回归〔O5〕/实机 S-ARR 全程·W5/W6）。
- 必做集＝**THOST 高 RPN 十八行对应断言十二行 AHOST-05/06/07/08/09/10/11/12/13/14/15/17**（THOST-20/21＝编制挂接与 C1.3 静态扫描制度面·非用例行）；宿主桩面＝假 MBX/ARR/UPG 注入·量产镜像禁 `AODF_TEST`。

## 1. 断言清单

| ID | 断言 | 层 | FMEA | 依据 |
| --- | --- | --- | --- | --- |
| **AHOST-01** | 词表封闭：CDC 文本面除 L0 八词＋L1 六词＋`read` 外一律「未知命令」（`pha/pha?` 实调＝未知命令）；工程/标定/升级写类词经 CDC 文本＝永不执行（集合比对验收） | L1/L2 | THOST-26 | ICD-HOST §3·MDR-24 |
| **AHOST-02** | 首字节分路：`0x01`→Modbus 帧（静默 ≥1 ms 帧尾）；ASCII ≥0x20→文本行；其它二进制→丢弃＋分路错计数递增；两域零重叠（混流注入三域各归位） | L1/L2 | THOST-25 | ICD-HOST §2·E-3 |
| **AHOST-03** | L0 译写面：`soft on`＝`MDR_CTRL_MODE` 0→1（HW→SW 放行）；`soft off`＝申请态回显、**实际保持 SW 至断电**〔拍板②〕；`freq/amp`＝写 `SOFT_FTW/ACW` Shadow（量化吸附回显）；`latch <ch>`＝写 `SOFT_LATCH_CMD` 自复位 | L1/L2 | 总账 #11 | ICD-HOST §3a |
| **AHOST-04** | L1＋`read` 域：六词字段集钉死（`stat?`＝`MDR_STAT`＋`FAULT_CODE`·`array?` 三态如实·`mute?`/`fault?` 位图）；`read` 有效域 10~15/20~24·25~29 RSV 读 0·域外响应；**写会话进行中只读照答** | L1/L2 | THOST-07 | ICD-HOST §3b/§3c |
| **AHOST-05** | Modbus 白名单：FC16 写区 D/区 M 外（含区 E/F/I/N/RSV）＝异常 0x02；FC01/05 等线圈类＝异常 0x01；未列地址读 0；从站恒 1（异址不答） | L1/L2 | THOST-09/08 | ICD-HOST §4 |
| **AHOST-06** | 传输窗互斥：`XFER_PHASE≠0` 换 `OBJ_TYPE` 开新窗＝忙拒；OBJ=1 与 OBJ=2/3 分流不串机；`SLOT≠0` 拒 | L1/L2 | THOST-01 | ICD-HOST §5 区 F |
| **AHOST-07** | APP 态 FW 族禁擦写：`FW_DATA/COMMIT`（OBJ=2/3）＝暂存容器定稿路径·**无 PFlash 编程原语调用**（静态调用图＋桩断言）；搬运/生效无 HOST 入口 | L1/L2/DOC | THOST-02 | DD §4.5·A-01/A-02 |
| **AHOST-08** | 忙暴露与折叠：镜像/借道忙注入＋`FW_BEGIN`＝UPG 回 `FW_BUSY` 不写 `UPRQ` 不复位；下游结果**原样**映已登记码（禁另造）；AHP 参数错线＝`0x0004`（细码 6 仅入结果寄存器） | L1/L2 | THOST-05/03 | DD §4.3/§5.5 |
| **AHOST-09** | 软控会话仲裁：三脸并发软控写＝后到接管·前会话失效＋告警位；VBUS 掉＝句柄失效＋告警·**`MDR_CTRL_MODE` 不回 HW**〔拍板②〕 | L2 | THOST-27 | ICD-HOST §1/§7·MDR-25 |
| **AHOST-10** | 链路写锁：单消费·非所有者会话写＝立即 `E_BUSY`（禁静默丢弃）；释放/掉线收尾路径；ARR/UPG 消费不另造锁 | L2 | THOST-04/06 | DD §5.1 |
| **AHOST-11** | 维护会话承载：`ENTER_MAINT` 无 SW-24 确认字＝拒；GAP 5 s/掉线＝自动上锁·重开须再过确认字；配置写（`SET_MDR_CFG`）/`CAL_ACK` 无会话或无令牌＝拒；`FW_FORCE_BOOT` 后仍在 APP 无 `UPRQ` | L2 | THOST-28/22 | DD §5.3/§5.5·拍板㉔ |
| **AHOST-12** | 门闩拒绝码矩阵：无令牌/未维护＝`FW_NEED_MAINT(2)`/`E_STATE`·争用＝`E_BUSY`·**禁参数错冒充门闩错**（`E_PARAM=0x0004` 仅参数域） | L1 | THOST-14/15 | DD §4.3/§5.5 |
| **AHOST-13** | S-ARR 传输面纪律：BEGIN 前＝令牌＋维护＋ARR 忙门闩·`ARR_VER_NEW/ARR_FLAGS_NEW` 递交（HOST 不做字段门闩·第二套禁）；`EXPECT_CRC` 双义（OBJ=1＝`body_crc16` 低 16·须 0 于读向）；读向＝备份通道禁假读；GAP 超时＝Abort 终态禁半包成功 | L1/L2 | THOST-10 | DD §4.4·STOR §6a |
| **AHOST-14** | COMMIT 收尾：对账①过＝清窗·败＝细因码族（`E_ARR_*` 映细因表·**禁一律折 CRC**·GAP 折 `E_FAIL`）；借道归还＋清窗先于完成应答；**生效措辞只到「持久化收口」**（对账②＝工具面消费·待生效位三态如实） | L2 | THOST-11/12/13 | DD §4.4·STOR §6a |
| **AHOST-15** | ISR 只搬运与环缓：中断例程调用图＝仅拷贝入环＋置标志（禁解帧/分路/取锁/调下游）；单生产单消费分环·环满丢弃新字节；分路三路缓冲隔离·静态 `.bss` 零堆分配 | L1/L2/DOC | THOST-17/18/19 | DD §6 |
| **AHOST-16** | 区 C 汇编：`FAULT_LATCH`＝邮箱硬掩码 0x21FF（bit14 折 bit4）＋MON 软位 9..12＋bit14 黄驻波＋**bit15 橙温度（板温或钟温任一·不进 `FAULT_CODE` 不关射频）**；`MUTE_SRC` 汇编；`MDR_STAT/ARR_VER_M/ARR_CRC_M/CNT 四字`镜像；**读暂败＝整帧照答·暂败字填 0·`E_STALE(0x0010)`** | L1/L2 | 总账 #13 | ICD-HOST §5 区 C·MON 卷 |
| **AHOST-17** | 身份与 RSV：`HW_REV` 失败整字 `0xFFFF`（禁半合法拆解）；绑定真源仅 `MCU_ID`（`SERIAL_ASCII` 不冒充·`sn?` 回退仅展示）；RSV 面（0x0010..18/0x001C..1F/0x011C..1F）读 0 无实现入口 | L1 | THOST-23/24 | DD §3/§4.9·总体册 §5.8 |
| **AHOST-18** | `CTRL_CMD` 收缩：1/3/4/7 有效（ARG0 命令 7：1/0）·余码拒 `CTRL_STATUS=3`；写后自清脉冲；**软停续打码（2/5/6/9/10）无入口**；Mute 解除＝SW-24 确认字门在 HOST 面 | L1/L2 | 总账 #9 | ICD-HOST §5 区 D·MBX 卷 |
| **AHOST-19** | `RF_FB_EN`：写须令牌·bit2..15 须 0 否则参数错；成功写＝更新运行值＋MBX `0x0078`＋**回写委托 ARR S-CFG 腿**（`T_MERGE`·到期前掉电＝该批未持久化如实）；联动 `PROT_EN` bit0 | L1/L2 | THOST-RF1/RF2 | DD §4.8·STOR §4 |
| **AHOST-20** | 遥测与阈值链：检波四路未使能＝`0xFFFF`（mV 域·MON 换算 HOST 只门控）；`LOG_LEVEL@0x0117` 写须令牌→`AodfLogSetLevel`（MON）·禁经其读写日志正文 | L1/L2 | THOST-RF3/总账 #15 | DD §4.8/§4.10 |

## 2. 必做集

高 RPN 十八行（THOST-01/02/04/05/06/08/10/11/12/14/15/17/18/20/21/23/27/28）对应＝**AHOST-05/06/07/08/09/10/11/12/13/14/15/17**（十二行断言·THOST-08 折入 AHOST-05 边界面·THOST-20/21＝编制挂接与 C1.3 静态扫描制度面）＋**红线面 AHOST-01**（MDR-24 词表封闭·H1 纯净面）——合计必做 13 条；AHOST-02/03/04/16/18/19/20 随宿主映射与 W5/W6 执行。
