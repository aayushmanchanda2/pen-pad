# 5. Build on GitHub Actions, install with AppDrop

Date: 2026-11-30. Status: accepted (owner's call).

The owner's Mac has little free space, so nothing is built there. GitHub Actions on `macos-latest` generates the Xcode project with XcodeGen, runs PenKit tests and UI tests on the iPad simulator, saves screenshots, and builds an unsigned `.ipa` (`CODE_SIGNING_ALLOWED=NO`). The owner installs it with AppDrop and a free Apple ID: apps signed this way expire after 7 days and need a reinstall, so boards are saved as files the Files app can see (D9 in the PRD).
