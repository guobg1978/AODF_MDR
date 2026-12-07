# notes · 脚本、草稿与临时产物

自 **2026-09-30** 起分层存放。

| 子目录 | 放什么 |
| --- | --- |
| `scripts/live/` | **反复使用**的同步/导出/生成脚本（如 SYS↔xlsx、FMEA、FW_BL） |
| `scripts/archive/` | 一次性补丁/生成脚本（`_patch_*`、历史 `_gen_*`），保留可追溯 |
| `scripts/misc/` | 其它脚本 |
| `drafts/` | Markdown 讨论草稿 |
| `scratch/` | 文本转储、临时 PDF 等 |
| `archive/superseded-dd/` | **已废止多头 DD**（合订本/旧开篇）；勿当活真源；见夹内 README |
| `_tools/` | 本机工具（tcc、ninja 等），勿当文档 |

## 常用 live 脚本

| 脚本 | 用途 |
| --- | --- |
| `scripts/live/_sync_sys_md_to_xlsx.py` | SYS Markdown → xlsx 筛选副本 |
| `scripts/live/_export_sys_xlsx_to_md.py` | xlsx → 回灌 SYS Markdown |
| `scripts/live/_gen_fmea.py` | 重生需求分解与 FMEA xlsx |
| `scripts/live/_sync_fw_bl.py` | 自 Datasheet 同步 `firmware/mcu/third_party/FW_BL` |

## 数量（本轮搬迁）

- **drafts**：11
- **scratch**：58
- **scripts/archive**：211
- **scripts/live**：10
- **scripts/misc**：11

