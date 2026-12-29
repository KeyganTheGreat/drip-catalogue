<div align="center">

<img src="./assets/hero_diagram.svg" alt="Uncover Anything — 5-stage evidence-first investigation architecture" width="100%" />

# Uncover Anything

**One Agent Skill and single-binary, zero-MCP [Blood](https://blood-lang.org/) CLI to investigate anything — and refuse to fool yourself.**

Inspect real-world PDFs, Office docs, emails, SQLite databases, archives, and media; hash primary artifacts; gate undecodable ciphers offline; decipher ancient scripts; collate drafts and profile tabular ledgers; link messy records; audit forensics; falsify scientific archive anomalies; evaluate math (`zeta(s)`, `gamma(s)`) and audit Lean 4 proofs; check prior art live (including Wayback, Wikidata & full GitHub trees); run orthogonal ACH; and pass a hard publication gate.

[![License: MIT](https://img.shields.io/badge/license-MIT-34d399?style=flat-square)](LICENSE)
[![Language: Blood](https://img.shields.io/badge/language-Blood_0.0.25-ef4444?style=flat-square)](https://blood-lang.org/)
[![Zero MCP](https://img.shields.io/badge/MCP_tools-0-818cf8?style=flat-square)](#why-pure-blood--zero-mcp)
[![Dependencies](https://img.shields.io/badge/dependencies-Blood_std_only-f59e0b?style=flat-square)](#why-pure-blood--zero-mcp)
[![OS](https://img.shields.io/badge/OS-Linux%20%7C%20macOS%20%7C%20Windows-10b981?style=flat-square)](#install)

</div>

---

## Why Pure Blood & Zero MCP?

Inspired by [REA (Reverse Engineer Anything)](https://github.com/morluto/rea) and [leanrea](https://github.com/aicodeking/leanrea), **Uncover Anything v4.0** is written **100% in [Blood](https://blood-lang.org/)** — compiling directly via LLVM into a single ~2 MB native binary with zero Python runtime, zero external packages, and zero MCP servers.

|  | Heavy MCP Stack | **`uncover-anything` v4.0 (Pure Blood)** |
| :--- | :--- | :--- |
| Server / runtime setup | Background MCP server + Python/Node deps | **Single native binary** (`blood build`, Blood `std` only — Linux/macOS/Windows) |
| Tools injected at startup | Dozens–hundreds of schemas | **0** (uses shell + built-in `uncover schema`) |
| Bundled engines & data | External binaries / OS dicts | **16 Blood modules + native LLVM cryptosolver + 165k gzipped offline wordlist** |
| Deterministic effect testing | Flaky tempdirs & system clocks | **Typed algebraic effects** (`std.sys.MemFs` + `std.sys.Clock.Fixed` + `std.Tape`) |
| Real-world file support | Narrow specialist formats | **PDF (FlateDecode/redactions), DOCX/XLSX/PPTX/EPUB, ZIP, SQLite, EML, HTML/HAR, CSV, JSON, media** |
| Evidence & unknowns tracking | Ephemeral chat memory | **Append-only SHA-256 `evidence_ledger.ndjson` + `sources/claims/unknowns`** |
| Publication discipline | Free-form LLM prose | **Machine-enforced `report-check`, `publication-gate` & `NOVELTY_UNVERIFIED` default** |

> **Core principle:** *Uncover is a research system, not a discovery marketing system.* Be exceptionally ambitious in investigation and exceptionally conservative in conclusions.

---

## Install

### 1. Install the Blood toolchain (Clang 16+ required)

```bash
# macOS / Linux
curl -fsSL https://blood-lang.org/install.sh | sh
```

```powershell
# Windows PowerShell
Invoke-WebRequest -Uri https://blood-lang.org/install.ps1 -OutFile "$env:TEMP\install-blood.ps1"
& "$env:TEMP\install-blood.ps1"
```

### 2. Build & install `uncover` + the Agent Skill

```bash
git clone https://github.com/ItIsCuthNotCup/uncover-anything.git
cd uncover-anything

# macOS / Linux: builds ~/.local/bin/uncover + copies bundled wordlist & Agent Skill
./install.sh

# Register the Agent Skill across Claude Code, Codex, Cursor, Antigravity, Gemini CLI, OpenCode, or Windsurf:
uncover setup --client claude-code
# or register across every supported client at once:
uncover setup --client all
```

```powershell
# Windows PowerShell (no symlinks required)
.\install.ps1 -Client claude-code
```

Or add the Agent Skill directly via `skills.sh`:

```bash
npx skills add ItIsCuthNotCup/uncover-anything
```

Verify your native binary in <1 second (100% offline):

```bash
uncover doctor --json
uncover selftest --json
```

---

## 30-Second Quick Start

```bash
# 1. Start a case workspace with persistent SHA-256 evidence, sources, claims & unknowns
uncover init ./my-case --title "Short Cipher Check" --question "Is Z13 uniquely solvable?"

# 2. Route any file, directory, URL, or raw cipher string to the right lane
uncover route --target examples/cipher_unicity/z13_sample.txt

# 3. Run Stage 2 feasibility gate offline (decompresses bundled 165k gzipped wordlist via std.compress.gzip -> STOP_BELOW_UNICITY)
uncover gate cipher --input examples/cipher_unicity/z13_sample.txt \
  --cipher-model homophonic --alphabet-size 26 --case ./my-case --summary

# 4. Forensically inspect ANY real-world artifact (PDF redactions/edits, DOCX tracked changes, XLSX hidden sheets, SQLite, EML, ZIP)
uncover inspect --input ./evidence.pdf --extract-text --case ./my-case --summary

# 5. Evaluate math (including Borwein Riemann zeta(s)) or audit a Lean 4 proof
uncover math eval --expr "zeta(3/2)/zeta(3)"
uncover math audit-lean --input examples/lean_audit/tainted_sorry_axiom.lean

# 6. Run the hard publication gate on the worked Ramanujan audit example
uncover adjudicate publication-gate \
  --manifest examples/ramanujan_audit/publication_manifest.json \
  --report examples/ramanujan_audit/report_excerpt.md
```

Need the exact JSON shape for any analytical command? Run `uncover schema <command>` (for example, `uncover schema adjudicate ach` or `uncover schema --all`).

---

## What It Covers (5 Stages · Universal Inspector · 6 Lanes)

1. **Stage 1 — Custody, Quarantine & Universal Artifact Inspection (`M15`):**
   - `uncover ingest` hashes any file or directory with `std.crypto.sha256`, logs W3C PROV-O lineage across 7 canonical source types, and collapses duplicate mirrors under one `physical_collection_id`.
   - `uncover inspect` performs zero-dependency native Blood forensic inspection of **PDFs** (incremental `%%EOF` edits, `/CreationDate` vs. `/ModDate` mismatches, `std.compress.deflate.inflate_zlib` FlateDecode text extraction, black-box redaction-layer overlap), **Office/EPUB** (pure-Blood ZIP walker using `inflate_raw`: DOCX tracked `<w:del>`/`<w:ins>` & comments, XLSX `hidden`/`veryHidden` sheets, PPTX speaker notes), **ZIP** (zip-bomb & path-traversal checks), **SQLite** (header & `-wal`/`-shm` checks), **EML** (SPF/DKIM/DMARC & `From`/`Return-Path` spoofing checks), **HTML/HAR**, and **images/binaries** (magic mismatch & JPEG `FFD9`/PNG `IEND` trailing EOF payloads).
2. **Stage 2 — Offline Feasibility Gate (`M06`–`M09`, `M14`):** Mandatory hard stop for short ciphers and unknown scripts (`STOP_BELOW_UNICITY`, `STOP_NON_LINGUISTIC_SIGNAL`, Gelb Types `0–III`, Vinča `0.58%` non-linguistic control anchor), decompressing the bundled 165,359-word public-domain ENABLE1 dictionary natively in Blood.
3. **Stage 3 — Six Domain Analysis Lanes:**
   - **Lane A · Decipherment & Cryptanalysis:** Lexicon grounding (`>=50%`), `[UNDECIPHERED]` hybrid parsing, textual & visual fragment joins, Inca Khipu / Proto-Elamite sum auditing, exact integer Maya/astronomical calendars, algebraic crib elimination, 2D grid / orientation-Markov anomalies, word-initialism Bayes factors, and a native LLVM-compiled Blood hill-climbing solver (`calibrated-solve` with shuffled null control).
   - **Lane B · Entity Linkage & Bi-Temporal Graphs:** Phonetic Soundex + Levenshtein linkage, bi-temporal knowledge graphs (`valid_from`/`valid_to` + `ingested_at`), chronological `temporal-components`, and span-grounded contradiction detection.
   - **Lane C · Forensics, Collation & Media Physics:** Document collation with negative controls (`forensics collate`), tabular CSV/TSV forensic profiler (`forensics csv-profile`), open-set stylometry (`<2,000`-word floor warning), Benford's Law firewall (`N>=50`, span `>=1.5` dex), MAP clusters, Rossmo CGT, Brandes centrality, video gravity/dual-drop kinematics, NOAA solar-shadow chronolocation, manuscript material dating, image audit.
   - **Lane D · Scientific Archive Mining:** Sentinel/`EARTH-CALIB`/chip-gap rejection, `>=30` matched control positions, bidirectional peer census + proper-motion filter, dense period sweep, Planck blackbody energy balance.
   - **Lane E · Experimental Math & Lean 4 Audits:** Safe recursive-descent math evaluator (`math eval` with Borwein accelerated `zeta(s)` & Lanczos `gamma(s)`), identity checks, LLL integer-relation search with blind holdouts, exact counterexample hunting, zero-trust Lean 4 static audit (`sorry`, `admit`, custom `axiom`, `unsafe`, `implemented_by`, `native_decide`).
4. **Stage 4 — Live Archives, Prior Art & Historical Integrity:** `uncover triage`, `uncover check-archive`, `uncover search-prior-art` (`arxiv`, `crossref`, `openalex`, `ia`, `oeis`, `wayback`, `wikipedia`, `wikidata`, `europepmc`), `uncover check-github-repo` (`git/trees?recursive=1` — no 1,000-file `/contents/` cap + PR search), using system `curl` via `std.sys.Process` so live HTTPS uses the host's audited TLS library; incremental `source`/`claim`/`unknown` builders, `uncover scaffold-audit`, 11-field claim registry, 6-dim/7-class originality audit (`NOVELTY_UNVERIFIED` default), and 9-question adversarial review.
5. **Stage 5 — Orthogonal ACH, Report Linter & Hard Publication Gate (`M16`):** Compatibility-guarded ICD 203 Heuer ACH (mandatory `null` + `deception` hypotheses, single-archive collapsing), Benedek Láng Tiers 1–4, Pylos Ta 641 blind holdout, `Id: NULL` anti-sycophancy masking, `uncover report-check`, and machine-enforced `publication-gate`.

---

## Worked Showcases & Empirical Scorecard

- **[Empirical Methods Scorecard (`M01`–`M16`)](docs/methods-scorecard.md)** — `66,905` audited records, `45` writing systems (`6,944,030` tokens), `19` unsolved ciphers, `0` fabricated translations, `0` false cracks.
- **[Ramanujan's Powerful-Numbers Formula](docs/showcases/ramanujan-powerful-numbers.md)** — Uncovers the distinct vs. multiplicity mismatch and 19-year `-3.6009377` typo while honestly keeping `NOVELTY_UNVERIFIED`.
- **[Ancient World & Unsolved Ciphers Benchmark](docs/showcases/ancient-world-benchmark.md)** — D'Agapeyeff Col 14 ($p = 6.425 \times 10^{-11}$), Dorabella 180° opposition, Somerton Man ($337{,}421\times$ Bayes Factor), Khipu sums, Voynich MI, Zodiac Z13 below-unicity.
- **[Isaac Newton's "Unidentified" Mint Sheet (`BL Lansdowne MS 801`)](docs/showcases/newton-haynes-manuscript.md)** — Mid-sentence join across split TNA volumes, shared 20× statutory slip (`40s.` vs `£40`), double chronological refutation.
- **[Martínez 1920 Regression Post-Mortem](docs/showcases/martinez-1920-regression.md)** — Why Uncover separates technical correctness from worldwide priority.

---

## Complete CLI Command Map

| Command Group | Subcommands |
| :--- | :--- |
| **Setup & Schema** | `doctor` · `selftest` · `setup (--client ...)` · `schema [cmd]` |
| **Case & Ledgers** | `init` · `route` · `status` · `source (add\|list)` · `claim (add\|list)` · `unknown (add\|resolve\|list)` · `report-check` · `evidence (list\|inspect\|verify\|export)` · `scaffold-audit` |
| **Live Prior Art** | `check-archive` · `search-prior-art` · `check-github-repo` · `triage` |
| **Stage 1 / 2** | `ingest` · `inspect` · `gate (cipher\|script\|cross-modal)` |
| **Lane A (`decipher`)** | `ground` · `fragment-join` · `visual-join` · `audit-ledger` · `verify-calendar` · `algebraic-crib` · `geometry-anomalies` · `initialism-bayes` · `calibrated-solve` |
| **Lane B (`graph`)** | `link` · `ingest` · `query-as-of` · `temporal-components` · `detect-contradictions` |
| **Lane C (`forensics`)** | `collate` · `csv-profile` · `stylometry-attribute` · `stylometry-rolling` · `benford` · `map-cluster` · `rossmo-cgt` · `graph-centrality` · `video-gravity` · `video-dual-drop` · `solar-chronolocate` · `material-dating` · `image-audit` |
| **Lane D (`science`)** | `fade-screen` · `control-positions` · `field-census` · `period-sweep` · `dust-energy-balance` |
| **Lane E (`math`)** | `eval` · `verify-identity` · `lll-relation` · `hunt-counterexample` · `audit-lean` |
| **Stage 4 (`integrity`)** | `source-lineage` · `claim-registry` · `originality-audit` · `adversarial-review` · `full-audit` |
| **Stage 5 (`adjudicate`)** | `ach` · `publication-gate` · `lang-tier` · `blind-holdout` · `mask-critique` · `claim-triage` |

---

## Repository Structure

```text
uncover-anything/
├── package.blood                    # Pure Blood package manifest (v4.0.0, zero external deps)
├── src/
│   ├── main.blood                   # Unified CLI, wrapper flags, doctor, setup & MemFs selftest
│   ├── util.blood                   # SHA-256, JSON formatting, RFC-4180 CSV, PRNG, arg parser
│   ├── schemas.blood                # Machine-readable `uncover schema` registry
│   ├── route.blood                  # Magic-byte sniffing & target-first router
│   ├── ledger.blood                 # Typed-effect case ledger, custody verification & report-check
│   ├── ingest.blood                 # PROV-O ingestion & deterministic directory manifest hashing
│   ├── inspect.blood                # Zero-dep PDF/Office/ZIP/SQLite/EML/HTML/HAR/image inspector
│   ├── gate.blood                   # Offline gzipped ENABLE1 unicity gate & M06/M08 script gates
│   ├── decipher.blood               # M01-M05, M10-M13 + native LLVM Blood hill-climbing solver
│   ├── graph.blood                  # Soundex/Levenshtein linkage & bi-temporal graphs
│   ├── forensics.blood              # Collation, CSV profiling, Benford, stylometry & media physics
│   ├── science.blood                # Multi-epoch fade screening, controls, period & blackbody tests
│   ├── math_audit.blood             # Recursive-descent math eval (Borwein zeta), LLL & Lean 4 audit
│   ├── integrity.blood              # Source lineage, 11-field claims, originality & 9-Q review
│   ├── adjudicate.blood             # Orthogonal ICD 203 ACH, publication-gate, Láng tiers & holdout
│   ├── network.blood                # Audited-TLS host curl wrapper for live archive & prior-art APIs
│   └── tests.blood                  # Blood unit, MemFs/Clock.Fixed effect, std.Tape & regression tests
├── data/english_clean.txt.gz        # Bundled 165,359-word public-domain ENABLE1 dictionary
├── .agents/skills/uncover-anything/ # Progressive-disclosure Agent Skill, 6 guides & eval triggers
├── .claude-plugin/ · .codex-plugin/ · .cursor-plugin/
├── docs/                            # M01–M16 scorecard & 4 worked showcases
├── examples/                        # Runnable Ramanujan, cipher & Lean 4 demos
├── install.sh / install.ps1         # Safe backup-aware POSIX & Windows Blood installers
└── THIRD_PARTY_NOTICES.md           # Public-domain ENABLE1 wordlist notice
```

---

## Responsible Use & License

See [DISCLAIMER.md](DISCLAIMER.md) for responsible-use guidance (lawful public sources only, no paywall/CAPTCHA bypass, Berkeley Protocol, Zero Vigilante Naming) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for bundled public-domain wordlist attribution. Licensed under [MIT](LICENSE).
