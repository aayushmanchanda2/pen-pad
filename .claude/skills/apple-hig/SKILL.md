---
name: apple-hig
description: Apple's Human Interface Guidelines as working rules, distilled from all 172 pages, plus a script that fetches Apple's current text. Use before designing, building or reviewing any screen, flow or copy, on the web as well as native: alerts, errors, loading, empty states, forms, onboarding, settings, layout, type, color, dark mode, motion, accessibility. Required for native Apple apps (SwiftUI, UIKit, iPad, iPhone, Mac, Apple Pencil, Liquid Glass) and for any web UI meant to feel like Apple's.
---

# Apple Human Interface Guidelines

Apple's HIG (https://developer.apple.com/design/human-interface-guidelines) is the most complete public rulebook for interface design: what to put on a screen, when to interrupt, how to word an error, how big a target is. Most of it holds on the web too. This skill gives you that rulebook in three layers, from fastest to most exact.

## 1. Always: read the core rules

Read `references/core.md` (about 1,000 words) before you design or review anything. It holds the rules that apply on every platform, web included, each tagged with the page it came from.

## 2. For the thing you are building: read its digest sections

Every one of Apple's 172 pages is distilled, in our own words, into the files below. Each page is a section headed `## <Title> (`<slug>`)` with a `Web:` line saying whether it carries over to a web app. Read only the sections you need; find one with `grep -n "(\`<slug>\`)" .claude/skills/apple-hig/references/*.md`.

| File | Covers |
|---|---|
| `references/platforms.md` | Design principles; designing for iOS, iPadOS, macOS, watchOS, tvOS, visionOS, games |
| `references/foundations.md` | Accessibility, color, dark mode, layout, typography, materials (Liquid Glass), motion, writing, privacy, icons, SF Symbols, RTL |
| `references/patterns.md` | Feedback, loading, modality, onboarding, undo, entering data, searching, settings, drag and drop, accounts, notifications |
| `references/components-a-to-p.md` | Alerts, buttons, lists and tables, menus, notifications, context menus, page controls, and more |
| `references/components-p-to-w.md` | Pickers, popovers, progress, sheets, sidebars, sliders, tab bars, text fields, toggles, toolbars, widgets, windows |
| `references/inputs.md` | Apple Pencil and Scribble, gestures, keyboards, pointing devices, focus |
| `references/technologies.md` | Sign in with Apple, Apple Pay, in-app purchase, generative AI, machine learning, Siri, iCloud, VoiceOver, and more |

Starting points by kind of work:

| Building | Sections |
|---|---|
| A web app screen | core, then `feedback`, `loading`, `alerts`, `modality`, `entering-data`, `writing`, and the component you are building |
| An iPad canvas or drawing app | `designing-for-ipados`, `apple-pencil-and-scribble`, `gestures`, `undo-and-redo`, `toolbars`, `multitasking`, `pointing-devices`, `keyboards`, `drag-and-drop` |
| Navigation and bars | `toolbars`, `sidebars`, `tab-bars`, `split-views`, `sheets`, `popovers` |
| A glass look (native or web) | `materials`, `color`, `toolbars`, `layout` |
| Anything with AI output | `generative-ai`, `machine-learning` |

## 3. For exact numbers or Apple's own words: fetch the live page

```sh
python3 .claude/skills/apple-hig/scripts/hig.py <slug>                    # one page as Markdown
python3 .claude/skills/apple-hig/scripts/hig.py --index                   # every slug and title (~45 s)
python3 .claude/skills/apple-hig/scripts/hig.py --changed-since 2026-12-02  # pages Apple changed since the digest (~50 s)
```

Fetch the page when you need a spec the digest does not give, when you will quote Apple, or when a page shows up in `--changed-since`. Standard library only; needs network access to `developer.apple.com`. If that host is blocked, say so in one line and work from the digest.

## How the HIG ranks against other rules

- The owner's `DESIGN.md` wins over everything, the HIG included.
- In a native Apple app, the HIG wins over the web-oriented UI skills (`tactile-design`, `emil-design-eng`, `make-interfaces-feel-better`). Use system components first: they pick up Liquid Glass, Dynamic Type and accessibility settings without extra work.
- On the web, follow the rules whose section says `Web: yes`, adapt the `partly` ones, and keep web accessibility (`better-accessibility`) as the floor. For Apple-style motion on the web, use `apple-design`.
- When you deviate from a HIG rule on purpose (the content is the glass, say), name the rule and the reason.

## Show your work

In the PR or the spec, list the HIG sections you used and any rule you chose not to follow, with the reason.

## Keeping the digest current

Apple revises the HIG every June and in smaller updates through the year. Run `--changed-since <the fetch date in the reference files>`; for each page listed, fetch it, rewrite its section in the digest in our own words (rules, not Apple's sentences; keep exact numbers), and update the fetch date. Do not paste Apple's text into the repo: it is Apple's copyright and goes stale.
