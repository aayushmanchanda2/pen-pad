# Threat model

Who can reach Pen Pad, what we protect, who we defend against, and what we accept. Use it to size a security change: a defence against something in "Not defended" needs the owner's yes first. It describes the app in pull request #1, which isn't merged yet. "(assumed)" marks a line nobody has confirmed.

**Who can reach it.** One person, on their own iPad. There is no server, no account and no sharing, so nobody can reach the app over a network. The repo and its builds are public.

**What needs protecting, worst loss first:**

1. The Anthropic API key. It can spend money.
2. The boards: whatever the person writes, says or imports.
3. The public repo and the build people download from it.

**Who we defend against:**

- **Anyone reading the public repo.** No keys, no install links and nothing private about the owner in code, issues, screenshots or test data.
- **Someone who gets a backup or a copy of the board files.** The key lives only in the Keychain, readable on this device only, never in settings, board files or logs. A spend limit on the key caps a leak.
- **Words inside an imported image or file.** Claude may read text that gives it orders. Its reply can only write, draw, add a sticky note or mark the board, so the worst case is odd ink. Keep it that way: an action that sends, deletes, opens a link or reads another app needs a new look at this page.

**What leaves the iPad.** Each turn sends a picture of the visible board, its text and recent turns to Anthropic. Speech is turned into text on the device where the iPad supports it; otherwise Apple's servers do it.

**Not defended, on purpose:**

- Someone holding the unlocked iPad. Boards are plain files in the Files app, so that a 7-day reinstall can't lose them.
- Someone who controls the owner's Apple, GitHub or Anthropic account (assumed).

**Known gap, not accepted:** a push to any `claude/` branch that has the CI workflow replaces the public "latest" build. Publish only from `main` before anyone else installs it.

Written 25 December 2026 from the code at 746dbcd.
