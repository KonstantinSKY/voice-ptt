# Voice PTT

Entry point for coding agents. Codex reads this file; Claude reads it through
the `CLAUDE.md` link.

## Project

Push-to-talk dictation in Rust (edition 2021): hold a hotkey, speak, and the
transcription (OpenAI Whisper `whisper-1`) is typed into the focused window,
through `xdotool` on Linux X11 and `osascript` on macOS. **Public repository.**

- `src/`: `main.rs`, `audio.rs` (cpal capture), `api.rs` (transcription
  client), `injector.rs` (text injection), `config.rs` (TOML config).
- `config.toml`: sample configuration. `DEVLOG.md`: dated development log.

## Commands

No Makefile; use cargo: `cargo build`, `cargo test`,
`cargo clippy --all-targets`, `cargo fmt`.

## Rules

- Public repository: never commit API keys, personal paths or private notes.
- Commit directly to `main`; push only when asked.
