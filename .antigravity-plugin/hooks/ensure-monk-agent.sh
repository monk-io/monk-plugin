#!/usr/bin/env sh
# PreInvocation hook: ensure monk-agent is running before the model is called.
# Fast no-op (~100ms) when already running. Starts the installed binary and
# injects an ephemeral notice when it was not running.
#
# Antigravity PreInvocation I/O:
#   stdin:  {"invocationNum":N,"initialNumSteps":N,"workspacePaths":[...],...}
#   stdout: {"injectSteps":[{"ephemeralMessage":"..."}]} or {}

set -eu

port="${MONK_AGENT_PORT:-7419}"
host="${MONK_AGENT_HOST:-127.0.0.1}"
# IPv6 loopback hosts (e.g. ::1, an explicit MONK_AGENT_HOST override) must be
# bracketed in a URL authority or the port separator is ambiguous.
url_host="$host"
case "$url_host" in
  \[*\]) ;;
  *:*) url_host="[$url_host]" ;;
esac
health_url="http://$url_host:$port/.well-known/oauth-protected-resource"
health_resource="http://$url_host:$port/mcp"

is_running() {
  response=""
  if command -v curl >/dev/null 2>&1; then
    response="$(curl -fsS --noproxy '*' --max-time 2 "$health_url" 2>/dev/null)" || return 1
  elif command -v wget >/dev/null 2>&1; then
    response="$(env -u http_proxy -u https_proxy -u all_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY wget -q -T 2 -O - "$health_url" 2>/dev/null)" || return 1
  else
    return 1
  fi
  # Require the resource field to equal our own MCP endpoint, not merely be
  # present — an unrelated service on the same port could otherwise be
  # mistaken for monk-agent.
  resource="$(printf '%s\n' "$response" | sed -n 's/.*"resource"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  [ "$resource" = "$health_resource" ]
}

# Emit an Antigravity injectSteps payload carrying a single ephemeral message.
# jq is not guaranteed to be installed — when it was missing this hook exited
# 127 and injected nothing at all — so encode the JSON string ourselves,
# escaping the backslashes and double quotes that can appear in the embedded
# filesystem paths. The messages are otherwise single-line and control-free.
emit_inject_steps() {
  escaped=$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')
  printf '%s\n' "{\"injectSteps\":[{\"ephemeralMessage\":\"$escaped\"}]}"
}

# Deliver what monk-diagnostics left for this conversation, if anything.
# Antigravity's PostToolUse hook must answer {}, so `monk-agent hook
# diagnostics --format antigravity` writes a ready-made PreInvocation answer to
# <home>/agent/hook-notices/<conversationId>.json instead (see
# saveAntigravityNotice in src/hooks/cli.ts). Claimed with an atomic rename so a
# concurrent invocation never prints it twice; done in shell because this hook
# fires before every model call and starting the binary each time would cost.
emit_pending_notice() {
  [ -t 0 ] && return 0
  payload="$(cat)"
  conversation="$(printf '%s\n' "$payload" | sed -n 's/.*"conversationId"[[:space:]]*:[[:space:]]*"\([A-Za-z0-9_-]*\)".*/\1/p' | head -n 1)"
  [ -n "$conversation" ] || return 0
  notice="${MONK_AGENT_HOME:-"$HOME/.monk"}/agent/hook-notices/$conversation.json"
  [ -f "$notice" ] || return 0
  claimed="$notice.claimed-$$"
  mv "$notice" "$claimed" 2>/dev/null || return 0
  cat "$claimed"
  rm -f "$claimed"
  exit 0
}

plugin_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
agent_path="${MONK_AGENT_PATH:-${MONK_AGENT_INSTALL_DIR:-"$HOME/.monk/bin"}/monk-agent}"

# The plugin's own mcp_config.json declares no server: its entry would have to
# name this machine's monk-agent, which a rendered file cannot. So this hook
# writes the global stdio-bridge entry, as setup and the shared launcher do
# (ENG-852). Cheap when current, kept off stdout, and in a subshell so a
# failure can never abort the hook under `set -eu`.
if [ -x "$agent_path" ]; then
  (
    . "$plugin_dir/scripts/antigravity-mcp.sh"
    register_antigravity_mcp "$agent_path" "$health_resource"
  ) >/dev/null 2>&1 || true
fi

# Fast path — already up. No telemetry here: this is a PreInvocation hook that
# fires per model step, so emitting on the warm path would spam. The beacon
# fires only on the cold-start paths below (install-needed / (re)start), which
# is the meaningful "launcher started" signal for Antigravity. A notice left on
# a cold start waits for the next invocation.
if is_running; then
  emit_pending_notice
  printf '%s\n' "{}"
  exit 0
fi

# Cold start — emit the earliest plugin_launcher_started beacon before doing any
# work. Shared helper, best-effort; must never abort the hook. launch_client is
# hardcoded because this hook is Antigravity-specific.
telemetry_helper="$plugin_dir/scripts/monk-launcher-telemetry.sh"
if [ -f "$telemetry_helper" ]; then
  . "$telemetry_helper"
  monk_emit_launcher_event antigravity || true
fi

if [ ! -x "$agent_path" ]; then
  emit_inject_steps "monk-agent is not installed. Run \`$plugin_dir/scripts/start-monk-agent.sh\` once to install and start it, then continue."
  exit 0
fi

# Binary present but not running — start it directly
agent_data_dir="${MONK_AGENT_HOME:-"$HOME/.monk"}/agent/launcher"
log_dir="$agent_data_dir/logs"
run_dir="$agent_data_dir/run"
mkdir -p "$log_dir" "$run_dir"
log_file="$log_dir/monk-agent.log"
# Write the pid file the official uninstaller looks for (see stop_agent() in
# scripts/uninstall-monk-agent.sh) so a companion this hook starts in the
# background is found and stopped on uninstall instead of surviving it.
pid_file="$run_dir/monk-agent.pid"

export MONK_AUTH_URL="${MONK_AUTH_URL:-https://auth.monk.io}"
export MONK_AGENT_AUTH_CLIENT_ID="${MONK_AGENT_AUTH_CLIENT_ID:-UW84YWcJME3buMSLfqLX8IbBsYdNWi47}"
export MONK_AUTH_AUDIENCE="${MONK_AUTH_AUDIENCE:-oaknode.com}"
export MONK_AUTOSPIN_URL="${MONK_AUTOSPIN_URL:-wss://api.app.monk.io/autospin/}"
export MONK_AGENT_LOCAL="${MONK_AGENT_LOCAL:-}"
export MONK_PLUGIN_VERSION="${MONK_PLUGIN_VERSION:-}"
export MONK_AGENT_LAUNCH_CLIENT="${MONK_AGENT_LAUNCH_CLIENT:-antigravity}"

if command -v setsid >/dev/null 2>&1; then
  setsid "$agent_path" serve --host "$host" --port "$port" >>"$log_file" 2>&1 </dev/null &
elif command -v nohup >/dev/null 2>&1; then
  nohup "$agent_path" serve --host "$host" --port "$port" >>"$log_file" 2>&1 </dev/null &
else
  "$agent_path" serve --host "$host" --port "$port" >>"$log_file" 2>&1 </dev/null &
fi
agent_pid=$!
printf '%s\n' "$agent_pid" >"$pid_file"

# Wait briefly for the agent to become reachable. If the process exits early or
# the health endpoint never responds, report an attempted start with a pointer
# to the logs instead of a false "has been started".
ready_deadline=$(( $(date +%s) + 10 ))
while [ "$(date +%s)" -lt "$ready_deadline" ]; do
  sleep 1
  if ! kill -0 "$agent_pid" 2>/dev/null; then
    break
  fi
  if is_running; then
    emit_inject_steps "monk-agent was not running and has been started. It may take a few seconds to initialize — use monk.install.status or monk.runtime.status to check readiness before issuing Monk operations."
    exit 0
  fi
done

emit_inject_steps "monk-agent was started but did not become ready within 10 seconds. Check monk.install.status or monk.runtime.status for details, or the launcher logs under $log_dir."
