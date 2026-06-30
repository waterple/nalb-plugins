#!/usr/bin/env bash
# Consult the local Codex (GPT) CLI non-interactively and print its answer.
#
# Wraps `codex exec` with the flags required for safe, headless consultation:
# empty stdin (</dev/null prevents the stdin-wait hang), read-only sandbox,
# no approval prompts, ephemeral session. Prints only Codex's final message.
#
# Usage: codex-consult.sh "<prompt>" [model]
set -euo pipefail

PROMPT="${1:?usage: codex-consult.sh \"<prompt>\" [model]}"
MODEL="${2:-}"

ans="$(mktemp)"
trap 'rm -f "$ans"' EXIT

args=(exec --skip-git-repo-check -s read-only -c approval_policy=never --ephemeral -o "$ans")
[ -n "$MODEL" ] && args+=(-m "$MODEL")
args+=("$PROMPT")

# </dev/null gives empty stdin — REQUIRED or codex blocks waiting on stdin.
codex "${args[@]}" </dev/null >/dev/null 2>&1 || true

if [ -s "$ans" ]; then
  cat "$ans"
else
  echo "codex returned no answer (check: codex doctor)" >&2
  exit 1
fi
