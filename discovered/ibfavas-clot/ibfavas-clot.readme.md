<p align="center">
  <img src="docs/brand/clot-lockup-dark-bg.svg" alt="CLOT" width="320" />
</p>

<p align="center">
  <code>v1.0.1</code> &middot; <code>Blood 0.0.28</code> &middot; <code>SQLite schema v8 (WAL + FTS5)</code> &middot; <code>256 MiB RAM cap</code> &middot; <code>MIT</code>
</p>

# CLOT

`clot` is a single-binary SIEM daemon written in Blood `0.0.28`, backed by SQLite (WAL and FTS5) and an offline Preact SOC console. It compiles to an `8.84 MiB` native binary and runs inside a `256 MiB` memory limit with log normalization, Micro-KQL v2 hunting, Sigma v2.1 rules, incident correlation, fleet tracking, offline enrichment, a hash-chained audit log, and approval-gated webhook playbooks.

![Clot Overview](docs/screenshots/overview.png)

## Measured v1.0.1 footprint and soak benchmark

Measured on Arch Linux with `./scripts/soak_bench.sh ./clot` against the schema-v8 `v1.0.1` binary. The benchmark sends 50,000 mixed-format events spread across a 24-hour window in batches of 1,000 to `POST /api/ingest`, then queries `/api/stats`, `/api/mitre`, `/api/entities/risk`, `/api/incidents`, `/api/search`, and three Micro-KQL queries (including `summarize n = count() by src_ip`).

| Metric | Measured value |
| :--- | :--- |
| Binary size (`./clot`) | `8.84 MiB` (`9,273,408` bytes) |
| Idle RSS | `15.17 MiB` |
| Current RSS (post-soak, after queries) | `89.25 MiB` |
| Peak RSS (`VmHWM`) | `94.87 MiB` (container and systemd cap: `256 MiB`) |
| Ingest time and sustained rate (50k mixed, schema v8) | `239.29s` (`209 EPS`) |
| SQLite DB size (50,000 events) | `22.87 MiB` |
| WAL size (passive checkpoints active) | `1.50 MiB` (`24.36 MiB` total) |
| `/api/health` after soak | `HTTP 200`, `"version":"1.0.1"`, `event_count: 50000` |
| Docker image size (`clot:v1.0.1`) | `545.09 MiB` |
| Docker idle memory (`--memory=256m`) | `6.30 MiB / 256 MiB` (`2.46%`) |

`soak_bench.sh` records sustained throughput across all 50,000 events without emitting a separate 1k burst rate. Reproduce the measurement locally after building `./clot`:

```bash
blood build clot.main -o ./clot
./scripts/soak_bench.sh ./clot
```

SQLite is configured with `PRAGMA journal_mode = WAL`, `PRAGMA synchronous = NORMAL`, `PRAGMA cache_size = -16000` (roughly 16 MiB page cache cap), and `PRAGMA temp_store = FILE` so large sorts spill to disk instead of RAM. Passive WAL checkpoints keep `-wal` from growing without bound during sustained ingestion.

## SOC console walkthrough

The console is compiled from Preact and TypeScript into `web/` with locally bundled IBM Plex Sans and JetBrains Mono `.woff2` fonts. No external requests are made at runtime.

### Correlated incidents and entity graph

Alerts sharing entities within the correlation window group into incidents with a `0` to `100` risk score, status lifecycle (`open`, `investigating`, `closed`), closure disposition (`true_positive`, `false_positive`, `benign`), analyst notes, an SVG entity graph, case report export links (`Report (HTML)` and `JSON`), and an approval-gated response queue. Clicking a graph node copies its value or pivots straight into Hunt.

![Incident INC-1 showing SVG entity graph, attack chain timeline, analyst note, case report links, and pending approval-gated response action](docs/screenshots/incidents-graph.png)

### Micro-KQL v2 hunting and field facets

Hunt runs index-backed Micro-KQL pipelines or FTS5 full-text queries with time-window pills, field facets (`category`, `source`, `outcome`, `severity`, `src_ip`), query history, saved queries, CSV or JSON export, and an inline Event Inspector showing normalized fields next to the raw log line.

![Hunt workbench running a Micro-KQL v2 query with field facets and expanded event inspector](docs/screenshots/hunt.png)

### Detections Studio, Sigma v2.1, and sequence rules

Detections manages the 10 built-in MITRE-mapped rules (`CL-001` through `CL-010`), custom KQL rules, two-stage sequence rules, imported Sigma v2.1 YAML rules, exclusion filters, and lookup lists. Each row shows kind, source format, severity, MITRE tactic/technique, hit count, and enable toggle, and a dry-run editor checks queries read-only before saving.

![Detections Studio showing built-in CL-001 through CL-010 and imported Sigma rules CL-120 and CL-121](docs/screenshots/detections.png)

### Fleet telemetry

Fleet tracks hosts reporting over `POST /v1/logs`, `POST /api/agents/heartbeat`, or active log streams, computing `online`, `stale`, and `offline` states from each host's heartbeat timeout. The Connect Host drawer gives copy-ready OpenTelemetry Collector, Fluent Bit, and heartbeat snippets.

![Operations Fleet tab showing online OTLP and Fluent Bit hosts, status filter pills, and Connect Host button](docs/screenshots/ops-fleet.png)

### Tamper-evident audit log and operations

Operations groups Fleet, Collectors and archive history, Threat Intel IOCs and feeds, Assets and GeoIP, Playbooks, Webhooks, and the Audit Log. Clicking **Verify Chain** checks every sequential SHA-256 link in `audit_log` and displays the verification banner, checked row count, chain head hash, and truncated row hashes.

![Operations Audit Log showing green Chain Verified banner, checked row count, and truncated Hash column](docs/screenshots/ops-audit.png)

## What collects automatically vs. remote devices

### Local Linux host (native install)

When `clot serve` runs without `--config` or `--no-auto-collect`, `auto_detect_local_config()` probes the local host for `journalctl` and readable log files:

| Source | Path / command | Default behavior |
| :--- | :--- | :--- |
| systemd journal | `journalctl -o json --follow` | Collected automatically when `journalctl` exists and the `clot` user belongs to `systemd-journal` |
| Arch package log | `/var/log/pacman.log` | Collected automatically when readable |
| OpenSSH / auth logs | `/var/log/auth.log`, `/var/log/secure` | Collected automatically when readable |
| Nginx access log | `/var/log/nginx/access.log` | Collected automatically when readable |
| Linux `auditd` | `/var/log/audit/audit.log` | Root-only (`0600`) by default; skipped unless readable by `clot` |

To let the unprivileged `clot` user read `/var/log/audit/audit.log` without running `clot` as root, set `log_group = clot` (or a shared group that includes `clot`) in `/etc/audit/auditd.conf`, reload `auditd`, and confirm the log directory permissions allow group read/traverse.

### Docker install

Containers cannot run host `journalctl` directly, and `Dockerfile` passes `--no-auto-collect` by default. A containerized `clot` instance receives logs only from network endpoints (`POST /api/ingest`, `POST /v1/logs`, syslog UDP/TCP `1514`), configured `http_pulls`, or host `/var/log` files explicitly bind-mounted read-only in `docker-compose.yml` alongside `--config /etc/clot/clot.json`.

### Remote devices and cloud sources

`clot` never scans your LAN or discovers remote hosts on its own. Forward telemetry from other machines explicitly:

| Source type | Recommended path | Config / endpoint |
| :--- | :--- | :--- |
| Linux, Windows, and macOS hosts | OpenTelemetry Collector or Fluent Bit | `POST /v1/logs` (`deploy/otel-collector.example.yaml`) or `POST /api/ingest` (`deploy/fluent-bit.example.conf`) |
| Routers, firewalls, switches, NAS | Syslog UDP or TCP `1514` | Enable `syslog` in `clot.json` (`bind: "127.0.0.1"` or explicit `"0.0.0.0"`) |
| Host liveness monitoring | Periodic heartbeat | `POST /api/agents/heartbeat` |
| GitHub Audit, CloudTrail, REST audit APIs | Scheduled pullers | `http_pulls` array in `clot.json` with `${ENV_VAR}` header expansion |

## Architecture

Parsing and rule evaluation live in pure Blood modules separate from SQLite storage, HTTP handling, and outbound delivery. Sigma v2.1 YAML parsing lives inside `clot.detect` (`src/detect/sigma.blood`).

```text
Log files / journald / syslog (1514) / HTTP pull / POST /api/ingest / POST /v1/logs
                                         |
                                         v
             clot.ingest (12 line parsers + OTLP/HTTP JSON)
                                         |
                                         v
        clot.detect (CL-001..CL-010, KQL, Sigma v2.1, sequences, IOCs)
                 |                                      |
                 v                                      v
  clot.store (SQLite v8 WAL + FTS5,             clot.notify (webhooks +
   hash-chained audit_log, playbooks)            approval-gated playbooks)
                 |
                 v
       clot.api (HTTP/1.1, RBAC, reports) <---> web/ (offline Preact console)
```

| Namespace / directory | Responsibility |
| :--- | :--- |
| `clot.schema` | Typed `NormalizedEvent`, `Alert`, `Category`, `Outcome`, `Severity`, and `ParseError` |
| `clot.ingest` | 12 pure line parsers (`src/ingest/*.blood`) plus OTLP/HTTP JSON (`src/ingest/otlp.blood`) |
| `clot.store` | SQLite schema v8 (WAL + FTS5), `audit_log` SHA-256 chain, lookups, filters, agents, TI feeds, assets, GeoIP ranges, archive runs, playbooks, and response actions |
| `clot.kql` | Micro-KQL v2 parser, evaluator, Thompson NFA `matches`, IPv4/IPv6 `in_cidr()`, and cached `in_lookup()` |
| `clot.detect` | Built-in `CL-001` through `CL-010`, custom KQL and two-stage sequence rules, Sigma v2.1 YAML and filter transpiler (`src/detect/sigma.blood`), IOC and Geo CSV parsers, and incident correlation |
| `clot.collect` | Local auto-detection, file tailer, `journalctl` follower, UDP/TCP syslog receiver, scheduled HTTP/cloud audit pullers, TI feed sync, multi-member `.jsonl.gz` cold archive rotation, and agent health loop |
| `clot.notify` | Outbound webhook dispatcher (`generic`, `slack`, `discord`, `ntfy`) and approval-gated playbook POST runner (`5s` timeout, `8 KiB` response cap) |
| `clot.api` | Loopback-first HTTP/1.1 server, constant-time ingest key auth, proxy RBAC, compliance and incident reports, and static asset serving (`.woff2` and `.svg` allowlisted) |
| `ui/` -> `web/` | Offline Preact and TypeScript console built with Vite into `web/` |

## Quickstart and service lifecycle

### Prebuilt release tarball

Tagged releases (`v*`) are built on `ubuntu-22.04` via [.github/workflows/release.yml](.github/workflows/release.yml) and attached to GitHub Releases as `clot-<tag>-linux-x86_64.tar.gz` alongside `SHA256SUMS.txt`. Each archive includes `clot`, `web/`, `deploy/`, `rules/`, `scripts/install-service.sh`, `clot.arch.example.json`, `clot.docker.example.json`, `LICENSE`, and `README.md`.

```bash
curl -LO https://github.com/<owner>/clot/releases/download/v1.0.1/clot-v1.0.1-linux-x86_64.tar.gz
curl -LO https://github.com/<owner>/clot/releases/download/v1.0.1/SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt
tar -xzf clot-v1.0.1-linux-x86_64.tar.gz
cd clot-v1.0.1-linux-x86_64
```

Replace `<owner>` with the repository owner or fork hosting the release.

### Native Linux and Arch Linux (build and foreground run)

Source builds require Blood `0.0.28` (`package.blood` pins the toolchain).

```bash
blood build clot.main -o ./clot
./clot serve
```

Open `http://127.0.0.1:8440`. Pass `--no-auto-collect` for offline or fixture-only runs with zero background collectors, or `--config clot.arch.example.json` for explicit collectors, archive paths, and HTTP pullers.

### Background `systemd` service

[scripts/install-service.sh](scripts/install-service.sh) installs `./clot` (or builds it with `blood build clot.main` if `blood` is on root's `PATH`) to `/usr/local/bin/clot`, installs `web/` to `/usr/local/share/clot/web`, creates the unprivileged `clot` system user (adding it to `systemd-journal` when present), creates `/var/lib/clot` and `/var/lib/clot/archives` (`0750`), installs [deploy/clot.service](deploy/clot.service) into `/etc/systemd/system/clot.service`, enables and starts the unit, and polls `http://127.0.0.1:8440/api/health` for up to 10 seconds.

The unit sets `MemoryMax=256M`, `NoNewPrivileges=yes`, `ProtectSystem=strict`, `ProtectHome=yes`, `PrivateTmp=yes`, and `ReadWritePaths=/var/lib/clot`.

```bash
# Install or upgrade
sudo ./scripts/install-service.sh

# Inspect, pause, resume, restart, or disable boot start
sudo systemctl status clot
sudo systemctl stop clot
sudo systemctl start clot
sudo systemctl restart clot
sudo systemctl disable clot
sudo journalctl -u clot -f

# Uninstall while preserving /var/lib/clot
sudo ./scripts/install-service.sh --uninstall

# Uninstall and delete /var/lib/clot
sudo ./scripts/install-service.sh --uninstall --purge
```

### Docker Compose

There is no official Blood image on Docker Hub, so compile `./clot` on the host first. The runtime image uses `archlinux:latest` to match host glibc and runs as non-root user `clot`.

```bash
./scripts/docker-build.sh clot:local
docker compose up -d
```

To build a versioned tag instead, run `docker build -t clot:v1.0.1 .` after compiling `./clot`. [docker-compose.yml](docker-compose.yml) binds to host loopback (`127.0.0.1:8440`, `127.0.0.1:1514/udp`, `127.0.0.1:1514/tcp`) with `mem_limit: 256m` and `memswap_limit: 256m`.

For HTTPS and Basic Auth termination, edit [deploy/Caddyfile](deploy/Caddyfile) and enable the optional Caddy sidecar:

```bash
docker compose --profile tls up -d
```

To tail host logs from inside the container, uncomment the `/var/log:/host-logs:ro` and `./clot.docker.example.json:/etc/clot/clot.json:ro` mounts in `docker-compose.yml` and pass `--config /etc/clot/clot.json`.

### Remote shippers

OpenTelemetry Collector: copy [deploy/otel-collector.example.yaml](deploy/otel-collector.example.yaml) and set the ingest key header (`X-Clot-Key` or `Authorization: Bearer`) to ship OTLP/HTTP JSON to `POST /v1/logs`.

Fluent Bit: copy [deploy/fluent-bit.example.conf](deploy/fluent-bit.example.conf) to ship structured logs over HTTP JSON to `POST /api/ingest` or `POST /v1/logs`.

Heartbeats: post host metadata to `POST /api/agents/heartbeat` with JSON fields `host`, `os`, `shipper`, `ip`, `version`, `tags`, and optional `heartbeat_timeout_secs` (minimum `10`).

## Supported log formats and collectors

All parsers return typed `clot.schema.ParseError` values on malformed input and do not panic.

| Format | CLI `--format` name (aliases) | Typical source |
| :--- | :--- | :--- |
| Auto-detect | `auto` | Mixed lines via `parse_lines_auto` |
| OpenSSH / auth | `auth` (`auth_log`, `auth.log`) | `/var/log/auth.log`, `/var/log/secure` |
| Key-value | `kv` (`firewall_kv`) | Firewalls, routers, structured syslog |
| Network JSON | `net_json` (`netjson`) | Suricata EVE, Zeek JSON |
| systemd journal | `journald` | `journalctl -o json` |
| Linux auditd | `auditd` | `/var/log/audit/audit.log` |
| Netfilter / UFW | `netfilter` (`iptables`, `nftables`, `ufw`) | Kernel iptables, nftables, UFW logs |
| Pacman | `pacman` | `/var/log/pacman.log` |
| Web access | `web_access` (`web`, `nginx`, `apache`) | Nginx and Apache CLF or combined logs |
| Container logs | `docker` (`docker_json`) | Docker JSON log driver lines |
| RFC syslog | `syslog` (`rfc5424`, `rfc3164`) | RFC 3164 and 5424 UDP/TCP streams (`1514`) |
| Windows events | `win_event` (`winevent`, `windows`, `sysmon`) | Exported Windows Event or Sysmon JSON |
| Cloud audit | `cloud_audit` (`cloudtrail`, `github_audit`) | CloudTrail and GitHub Audit JSON |
| OTLP/HTTP JSON | `POST /v1/logs` | OpenTelemetry Collector, Fluent Bit |

Scheduled `http_pulls` entries in [clot.arch.example.json](clot.arch.example.json) and [clot.docker.example.json](clot.docker.example.json) poll `github_audit`, `cloud_audit`, or `auto` JSON endpoints at intervals of at least `15` seconds with `cursor_param`, `cursor_field`, `items_path`, `max_bytes` (capped at `2 MiB`), and `${ENV_VAR}` header expansion so bearer tokens remain in process environment variables.

## Micro-KQL v2, Sigma v2.1, and sequence rules

Pipeline stages: `events`, `window <dur>`, `where <expr>`, `summarize <alias> = count()|distinct_count(<field>) by <field>`, `project <cols>`, and `limit <n>`. Expression predicates support `==`, `!=`, `<`, `<=`, `>`, `>=`, `contains`, `and`, `or`, `not`, Thompson NFA regex matching (`matches`), IPv4/IPv6 CIDR matching (`in_cidr(field, "cidr")`), and cached lookup matching (`in_lookup(field, "name")`). String literals must be quoted (`"medium"`, `"high"`).

```kql
events | where severity >= "medium" | limit 50
```

```kql
events | window 15m | where category == "auth" and outcome == "failure" | summarize fails = count() by src_ip | where fails >= 5
```

```kql
events | where in_cidr(src_ip, "10.0.0.0/8") and action matches "(?i)ssh_.*" | limit 50
```

```kql
events | where not in_cidr(src_ip, "10.0.0.0/8") and src_ip != null | summarize hits = count() by src_ip
```

```kql
events | where in_lookup(user, "vip_users") | project ts, severity, user, src_ip, action | limit 50
```

```kql
events | where source contains "suricata" or raw contains "ET MALWARE" | summarize hits = count() by dst_ip
```

### Sigma v2.1 YAML and exclusion filters

Import Sigma v2.1 rules via `--rules-dir`, the Detections Studio import drawer, or `POST /api/rules/import-sigma` with `{ "yaml": "...", "dry_run": true|false }`. Documents containing `filter:` entries transpile into `rule_filters` rows (managed at `/api/filters`) that suppress matching alerts globally or for listed rule IDs. See [rules/sigma.example.yml](rules/sigma.example.yml) for a bundle with rules `CL-120`, `CL-121`, and filter `FLT-121-ALICE`.

### Two-stage sequence rules

Sequence rules correlate an ordered pair of base rule matches on a shared entity inside a bounded window. Their `source_raw` JSON specification contains four fields: `first_id`, `second_id`, `join_on` (`src_ip`, `user`, or `host`), and `window_secs`. Custom KQL rule JSON examples live in [rules/custom.example.json](rules/custom.example.json).

## Built-in detections (`CL-001` through `CL-010`)

Startup seeds these 10 built-in rules idempotently from `src/detect/rules.blood` without overwriting user edits. Custom KQL, sequence, and imported Sigma rules use IDs `CL-1xx` and above.

| ID | Rule | Severity | MITRE tactic | Technique | Trigger summary |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `CL-001` | Auth Brute Force | High | Credential Access | `T1110` Brute Force | Repeated auth failures from one source IP within 5 minutes |
| `CL-002` | Credential Compromise | Critical | Initial Access | `T1078` Valid Accounts | Auth success after repeated failures from the same source IP within 10 minutes |
| `CL-003` | Suspicious Privilege Escalation | High | Privilege Escalation | `T1548.003` Sudo & Caching | Denied sudo/IAM escalation, service-user escalation, or post-failure escalation |
| `CL-004` | Network Port Sweep | Medium | Discovery | `T1046` Network Service Discovery | Single source IP contacting 6 or more distinct destination ports within 2 minutes |
| `CL-005` | Network Threat / C2 / Exfil | High | Command and Control | `T1071` Application Layer Protocol | Suricata/Zeek alert or high/critical network threat event |
| `CL-006` | Threat Intel IOC Match | High | Command and Control | `T1071` Application Layer Protocol | Event IP, user, or host matched an active indicator in `iocs` |
| `CL-007` | Suspicious Process / LOLBin / Encoded PowerShell | High | Execution | `T1059.001` PowerShell | High-severity Windows, Sysmon, or auditd process execution matching LOLBin or encoded PowerShell indicators |
| `CL-008` | Cloud / IAM High-Risk Change or Defense Evasion | High | Defense Evasion | `T1562.008` Impair Cloud Logs | CloudTrail root or logging changes, GitHub org/branch changes, or Windows `4720`/`4728`/`4732` events |
| `CL-009` | Web Attack Probe | High | Initial Access | `T1190` Exploit Public App | Web access logs showing traversal, SQLi, `.env`, or high-severity attack probes |
| `CL-010` | Agent Silent / Offline | High | Defense Evasion | `T1562.001` Disable or Modify Tools | Monitored fleet host stopped sending heartbeats or telemetry past its timeout |

## Threat intelligence, asset enrichment, and cold archives

Scheduled threat intel feeds poll remote `csv`, `json`, `ip_lines`, or `domain_lines` sources into `iocs` on an interval of at least `60` seconds, with `${ENV_VAR}` header expansion (for headers such as ThreatFox `Auth-Key`), bounded `2 MiB` sync responses, and automatic pruning of stale IOCs past `stale_after_days`.

Asset inventory maps hostnames or IPv4 CIDRs to criticality tiers that scale raw `0` to `100` entity risk scores (capped at `100`):

| Criticality | Multiplier |
| :--- | :--- |
| `crown_jewel` | `1.5x` |
| `high` | `1.25x` |
| `normal` | `1.0x` |
| `low` | `0.75x` |

Offline IPv4 GeoIP and ASN enrichment imports local CSV rows (`cidr,country,asn,org`) via `POST /api/geo/import` or Operations > Assets & Geo. Lookups run solely against SQLite with most-specific CIDR precedence and zero outbound requests. Sample data is in [fixtures/geo_sample.csv](fixtures/geo_sample.csv).

Setting `retention.archive_dir` writes expiring events to multi-member `.jsonl.gz` files (via `std.compress.gzip` when `compress_archive` is `true`, or plain `.jsonl` otherwise) before deleting them from SQLite. If archive writing fails with an I/O error, pruning aborts so expiring events are preserved. Completed runs are stored in `archive_runs` and visible under Operations > Collectors.

## Governance, proxy RBAC, audit integrity, reports, and playbooks

### Proxy-authenticated RBAC

Enable role checks behind Caddy or Envoy with `--trust-proxy-auth` (or `CLOT_TRUST_PROXY_AUTH=1`). When disabled (the default), requests execute as `local / admin`.

| Role | Allowed operations |
| :--- | :--- |
| `viewer` | All `GET /api/*` routes, `POST /api/query`, `POST /api/rules/dry-run` |
| `analyst` | All `viewer` routes, alert and incident triage (`PATCH /api/alerts/{id}`, `PATCH /api/incidents/{id}`), incident notes, response proposal, approval, and rejection |
| `admin` | All routes including rules, Sigma import, lookups, filters, IOCs, TI feeds, assets, GeoIP import, webhooks, playbooks, agents, and retention pruning |

`GET /api/health`, `/`, `/assets/*`, `POST /api/ingest`, `POST /v1/logs`, and `POST /api/agents/heartbeat` bypass proxy role checks so shippers keep sending telemetry; ingest routes remain guarded by `CLOT_INGEST_KEY` when set. Strip untrusted client `X-Clot-User` and `X-Clot-Role` headers at the proxy before setting trusted values, as shown in the commented `forward_auth` block in [deploy/Caddyfile](deploy/Caddyfile).

### SHA-256 hash-chained audit log

Every state mutation appends a row to `audit_log` inside an immediate SQLite transaction:

```text
row_hash = hex(sha256(prev_hash + "|" + ts + "|" + actor + "|" + action + "|" + target_type + "|" + target_id + "|" + detail))
```

Row 1 uses `prev_hash = "GENESIS"`. Verify the chain in Operations > Audit Log (**Verify Chain**), via `GET /api/audit/verify`, or from the CLI (exits `0` if valid, `1` if tampered):

```bash
clot audit verify --db /var/lib/clot/clot.db
```

### Compliance and incident case reports

Summary reports live at `GET /api/reports/summary?days=30&format=html|csv|json` (`days` clamped `1` to `365`) with event, alert, and incident totals, dispositions, top MITRE techniques, top 10 risky entities, fleet status, and audit chain status. CSV cells neutralize formula prefixes; HTML reports bundle zero external assets and escape dynamic text.

Per-incident case reports live at `GET /api/reports/incident/{id}?format=html|json` with metadata, disposition, entities, linked alerts, analyst notes, and response action history.

### Approval-gated webhook playbooks

Playbooks only dispatch HTTP or HTTPS POST requests and never execute shell commands. Supported JSON-escaped template placeholders are `{{incident_id}}`, `{{incident_title}}`, `{{severity}}`, `{{entity}}`, `{{playbook_name}}`, `{{approved_by}}`, and `{{ts}}`. Proposing an action (`POST /api/incidents/{id}/responses`) stores a `pending` record and sends zero network traffic until an `analyst` or `admin` calls `POST /api/responses/{id}/approve` (or clicks **Approve & Execute**).

## CLI commands, environment variables, and HTTP API reference

| Command | Syntax |
| :--- | :--- |
| `serve` | `clot serve [--port 8440] [--bind 127.0.0.1] [--allow-non-loopback] [--ingest-key <secret>] [--trust-proxy-auth] [--db clot.db] [--web-dir web] [--config <path>] [--rules-dir <path>] [--no-auto-collect]` |
| `ingest` | `clot ingest [path|-] [--format auto\|auth\|kv\|net_json\|journald\|auditd\|netfilter\|pacman\|web_access\|docker\|syslog\|win_event\|cloud_audit] [--db clot.db]` |
| `query` | `clot query <kql> [--db clot.db] [--now <ts>]` |
| `prune` | `clot prune --db <path> --older-than <ts>` |
| `replay` | `clot replay <path> [--db <path>]` |
| `audit verify` | `clot audit verify --db <path>` |

Note: there is no `alerts` CLI subcommand in `src/main.blood`. Query or update alerts over HTTP via `GET /api/alerts` and `PATCH /api/alerts/{id}`, or view them in the console.

| Environment variable | Purpose |
| :--- | :--- |
| `CLOT_BIND` | Listener host override (default `127.0.0.1`) |
| `CLOT_ALLOW_NON_LOOPBACK=1` | Required opt-in before binding `0.0.0.0` |
| `CLOT_INGEST_KEY` | Enables constant-time `X-Clot-Key` / `Authorization: Bearer` checks on ingest and heartbeat endpoints |
| `CLOT_TRUST_PROXY_AUTH=1` | Enables proxy-authenticated RBAC reading `X-Clot-User` and `X-Clot-Role` |

| Route group | Endpoints |
| :--- | :--- |
| Health and identity | `GET /api/health`, `GET /api/whoami` |
| Ingestion | `POST /api/ingest`, `POST /v1/logs` |
| Hunt and analytics | `POST /api/query`, `GET /api/search`, `GET /api/stats`, `GET /api/mitre`, `GET /api/entities/risk` |
| Alerts and incidents | `GET /api/alerts`, `PATCH /api/alerts/{id}`, `GET /api/incidents`, `GET /api/incidents/{id}`, `PATCH /api/incidents/{id}`, `POST /api/incidents/{id}/notes` |
| Rules, Sigma, lookups, filters | `GET\|POST /api/rules`, `POST /api/rules/dry-run`, `POST /api/rules/import-sigma`, `PATCH\|DELETE /api/rules/{id}`, `GET /api/lookups`, `GET\|PUT\|DELETE /api/lookups/{name}`, `GET\|POST /api/filters`, `PATCH\|DELETE /api/filters/{id}` |
| Fleet and collectors | `POST /api/agents/heartbeat`, `GET /api/agents`, `GET\|PATCH\|DELETE /api/agents/{host}`, `GET /api/collectors`, `GET /api/archives`, `POST /api/retention/prune` |
| Threat intel and enrichment | `GET /api/iocs`, `POST /api/iocs/import`, `DELETE /api/iocs/{id}`, `GET\|POST /api/ti/feeds`, `PATCH\|DELETE /api/ti/feeds/{id}`, `POST /api/ti/feeds/{id}/sync`, `GET\|POST /api/assets`, `PATCH\|DELETE /api/assets/{id}`, `GET /api/geo/status`, `GET /api/geo/lookup`, `POST /api/geo/import` |
| Webhooks, audit, reports, playbooks | `GET\|POST /api/webhooks`, `PATCH\|DELETE /api/webhooks/{id}`, `POST /api/webhooks/{id}/test`, `GET /api/webhooks/deliveries`, `GET /api/audit`, `GET /api/audit/verify`, `GET /api/reports/summary`, `GET /api/reports/incident/{id}`, `GET\|POST /api/playbooks`, `PATCH\|DELETE /api/playbooks/{id}`, `GET /api/responses`, `POST /api/incidents/{id}/responses`, `POST /api/responses/{id}/approve`, `POST /api/responses/{id}/reject` |

## Security model, boundaries, and license

`clot` builds on Blood `0.0.28` and `bsqlite`. Blood's built-in TLS stack is pre-alpha and unaudited, so TLS termination, Basic Auth, and OIDC/SSO belong in an external reverse proxy such as Caddy or Envoy.

`clot serve` binds to `127.0.0.1` by default. Binding `0.0.0.0` requires `--allow-non-loopback` (or `CLOT_ALLOW_NON_LOOPBACK=1`) and logs a warning to stderr; arbitrary non-loopback IP literals are rejected.

When `CLOT_INGEST_KEY` is set, `POST /api/ingest`, `POST /v1/logs`, and `POST /api/agents/heartbeat` require a matching `X-Clot-Key` or `Authorization: Bearer` header compared in constant time.

Outbound webhooks and playbooks reject non-HTTP/HTTPS schemes, malformed URLs, and control characters, enforcing a `5s` timeout and `8 KiB` response cap. Playbooks never invoke a shell.

Micro-KQL `matches` compiles expressions to a linear-time Thompson NFA matcher in `src/kql/matcher.blood`, avoiding exponential backtracking on untrusted patterns.

The Preact console ships locally inside `web/` with zero external CDN requests, strict static extension allowlisting, `X-Content-Type-Options: nosniff`, no `dangerouslySetInnerHTML` or `innerHTML` usage, and HTML escaping on server-rendered reports.

HTTP body limits are `2 MiB` for ingest, GeoIP import, and TI feed sync responses, `1 MiB` for IOC import, `512 KiB` for Sigma and lookup imports (`256 KiB` YAML limit inside the Sigma parser), `64 KiB` for general JSON bodies, and `16 KiB` for agent heartbeats.

GitHub Actions CI ([.github/workflows/ci.yml](.github/workflows/ci.yml)) runs backend type-checking, tests, linting, builds, UI type-checking/builds, `innerHTML` checks, `bash -n scripts/install-service.sh`, and `docker compose config --quiet` on every push to `main` and pull request.

Released under the MIT License. See [LICENSE](LICENSE).
