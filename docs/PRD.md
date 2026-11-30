# Pen Pad: product requirements

Status: draft v1, 2026-11-30. Owner: Aayush. Written by Claude from the owner's messages; open questions are answered in "Decisions" and can be overruled.

## What it is

A native iPad whiteboard where Claude is a teacher and thinking partner. You write and draw with the Apple Pencil, and Claude reads the board and answers on the board: in handwriting, with drawings, and with cards. There's no chat window. You talk to it by writing, or by holding a button and speaking.

The model for the experience is Zain Shah's demo (X, 2026-11-29). You write back and forth, draw a tic-tac-toe grid and it plays, say "let's play pictionary" and it switches, and you doodle a house together. Pen Pad takes that and aims it at learning: "teach me X", working through a problem together, getting feedback on your work and giving feedback back.

## Who it's for

One person (Aayush), on their own iPad, installed through AppDrop with a free Apple ID. It's not for the App Store. The app needs a 7-day reinstall, so nothing important may live only inside it (see Data).

## Goals

1. **Feels native.** It's PencilKit ink with Apple's tool picker, pinch to zoom and two-finger pan, and the same Pencil feel as Notes and Freeform. No web views for the core canvas.
2. **Claude answers on the page.** Replies arrive as handwriting that writes itself out (PenGPT, running on the iPad), as simple drawings (lines, arrows, shapes, grids, graphs), and as cards (sticky notes, skill map).
3. **It teaches.** A Teach mode based on Jane Street's Socratic tutor skill: diagnostic questions, a skill map with levels 0 to 5, one question at a time, no free answers, and spaced review.
4. **The board holds more than ink.** Cards for sticky notes, typed text, images, audio, video and files, placed and moved on the same infinite board, in the style of Freeform, tldraw and React Flow.
5. **Room for more agents.** Claude is the first agent. The design has an agent roster, so specialist agents (for example one that transcribes an audio card, or one that critiques a diagram) can be added later without changing the board.

## Not doing in v1

- Sync across devices, sharing, or collaboration.
- PenGPT's drawing model (54M parameters plus a text encoder). In v1 Claude draws with simple vector strokes, and the sketch model is a later ticket.
- Copying the user's own handwriting from a photo (PenGPT `hand.py` needs PyTorch and InkSight; later ticket).
- Connectors and edges between cards like React Flow (later; the data model leaves room for them).
- Linking notes from AayushOS or Linear (later; needs an agreed source).
- App Store or TestFlight.

## Core experience

### The board
- An infinite board with a PencilKit ink layer and a card layer, in the same coordinate space, zoomable from 25% to 400%.
- Apple's tool picker (pen, marker, pencil, eraser, lasso, ruler, colours). The finger pans and zooms, and the Pencil draws. Pen Pad doesn't draw with a finger by default; that's a setting.
- A board list (like Freeform's) that is created, renamed and deleted, with saves after every change.

### Talking to Claude
- **Write, then pause.** About 1.5 seconds after the last Pencil stroke, Pen Pad sends the board to Claude. A setting turns this off, and a "Send" button (and a Pencil double-tap, where the Pencil supports it) sends at once.
- **Hold to talk.** A mic button transcribes speech on the device (Apple Speech) and sends it with the board.
- **Claude's turn.** A "thinking" indicator shows near where Claude will write. Then Claude's handwriting writes itself out in its own ink colour, at writing speed. Drawings appear the same way. Spoken replies (Apple speech synthesis) are optional and off by default.
- **Feedback both ways.** Circle or cross out part of Claude's ink and write "?" or "no", and Claude treats that as feedback on what it wrote. Claude marks your work with ticks, circles and margin notes when you ask it to check something.

### Modes
Claude picks a mode from what you write or say, and you can set it from a mode menu:
- **Partner** (default): work a problem together. Claude adds one step or one question at a time, and doesn't take over the board.
- **Teach**: the Socratic tutor loop (below).
- **Play**: games such as tic-tac-toe, pictionary (you draw and Claude guesses, or Claude draws and you guess), and hangman.
- **Answer**: when you just want a direct answer ("just tell me").

### Teach mode (adapted from Jane Street's socratic-tutor skill)
- Asks first whether you want a quick answer or a proper lesson.
- Splits the topic into 4 to 10 sub-skills and runs a 3 to 5 question diagnostic before teaching anything.
- A **skill map card** on the board shows each sub-skill at level 0 to 5 and updates as you go.
- Asks one question at a time and stops. When you're wrong, it asks a narrower question rather than giving the answer, and explains directly only after 2 to 3 misses.
- Is strict: levels are earned over 2 or more independent checks, and there's no flattery. It brings back old sub-skills without warning for spaced review.
- Saves the session state with the board, so a lesson resumes the next day.

### Cards
Sticky note, text, image (Photos or Files), audio (record or import, with a transcript once an agent supports it), video (import and play inline), and file (PDF or other, shown with a preview). Each card has a position, a size and a z-order, and can be moved, resized and deleted. Claude sees cards as part of the board snapshot, plus their text content where they have some.

## Decisions (answered by Claude, owner can overrule)

| # | Question | Decision | Why |
|---|---|---|---|
| D1 | Native or web? | Native Swift, SwiftUI with PencilKit, iPadOS 17 and later | The owner's call. PencilKit gives the Notes and Freeform Pencil feel |
| D2 | How does PenGPT run on the iPad? | A Swift port of `inference/pen.py` (the handwriting path), tested against the Python output token for token. Done: `PenKit`, see ADR 2 | Native, small (5.8 MB model), and testable in the cloud on Linux. A web view would mean shipping a browser runtime for one feature |
| D3 | Where does the API key live? | Pasted once into Settings and kept in the iPad Keychain. Never in code or the repo | One user, one device. No server to run. A spend limit on the key caps the risk |
| D4 | Which model? | `claude-opus-5-5` at low effort by default, with Sonnet 5.5 and Haiku 5.5 selectable in Settings | Teaching quality comes first; low effort keeps replies fast. Cost is about 1 to 2 cents a turn |
| D5 | How does Claude know where things are? | Pen Pad sends a snapshot of the visible board with a faint labelled coordinate grid, and Claude answers in those coordinates. Pen Pad snaps handwriting into the nearest clear space | Image models place things more accurately against a visible grid |
| D6 | How does Claude reply? | Structured JSON actions (write, draw, card, mark, speak, set mode, update skill map), checked against a schema | Predictable to render and to test |
| D7 | Install | Unsigned `.ipa` built by GitHub Actions, shared with AppDrop, signed with the owner's free Apple ID | The owner's call, 2026-11-30 |
| D8 | Build where? | GitHub Actions macOS runners on a public repo | Nothing installed on the owner's Mac, and free minutes |
| D9 | Data | Boards saved as files in the app's Documents folder, visible in the Files app, with an export button | A 7-day reinstall can wipe app data. Files are the backup. Sync is a later ticket |
| D10 | Default hand | `ip5mm` ("Clean print"), with five others in Settings | Changed by Aayush on 2026-11-30 from `wsqyb`. Compared about 30 writers for the launch footage: `ip5mm` reads clearly at video and page sizes and keeps most punctuation, while `wsqyb` misreads words such as "lesson". It still drops some commas and colons, so Claude's short replies should avoid relying on them. |
| D11 | Streaming | Not in v1: one request per turn at effort low, then the actions render in order | Simpler and testable with the mock. Streaming the first action is the next step if first ink takes longer than 4 seconds |
| D12 | Look and feel | Warm paper, floating capsules instead of bars (Liquid Glass on the iOS 26 SDK, a material otherwise), neutral ink tint, terracotta only for Claude, critically damped springs, haptics only on commits | Matches Freeform and FigJam: the board is the app and the chrome floats. One accent colour makes it obvious what Claude did |
| D13 | Claude's presence | A pen nib that breathes while Claude thinks and rides the ink while Claude writes. No dots, no spinner in the bar | Feels like a person writing next to you, not a chat app waiting on a server |
| D14 | Keeping momentum | Focus timer (15, 25, 45 min, no fail state), a faint "What are we working on?" on empty boards, a "pick up where you left off" card with Claude's one-line next step, one question per turn, "smaller" or "?" shrinks the step, and a quiet chime and star when a skill levels up. No streaks, points or notifications | Starting is the hard part; these lower the cost of starting and resuming without adding things to manage |

## Risks

1. **Handwriting legibility.** PenGPT's own tests read 54% of sampled words exactly, against 66% for real ink. Mitigation: greedy sampling (the most legible), a hand picked for clarity, a slider for size, and a setting that falls back to a clean typed font.
2. **Claude's spatial accuracy.** Placing an O in the right tic-tac-toe cell needs good coordinates. Mitigation: the grid overlay (D5), and snapping to detected cells for known games.
3. **Latency.** A turn is snapshot, Claude, then PenGPT. Target: first ink within 4 seconds. Mitigation: stream the reply, start writing the first action while the rest arrives, keep effort low.
4. **Free Apple ID limits.** 7-day expiry and at most 3 free-signed apps. Mitigation: data in Files (D9). Paying $99 a year later needs no code change.

## Success measures

- Write "hello" and get a handwritten reply within 4 seconds, legible at a glance.
- Draw a tic-tac-toe grid, play an X, and Claude plays a legal O in a real cell, 9 games out of 10.
- "Teach me binary search" runs a diagnostic, shows a skill map card, and asks one question at a time.
- A board with ink and one of each card type survives closing and reopening the app.

## Milestones

1. **PenKit:** PenGPT handwriting in Swift, matching Python token for token. Proven on Linux and macOS.
2. **Board:** boards list, infinite PencilKit board, tool picker, saving.
3. **Claude loop:** Settings with the key, snapshot to Claude to JSON actions, handwriting and drawing replies, mock mode for tests.
4. **Modes:** Partner, Teach with the skill map card, Play with tic-tac-toe and pictionary.
5. **Voice:** hold to talk, optional spoken replies.
6. **Cards:** sticky, text, image, audio, video, file.
7. **Ship:** CI build, simulator screenshots, an unsigned `.ipa`, AppDrop link.

## References

- PenGPT, Sam Greydanus: post https://greydanus.github.io/2026/11/12/pengpt/ and code github.com/greydanus/pengpt (Apache-2.0)
- Zain Shah's demo: x.com/zan2434/status/2127169806348775781
- Jane Street, `socratic-tutor` skill: github.com/janestreet/agent_skills
- Canvas ideas: Apple Freeform, tldraw (shapes as typed records, embeds), Excalidraw (hand-drawn style), React Flow (nodes and edges)
