# 3. The app calls the Claude API directly, with a key in the Keychain

Date: 2026-11-30. Status: accepted (owner can overrule).

One user and one device, so there is no server. The owner pastes an Anthropic API key once into Settings. It is stored in the iPad Keychain and never in code, the repo, logs or board files. A spend limit on the key in the Anthropic console caps the risk. A proxy (for example the Vercel function that Mikey uses) can replace this later without changing the board.

Default model `claude-opus-5-5` at `effort: low`, with Sonnet 5.5 and Haiku 5.5 selectable in Settings.
