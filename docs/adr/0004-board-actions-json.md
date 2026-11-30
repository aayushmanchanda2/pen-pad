# 4. Claude replies with JSON board actions against a grid snapshot

Date: 2026-11-30. Status: accepted.

Each turn sends a PNG of the visible board with a faint labelled coordinate grid, plus a text list of cards and recent Claude writing. Claude answers with one JSON object of actions (`write`, `draw`, `card`, `mark`, `speak`, `mode`, `skills`), checked against a schema (`output_config.format`). The app renders each action: `write` through PenKit, `draw` as vector strokes, `card` as a sticky note. This keeps rendering predictable and testable with a mock client.
