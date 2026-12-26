<p align="center"><img src="assets/logo.png" alt="Blood Lineage" width="280"></p>

# Blood Lineage

**Status:** ✅ CAST — built and verified 2026-12-25
**Stance:** Open — Local. **Capabilities:** the first-party `pkg/http` package's declared set (`Clock`, `Fs`, `Net`, `Process`, `Random`, `Scheduler`) plus this spell's own `Fs` reads and `Stdio`, the `Clock`, and `Stdio`.
**Writing:** the Ledger writing (Batch D). This chapter speaks to COM-03, COM-06, COM-07, and COM-11. No COM gate is marked passed by this chapter; the battery stands 0/12.

Trace Hook installation and replacement history on an account from ledger records, in order. Lineage rides the Chronicle pattern (`account_tx`) extended to a full marker walk under a declared page cap of **10 pages per run** — a walk the cap stops reports `truncated=true`. It filters to SetHook transactions, orders them ascending by ledger, and renders each install with its HookHash where the record carries one (or its CreateCode size where it carries code). The retention window is a live constraint: the node's complete_ledgers range bounds what history exists, and the witness line reports the oldest ledger the walk reached. **The spell never signs. The spell never submits.**

## Protocol

```
$ blood_lineage fixtures/policy-lab.txt rLDg9iqtNWSMhZJEr89TWLKsesKP5bTNqj 4 http://127.0.0.1:8923/   (against the Mock's recorded Ribcage page, which carries a marker)
LINEAGE account=rLDg9iqtNWSMhZJEr89TWLKsesKP5bTNqj ledger_index=15237869 tx=C0F77E7D71CFACE6DB7381E43BEA4AF483EFAB132C2524D9CBA06B82A0796F3F result=tesSUCCESS hooks=createcode_bytes=4212
# ... the same install line repeats for each of the 10 capped pages; the total line carries the bound
LINEAGE_TOTAL installs=10 pages=10 truncated=true
WITNESS node=http://127.0.0.1:8923/ ledger_index=15247645 reached_min=13293254 retrieved_unix=1798261639 validated=true
```

The full verdict set and the failure modes stand in [SPELL.md](SPELL.md) and in the source header of `main.blood`.

## Proof tier

The Blood binary's tier is the **fixture tier**: against the Mock's ever-marked recorded page, the walk proves its declared cap in the open (10 pages, truncated=true). The **live tier stands in the cross-check**: lineage.py walks the Ribcage account on the live node over HTTPS and surfaces both installs from hookcraft log 0007 in order — the plain install CC4C4947... at ledger 15237857, then the kill-switch arming C0F77E7D... at ledger 15237869 — with the node's retention floor standing at or below the older install. The spell speaks no https (pkg/tls is unaudited), and the chapter claims no live run for the binary.

## Caller

`lineage.py` is the independent cross-check. It ports the spell's work to Python and runs the Blood binary against the lab double, against denying and proxy routes, and reads the live Xahau testnet itself where the chapter claims a live tier.

- `python3 lineage.py check` — every line must read AGREE

## Receipts (2026-12-25)

- `blood check` ok · `blood lint` 0 findings · `blood test` **3 of 3**
- Binary: `blood_lineage`, 1,878,464 bytes, native ELF
- Lab run: Blood Mock served the recorded first Ribcage page (taken from the live node 2026-12-25); the walk ran to its declared cap — 10 pages, truncated=true — and the tallying proxy counted exactly 10 requests
- L2 battery: **3 shape refusals** (malformed account, page sizes 0 and 101) — **zero reached the Mock**, counted by the tallying proxy
- Live walk (cross-check, HTTPS): both Ribcage installs surfaced in order — CC4C4947... at ledger 15237857, C0F77E7D... at ledger 15237869 (hookcraft log 0007) — and the node's complete_ledgers floor (13293254) stands below the older install
- Cross-check: `lineage.py check` — **AGREE** on all 6 cases

## The law

Blood is an early pre-alpha language. Nothing in this org touches keys, payments, or production systems. Every spell declares its reach in its own source, and the compiler enforces the declaration. A manifest describes intent. Only the compiler, the execution environment, and independent tests enforce it.

*Agents bound by Blood.*
