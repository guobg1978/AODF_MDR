# MCU-HOST · 03-主机协议

- **栈**：MCU
- **模块**：**MCU-HOST**
- **状态**：[DD v0.1](./2026-12-12_DD_MCU-HOST-主机协议_v0.1.md)（**已落树·2026-12-12·HOST 卷批·批次序第 7 位**）· **改型平移自旧仓文内 v1.31**（修订链 0.1→1.31·HOST-01..10 全关随承）＋GH 人格新写章 · [设计 FMEA v0.1](./2026-12-12_DD_MCU-HOST-设计FMEA_v0.1.md)（THOST-01..24＋RF1..03 承接改写＋25..28 新线·**16 留空号**＝双通道裁）· 断言清单 [AHOST-01..20](../../../30-测试/2026-12-12_TEST_MCU-HOST-断言清单_v0.1.md)（30-测试 树）
- **范围**：USB-B 单口**复合三脸**（CDC-ACM 文本＋CDC 共口 Modbus 页＋AHP vendor Bulk·PID `0xA0E0`）；首字节分路；**L0 GH 人格八词＋L1 自有只读六词＋`read`**（MDR-24 词表封闭红线·**L2 永不入 CDC**）；Modbus **FC03/FC16 自有页**（写域白名单＝区 D＋区 M）；AHP 命令族（承 24/裁 8/新 3＝`SET_MDR_SOFT`/`SET_MDR_CFG`/`CAL_ACK`）；传输窗 OBJ 重定义（1=阵文件·2/3=固件暂存）；会话令牌（单通道·仅 AHP 申请）＋维护会话承载面〔拍板㉔·SW-24 确认字＋GAP 5 s〕＋软控会话仲裁（MDR-25）；区 A/B/C 镜像汇编（`MAP_VER=0x0201`·`0x0102` 掩码 0x21FF·bit15 cal_stale）；环缓与 ISR 只搬运；日志阈值链（`LOG_LEVEL@0x0117`）
- **裁除登记**：RS485 物理口/双从站/`P_HOST_ADDR`/`MOT_IF_TYPE/SYNC_SRC/TRIG_SRC`/机台几何/运行时序区 K/`IMAGE_CRC_*`/`LIVE_BMIDX`/软停续打章/四项时间/`PAT_*`（MOT/点列/播出面·无点列兼容义务·DD 总账 #18）
- **上游**：[总体册 v0.5](../2026-12-11_DD_MCU-BL与FW软件架构与总体设计_v0.1.md) §5（G4 冻结版） · [ICD-HOST v0.7（G2 冻结·字节真源）](../../../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-HOST-主机协议复合栈_v0.1.md) · [ICD-STOR v0.7 §6（流程编排主真源）](../../../10-子系统设计需求/接口与数据约定/2026-12-10_SUB_ICD-STOR-存储与数据文件_v0.1.md) · [MCU-ARR](../02-补偿阵持久化与标定数据/2026-12-12_DD_MCU-ARR-补偿阵持久化与标定数据_v0.1.md) · [MCU-MBX](../04-FPGA邮箱与命令/2026-12-11_DD_MCU-MBX-邮箱与命令_v0.1.md) · [MCU-MON](../05-监护与指示/2026-12-12_DD_MCU-MON-监护与指示_v0.1.md) · [MCU-UPG](../06-升级与IAP/)（待平移·S-UPG 面） · [`../../README.md`](../../README.md)
- **开口项**：HOST-T1（分路错观测挂点·W4）/T2（三脸缓冲容量回填·开码）/T3（`LOG_READ` 载荷·O10 专题）；O5 承（CDC 字面二访回填）/E-1/E-2 承（W4 冻结轮）
- **文件约定**：主本 `YYYY-MM-DD_DD_MCU-HOST-*` Markdown；勿以 xlsx/docx 当唯一主本
