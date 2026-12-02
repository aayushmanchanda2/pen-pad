# AGENTS.md

Rules for agents working in this repo. Read `docs/PRD.md` first, then `docs/adr/`.

- Public repo: no API keys, no AppDrop links, nothing private about the owner.
- `PenKit/` is a Swift package with no UIKit, so it builds and tests on Linux:
  `docker run --rm -v "$PWD/PenKit":/src -w /src swift:6.1-noble swift test -c release`.
  Any change to `Pen.swift` or `Ink.swift` must keep `testWriteMatchesPython` green. Regenerate fixtures only from PenGPT's own `pen.py` (`tools/make_fixtures.py`).
- The app (`App/`) needs macOS and Xcode. CI builds it; `project.yml` is the source of truth (XcodeGen), and the `.xcodeproj` is not committed.
- Claude API: raw HTTPS to `/v1/messages`, no SDK. Model ids and parameters live in one place (`ClaudeClient.swift`).
- Keep `NOTICE` current when code or weights come from another project.
