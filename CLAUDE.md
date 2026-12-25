# Instructions for agents

## Design: Apple's Human Interface Guidelines

Pen Pad is a native iPad app, so Apple's HIG is the build guide for every screen, control, flow and piece of UI copy.

Before you design, build or review UI, read `.claude/skills/apple-hig/SKILL.md`, then `.claude/skills/apple-hig/references/core.md`. Then read the digest sections for what you are building. For this app that usually means `designing-for-ipados`, `apple-pencil-and-scribble`, `gestures`, `undo-and-redo`, `toolbars`, `materials`, `multitasking`, `pointing-devices`, `keyboards` and `drag-and-drop`.

- Use system components (SwiftUI, PencilKit) first. They pick up Liquid Glass, Dynamic Type and accessibility settings on their own.
- If you break a HIG rule on purpose, name the rule and say why in the PR.
- To get Apple's current text for a page, run `python3 .claude/skills/apple-hig/scripts/hig.py <slug>`.

## Security

`docs/SECURITY.md` is the threat model. Read it before you touch the API key, what is sent to Claude, what Claude may do on the board, or CI, and before you add a security control.
