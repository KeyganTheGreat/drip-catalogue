# bloog

bloog is a planned lightweight local worklog CLI written in Blood for trusted, auditable agent-assisted work. It is intended to be useful to people and automation without making a hosted service or a second writable log format necessary.

## Current status

This repository is in the documentation and scaffold phase for `v0.0.1`.

The worklog CLI is not implemented. `main.blood` is still the original Blood hello example. The commands, JSON log, exports, and release artifacts described in the documentation are planned behavior, not available features.

No installation, quickstart, build, native binary, Wasm, or test-success claim is made here.

## Goals

- Keep one canonical JSON log at `.bloog/log.json`, with `--log <path>` for a custom location.
- Record timed sessions with notes, supplied proofs, supplied agent IDs, and stable sequential IDs.
- Allow one open session per log, represent meetings as timed sessions, and keep breaks in separate sessions.
- Store canonical RFC3339 UTC timestamps with `Z` and derive integer-second durations from absolute instants. Render human-readable timestamps in the host-local timezone by default, with display-only timezone and format options subject to Blood capability verification.
- Distinguish billable work from off-contract work so only closed billable sessions count toward an optional cap.
- Preserve old and new values, reasons, evidence, and timestamps for corrections.
- Generate Markdown as an export, never as a second writable backend.

The initial trust claim is auditable local records. bloog does not claim tamper-proof storage or independently verified provenance.

## Documentation

- [Documentation index](docs/README.md)
- [Product specification](docs/SPEC.md)
- [Conceptual architecture](ARCHITECTURE.md)
- [Roadmap and open research](docs/ROADMAP.md)

The specification describes planned behavior. The architecture explains planned data and state invariants. The roadmap is nonbinding. This README is the authoritative statement of what the repository currently implements.

## Privacy

Session proofs and agent IDs are supplied metadata, not independently verified evidence. The project does not intend to store secrets, transcripts, token counts, or cost data. Future Markdown exports omit agent IDs and internal local paths by default.

## License

Released under the [MIT License](LICENSE). Copyright 2026 Vini B.
