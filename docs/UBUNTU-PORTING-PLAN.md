# Ubuntu support plan

This document describes the Ubuntu desktop release work for KiteStudio. It is a design and implementation checklist, not a claim that Ubuntu packaging has already been completed.

## Goal

Ship KiteStudio as a reliable Ubuntu desktop application while keeping the existing Python editor server, browser UI, HyperFrames project model, and render pipeline.

## Recommended approach

Keep the existing Python + JavaScript application. Add a small native desktop shell only if a native window is required (recommended: Tauri 2 with the existing local UI, subject to a prototype of process lifecycle and WebView compatibility). Do not rewrite the editor in Qt or Electron as a first step.

Support targets:
- Ubuntu 24.04 LTS x86_64 as the first supported release.
- Ubuntu 22.04 LTS x86_64 as a compatibility target after dependency testing.
- Ubuntu 26.04 LTS only after it is released and validated in CI.
- AppImage and .deb packages; optionally Flatpak later.

## Work packages

### 1. Audit and dependency detection
- Inventory Python, Node.js, FFmpeg, Chrome/Chromium and HyperFrames requirements.
- Define a supported FFmpeg and Node.js version range; currently package.json requires Node.js >=22.
- Detect missing tools and display actionable install instructions.
- Never install system packages silently or run commands with sudo without explicit user consent.
- Validate paths containing spaces and non-ASCII characters.

### 2. Linux desktop behavior
- Add Linux-specific process management and signal handling.
- Start the backend bound to 127.0.0.1 only, use an ephemeral or safely selected port, and pass the chosen port/token to the UI.
- Ensure child processes are terminated on app exit and orphaned render processes can be recovered safely.
- Add a .desktop launcher, icon, MIME association (optional), and correct XDG paths.
- Store app cache/config in XDG-compliant locations while preserving the current KITESTUDIO_HOME override.
- Verify Linux file permissions, executable bits, case-sensitive paths and atomic file replacement.

### 3. Browser and rendering
- Prefer system Chromium/Chrome with explicit detection; document supported browser package names.
- Verify Playwright Core can launch the selected browser on Ubuntu and provide clear diagnostics when browser libraries are missing.
- Test HyperFrames rendering using the project-pinned HyperFrames version and FFmpeg.
- Keep preview/render parity tests.

### 4. Packaging
- Produce AppImage and .deb artifacts from CI.
- Bundle application-owned Python/JS assets; avoid bundling system FFmpeg/Chromium initially unless licensing, update, and size implications are resolved.
- Include dependency checks and a first-run setup screen.
- Sign/checksum published artifacts and attach Linux release notes.

### 5. CI and release testing
- Add Ubuntu 24.04 to GitHub Actions first; retain macOS and Windows jobs.
- Test a clean install, app launch, project discovery, editing, preview, render, stop/cancel, restart recovery, and uninstall.
- Run unit/UI tests and the preview-vs-render visual parity suite.
- Test both X11 and Wayland sessions where practical.

## Important security requirements
- Keep the backend loopback-only; never expose it to the LAN by default.
- Add an unpredictable per-launch session token and validate it on state-changing endpoints.
- Restrict project file access to user-selected/approved project folders.
- Protect against path traversal and symlink escapes on project and asset paths.
- Bind browser UI requests to the local app session and use appropriate origin/CSRF checks.
- Do not open untrusted HyperFrames projects without a clear warning: project HTML can execute scripts.
- Do not claim that loopback binding alone makes arbitrary local web endpoints safe.

## Acceptance criteria
- A clean Ubuntu 24.04 machine can install the .deb or launch AppImage without manual source edits.
- Missing Node.js, FFmpeg or browser dependencies are detected with clear help.
- User can open a HyperFrames project, edit it, preview it and render it.
- Original project files remain unchanged except KiteStudio's documented edits/history/output files.
- Closing the app does not leave unwanted server, browser or render processes behind.
- Automated tests pass, including preview/render comparison.
- README includes accurate Linux install, troubleshooting and uninstall instructions.

## First implementation milestone
1. Add Linux CI job and run existing test suite.
2. Fix Linux-specific failures found by the test run.
3. Add a Linux desktop launcher and XDG paths.
4. Add AppImage/.deb packaging.
5. Prototype native shell and decide whether to ship it, based on usability and reliable process lifecycle.
