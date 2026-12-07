#!/usr/bin/env bash
# PostToolUse hook: format the .rs file Claude just edited or wrote with the
# project's own rustfmt setup, so formatting never needs a separate pass.
#   toolchain: RUSTFMT_TOOLCHAIN from the project Makefile; else nightly when
#              rustfmt.toml enables unstable features; else the default one.
#   edition:   the nearest `edition = "..."` in a Cargo.toml above the file.
# Never blocks the edit: failures are ignored.
set -u
file=$(jq -r '.tool_input.file_path // empty')
case "$file" in *.rs) ;; *) exit 0 ;; esac
[ -f "$file" ] || exit 0
root=${CLAUDE_PROJECT_DIR:-$PWD}

toolchain=$(sed -n 's/^RUSTFMT_TOOLCHAIN *:\{0,1\}= *//p' "$root/Makefile" 2>/dev/null | head -n1)
if [ -z "$toolchain" ] && grep -qs '^unstable_features *= *true' "$root/rustfmt.toml" "$root/.rustfmt.toml"; then
    toolchain=nightly
fi

edition=
dir=$(dirname -- "$file")
while [ -z "$edition" ]; do
    edition=$(sed -n 's/^edition *= *"\([0-9]*\)".*/\1/p' "$dir/Cargo.toml" 2>/dev/null | head -n1)
    [ "$dir" = "$root" ] || [ "$dir" = / ] && break
    dir=$(dirname -- "$dir")
done

args=(--edition "${edition:-2021}")
if [ -n "$toolchain" ]; then
    args=(+"$toolchain" "${args[@]}" --config skip_children=true)
fi
rustfmt "${args[@]}" "$file" >/dev/null 2>&1 || true
exit 0
