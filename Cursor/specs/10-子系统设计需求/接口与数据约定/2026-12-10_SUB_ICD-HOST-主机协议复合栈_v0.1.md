# SUB_ICD-HOST · 主机协议复合栈（CDC 文本 GH 人格＋自有 Modbus 页＋AHP 面）

日期：2026-12-10 · **版本 0.7**（v0.1 首版新写·W2 ARCH＋ICD 接口波交付物④·票 W2-ARCH-01；v0.2＝拍板㉒ 定谳销账轮——四项 NA 拟案经会话逐项展开〔推荐案理由/翻转代价/影响面〕后用户裁定「维持」全数转正·全卷待裁标注清扫；v0.3＝拍板㉓ read 收口轮——用户评审指出：①板载数字温度两路勘正（板温＋钟温·补 `read 15`/区 C 0x0105）②`read` 收口为模拟量遥测·21~28 全段迁 L1 自有只读查询；v0.4＝拍板㉓ 勘正轮〔用户复核「只迁 25~28」——检波四路 21~24 恢复 read（拍板⑩ 槽位维持）·`det?` 撤回·L1 六词〕；**v0.5＝拍板㉔ 八点评审批**〔撤 ENG 两态化·工程许可迁维护会话〔SW-24 挂会话进入〕·FAULT_LATCH bit15 温度告警合并〔E-4 销账〕·STATUS0 bit15 cal_stale＋CAL_ACK 新词〔二1 软闭环〕·S-CFG 合并防抖注·E-5 SMA 运行期诊断登记〕；**v0.6＝G2 冻结轮**〔拍板㉕：冻结达成·L1 字面维持转正·§6 三新词待逐词重议例外面登记〕；**v0.7＝拍板㉖ 三新词定谳**〔逐词重议裁定：三词全数维持——冻结例外面就此销账·内容零改写仅状态转正〕） · 类型：`SUB` / ICD（**主机接口字节真源·G2 已冻结**）
**✅ G2 冻结（2026-12-10·W2 出口门禁·用户裁定〔拍板㉕〕）**：本卷冻结——此后任何修改走变更票＋A4.16；~~例外面＝§6 三新词待逐词重议~~ **例外面已销账（拍板㉖·2026-12-10 逐词重议裁定：三词全数维持·v0.7 状态转正·内容零改写）**；§3b L1 响应字面六词**维持转正**（拍板㉕·O5 兜底门保留——二访实测冲突仍可改）；既有 O5/O10/E-x 门控开口照旧不因冻结失效。
**正本关联**：[`00-系统需求/2026-12-08_SYS_MDR系统需求清单.md`](../../00-系统需求/2026-12-08_SYS_MDR系统需求清单.md) **v0.29**（消费行＝SYS-61/SW-02/SW-24/MDR-03/20/21/22/23/24/25/26/45/46/62/70/71/72/PC-18/20/21/27·开口 O5/O9/O10·**v0.29＝拍板㉔ MDR-03 两态化变更票**）＋[`15-系统架构设计/2026-12-09_ARCH_MDR系统架构.md`](../../15-系统架构设计/2026-12-09_ARCH_MDR系统架构.md) **v0.8**（§3 流 2/3/5·§7/§10 控制面·§11 USB 身份·§12 三栈分层）＋[`SUB_ICD-MBX…`](./2026-12-10_SUB_ICD-MBX-MCU与FPGA邮箱与硬线_v0.1.md) **v0.11**（MDR 页/公共底座/借道 A1..A6/§4a BOOT）＋[`SUB_ICD-GHMDR…`](./2026-12-10_SUB_ICD-GHMDR-GH并口协议_v0.1.md) v0.5（§13 观测面挂点）＋[`SUB_ICD-STOR…`](./2026-12-10_SUB_ICD-STOR-存储与数据文件_v0.1.md) **v0.3→v0.4**（§4 PART_CFG/回写·§5 UPG 容器/§6 流程主真源/§7 CRC 族）＋FMEA 摘要 **v0.16→v0.17**（§3.4）。
**素材源锚**（只读引用·锚＝旧仓 `d06fd7c`）：①旧 [`SUB_ICD-HOST-主机协议双栈_v1.15.md` 文内 **v1.43**](E:\Project\Laser\AODF\Cursor\specs\10-子系统设计需求\接口与数据约定\2026-09-29_SUB_ICD-HOST-主机协议双栈_v1.15.md)（1064 行）＝**AHP 帧格式/命令族/寄存器图区分制/写令牌与维护会话/传输窗三段制/错误码族/身份字段编码（其 §02c1）的承袭真源**（MOT 点列/播出语义条目不继承）；②C97 全栈评估 v0.15 §6（MCU 三栈与 VID/PID 定案）；③反查纪要 v0.5 §7.3（flytest 43 指令码枚举）＋Aod.dll/UVLDS.exe IL 反解（切分符/数字个数/空格容忍硬约束＝SYS v0.18 已落条）。
**下游**：W4 MCU-DD（CDC 解析器/Modbus 引擎/AHP 栈/composite 描述符）＋W4 PC 架构章（统一命令面内核壳）→ W5 TC（串口兼容用例·TC 依据＝本册＋SYS 对应行）。
**治理登记**：治理册 §6（承袭登记行·本批随轮）。
**✅ 拍板㉒（2026-12-10 用户裁定「维持」·四项 NA 拟案全数转正销账）**：㉒-a Layer 2 承载＝**AHP 专载**（§3/§8·MDR-24 验收零例外成立）；㉒-b 复合 PID 终值＝**0xA0E0**（§1·O9 关板随 SYS G2 轮）；㉒-c AHP 绑定＝**WCID 优先＋INF 兜底**（§1）；㉒-d map_ver/fw_ver 编码＝**(MAJOR<<8)|MINOR·MDR 换链 0x0201**（§5·STOR §5/§8 同轮销账 D-3）。呈报过程＝v0.1 轮 AskUserQuestion 未获回复按推荐案落册标注待裁，本轮会话四项展开（推荐案理由/翻转所得所失/影响面逐项摊开）后用户裁定维持。

---

## 0. 范围与处置总表（旧 v1.43 → MDR 复合栈）

| 面 | 旧线（v1.43） | MDR 处置 | 依据 |
| --- | --- | --- | --- |
| 通道拓扑 | RS485 Modbus RTU＋USB AHP 双栈 | **RS485 现场口裁**；USB-B 单口**复合三脸**：CDC-ACM（文本词表＋Modbus 页·首字节分路）＋AHP Bulk（自有工具族） | 拍板①⑦·SYS-61/MDR-25 |
| AHP 帧（旧 §03） | Magic 0xADF1…CRC32 | **逐字复用·语义零触碰**（MDR-20③） | MDR-20③ |
| AHP 命令族 | 34 命令 | **复用 24＋裁 8（MOT 面）＋新增 2（SET_MDR_SOFT/SET_MDR_CFG）**（§6） | 无点列兼容义务 |
| 主机寄存器图 | 九区 0x0000..0x0719·MAP_VER=0x0120 | **区分制承袭·MDR 换链 `MAP_VER=0x0201`**：区 A/B/C/D/E/F/G/H/I 骨架保留（字段重定义）·区 J/K（机台几何/运行时序）裁·**新 区 M/N（MDR 软控/配置镜像）**（§5） | ㉒-d 拟案 |
| 写令牌/维护会话 | 双通道令牌（USB/RS485） | 复用·**单通道化**（仅 AHP 会话申请·RS485 腿裁） | SYS-58 承 |
| 传输窗（旧 §02h/i/j/k） | OBJ=USER_IMAGE/FW_MCU/FW_FPGA | 三段制复用·**OBJ 重定义**：1=阵文件全文（S-ARR 备份/下载）·2/3=固件→**PART_UPG 暂存**（STOR §5 容器） | 拍板㉑·STOR §5/§6 |
| 升级命令族/流程 | 整镜像直写＋FW 族 | FW 族复用·目标改暂存＋搬运分离（S-UPG·W4 MDR-70）；**USER_IMAGE 整镜像概念裁**（点列面） | 无点列兼容义务 |
| CDC 文本词表 | —（旧线无 CDC） | **新写**：Layer 0 GH 人格（SYS MDR-21 静态面）＋Layer 1 自有只读查询（拍板⑱） | 拍板⑨⑩⑱ |
| Modbus | RS485 RTU 从站（FC03/04/06/10） | **CDC 共口自有 Modbus 页**：FC03＋FC16（单从站·写域白名单）（§4） | 拍板⑨ |
| 错误码族 | AHP 0x0000..0x0010＋Modbus 异常码 | AHP 码全承（E_HARDCAP/E_IDENT 随对象域收窄注）；Modbus 异常码标准 | 旧 §05 |
| 身份字段编码 | §02c1（HW_REV 双串/MCU_ID/SERIAL_ASCII） | 承袭（EXT_SRAM/晶体 UUID 裁·V20 板 HW_REV_SENSE 诊断 2 路保留） | §02c1 |

## 1. USB 枚举与身份（O9·MDR-25/46）

- **composite 单设备**：IAD CDC-ACM（接口 0 控制＋接口 1 数据·usbser 系统类驱动→虚拟 COM 口）＋**AHP vendor Bulk**（接口 2·EP OUT/IN 各一·FS 64 B MPS·GD32 USBD FS 片内 PHY 承旧 §07）。
- **身份**：`idVendor=0x1209`（自有·承旧线 H-04 闭票值）；**`idProduct=0xA0E0`（mdr-v20 复合构建——拍板①候选值终值化·拍板㉒-b 定谳）**；AHP 专用构建（无 CDC 脸）＝`0xA0DF` 承旧；**绝不冒用 G&H `VID_1F46/PID_1100`**（MDR-25）。字符串：iProduct「AODF-MDR」·iSerial＝`SERIAL_ASCII`（空则 `MCU_ID` 12 字节 hex 派生）。
- **主机绑定**：CDC 脸＝usbser 通用类驱动**免 INF**（MDR-46·flytest 寻口＝`PortName` 配置项一次性适配）；AHP 脸＝**WCID（MS OS 兼容 ID 描述符）优先自动绑 WinUSB＋INF 白名单（加复合 PID＋接口号）老系统兜底**（拍板㉒-c 定谳）。机台侧注册表白名单追加我方 PID＝一次性动作（MDR-25）。
- **会话失效告警**（MDR-25·复刻 GH AppNote P16 断连语义）：VBUS 掉→软控会话句柄失效＋告警位（§5 区 C `STATUS0` bit10 源）；`MDR_CTRL_MODE` 不因掉线自动回 HW（拍板②：Software→Hardware 须重新上电）。
- 枚举验收＝插入后 COM 口与 AHP 设备同时呈现（MDR-25）；分路健壮性＝W5 混流注入（FMEA §3.4）。

## 2. CDC 通道与线格式（MDR-21 静态面）

| 项 | 约定 | 出处 |
| --- | --- | --- |
| 串口参数 | 9600-8-N-1（逻辑口径·CDC 传输与波特率解耦·非契约依赖） | 2026-12-06 用户裁定 |
| 行结尾 | `\r`／`\n`／`\r\n` **三态容忍** | C92 探测矩阵 |
| 空格容忍 | 命令词与首参数间容忍 `0..N` 个空格（Aod.dll 无空格拼接 `'freq{0},{1}'`） | SYS v0.18 IL 实证 |
| 回包数字纪律 | 数字以 `,`／`:`／`\n` 隔开·不含多余数字（Aod.dll `Split(',',':','\n')` 逐段 `TryParse`） | SYS v0.18 IL 实证 |
| 数字个数 | `read <n>` 每槽恰 **2 数**（槽号＋值）·`freq?` 恰 **4 数**·`amp?` 恰 **2 数** | SYS v0.18 IL 实证 |
| 大小写 | 小写词表（GH 惯例）；容忍细则＝**O5 占位**（MDR-45·二访正控回填·不进承诺行为面） | MDR-45 |
| 响应超时（工具侧） | 250 ms（C93 抓包·Aod.dll 实测等待 1000 ms）口径存档 | MDR-21 备注 |
| **首字节分路**（MDR-20①） | 首字节 `0x01`（从站址）→Modbus 帧解析；ASCII 可打印（≥0x20）→文本行；其它二进制→**丢弃＋分路错计数**（§5 区 C 观测）；Modbus 帧以**静默 ≥1 ms** 判帧尾（承旧取整口径·CDC 无线路字符时序）·主站响应超时 1000 ms 承旧 | MDR-20①·旧 §01 |

分路歧义消解：从站址固定 1（§4）→ Modbus 帧首字节恒 `0x01`；文本命令首字符恒 ASCII ≥0x20——**两域零重叠**。半帧/杂帧→按上述丢弃路径·W5 混流注入验收（FMEA §3.4）。

## 3. 分层命令表（MDR-23/24·ARCH §12 消费·拍板⑱）

**层×通道×形态矩阵**：

| 层 | 词表/操作集 | CDC 文本 | CDC Modbus 页 | AHP | 形态 |
| --- | --- | --- | --- | --- | --- |
| **L0 GH 人格** | `soft on/off`·`soft?`·`freq`·`freq?`·`amp`·`amp?`·`latch`·`read`（§3a） | ✓ | 运行控制等效走区 M（§4 写域） | ✓（区 M/`SET_CTRL`） | H1 全部＋H2/H3 兼容测试面 |
| **L1 自有只读查询** | `ver?`·`sn?`·`stat?`·`mute?`·`array?`·`fault?`（§3b·**六词·拍板㉓ 迁入 `fault?`**）＋`read n`（§3c·**模拟量遥测 10~15/20~24·拍板㉓ 收口＋v0.4 勘正**） | ✓ | ✓（FC03 同图读） | ✓ | 同上 |
| **L2 工程/标定/升级** | 维护/令牌·传输窗（阵/固件）·调试窗·MDR 配置写（§5 区 E/F/I/M/N·§6） | **✗＝「未知命令」** | **✗＝写域外（异常 0x02）** | ✓（**专载·拍板㉒-a 定谳**） | 仅 H2 CLI／H3 调试上位机／H5 headless |

红线（MDR-24·FMEA §3.4）：**CDC 文本面 ⊆ L0∪1 封闭**——词表集合比对验收（无工程/标定/升级写类词）；L2 承载＝**AHP Bulk 专载**（拍板㉒-a 定谳）：H1 机台脸纯净面零例外、权限面单通道；H2 CLI/H5 headless 的 L0∪1 兼容测试＝同一 CLI 经 CDC 口执行。

### 3a. Layer 0 逐词表（GH 人格·SYS MDR-21 静态面）

| 词 | 语义 | 响应（静态面·细部字面＝O5 占位） |
| --- | --- | --- |
| `soft on` | 请求软控（`MDR_CTRL_MODE` 0→1·MCU 译写 MBX） | 「Enabled Software Control」 |
| `soft off` | 退出软控申请（1→0 仅断电生效——回显后**实际保持 SW 直至断电**·GH 语义复刻·响应文案不改） | 「DisEnabled Software Control」（GH 原文拼写·忠实复刻） |
| `soft?` | 软控态查询 | 态字符串 |
| `freq <ch>,<MHz>` | 软控频率（ch=1/2；写 Shadow·`latch` 后生效；量化吸附回显例「freq 1,140→Wrote Frequency 139.999 MHz」） | 吸附后频率回显 |
| `freq?` | 频率双回显＝X/Y 各 Shadow＋Output **4 数** | 4 数（`,` 隔开） |
| `amp <ch>,<%>` | 软控幅度（max 99.99·ACW14 码域换算） | 回显 |
| `amp?` | 幅度＝X/Y 输出值 **2 数** | 2 数 |
| `latch <ch>` | 软锁存拍（ch=1/2/3=双通道·等效 `SOFT_LATCH_CMD`·计为 MDR-52 成功编程） | 回显 |

`soft on/off`＝译写 `MDR_CTRL_MODE`（MCU 验门：HW→SW 放行·三态硬互斥 MDR-03）；`freq/amp/latch`＝译写 MBX `SOFT_FTW/ACW/SOFT_LATCH_CMD`（走同一直通管线·ARCH §3 流 2）。**`pha`/`pha?`＝裁撤不实现**（拍板⑩）——实调→「未知命令」。**词表封闭**：CDC 文本面除本表 8 词＋§3b 6 词＋`read` 外一律「未知命令」。

### 3b. Layer 1 自有只读查询（拍板⑱·字段集钉死；拍板㉓ 增 `fault?` 迁入词〔v0.4 勘正：`det?` 撤回·检波留 read〕·响应字面**维持转正〔拍板㉕·2026-12-10 用户裁定·G2 冻结随批〕**——O5 兜底门保留：二访实测发现机台解析冲突仍可改）

| 词 | 字段集（值源） | 响应示例（NA 拟案） |
| --- | --- | --- |
| `ver?` | MCU 固件 MAJOR.MINOR＋FPGA MAJOR.MINOR＋`MAP_VER`（§5 区 A 同源·SW-02） | `FW:1.0 FPGA:1.0 MAP:0x0201` |
| `sn?` | `SERIAL_ASCII`（空→`MCU_ID` 24 hex） | `SN:MD26A0001` |
| `stat?` | `MDR_STAT` 镜像（0x0110）＋`FAULT_CODE`（SYS-25 链最高位码） | `STAT:0x0000 FAULT:0 CODE:0` |
| `mute?` | `MUTE_SRC` 位图（0x011B·§5） | `MUTE:0x0000` |
| `array?` | `ARR_VER`＋`ARR_CRC`（＝MBX 同值·STOR §2 单一真源）＋待生效位（**MCU 侧比较法**：DFlash 文件头 vs MBX 生效值·拍板⑲）＋标定位（calibrated） | `ARR:ver=3 crc=0x12AB pending=0 cal=1` |
| `fault?` | `FAULT_LATCH` 位图明细（**拍板㉓ 自 `read 28` 迁入**·与 `stat?` 摘要互补——原 25~27 已由 `stat?`/`mute?` 既有字段承载） | `LATCH:0x0000` |

### 3c. `read <n>` 寄存器图（**模拟量遥测专载·有效域 10~15/20~24·拍板㉓ 收口〔v0.4 勘正：检波四路恢复〕**）

| n | 语义 | 值源（§5 区 C） |
| --- | --- | --- |
| 10~13 | GH PA 温度槽→**安全占位 `0`（`0.00 ℃`）**（板外 A3 功放无板载 PA 温度·机台仅判上限已核验） | 常量 |
| 14 | 板温 ×0.01 ℃ | `TEMP_BRD_x10C`（0x0104·×10 换算） |
| 15 | **钟温 ×0.01 ℃**（拍板㉓·板载数字温度两路勘正：板温＋钟温） | `TEMP_CLK_x10C`（0x0105·×10 换算） |
| 20 | `V24_SENSE` ×0.001 V | `V24_mV`（0x010E） |
| 21~24 | 检波 `FWD_X`/`REV_X`/`FWD_Y`/`REV_Y` ×0.001 V（未使能＝无效字·**v0.4 勘正恢复——拍板⑩ 槽位维持**） | 0x0106/0x0107/0x0118/0x0119（`RF_FB_EN` 联动） |
| 25~29 | **RSV（读 0）**——拍板㉓ 收口：原 25~28 状态四槽迁 L1 词（§3b）/Modbus FC03 区 C；flytest 消费面（`read 10~14`）零触碰 | — |
| 域外 | 未知寄存器响应 | — |

**双轨收口（拍板㉓·2026-12-10 用户裁定·v0.4 勘正「只迁 25~28」·拍板⑱(e)「取舍随 W2 定」就此销账）**：`read` ＝**模拟量遥测专载**（温度族 10~15＋V24＝20＋检波四路 21~24）；状态类（25~28）＝L1 命令字（§3b 六词）＋**Modbus FC03 数值面**（区 C 同址保有＝机台/PLC 数值集成路径）。`MUTE_SRC` 位图（NA 拟案）：bit0=超时消隐生效（`MDR_STAT` bit1）·bit1=软 Mute（`CTRL_CMD=3` 后未解）·bit2=硬 trip 锁存（`FAULT_LATCH` 停机类≠0）·bit3=Null/未标定限功率（SYS-10·`MDR_STAT` bit9）·bit4=射频允许 E=0（B 层未允许）·bit5=三保护启用跳闸（PROT_EN）；综合态＝`STATUS0` bit6。

### 3d. 碰撞对表（拍板⑱「定稿必查」义务·本表收口）

| 新词 | 源①Aod.dll 消费子集（IL 反查） | 源②GH 在库四文档已知 CLI 词 | 源③flytest 43 指令码枚举 | 结论 |
| --- | --- | --- | --- | --- |
| `ver?`/`sn?`/`stat?`/`mute?`/`array?` | 零命中（消费集＝soft/freq/amp/pha/read 族） | 零命中（已知词＝soft/freq/amp/pha/read/latch 族） | 零相关（机台内部码非驱动器词） | **零撞名** |
| `fault?`（拍板㉓ 增·v0.4 勘正后唯一新词） | 零命中（消费集＝soft/freq/amp/pha/read 族） | 零命中（已知词＝soft/freq/amp/pha/read/latch 族——`latch` 为 L0 已用词·`fault` 无命中） | 零相关 | **零撞名** |

兜底门：GH AppNote 全集正字面以二访正控捕获（O5）复核；若出现撞名→变更票更名（A4.16）。W5 用例＝新词响应/未知词响应/GH 子集回归（FMEA §3.4）。

## 4. 自有 Modbus 页（CDC 共口·拍板⑨）

| 项 | 约定 | 出处 |
| --- | --- | --- |
| 承载 | CDC-ACM 接口内·首字节分路（§2）——**非独立物理口** | MDR-20① |
| 从站地址 | **固定 1**（单从站·点对口无总线寻址·`P_HOST_ADDR` 寄存器裁） | 拍板⑨（双从站 01/02 语义注销） |
| 功能码 | **FC03 读保持寄存器＋FC16 写多寄存器**；FC04 同址镜像可选（W4 按需·承旧惯例）；其余→异常 0x01 | 拍板⑨（FC03/FC16 基面） |
| 校验 | CRC16 Modbus·**低字节在前**（Modbus 惯例） | 旧 §02 |
| 字序 | 寄存器 u16 大端（RTU 标准）；跨寄存器 u32＝低地址为高 16 位（承旧 §02b·旧例外项〔四项时间/邮箱〕随 MOT 面裁） | 旧 §02b |
| **写域白名单** | 仅**区 D**（`CTRL_CMD`/`CTRL_ARG0`/`RF_FB_EN`/`LOG_LEVEL`）＋**区 M**（MDR 软控镜像）——其余区写→异常 0x02；**维护/传输/调试/配置（区 E/F/I/N）＝AHP 专属** | MDR-24 红线工程面收口 |
| 未列地址 | 读返回 0；写→异常 0x02 | 承旧 |
| 异常码 | 0x01 非法功能·0x02 非法地址·0x03 非法值·0x04 内部失败·0x06 从站忙（映射 AHP 码族承旧 §05） | 旧 §05 |

## 5. 主机侧寄存器图 v0.1（`MAP_VER=0x0201`·换链）

**通则（承旧 §02b/§02c1）**：地址＝PDU 保持寄存器 0 基·16-bit；本图与 **MBX 邮箱图为两张图**（本图 MCU 维护·镜像/译写 MBX；**PC 不得直打邮箱地址**——承旧 §02f1 纪律）；`MAP_VER` 编码＝u16 `(MAJOR<<8)|MINOR`·MDR 换链 **MAJOR=2**·首版 **0x0201**——与旧线 0x01xx 链隔离（旧线工具连 MDR 板读图即拒·防误操作）〔**拍板㉒-d 定谳**〕；`fw_ver`＝u32 `(MAJOR<<16)|MINOR`（与区 A 版本拆字同源·UPG 头 §5 STOR 同编码）。

### 区 A · ID/版本（0x0000..0x001F·32 字）

| 地址 | 名称 | 权限 | 说明 |
| --- | --- | --- | --- |
| 0x0000 | MAP_VER | R | **0x0201**（本图首版·换链） |
| 0x0001 | DEVICE_MAGIC | R | 0xADF1（承） |
| 0x0002 | PROTO_VER | R | 0x0001（AHP 协议主版本·承） |
| 0x0003/0x0004 | MCU_FW_MAJOR/MINOR | R | 承（十进制 MAJOR.MINOR） |
| 0x0005/0x0006 | FPGA_FW_MAJOR/MINOR | R | 承 |
| 0x0007 | HW_REV | R | 承 §02c1.3（`HW_REV_SENSE_HI/LO` 双串译码·V20 诊断 2 路保留·失败 0xFFFF） |
| 0x0008..0x000F | SERIAL_ASCII | R | 承 §02c1.5（16 字符·低字节在前） |
| 0x0010..0x0018 | （裁→RSV） | R | 原 CRYSTAL_UUID/MODEL——硬绑定面裁（绑定真源＝MCU_ID） |
| 0x0019 | FEATURE_FLAGS | R | 重定义：bit0=USBD·bit1=DF_REQ·bit2=CDC 脸在位·bit3=AHP 会话曾建立 |
| 0x001A/0x001B | FPGA_GOLDEN_MAJOR/MINOR | R | 承（Golden 轻量邮箱 `LM_VER` 拆包镜像·未读过=0） |
| 0x001C..0x001F | RSV | R | 原 EXT_SRAM_SIZE_KiB 等——点列工作集面裁 |

### 区 B · 绑定/阵摘要（0x0020..0x002F·16 字）

| 地址 | 名称 | 权限 | 说明 |
| --- | --- | --- | --- |
| 0x0020..0x0027 | MCU_ID | R | 承 §02c1.4（硬件序列号真源·升级绑定 PC-21/MDR-70②） |
| 0x0028 | BIND_FLAGS | R | 重定义：bit0=MCU_ID 有效·bit1=阵已标定（calibrated）·bit2=Null 限功率中·bit3=阵待生效（MCU 侧比较）·bit4=CFG 校验败回默认中（D-4 观测面） |
| 0x0029 | ARR_CRC | R | 重定义（原 LUT_CRC_HI）：生效阵 CRC16 折叠＝MBX `ARR_CRC`（0x011C）同值单一真源（STOR §2） |
| 0x002A | RSV | R | （原 LUT_CRC_LO——u16 单字化） |
| 0x002B | ARR_VER | R | 重定义（原 LUT_KIND）：生效阵版本（MBX 0x011D 同值·u16 单调） |
| 0x002C..0x002F | （裁→RSV） | R | 原 PAT_CRC——图元库面裁 |

### 区 C · 状态/故障（0x0100..0x011F·32 字）

| 地址 | 名称 | 权限 | 说明 |
| --- | --- | --- | --- |
| 0x0100 | STATUS0 | R | 重定义（对齐 MBX STATUS0＋主机会话位）：bit2=Flash 维护·bit5=综合忙·bit6=消隐（A 层执行态）·bit7=射频允许（E=镜像 B·五层禁混名）·bit8=DFlash 交权·bit9=维护会话·bit10=USB 会话 up·bit11=写令牌持有（AHP·单通道）·bit12=调试态·bit13=限功率（SYS-10 面）·bit14=阵标定有效·**bit15=机台标定过期粘滞（cal_stale·拍板㉔-二1 软闭环：PWR_MAX 下调/阵文件重灌时 MCU 置位〔值源＝PART_CFG-MDR flags bit0·STOR §4〕·AHP `CAL_ACK` 工程命令清除·`stat?`/`array?` 暴露＝MDR-55⑥ 维护义务观测面）**·bit0/1/3/4 读 0（MOT 位裁·调试态迁 bit12） |
| 0x0101 | FPGA_STATE | R | 镜像 MBX 枚举（0=IDLE·3=MAINT·4=DFLASH_BORROW·5=INIT·6=FAULT·7=DEBUG·8=GOLDEN_MAINT·9=CFG；旧码 1/2/10/11 裁·读到未定义码按 FAULT） |
| 0x0102 | FAULT_LATCH | R | 合并图承旧 §02e1 MDR 化：邮箱硬位掩码 `0x21FF`（bit14 折 bit4）＋MCU 软位 bit9..12（板温过温/母线欠压/心跳丢失/母线过压）＋bit14=未停机驻波告警（黄）＋**bit15=未停机温度告警（橙·板温或钟温任一越限·不进 FAULT_CODE 不关射频·源经 0x0104/0x0105 分辨〔拍板㉔-二4·E-4 收口——bit13 已被 `lat_lmk_unlock` 占用（掩码 0x21FF 含 bit13）·钟温并入 bit15 与用户裁定「纳入橙色告警位」文义一致〕·阈值 W3/W4 HW 定谳）**；**失步腿裁** |
| 0x0103 | FAULT_CODE | R | SYS-25 链 MDR 版：0=无·1..8 对应 bit0..7（码 9 失步裁）·10=板温过温·11=母线欠压·12=心跳丢失·13=母线过压·14=LMK 失锁·15=Y 熔断后异常（优先级承 SYS-25） |
| 0x0104 | TEMP_BRD_x10C | R | 板温 0.1 ℃（MCU-MON 镜像·`read 14` 值源） |
| 0x0105 | TEMP_CLK_x10C | R | **重定义（拍板㉓·板载数字温度两路勘正）**：钟温 0.1 ℃（第 2 路·近时钟·MCU-MON 镜像·`read 15` 值源；原 TEMP_AUX 裁位回收·告警面＝FAULT_LATCH bit15 温度告警〔拍板㉔-二4 已收口·阈值 W3/W4〕） |
| 0x0106/0x0107 | FWD_X_mV/REV_X_mV | R | **重定义（原 ×0.01 W 功率→检波电压 ×0.001 V）**：`RF_FB_EN` 对应位=0 时读 0xFFFF（未使能）——与 `read 21/22` 同语义同值 |
| 0x0108..0x010C | （裁→RSV） | R | 原 CUR_GROUP/WIN_*/位（播出/窗口面裁） |
| 0x010D | TOKEN_OWNER | R | 重定义：0=无·1=AHP（单通道·RS485 腿裁） |
| 0x010E | V24_mV | R | 承（24 V 输入母线·MDR-04·`read 20` 值源） |
| 0x010F | AHP_LAST_ERR | R | 承（迁此址·原 PLAY_CTX_STATUS 裁） |
| 0x0110 | MDR_STAT | R | **新**：MBX 0x0126 镜像（bit0~9 语义＝ICD-MBX §6·`stat?` 值源） |
| 0x0111 | ARR_VER_M | R | **新**：MBX 0x011D 镜像（`array?` 值源） |
| 0x0112 | ARR_CRC_M | R | **新**：MBX 0x011C 镜像 |
| 0x0113..0x0116 | CNT_FREQ_REJ/CNT_PWR_CLAMP/CNT_CHIRP_OOW/CNT_CPW_CODE0 | R | **新**：MBX 0x0127..0x012A 镜像（写 0 清经 AHP 区 N 透传·W4 复核） |
| 0x0117 | LOG_LEVEL | R/W | 承（迁此址）：0..3·写须令牌（AHP）·Modbus 写域白名单内（§4） |
| 0x0118/0x0119 | FWD_Y_mV/REV_Y_mV | R | 同 0x0106/07（Y 轴·`read 23/24` 值源） |
| 0x011A | INTERLOCK_SENSE | R | 承 §02e4：bit0/1=FUSE_SENSE X/Y·bit2=`RST_DONE`（未读到按未读到处理） |
| 0x011B | MUTE_SRC | R | **新**（§3c 位图定义·`mute?` 值源·MCU 汇编） |
| 0x011C..0x011F | （裁→RSV） | R | 原 IMAGE_CRC_*/LIVE_BMIDX（整镜像/图元面裁；UPG 暂存观测走维护读面 W4） |

### 区 D · 控制（0x0200..0x020F·16 字）

| 地址 | 名称 | 权限 | 说明 |
| --- | --- | --- | --- |
| 0x0200 | CTRL_CMD | R/W | 重定义（＝MBX CTRL_CMD 收缩）：1=清故障·3=Mute·4=解除 Mute（SW-24 确认字门在 MCU/HOST 面·MBX 不重复）·7=允许恢复；其余码拒（CTRL_STATUS=3）——旧码 2/5/6/8..12 裁 |
| 0x0201 | CTRL_ARG0 | R/W | 命令 7：1=断言/0=撤销（余码忽略·承） |
| 0x0202 | （裁→RSV） | R/W | 原 CTRL_ARG1（GTP 实例面裁） |
| 0x0203 | CTRL_STATUS | R | 承：0=空闲·1=执行中·2=成功·3=拒绝（细码 AHP_LAST_ERR） |
| 0x0204 | RF_FB_EN | R/W | 承 §02f2：bit0 前向·bit1 后向·默认 0x0003；成功写→回写 PART_CFG-MDR（STOR §4）＋联动 `PROT_EN` bit0 驻波武装（MBX v0.10） |
| 0x0205..0x020F | （裁→RSV） | R/W | 原 MOT_IF_TYPE/SYNC_SRC/TRIG_SRC/P_HOST_ADDR——MOT 面裁·从站固定 1（§4） |

### 区 M · MDR 软控镜像（0x0280..0x028F·新写）

**MCU 译写 MBX MDR 页同名寄存器**（`MDR_CTRL_MODE`/`SOFT_FTW`/`SOFT_ACW`/`SOFT_LATCH_CMD`）；L0 `freq/amp/latch` 文本词、Modbus FC16、AHP `SET_MDR_SOFT`（§6）三入口汇此同一译写层。

| 地址 | 名称 | 权限 | 说明 |
| --- | --- | --- | --- |
| 0x0280 | MDR_MODE_M | R/W | 写＝请求 `MDR_CTRL_MODE` 迁移（**两态·拍板㉔ 撤 ENG**：0→1 经 `soft on`/本写；**1→0 仅断电**·写 0 拒绝并回错；工程/维护许可＝维护会话承载·见 §7） |
| 0x0281..0x0284 | SOFT_FTW_X/Y | W | FTW20（u32×2 字·MBX 同名·经 SOFT_LATCH 生效·**两态均可**〔拍板㉔-一2·HW 态双控共存·后写覆盖〕） |
| 0x0285/0x0286 | SOFT_ACW_X/Y | W | ACW14 |
| 0x0287 | SOFT_LATCH_M | R/W | 写 1＝软锁存拍（自复位·计为 MDR-52 成功编程） |
| 0x0288..0x028F | RSV | R | 写拒 |

### 区 N · MDR 配置镜像（0x0290..0x029F·新写·**AHP 专属写**）

MCU 译写 MBX 配置寄存器＋成功回写 PART_CFG-MDR（STOR §4 映射集·S-CFG 流程）；域校验＝MBX 侧（域外拒绝·保持前值＋回错）。

| 地址 | 名称 | 权限 | 说明 |
| --- | --- | --- | --- |
| 0x0290..0x0293 | MDR_BASE_FTW_X/Y | R/W | CTW32 基址（u32×2·名义入吸附回读·MDR-13/16） |
| 0x0294 | MDR_FM_GAIN_M | R/W | 0..15（换档零重标定） |
| 0x0295..0x0298 | MDR_FREQ_MIN/MAX | R/W | FTW20 码（设计包络域校验·MDR-51） |
| 0x0299/0x029A | MDR_PWR_MAX_X/Y | R/W | ACW14 码（MDR-55·默认满码） |
| 0x029B | MDR_BLANK_TMO_M | R/W | 30..3600 s（域外拒绝·持久＝PART_CFG·拍板㉑） |
| 0x029C | PROT_EN_M | R/W | 三保护投退（默认全关 O12·独立于使能链；bit 语义＝MBX 0x0118——**bit2＝电压类〔欠压＋过压〕〔拍板㉔-一1〕**） |
| 0x029D..0x029F | RSV | R | 写拒（计数清零透传挂 W4·E-2） |

### 区 E · 维护/令牌（0x0300..0x030A·承）

`MAINT_CMD/STATE`（1 进/2 出）·`TOKEN_REQ`（重定义：1=AHP 会话申请·2 释放）/`TOKEN_STATE`·`DF_REQ_CMD`（调试用）·`MAINT_ERR`·`FORCE_BOOT_CMD/STATE`·`PATH_SEL_CMD/STATE`·`HOST_RELOAD_CMD`（0x030A 写 1＝有序软复位＋FPGA 再装载·脉冲·复位后会话必断）——**逐字承旧 §02g**；维护会话与借道 A1..A6 编排＝ICD-MBX §4 主真源。

### 区 F/G/H · 传输窗三段（0x0400/0x0500/0x0580·承＋对象重定义）

- 区 F 控制承旧（`XFER_PHASE/OBJ_TYPE/TOTAL/OFFSET/CHUNK_LEN/SLOT 必 0/EXPECT_CRC/XFER_CMD/BYTES_DONE`）；**`OBJ_TYPE` 重定义**：**1=`ARR_FILE`**（阵文件全文 8224 B＝头 32 B＋体 8192 B·STOR §2）·**2=`FW_MCU_APP`**（→PART_UPG 暂存·STOR §5 image_type=2）·**3=`FW_FPGA_APP`**（→暂存·image_type=1）·其余拒；`XFER_CMD` 写向 1/2/3/4 与**读向 5/6/7**（`READ_BEGIN/READ_FILL/READ_COMMIT`）承旧 §02m2。
- **0x040D..0x040F 按 OBJ 双义（新写）**：OBJ=1（阵）：0x040D=`ARR_VER_NEW`（u16·须 ≥ 板载+1 单调）·0x040E=`ARR_FLAGS_NEW`（bit0=calibrated）·0x040F=RSV；OBJ=2/3（固件）：0x040D=`UPG_MAP_VER`·0x040E/0F=`UPG_FW_VER`（u32）——**两组字段即 STOR §5 容器头 map_ver/fw_ver/product_id 之源**（product_id＝MCU 自 MBX 0x0006 镜像填装）。
- EXPECT_CRC 语义：OBJ=1＝`body_crc16`（STOR §2·u32 低 16 位·`hdr_crc16` 由 MCU 组头自算）；OBJ=2/3＝`image_crc32`。
- 区 G 数据窗 0x0500..0x057F（256 B·小端装填）承旧；区 H 提交 0x0580..0x0587（`COMMIT_RESULT/ERR/RESULT_CRC/PROGRESS_PCT`）＋`FW_RESULT/FW_FPGA_STATE`（0x0584/85）承旧。
- **COMMIT 语义（按 OBJ）**：OBJ=1＝S-ARR 步 5/6（擦 PART_ARR 3 扇区→体→**头最后写**→读回验双 CRC16——不对账不算成功·拍板㉑）；OBJ=2/3＝暂存容器定稿（体→头最后写·`image_crc32` 读回校验＋容器头完整性）——**搬运/生效＝S-UPG（W4 MDR-70）非本窗职责**。
- **读向＝强制备份通道**：OBJ=1 读向＝S-ARR 步 2 板载阵全文备份（`IMAGE_READ_*` AHP 0x0103..05 承旧·禁止假读承旧 §02m）。

### 区 I · 调试窗（0x0600..0x062F·承）

`HDBG_EN/STATE/TARGET/ADDR_HI/ADDR_LO/LEN/CMD/STATUS/ERR/CAPS/DATA[0..31]` 承旧 §02n（透传 MBX `DBG_*`）；**变更**：`HDBG_TARGET` 1=SRAM 裁（`fpga_srw` 裁）·2=BRAM（组织与索引律＝ICD-STOR §2·区号细表随 W4 FPGA-DD）·3=AD9910·4=DSA；0x0630..0x0637 四项时间**裁→RSV**（MOT 播出时序面）；`DBG_ONESHOT_TIMING` AHP 命令随裁。

## 6. AHP 命令族处置表（旧 §04 → MDR）

| 处置 | 命令 | 说明 |
| --- | --- | --- |
| **承（24）** | `PING`·`GET_IDENTITY`·`GET_BIND_INFO`·`GET_STATUS`（含 `E_STALE` 语义）·`SET_LOG_LEVEL`·`SET_CTRL`（CTRL_CMD 族·经区 D）·`SET_RF_FB_EN`·`HOST_RELOAD`·`ENTER/EXIT_MAINT`·`IMAGE_BEGIN/DATA/COMMIT`·`IMAGE_READ_BEGIN/DATA/COMMIT`·`IMAGE_ABORT`·`FW_BEGIN/DATA/COMMIT/ABORT`·`FW_FORCE_BOOT`·`FW_QUERY`·`LOG_READ`·`DBG_ENABLE/READ/WRITE/DISABLE/POLL/ABORT/IO_UPDATE` | 语义零触碰（MDR-20③）；`IMAGE_*` 对象＝OBJ_TYPE 重定义（§5 区 F）；`E_HARDCAP/E_IDENT` 随对象域收窄注（点列库面裁·保留码位） |
| **裁（8）** | `SET_MOT_IF_TYPE`·`SET_SYNC_SRC`·`SET_TRIG_SRC`·`GET/SET_MACHINE_GEOM`·`GET/SET_RUN_TIMING`·`DBG_ONESHOT_TIMING`（＋旧 `PAT_*` 废止注承） | MOT/播出面（无点列兼容义务） |
| **新（3·拍板㉖ 定谳——2026-12-10 逐词重议裁定三词全数维持：SOFT＝整块 16 B 原子写〔H3/H5 AHP-only 拓扑唯一软控通路〕/CFG＝S-CFG 唯一通道〔Modbus 白名单不含区 N〕/CAL_ACK＝软闭环工程清除腿〔会话＋令牌 AHP-only〕）** | `0x0030 SET_MDR_SOFT`（Payload＝区 M 整块 0x0280..0x0287·16 B）·`0x0031 SET_MDR_CFG`（Payload＝区 N 块 0x0290..0x029C·**须维护会话〔SW-24 进入〕＋令牌〔拍板㉔·原「ENG 态」条件改会话承载〕**）·`0x0032 CAL_ACK`（**机台标定过期粘滞清除〔拍板㉔-二1 软闭环〕**·须维护会话＋令牌·清 PART_CFG flags bit0＋STATUS0 bit15——MDR-55⑥「下调上限/重灌阵后重做机台域 AOD 校正」的机内确认点） | L2 运行控制/配置写/标定确认 over AHP 承载面（㉒-a 配套·**三词定谳转正〔拍板㉖〕——G2 冻结例外面销账**） |

**错误码族**：AHP `0x0000..0x0010` 全承（旧 §05＋§02m3 细因映射）；Modbus 异常码见 §4。

## 7. 会话·令牌·互斥（MDR-25＋承旧 H-06/SW-41）

- **软控会话仲裁**（MDR-25）：单一活动会话持有控制权·**后到接管·前会话失效并告警**；会话粒度＝CDC 文本会话/Modbus 会话/AHP 会话三者间互斥（软控态）。
- **写令牌**（承旧·单通道化）：维护/传输/配置写须持令牌；**仅 AHP 会话申请**（区 E `TOKEN_REQ`）；持令牌掉线（VBUS 丢失）→释放令牌；收片中走 Abort。
- **维护会话＝工程/维护许可承载面（拍板㉔·撤 ENG）**：`ENTER_MAINT` 前置 **SW-24 确认字**（H2/H3 交互确认·H5 脚本化确认字——原 ENG 态进出条件迁此）；配置写（`SET_MDR_CFG`）/标定/灌装（S-ARR）/升级（S-UPG）四类操作的门＝本会话＋令牌；会话内可查询（MBX `STATUS0` bit9/区 C 0x0100 bit9）；GAP 5 s 超时/掉线→**自动上锁**（较粘性模式值更安全·重开须再过确认字）；织物侧仲裁＝FPGA MAINT(3)/DFLASH_BORROW(4)（ICD-MBX §4/§4a·零改动）。
- **传输会话纪律**（承旧 §08.2a）：分片间隙 `5000 ms` 超时→Abort 终态（置低 DF_REQ·清会话·失败可区分）；读写会话互斥；`DF_REQ` 高期间邮箱不可达→监护须先 Abort 再软 Mute（承旧 §08.2b·ICD-MBX §4a 注）。

## 8. 权限×形态×层矩阵（MDR-24/26/71·SW-24·PC-05）

| 形态 | 通道 | 层域 | 高风险确认字 | 出厂区（PC-05） |
| --- | --- | --- | --- | --- |
| H1 flytest 机台 | CDC 文本（L0∪1） | **封闭·永不工程/标定/升级词** | — | — |
| 产线/PLC 集成 | CDC Modbus 页 | FC03 读＋FC16 限写域（区 D/M） | —（软控等效面） | — |
| H2 CLI | AHP（L0∪1∪2）＋CDC（L0∪1 兼容测试） | 全层 | 交互确认 | 有 |
| H3 调试上位机 | AHP | 全层 | 交互确认 | 继承 PC-05 |
| H5 headless | AHP | 全层 | **脚本化确认字**（配置态预置·SW-24 算法同族·拍板⑧） | 有 |

**确认字清单**（SW-24）：清 Mute·提功率钳位·进调试·升级·**维护会话进出（拍板㉔·原「工程模式进出〔ENG〕」条件迁此——工程/维护许可＝会话承载〔§7〕）**——缺字拒绝；调试特权掉电回默认（SYS-27/MDR-71）。升级入口仅 H2/H3/H5（MDR-70）；`array?`/阵操作/配置写＝工程面（H1 永无）。

## 9. 升级与维护面对表（S-UPG/S-ARR/S-CFG 消费）

- **S-ARR（阵生产下载·STOR §6a 九步主真源）**：步 2 强制备份＝OBJ 1 读向；步 4~6 下发/擦写/读回校验＝OBJ 1 写向＋COMMIT（§5 区 F）；步 8 重启对账＝工具读 MBX `ARR_VER/ARR_CRC`（经 `GET_STATUS` 区 C 镜像）；步 9＝`array?` 收尾。**本册钉传输面·流程纪律以 STOR §6a 为准（禁止自立变体）**。
- **S-UPG（升级·STOR §6c）**：暂存＝OBJ 2/3 写向→PART_UPG 容器（STOR §5·头字段源＝§5 区 F 0x040D..0F＋product_id 自板）；**搬运/提交＝W4 MDR-70**（FPGA 比特流＝Golden 维护态 `FORCE_BOOT`/`PATH_SEL` 编排承旧 §08.5 摘要·MCU 固件＝BL/IAP 承旧 §08.4）；防错刷域＝`product_id`＋`map_ver`（PC-21/MDR-70②·型号/SN/版本矩阵＝MCU_ID＋PRODUCT_ID＋map_ver 三元）。
- **S-CFG（配置·STOR §6b）**：区 N 写→MBX 校验→回写 PART_CFG-MDR（**合并防抖回写·拍板㉔-一3**：任一配置寄存器成功写→T_MERGE 定时器〔NA 拟案 200 ms·W4 可调〕静默到期单次读改擦写回＋读回校验——细目＝STOR §4 回写模式/§6b）；`RF_FB_EN` 同款（区 D）。
- 升级全程并口安全态（MDR-70①）＋升级后阵完好性自检（MDR-70③·`array?`/`GET_STATUS` 观测）。

## 10. H5 headless 特有面（MDR-26）

脚本化确认字（§8）；**机器可读输出**＝结构化结果码行（`OK <op>`/`ERR <code>`·NA 拟案·W4 PC 架构章定稿）；**API 稳定性＝命令面版本 × `MAP_VER` 兼容矩阵**（map_ver 编码 §5〔拍板㉒-d〕·矩阵表随 W4 PC 架构章维护）；场景集＝特征化扫频驱动（MDR-61·PC-18 向导 headless 腿）/产线自动化/回归-cosim 台。

## 11. 开口与占位

| # | 项 | 门控 | 收口 |
| --- | --- | --- | --- |
| ~~㉒-a~~ | **Layer 2 承载＝AHP 专载**（§3/§8）——已裁定维持 | —（**拍板㉒·2026-12-10 用户裁定**） | **已销账**（全卷标注转正） |
| ~~㉒-b~~ | **复合 PID 终值 0xA0E0**（§1）——已裁定维持 | —（O9 关板随 SYS G2 轮） | **已销账** |
| ~~㉒-c~~ | **WCID 优先＋INF 兜底**（§1）——已裁定维持 | — | **已销账** |
| ~~㉒-d~~ | **map_ver/fw_ver 编码＝(MAJOR<<8)\|MINOR·MDR 链 0x0201**（§5）——已裁定维持 | —（STOR §8 D-3 同轮销账） | **已销账** |
| O5 残余 | 响应字面细部/大小写容忍/Layer 1 字面终值（**字面已随拍板㉕ 维持转正〔G2 冻结〕·O5 兜底＝二访实测冲突仍可改**） | MDR-45 二访正控 | 回填＝本册升版＋SYS MDR-21 随注（已收口 v0.30） |
| O10 | PC-48 日志下载协议（`LOG_READ` 载荷细目） | 专题立票 | 随专题同轮 |
| E-1 | 区 M/N 字段与 MBX MDR 页逐址对齐复核（含计数清零透传挂点） | W4 MCU-DD | 随 W4 冻结轮 |
| E-2 | `MUTE_SRC` 位图 bit5（三保护 trip）与 `PROT_EN` 联动时序 | W4 MCU-MON | 同上 |
| E-3 | 分路错计数/杂帧观侧位挂点（区 C 预留） | W4 MCU-DD | 同上 |
| ~~E-4~~ | **钟温越限告警面——已收口**：并入 `FAULT_LATCH` **bit15 未停机温度告警**（橙·板温或钟温任一越限·源经 0x0104/0x0105 分辨·不进 `FAULT_CODE` 不关射频——§5 区 C 0x0102/0x0105；bit13 候选作废＝已被 `lat_lmk_unlock` 占用〔硬掩码 0x21FF〕；阈值定谳 W3/W4） | —（**拍板㉔-二4·2026-12-10**） | **已销账**（阈值随 W3/W4 冻结轮） |
| E-5 | **6 同型 SMA 运行期合理性诊断**（使能态 FWD 基线检查：软控幅度>0 且通道使能而 FWD 持续近零→**黄级告警不 trip**——拍板㉔-二3；**上电发射探测方案否决**＝与 MDR-53/SYS-26 上电即消隐冻结冲突〔§3a read 基线＝运行期面〕） | W4 MCU-MON | 随 W4 冻结轮 |

## 12. 维护约定

1. **主本制**：本册＝MDR 线主机接口唯一字节真源（CDC 词表/Modbus 页/AHP 面/主机寄存器图）；MBX 图真源＝ICD-MBX·存储格式真源＝ICD-STOR——本册镜像字段与他卷冲突时以真源卷为准并同轮修本册。
2. **同轮连动**：改 SYS/ARCH 主机面条款同轮落本册；冲突走变更票（契约 NA 在场制·G2 冻结后 A4.16）。
3. **占位纪律**：O5/E-x 门控回答到位前相关语义不进承诺行为面。
4. **TC 真源制**：W5 主机面用例依据＝本册＋SYS 对应行（含串口兼容用例三硬约束）。
5. 工程符号随文标注制沿用（`.cursor/rules/writing-clarity.mdc`）。

## 13. 修订

| 版本 | 说明 |
| --- | --- |
| 0.1 | 2026-12-10（NA·W2 交付物④·票 W2-ARCH-01·首版新写·旧 v1.43 降素材）：①§0 处置总表（AHP 帧/命令族/寄存器图区分制/令牌/传输窗承袭·RS485 与 MOT/点列面裁·CDC 词表与 Modbus 页新写）；②§1 USB 复合枚举（VID 0x1209/PID 0xA0E0〔㉒-b〕·WCID＋INF〔㉒-c〕·usbser·MDR-25/46）；③§2 CDC 线格式（三态结尾/空格容忍/数字纪律/首字节分路）；④§3 分层命令表（L0 八词＋L1 五词＋`read` n=10~29 终值含 n=25~29〔BOARD 0.32 方向落终值〕＋双轨并存＋碰撞对表三源零撞名）；⑤§4 Modbus 页（单从站·FC03/FC16·写域白名单）；⑥§5 主机寄存器图换链 0x0201〔㉒-d〕（区 A/B/C/D 重定义＋新 区 M/N＋区 E/F/G/H/I 承袭与对象重定义）；⑦§6 AHP 命令族处置（承 24/裁 8/新 2）；⑧§7 会话令牌（MDR-25 仲裁＋GAP 5 s 承旧）；⑨§8 权限×形态×层矩阵；⑩§9 S-ARR/S-UPG/S-CFG 消费对表；⑪§10 H5 headless；⑫§11 开口（㉒-a..d 待裁＋O5/O10/E-1..3）。四项 NA 拟案呈报未获回复按推荐案落册·待拍板㉒销账。 |
| 0.2 | 2026-12-10（NA·拍板㉒ 定谳销账轮·用户裁定「维持」·会话四项展开后逐项维持）：①卷首⚠待裁清单转 **✅拍板㉒ 定谳块**（四项全数转正：a Layer 2＝AHP 专载〔MDR-24 验收零例外〕/b PID 0xA0E0/c WCID＋INF/d 编码链 0x0201）；②§1/§3/§5/§10 待裁标注清扫（〔㉒-x 待裁〕→〔拍板㉒-x 定谳〕）；③§11 四行销账（O9 关板随 SYS G2 轮·STOR §8 D-3 同轮销账）；④**余留 NA 拟案维持标注**＝`SET_MDR_SOFT`/`SET_MDR_CFG` 两新命令（§6）＋`read` 双轨/L1 响应字面（§3b/§3c）——G2 用户评审确认面。正本零变化（v0.28 维持）。 |
| 0.3 | 2026-12-10（NA·拍板㉓ read 收口轮·用户评审两点指令）：①**板载数字温度两路勘正**——`read 15`＝钟温 ×0.01 ℃＋区 C **0x0105 重定义 `TEMP_CLK_x10C`**（原 TEMP_AUX 裁位回收·告警面挂 E-4 当前纯遥测）；②**`read` 收口＝模拟量遥测专载**（有效域 10~15/20·21~29→RSV 读 0·flytest 消费面 10~14 零触碰）；③**L1 词表五→七**：`det?`（检波四路·自 read 21~24 迁入）＋`fault?`（`FAULT_LATCH` 明细·自 read 28 迁入）·原 25~27 由 `stat?`/`mute?` 既有字段承载；④**拍板⑱(e)「read 双轨取舍随 W2 定」就此销账**——数值集成路径替代＝Modbus FC03 区 C 同址；⑤§3d 碰撞表增行（det?/fault? 三源零撞名）＋§3 矩阵/§3a 词表封闭注/区 C 四行值源注同步；A4.16 面＝拍板⑩ 所定 read 21~24 槽位用户自裁修订迁出＋MDR-24 封闭集合扩容（红线本体不变）。正本零变化（v0.28 维持·MDR-21 read 图注随 G2 轮既有登记）。 |
| 0.4 | 2026-12-10（NA·拍板㉓ 勘正轮·用户复核「只迁 25~28」）：①**检波四路 21~24 恢复 `read`**（拍板⑩ 槽位维持·v0.3 的「迁出」作废）；②**`det?` 撤回**（L1 六词＝原五＋`fault?`）；③read 有效域勘正＝10~15/20~24（25~29 RSV 不变）；④§3 矩阵/§3a 封闭注/§3b/§3c 表/§3d 单新词行/区 C 0x0106/07·0x0118/19 值源注恢复 read 引用同步；双轨收口注改「状态类（25~28）＝L1＋FC03」。正本零变化（v0.28 维持）。 |
| 0.5 | 2026-12-10（NA·拍板㉔ 八点评审批·用户裁定「同意，并继续」）：①**撤 ENG 两态化**——0x0280 `MDR_MODE_M` 两态（1→0 仅断电·写 0 拒绝并回错）·工程/维护许可迁**维护会话**（§7 新增承载面：SW-24 确认字挂 `ENTER_MAINT`·写令牌·GAP 5 s 自动上锁；织物仲裁＝MBX MAINT(3)/DFLASH_BORROW(4) 零改动——三面正交）；②§5 0x0102 `FAULT_LATCH` **bit15 重定义＝未停机温度告警**（橙·板温或钟温任一〔二4·E-4 销账·bit13 已被 `lat_lmk_unlock` 占用作废〕）＋0x0105 告警面注；③§5 `STATUS0` **bit15＝cal_stale 机台标定过期粘滞**（值源＝PART_CFG-MDR flags bit0〔STOR §4〕·二1 软闭环·`stat?`/`array?` 暴露）；④§6 新（3·NA 拟案）增 **`0x0032 CAL_ACK`**（清 cal_stale·须维护会话＋令牌）＋`SET_MDR_CFG` 条件由 ENG 态改会话；⑤0x029C `PROT_EN_M` bit2＝电压类〔欠压＋过压〕（一1·MBX 0x0118 同步）；⑥0x0281..84 `SOFT_*` 两态均可（一2·HW 态双控共存·后写覆盖）；⑦§8 确认字清单 ENG 进出→维护会话进出；⑧§9 S-CFG 合并防抖回写注（一3·T_MERGE 200 ms NA 拟案·W4 可调）；⑨§11 E-4 销账＋**E-5 新登**（二3 SMA 运行期诊断·上电发射方案否决）；⑩正本关联同步 SYS v0.29（拍板㉔ 变更票）/ARCH v0.8/MBX v0.11/STOR v0.4/FMEA v0.17。 |
| 0.6 | 2026-12-10（NA·**G2 冻结轮**·拍板㉕ 用户裁定：①G2 批准冻结②L1 字面维持③三新词逐词重议④下一波＝FPGA-DD·HW 已在 layout）：①卷首 **✅G2 冻结块**（此后修改走变更票＋A4.16）；②§3b L1 响应字面六词**维持转正**（O5 兜底门保留——二访实测冲突仍可改）；③§6 三新词标注改**待逐词重议**（冻结例外面·维持/裁撤/改码待用户逐词裁定·裁定后走小轮变更票）；④§11 O5 行随注（字面转正·SYS MDR-21 随注已收口 v0.30）。W2-ARCH-01 就此关票（G2 达成）。 |
| 0.7 | 2026-12-10（NA·**拍板㉖ 三新词定谳轮**·G2 冻结后修订第 1 笔·通道＝冻结例外面〔拍板㉕ 预登记〕·用户逐词重议裁定：**三词全数维持**——SET_MDR_SOFT 整块 16 B 原子写〔H3/H5 AHP-only 拓扑唯一软控通路·H5 特征化台架刚性需求〕/SET_MDR_CFG＝S-CFG 唯一通道〔Modbus 写域白名单不含区 N·承袭 24 词无区 N 写路〕/CAL_ACK＝软闭环工程清除腿〔会话＋令牌 AHP-only〕）：①§6 新词行标注 NA 拟案→**拍板㉖ 定谳**（含三词各自维持理由随注）；②卷首 G2 冻结块**例外面销账**；③**内容零改写**（码位/Payload/门全数维持原案）。W4-FPGA-01 波内收口面之一就此销账。 |
