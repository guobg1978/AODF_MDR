# MCU-BRD · 00-启动与板级服务（占位骨架·待平移）

- **主名**：**MCU-BRD**（APP 镜像板级服务 / bring-up）
- **状态**：**待平移**（票 MCU-DD-01·批次序第 3 位·随用户指令落树）
- **旧册锚**：旧仓 `Cursor/specs/20-模块详细设计/MCU/00-启动与板级服务/2026-09-30_DD_MCU-BRD-板级与板级服务_v0.1.md`（**文内 v1.12**·@1deaba9 只读）＋同夹设计 FMEA v0.1
- **将承载**：APP 上电 bring-up／看门狗〔**FWDGT 同参制**·APP `main` 首行立即喂狗·杜绝 BL 交接期误复位〕／调试串口排水／**MDR 增量＝`MCU_STAT_1` 直驱〔就绪位 1 后拉高〕＋PART_CFG 回装＋`PA_PSU_RC` 开漏 OC〔U30.28/PB1·FT 纯开漏关内部上拉·板上拉 6V_SYS（R216 22K）·「OD, Low => 24V on」〕＋FUSE 状态汇采〔MBX `0x007F`·板级 `FUSE_24V_OK_X/Y` 无 MCU GPIO 连线·禁写其 GPIO 初始化〕＋LMK04832 配钟**／§15 身份装载（`HW_REV`/`MCU_ID`）
- **本 README 为占位骨架**——随该卷平移批替换为本仓版；DD＋设计 FMEA＋断言清单三件套届时同批落树
