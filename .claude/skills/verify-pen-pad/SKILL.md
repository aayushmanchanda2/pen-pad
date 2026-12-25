---
name: verify-pen-pad
description: Prove a Pen Pad change works and try to break it. Runs the handwriting engine's tests on Linux or a Mac, and the iPad app in the simulator on a Mac or in CI. Use before calling any change to App/ or PenKit/ done.
---

# Verify Pen Pad

Two parts, and only one of them runs in a cloud session.

| Part | Where it runs | What it proves |
|---|---|---|
| `PenKit/` (turns text into handwriting) | Linux or Mac | The ink matches PenGPT's own output, and odd text doesn't crash it |
| `App/` (the iPad app) | A Mac with Xcode, or CI | The board, the buttons and a full turn with a mock Claude |

## 1. The handwriting engine

```sh
docker run --rm -v "$PWD/PenKit":/src -w /src swift:6.1-noble swift test -c release
```

If Docker isn't running in a cloud session, start it with `setsid nohup dockerd >/tmp/dockerd.log 2>&1 &`. `BreakTests.swift` is the part that tries to break it: nothing to write, emoji, other scripts, control characters, a 500-letter word, a writer that doesn't exist. Add a case for any text that has gone wrong on a real board.

Read the `NOT WRITTEN` lines as well as the totals. The model can't write some words, and `layout` then leaves them out of the line with no sign on the board that a word is missing. Known on 25 Dec 2026: Hindi, and a 500-letter word.

## 2. The app

On a Mac:

```sh
cd App && xcodegen generate && cd ..
xcodebuild test -project App/PenPad.xcodeproj -scheme PenPad -destination "id=$(python3 .github/scripts/pick_simulator.py)"
```

`-mockClaude` is on in these tests, so nothing calls Claude or spends money. With no Mac, push the branch: CI runs the same tests and puts the screenshots on the `ci-screenshots` branch. That push also replaces the "latest" test build people install, so for a change that isn't code put `[skip ci]` in the commit message.

Look at the screenshots. The tests only check that the buttons are there and no error banner shows; they can't see ink on top of other ink.

## 3. Try to break your change

In the simulator or on the iPad, pick what fits: no connection when Send is pressed, a wrong API key, Send pressed twice, Send with an empty board, a very full board, turning the iPad mid-reply, Split View at its narrowest, leaving the board while Claude is writing, the largest text size. If a case can be scripted, add it to `App/PenPadUITests/`.

## 4. Say what you ran

Paste the test totals and name the screenshots you looked at. If you could not run the app, say "app not run" in those words: a green PenKit run says nothing about the board.
