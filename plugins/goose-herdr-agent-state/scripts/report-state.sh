#!/usr/bin/env bash
# Report goose lifecycle state and session identity to the Herdr pane that
# hosts this goose session.
#
# Usage: report-state.sh <working|idle|blocked|unknown|release>
#
# goose writes a JSON payload to this script's stdin on every hook event. That
# payload always includes the event name and the current session id, so this
# script forwards three things to Herdr (or to a small on-disk record):
#
#   1. On SessionStart, the session identity via `herdr pane report-agent-session`
#      so Herdr can persist a resumeable session reference for the pane.
#   2. On SessionStart, a restore record under ~/.local/state/goose-herdr so the
#      `goose-herdr restore` command can relaunch goose after a Herdr restart
#      (Herdr only auto-resumes agents it has an official integration for).
#   3. On every event, the lifecycle state via `herdr pane report-agent`.
#
# This is a no-op outside Herdr. Inside a Herdr-managed pane it forwards the
# requested state through the `herdr pane` CLI so Herdr's sidebar can show goose
# as idle/working instead of relying on screen heuristics.

set -u

# Only act when goose is running inside a Herdr-managed pane.
[ "${HERDR_ENV:-}" = "1" ] || exit 0

# Herdr injects the caller's pane id and binary path into managed panes.
pane_id="${HERDR_PANE_ID:-}"
[ -n "$pane_id" ] || exit 0

herdr_bin="${HERDR_BIN_PATH:-}"
[ -n "$herdr_bin" ] && [ -x "$herdr_bin" ] || herdr_bin="herdr"

state="${1:-idle}"
source_id="custom:goose-herdr"
agent_label="goose"

# Read the hook event payload goose writes to stdin (may be empty on old
# goose versions or when invoked manually).
payload="$(cat 2>/dev/null || true)"
event="$(printf '%s' "$payload" | jq -r '.event // empty' 2>/dev/null || true)"
session_id="$(printf '%s' "$payload" | jq -r '.session_id // empty' 2>/dev/null || true)"

session_id_args=()
if [ -n "$session_id" ]; then
  session_id_args+=(--agent-session-id "$session_id")
fi

# Record the session identity so `goose-herdr restore` can relaunch goose in
# this pane after a Herdr server restart. Per-pane files avoid a shared-file
# race when several goose sessions start at once.
write_restore_record() {
  state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/goose-herdr/restore"
  mkdir -p "$state_dir" 2>/dev/null || return 0

  safe_pane_id="${pane_id//:/_}"
  record_file="$state_dir/${safe_pane_id}.json"
  now="$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || true)"

  jq -n \
    --arg pane_id "$pane_id" \
    --arg agent "$agent_label" \
    --arg session_id "$session_id" \
    --arg cwd "${PWD:-}" \
    --arg updated_at "$now" \
    '{pane_id:$pane_id, agent:$agent, session_id:$session_id, cwd:$cwd, updated_at:$updated_at}' \
    > "$record_file" 2>/dev/null || return 0
}

case "$state" in
  release)
    "$herdr_bin" pane release-agent "$pane_id" \
      --source "$source_id" --agent "$agent_label"
    ;;
  working|idle|blocked|unknown)
    # Register the session identity once a session starts so Herdr records a
    # session reference for the pane (the prerequisite for a later resume).
    if [ "$event" = "SessionStart" ] && [ -n "$session_id" ]; then
      "$herdr_bin" pane report-agent-session "$pane_id" \
        --source "$source_id" --agent "$agent_label" \
        --agent-session-id "$session_id"
      write_restore_record
    fi

    "$herdr_bin" pane report-agent "$pane_id" \
      --source "$source_id" --agent "$agent_label" --state "$state" \
      "${session_id_args[@]}"
    ;;
  *)
    exit 0
    ;;
esac
