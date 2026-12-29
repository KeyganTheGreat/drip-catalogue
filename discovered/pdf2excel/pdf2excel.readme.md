# 格式转换工具（纯 Blood 多格式转换器）

一个**完全使用 Blood 语言实现**的本地多格式文档与表格转换工具。所有解析器与生成器都在 Blood 进程内部运行，**不调用 LibreOffice、ONLYOFFICE、Word、pandoc、pdftotext、pdftoppm 等任何第三方转换程序**。

## 支持的格式

| 格式 | 作为输入 | 作为输出 | 纯 Blood 实现说明 |
|------|---------|---------|------------------|
| PDF (`.pdf`) | ✓ | ✓ | 读取：`pdf` 包对象/Flate 解压 + 自研 ToUnicode CMap / CID 字体解码 + 坐标聚类；生成：自研 TrueType 字体稀疏子集嵌入（`CIDFontType2` + `Identity-H` + `ToUnicode`）+ 矢量表格边框排版 |
| Word (`.docx`) | ✓ | ✓ | 基于 `zip` 包解压/压缩 OpenXML；解析 `word/document.xml` 的段落、标题、表格；生成含样式、表头底色、网格边框的 WordprocessingML |
| Excel (`.xlsx`) | ✓ | ✓ | 基于 `zip` 包解析/生成工作簿 XML、`sharedStrings` 与内联字符串、首行样式与自动列宽 |
| CSV (`.csv`/`.tsv`) | ✓ | ✓ | 标准引号转义、UTF-8 BOM（可选） |
| JSON (`.json`) | ✓ | ✓ | 自研递归下降 JSON 解析器（自动识别对象数组、二维数组、对象嵌套数组）与文档/表格导出 |
| Markdown (`.md`) | ✓ | ✓ | 标题、列表、GFM 管道表格解析与渲染 |
| 纯文本 (`.txt`) | ✓ | ✓ | 段落分段与制表符表格识别 |

- **表格合并**：多页 PDF / 多工作表默认合并为一个工作表 `Sheet1`（自动去重后续页相同表头），也可勾选拆分。
- **无界面 CLI**：无参数运行进入原生 GUI；传入文件与 `-f` 参数则作为命令行工具批量转换。

## 原生 macOS 图形界面

- 纯 Blood 原生界面（`pkg/ui` Metal 渲染 + CoreText 苹方字体 + `ui.desktop` 系统对话框/通知），单进程、单 Dock 图标。
- **首页转换方式选择**：启动即展示常用转换方式卡片（PDF → Excel / Word / Markdown / 纯文本、文档 → PDF、表格 → CSV、JSON → Excel、任意格式 → JSON），点选后进入工作台并预置对应输出格式，工作台可随时「← 首页」返回。
- 支持拖拽 PDF / Word / Excel / CSV / JSON / Markdown / TXT 文件或文件夹直接进窗口，拖入时高亮提示（拖入会自动进入工作台）。
- 选中文件即刻显示**纯 Blood 内容预览**（标题、段落、表格行列预览），无需外部渲染进程。
- 支持「打开方式」、拖到 `.app` 或 Dock 图标载入；后台非阻塞转换、实时进度条与日志、完成后发送 macOS 通知。

## 构建与使用

```sh
# 构建命令行二进制（无参数启动 GUI，带参数走 CLI）
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood test
blood build -o pdf2excel

# 打包「格式转换工具.app」（包含图标、文件类型关联、Ad-hoc 签名）
./macos/build-app.sh
open ./格式转换工具.app

# CLI 示例
./pdf2excel report.pdf -f xlsx                 # PDF → Excel（默认合并为 1 个 sheet）
./pdf2excel report.pdf -f docx -o report.docx  # PDF → Word
./pdf2excel report.pdf -f md                   # PDF → Markdown
./pdf2excel notes.md -f pdf                    # Markdown → PDF（内嵌中文字体）
./pdf2excel data.csv -f xlsx                    # CSV → Excel
./pdf2excel data.json -f xlsx                    # JSON → Excel
./pdf2excel ./documents -f pdf -o ./pdf_out     # 批量转换目录下文件为 PDF
```

## 代码结构

- `doc_model.blood`：统一文档块/表格模型与纯 Blood JSON 解析器。
- `pdf_native.blood`：纯 Blood PDF 文本与表格提取（ToUnicode CMap、CID 双字节/单字节编码、文本矩阵坐标与列聚类）。
- `pdf_write.blood`：纯 Blood PDF 写入（TrueType 稀疏子集、ToUnicode CMap、Flate 压缩流、自动分页与表格绘制）。
- `office_read.blood` / `office_write.blood`：纯 Blood DOCX / XLSX / CSV / Markdown / TXT 读取与 DOCX 生成。
- `converter.blood`：多格式调度与输出路径计算。
- `main.blood`：命令行参数解析与 GUI/CLI 入口。
- `gui_main.blood` / `gui_job.blood`：Blood 原生图形界面与后台任务管理。
- `native/drop_mac.m`：窗口拖放与 macOS「打开文件」事件桥接（仅窗口系统事件，不参与任何文档转换）。

## 测试

```sh
blood check
blood test
```

包含纯 Blood 往返测试：内存构造 PDF 解析、模型 → DOCX / Markdown / JSON / PDF（内嵌 TrueType 子集）生成后再次解析回读校验中文与表格数据。

## 开源许可

本项目基于 [MIT License](LICENSE) 开源，版权所有 (c) 2026 IBRANCE。
