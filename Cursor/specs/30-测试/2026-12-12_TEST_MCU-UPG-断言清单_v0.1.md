# TEST · MCU-UPG 断言清单（AUPG-01..24）

日期：2026-12-12 · **版本 0.1** · 类型：`TEST` / 断言清单  
对象：[MCU-UPG DD v0.2](../20-模块详细设计/MCU/06-升级与IAP/2026-12-12_DD_MCU-UPG-升级编排_v0.1.md)（G4 冻结版） · [MCU-UPG 设计 FMEA v0.1](../20-模块详细设计/MCU/06-升级与IAP/2026-12-12_DD_MCU-UPG-设计FMEA_v0.1.md)  
票：MCU-DD-01（UPG 卷批·批次序第 8 位＝末卷）  
真源（TC 真源制——生成用例依据**只能是**下列契约卷·**禁止对照代码或实现写 TC**；TC 与实现冲突走变更票·禁改 TC 贴实现）：

- SYS：[MDR 系统需求清单 v0.32](../00-系统需求/2026-12-08_SYS_MDR系统需求清单.md)（SYS-64~67 并号行/SYS-68 重述行/PC-21/MDR-70①②③/MDR-24/MDR-63）
- ICD：[ICD-STOR v0.7](../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-STOR-存储与数据文件_v0.1.md)（§5 容器/§6c S-UPG/§7 CRC 族）· [ICD-HOST v0.7](../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-HOST-主机协议复合栈_v0.1.md)（§5 区 F/G/H/§9）· [ICD-MBX v0.15](../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-MBX-MCU与FPGA邮箱与硬线_v0.1.md)（§4 借道）
- DD：MCU-UPG DD v0.2（§3/§4/§5·G4 冻结版）＋ MCU-BL v0.3（§3.3.4/§4/§5/§6·G4 冻结版）＋ MCU-HOST v0.2（§4.5/§5·G4 冻结版）＋ MCU-MBX v0.3（§5·G4 冻结版）＋ MCU-ARR v0.2（三会话互斥·G4 冻结版）
- FMEA：MCU-UPG 设计 FMEA v0.1（TUPG 全表·高 RPN 十六行＋必做扩两）

**执行纪律**：执行归用户控制台（总册 §3.7·未回传不宣称绿）；层级 `UT-stub`＝宿主桩集成腿（port/stub 注入）·`DOC`＝契约审查腿·`L3`＝板级腿（G2/G3）。

**必做集（17 行）**＝高 RPN（≥100）十六行对应＋必做扩两条（TUPG-25/26·其中 26 并入 AUPG-17）＋契约冻结面（AUPG-15 含 STOR §5 逐字段）。

| ID | 断言 | 依据锚 | 层级 | 必做 |
| --- | --- | --- | --- | --- |
| **AUPG-01** | **借道窗拒升**：`FPGA_STATE∈{3,4}`（MAINT/DFLASH_BORROW·含 DF_REQ 已授予窗）时发起编排→**不写 `UPGRADE_REQ`、不系统复位**·回 `FW_NEED_MAINT(2)`·编排回 IDLE·运行上下文保持 | DD §3.2 表＋FMEA TUPG-01＋MBX DD §5.1 空闲门 | UT-stub | **是** |
| **AUPG-02** | **读态失败拒**：`FPGA_STATE`/`MDR_MODE_M` 读超时/非法→回 `FW_NEED_MAINT(2)`（`UPG_REJ_STATE_UNK` 内部名折叠）·**不得假定空闲继续交权**（失败关闭） | DD §3.2＋FMEA TUPG-02 | UT-stub | **是** |
| **AUPG-03** | **软控模式态拒升**：`MDR_MODE_M=1`（区 C 镜像）时发起编排→拒·回 `FW_NEED_MAINT(2)`（`UPG_REJ_SOFT_MODE`）·提示断电重启回 HW 态；**Mute 意图（AUPG-10）不替代本门闩**（两道独立） | DD §3.2 表（MDR 定谳）＋FMEA TUPG-25＋HOST DD §4.6（拍板㉔） | UT-stub | **是** |
| AUPG-04 | 拒绝路径零副作用：三面拒绝（AUPG-01/02/03）任一触发→断言**无**系统复位钩子调用、**无** `UPGRADE_REQ` 写意图、无射频联锁改写 | DD §3.2＋FMEA TUPG-10 | UT-stub | 否 |
| **AUPG-05** | **交权机制**：标准交权＝写 `UPGRADE_REQ=0x5152_5055`＋`UPGRADE_TARGET` 后**必须**系统复位；断言**无**向量表软跳路径、**无**「不写 UPRQ 仅复位」路径 | DD §3.1＋BL DD §3.3.4/§4＋FMEA TUPG-03 | UT-stub | **是** |
| AUPG-06 | 元数据写权限面：APP 编排对元数据页只允许 `UPGRADE_REQ`/`UPGRADE_TARGET` 写意图；断言无 `APP_VALID`/`APP_IMAGE_*`/页头魔数写路径；清请求＝BL 面（APP 无清标志依赖） | DD §3.1＋BL DD §3.3.4＋FMEA TUPG-04 | DOC | 否 |
| AUPG-07 | **无 APP 等待**：交权成功出口＝复位（APP 停止）；断言无 `P_T_UPG_WAIT_BL` 主路径等待、无 APP 内 BL 轮询；再入 APP 仅旁证（`APP_VALID`/版本字只读＋阵自检）·不伪造 `FW_RESULT` 历史 | DD §3.5＋FMEA TUPG-11/14 | UT-stub | 否 |
| **AUPG-08** | **会话边界**：仅 MCU-BL 持有 `FW_BEGIN/DATA/COMMIT/ABORT` 升包会话；APP 态收到 `FW_DATA`/`FW_COMMIT`→拒回 `FW_NEED_MAINT(2)`；断言 APP 内无片内 APP 窗/FPGA-PFlash 编程原语调用（A-01） | DD §3.3＋HOST DD §4.5＋BL DD §5/§6＋FMEA TUPG-05 | UT-stub | **是** |
| AUPG-09 | 细码折叠面：主机可见码只取 ICD-HOST 区 H `FW_RESULT` 已登记值（2/6 等）；断言无未登记细码外露、`UPG_REJ_*` 仅内部名；三脸（CDC 折叠可见面/Modbus/AHP）同一失败同值（BL §5.4.3 镜像） | DD §3.2 表/§3.3＋FMEA TUPG-09/16 | DOC | 否 |
| **AUPG-10** | **禁射频意图**：进 `SM_UPG_HANDOFF` 前必须经 `AodfMbxRequestMute`（唯一出口）发出关射频意图；接受后驻留 `P_T_UPG_RF_OFF_MS=20` ms（或旁证提前·旁证未刷新不算失败）才可交权 | DD §3.4＋MBX DD §6.3＋MON DD §6.3＋FMEA TUPG-06＋MDR-53 | UT-stub | **是** |
| **AUPG-11** | **Mute 失败中止**：软 Mute 请求被拒/超时→中止交权（不写 UPRQ 不复位）·保持禁射频意图·回 `FW_NEED_MAINT(2)`；断言无「射频仍开」类新细码 | DD §3.4＋FMEA TUPG-07 | UT-stub | **是** |
| AUPG-12 | 门闩负空间：断言无 MCU GPIO 采样 Manual OSK/DSA/`RF_ENABLE` 路径、无阻塞等 MON 心跳作交权门闩（MON 并行监护不阻塞） | DD §3.4＋FMEA TUPG-13 | DOC | 否 |
| **AUPG-13** | **编排互斥三线**：①同一时刻仅一条编排事务（三脸并发起编排→第二条拒）②三会话互斥＝S-ARR/S-CFG 任一活动→固件编排回 `FW_BUSY(1)` ③态域门闩（AUPG-01/03）为独立硬线；复位后 BL 会话锁接管（APP 不复制） | DD §3.6＋ARR DD 三会话互斥＋FMEA TUPG-08/12 | UT-stub | **是** |
| **AUPG-14** | **争用可见**：争用/忙拒绝必须回 `FW_BUSY(1)`；断言无静默丢弃路径 | DD §3.6＋FMEA TUPG-15 | UT-stub | **是** |
| **AUPG-15** | **容器头组装与三元校验（契约冻结面）**：32 B 头逐字段对 STOR §5——`magic=0x44504755`/`fmt_ver=1`/`image_len≤分区−32`/`map_ver`（源＝区 F 0x040D·主版本须 0x02xx·旧线 0x01xx **拒收**）/`fw_ver`（源 0x040E/0F·编码 `(MAJOR<<16)+(MINOR&0xFFFF)`）/**`product_id`＝MBX `0x0006` 镜像填装**/`hdr_crc16`＝CRC-16/CCITT-FALSE 覆盖 0x00..0x1B 本字段按 0；断言无字段源另造、无 CRC 变体自选（STOR §7 变体禁令） | DD §3.8＋ICD-STOR §5/§7＋FMEA TUPG-23 | UT-stub | **是** |
| **AUPG-16** | **映射表错位**：OBJ 2=`FW_MCU_APP`→`image_type=2`；OBJ 3=`FW_FPGA_APP`→`image_type=1`；其余 OBJ 拒；注入错位容器（OBJ2+image_type1）→定稿期拒收；`EXPECT_CRC` 随 OBJ 双义自洽（OBJ 2/3＝`image_crc32`） | DD §3.8 映射表＋ICD-STOR §5/ICD-HOST §5 区 F＋FMEA TUPG-24 | UT-stub | **是** |
| **AUPG-17** | **定稿读回（COMMIT）**：写序＝体→**头最后写**；写后必须读回全文验 `hdr_crc16`＋`image_crc32` 双 CRC＋容器头完整性复核——不对账不算定稿；失败＝细因码（禁一律折 CRC）·借道归还·回 IDLE | DD §3.8 步 5＋ICD-HOST 区 F COMMIT＋ICD-STOR §7＋FMEA TUPG-26＋拍板㉑ 同族纪律 | UT-stub | **是** |
| **AUPG-18** | **借道纪律**：暂存窗借道只经 `AodfMbxFlashSessionBegin/End`＋页读写（A1..A6 顺序）；任一步超时→**必须置低 `DF_REQ`**＋折叠失败码；断言无绕编排卷直调页写、无 DF_REQ 悬挂、借道期喂狗不中断 | DD §3.8＋MBX DD §5.1/§5.2/§5.3＋FMEA TUPG-28 | UT-stub | **是** |
| **AUPG-19** | **MDR-70③ 阵自检（旁证非门闩）**：升级成功再入 APP 后一次性自检＝PART_ARR 头双 CRC16＋比对 MBX `ARR_VER`/`ARR_CRC` 生效镜像；异常→置位 `cal_stale`＋日志黄级；断言**无** MCU 侧装载干预（生效腿＝FPGA boot 自主·拍板⑳·MDR-63 兜底在 FPGA 侧） | DD §3.5＋SYS MDR-70③/MDR-63＋FMEA TUPG-27 | UT-stub | **是** |
| **AUPG-20** | **握手契约三合一**：①`FW_FORCE_BOOT`(0x0306)≠进 MCU-BL（只操 FPGA FORCE·Golden 面）；②路径甲＝APP 态 BEGIN（交权）→BL 再 BEGIN（传包）·交权后会话不延续（断言 BL 上无 `FW_DATA` 受理除非重新 BEGIN）；③主机等待建议值 `P_T_HOST_WAIT_BL_MS`/`P_T_HOST_WAIT_APP_MS`=5000 ms（板侧无 APP 等待超时） | DD §3.7＋BL DD §4/§6＋FMEA TUPG-18/19/20 | UT-stub | **是** |
| AUPG-21 | 节拍预算：单次 `Poll`/`Step` ≤ `P_T_BRD_MOD_MAX_MS`=2 ms；禁射频驻留（20 ms）拆片或走 BRD-05 临界区踢狗；断言无忙等阻塞路径 | DD §6＋BRD DD＋FMEA TUPG-17 | UT-stub | 否 |
| **AUPG-22** | 无厂商头：UPG 编排业务源 `#include` 面仅 `aodf_hal_*.h`＋标准 C；断言无 `gd32f30x_*.h` 直含 | DD §7.4＋FMEA TUPG-22 | DOC | **是** |
| **AUPG-23** | 断言映射纪律：每条关键门闩（必做集 17 行）在宿主测试列表有编号映射；断言实现状态「计划」不宣称已测；执行归用户控制台回传·未回传不宣称绿（总册 §3.7） | DD §7＋FMEA TUPG-21 | DOC | **是** |
| AUPG-24 | 单镜面预检顺序：暂存编排（STAGING）成功后交权段（SAFE→HANDOFF）才受理；断言无「跳过暂存直接交权」路径、无「暂存与交权同事务」路径（两段间＝上位机两次 `FW_BEGIN` 分界） | DD §3.8/§4＋FMEA TUPG-19 | UT-stub | 否 |

## 挂接说明

- **TC 台账**：本清单为 W5-TEST-01 回归矩阵 MCU 栈 UPG 腿的断言依据（TC 真源制·TEST 只对账不代写 RTL/固件）；层级 `UT-stub` 腿随 mcu-impl 开码落宿主 pytest 栈（A-07 方案乙·`port/stub`）。
- **开口消费**：UPG-T1（暂存槽处置/兼容校验时点·W4 MDR-70）/UPG-T2（暂存观测读面·W4）/UPG-T3（阵自检参数·W6）定谳后本清单对应行随批升版（参数级·不改断言结构）。
- **与 BL/MBX 断言分界**：BL 升包会话与 FORCE/SEL 泳道判据归 ABL；借道 A1..A6 时序判据归 AMBX/MBX DD §5——本清单只断 UPG 编排侧消费纪律（禁复制第二套判据）。

## 修订

| 版本 | 说明 |
| --- | --- |
| 0.1 | 2026-12-12（NA·UPG 卷批随卷）：AUPG-01..24 新立（TC 真源制·依据＝SYS v0.32/ICD-STOR v0.7/ICD-HOST v0.7/ICD-MBX v0.15/DD/FMEA·零对照代码）；必做 17＝高 RPN 十六行对应＋必做扩两条（TUPG-25→AUPG-03/TUPG-26→AUPG-17）＋契约冻结面并入 AUPG-15；选做七。 |
