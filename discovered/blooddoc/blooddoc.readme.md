# blooddoc

**A 1.08 MiB native born-digital PDF & Office (`DOCX`, `XLSX`, `PPTX`, `EPUB`, `HTML`) → LLM Markdown, Structured JSON & RAG Chunk engine — written in [Blood](https://github.com/anomalyco/blood).**

Document ingestion pipelines for RAG and AI agents typically haul **200–400 MB** of Python wheels (`markitdown`, `pdfplumber`, `pymupdf4llm`, `onnxruntime`) or **16–32 GB RAM + GPU VRAM** (VLM/OCR stacks like MinerU) even though **70–90% of enterprise & arXiv documents are born-digital** with native text, font sizes, and `(x, y)` coordinates already inside the file.

`blooddoc` ships as a **1.08 MiB** standalone native binary (CLI + stdio MCP server) with zero runtime dependencies:

- **3,470 pages/sec cold CLI** and **6,594 pages/sec hot MCP** across 118 real arXiv pages (Attention Is All You Need, BERT 2-col, ResNet 2-col, GPT-3 75p)
- **20,373 pages/sec multi-core batch** in-memory (**25.9 ms** to parse & write 24 mixed docs / 489 pages to disk on Apple M4)
- **130×–169× faster than Microsoft `markitdown`**, **506×–534× faster (147× less RAM) than `pymupdf4llm` 2.3 + ONNX**, and **4×–9× faster than Chrome C++ `pypdfium2`**
- **Geometric PDF layout engine:** `/ToUnicode` CMap + TeX `/Differences` + `CMSY` decoding, automatic 2-column XY-cut reading order, running header/footer stripping, font-size heading hierarchy, Markdown table extraction, and automatic **scanned-page detection (`needs_ocr: true`)** so hybrid pipelines only send image-only pages to a GPU OCR/VLM
- **Native Office & Web:** `DOCX` (headings, lists, tables), `XLSX` (multi-sheet tables + shared strings), `PPTX` (slide order + tables), `EPUB`, and `HTML` (strips `<script>`, `<style>`, `<nav>`)
- **Heading-aware RAG chunker** (`--format chunks`) + **stdio MCP server** (`blooddoc mcp`)

---

## Benchmarks (Apple M4, 10 cores, 16 GB RAM, macOS 26.5.1)

Full methodology, exact `/usr/bin/time -l` peak RSS, accuracy audit, and raw JSON are in [`benchmarks/BENCHMARK.md`](benchmarks/BENCHMARK.md).

### 1. Real arXiv PDFs — 118 Pages (`Attention 15p`, `BERT 2-col 16p`, `ResNet 2-col 12p`, `GPT-3 75p`)

| Engine & Mode | 118p Total | Pages/sec | Peak RSS | Footprint | Speedup vs Cold `blooddoc` |
|---|---:|---:|---:|---:|---:|
| **`blooddoc mcp` (hot stdio)** | **17.9 ms** | **6,594** | 17.4 MB | **1.08 MiB** | 1.9× faster |
| **`blooddoc parse` (cold CLI)** | **34.0 ms** | **3,470** | **11.2 MB** | **1.08 MiB** | 1.0× |
| `pypdfium2` C++ PDFium (warm / cold) | 135.1 / 313.4 ms | 873 / 376 | 60.8 / 50.2 MB | 8.7 MiB | **4.0× / 9.2× slower** |
| `pymupdf` raw C++ `fitz` (warm / cold) | 340.8 / 665.9 ms | 346 / 177 | 80.4 / 65.5 MB | 109.6 MiB | **10.0× / 19.6× slower** |
| `pypdf` (warm / cold) | 845.3 / 1,086.2 ms | 140 / 109 | 84.6 / 53.0 MB | 12.5 MiB | **24.9× / 31.9× slower** |
| **Microsoft `markitdown`** (warm / cold) | 4,412.9 / 5,735.7 ms | 27 / 21 | 196.3 / 175.8 MB | 218.2 MiB | **129.8× / 168.7× slower** |
| `pdfplumber` (warm / cold) | 4,455.3 / 4,861.4 ms | 26 / 24 | 504.1 / 445.8 MB | 40.4 MiB | **131.0× / 143.0× slower** |
| **`pymupdf4llm` 2.3 + ONNX** (warm / cold) | 17,203 / 18,165 ms | 7 / 6 | **1,646 / 1,249 MB** | 234.6 MiB | **505.9× / 534.2× slower** |

### 2. Office & HTML (`DOCX` 60h/25t, `XLSX` 4,500 rows, `PPTX` 40 slides, `HTML` 398 KB)

| Engine & Mode | DOCX | XLSX (4.5K rows) | PPTX (40 slides) | HTML (398 KB) | **4-Doc Total** | **Peak RSS** |
|---|---:|---:|---:|---:|---:|---:|
| **`blooddoc mcp` (hot stdio)** | **0.4 ms** | **6.1 ms** | **0.4 ms** | **2.7 ms** | **9.5 ms** | 6.2 MB |
| **`blooddoc parse` (cold CLI)** | **5.3 ms** | **11.0 ms** | **6.1 ms** | **5.5 ms** | **28.0 ms** | **5.0 MB** |
| Native Python libs (warm / cold) | 25.9 / 70.7 | 199.8 / 277.8 | 8.8 / 73.9 | 92.3 / 153.2 | 326.9 / 575.6 ms | 100.2 / 43.9 MB |
| **Microsoft `markitdown`** (warm / cold) | 216.8 / 562.8 | 999.6 / 1,327 | 55.8 / 390.7 | 185.7 / 524.1 | 1,457.9 / 2,804.5 ms | 190.6 / 176.7 MB |

### 3. Multi-Core Batch (24 Mixed Docs / 489 Pages / ~857K Tokens on 10 Cores)

- **`blooddoc batch` (in-memory):** **23.1 ms** (12-PDF batch: **17.4 ms = 20,373 pages/sec**)
- **`blooddoc batch --out-dir` (writing all 24 `.md` files):** **25.9 ms** (**~195× faster** than 10-core `markitdown` multiprocessing at 5,059 ms, **~685× faster** than sequential `markitdown` at 17,739 ms)

---

## Build from Source

Requires the [Blood toolchain](https://github.com/anomalyco/blood) (`v0.0.26`+):

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
export PATH="$HOME/.blood/bin:$PATH"

blood test
blood check
blood build --opt 3 --lto thin -o ./blooddoc
```

---

## CLI Usage

```sh
# Parse PDF, DOCX, XLSX, PPTX, EPUB, or HTML to clean Markdown
./blooddoc parse paper.pdf
./blooddoc parse paper.pdf --pages 1-5 -o out.md

# Structured JSON with per-page layout & OCR-routing flags
./blooddoc parse paper.pdf --format json

# Heading-aware, token-budgeted RAG chunks
./blooddoc parse paper.pdf --format chunks --max-tokens 512

# Fast document inspection (pages, columns, tables, headings, scanned pages)
./blooddoc inspect paper.pdf --json

# Multi-core parallel batch ingestion across a directory
./blooddoc batch ./documents --out-dir ./markdown_out
```

---

## MCP Server Setup (Claude Code, Cursor, OpenCode, Codex)

```json
{
  "mcpServers": {
    "blooddoc": {
      "command": "/absolute/path/to/blooddoc",
      "args": ["mcp", "/path/to/your/documents"]
    }
  }
}
```

Exposed tools: `parse_document`, `inspect_document`, `extract_chunks`, `batch_parse`.

---

## Honest Scope & Trade-offs

- **`blooddoc` is a born-digital geometric parser, not a Vision/OCR model.** It does not run neural OCR on photographed pages, handwritten scans, or complex equation images. Instead, it automatically flags scanned/image-only pages (`needs_ocr: true`) so your pipeline processes 80–95% of pages at **3,470–20,373 pages/sec on CPU** and escalates only the remaining scanned pages to a GPU OCR/VLM like MinerU.

---

## License

MIT
