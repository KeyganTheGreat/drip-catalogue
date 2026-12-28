# Blood Policy Lab

A small, independently authored synthetic state-machine experiment in Blood 0.0.23. It explores project-scoped memory metadata, separation of read/guide/act requests, explicit approval and lease expiry, interruption, a bounded intent journal, and exact receipt matching.

**This is a laboratory fixture, not a production assistant or security boundary.** It does not read actual memory records, run models, authorize real users, access a desktop, microphone, filesystem, network, or execute actions. All identifiers and data are authored synthetic numeric examples. The package declares no capabilities. The model uses scalar equality; it is not cryptographic or OS-backed authentication. There is no trusted time, durable storage, or replay protection across physical restart. The main entry point runs a deterministic state transition only. No actual action execution or production integration is included.

## Reproduce

The original verified source used the external Blood v0.0.23 Linux x86-64 compiler, SHA-256 `94a976eface5c6d2aa6e47ecc67791e0efbd041c6cc01b56c430428855e3d654`; native execution used Clang 21.1.8. The compiler is not distributed here. Obtain and verify the corresponding official [Blood release](https://github.com/anomalyco/blood/releases/tag/v0.0.23). A writable sibling directory is required for the fresh disposable cache used by the replay script.

```sh
# Verification of the source-only release
sha256sum -c SOURCE.sha256

# Check, VM test and lint with the exact compiler
BLOOD=/absolute/path/to/blood bash replay.sh

# Optional: also rerun native tests and deterministic entry point
BLOOD=/absolute/path/to/blood CLANG_BIN=/absolute/path/to/llvm/bin bash replay.sh
```

Version 0.2.0-rc.1 is an additive source-only candidate for the existing lab. It exposes a typed note projection, keeping verified and external fixture labels distinct; see [NOTE_DISPLAY.md](NOTE_DISPLAY.md). The original visibility predicate, journal logic, policy transitions, and original 11 test groups remain unchanged. Two new groups exercise 972 input/caller combinations and four full-width boundary checks. Both the VM and native engine were replayed on the candidate corpus using the pinned Blood compiler and Clang 19.1.7, with 13/13 groups passing on each; see [VERIFICATION.md](VERIFICATION.md) for exact evidence and limitations.

## Architectural inspirations

Independent high-level architecture review of the following public documents informed the experiment. No Myco, OpenDive, Linux or other third-party implementation was copied, imported, linked or redistributed. These are separate projects, not dependencies or affiliations. Their descriptions are not runtime verification claims for this lab.

- [goondocks-co/myco, README](https://github.com/goondocks-co/myco/blob/b154d8f403e931259c66e07f5293284cbe8654a4/README.md) (commit `b154d8f403e931259c66e07f5293284cbe8654a4`): shared knowledge and local project context.
- [myco-ai/myco, README](https://github.com/myco-ai/myco/blob/4966c971955254889b0eb13fe53bc50906c6f0de/README.md) and [architecture](https://github.com/myco-ai/myco/blob/4966c971955254889b0eb13fe53bc50906c6f0de/docs/architecture.md) (commit `4966c971955254889b0eb13fe53bc50906c6f0de`): scoped project context, provenance and task lifecycle.
- [elreco/opendive, README](https://github.com/elreco/opendive/blob/d7f420d75bf1b73687406d8bf7558ca70d29a88b/README.md) (commit `d7f420d75bf1b73687406d8bf7558ca70d29a88b`): explicit review and stopping uncertain actions.
- [georgesmomo/opendive, README](https://github.com/georgesmomo/opendive/blob/fe7e52c4a07b07158d49c6a214da4a40b4176b6c/README.md) and [FAQ](https://github.com/georgesmomo/opendive/blob/fe7e52c4a07b07158d49c6a214da4a40b4176b6c/docs/FAQ.md) (commit `fe7e52c4a07b07158d49c6a214da4a40b4176b6c`): modes, budgets, stop/pause and untrusted observation data.
- [sahilmahendrakar/opendive, README](https://github.com/sahilmahendrakar/opendive/blob/e9e71e06c66e8935154cc4015626950b9ede0bd5/README.md) (commit `e9e71e06c66e8935154cc4015626950b9ede0bd5`): local-first design inspiration only; no model, voice or desktop backend is included.

The source is MIT-licensed. The separately obtained Blood compiler and any external toolchain components retain their own licenses. See [LICENSE](LICENSE).
