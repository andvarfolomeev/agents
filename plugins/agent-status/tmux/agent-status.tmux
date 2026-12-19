#!/bin/sh
# agent-status: tmux side of the agent-status plugin. Run it from tmux.conf
# (run-shell /path/to/agent-status.tmux) after setting any @agent-status-*
# option below; see ../README.md.

scripts="$(cd "$(dirname "$0")" && pwd)/scripts"

opt() {
  value=$(tmux show -gqv "$1")
  printf '%s' "${value:-$2}"
}

# prefix + key: agent picker; prefix + next key: the agent that needs you most
# (display-popup doesn't expand formats in its command; run-shell does)
tmux bind "$(opt @agent-status-picker-key a)" \
  run -b "tmux display-popup -c '#{client_name}' -E -B -w 90% -h 85% \"'$scripts/picker.sh' '#{client_name}'\""
tmux bind "$(opt @agent-status-next-key A)" \
  run -b "'$scripts/next.sh' '#{client_name}' '#{pane_id}'"

# A finished agent stops asking for you once its pane is on screen. Fixed
# array index: re-sourcing tmux.conf replaces the hook instead of adding one.
for hook in pane-focus-in window-pane-changed session-window-changed client-session-changed; do
  tmux set-hook -g "$hook[7501]" "run -b \"'$scripts/seen.sh' '#{pane_id}'\""
done

# Tab marker for the most urgent agent in a window; put #{E:@agent-status-marker}
# into window-status-format and window-status-current-format. Icons are tmux
# formats (styles allowed) but must not contain commas.
blocked_icon=$(opt @agent-status-blocked-icon ' #[fg=yellow]●')
error_icon=$(opt @agent-status-error-icon ' #[fg=red]●')
done_icon=$(opt @agent-status-done-icon ' #[fg=green]●')
working_icon=$(opt @agent-status-working-icon ' ○')
states='#{P:#{@agent_state} }'
tmux set -g @agent-status-marker \
  "#{?#{m:*blocked*,$states},$blocked_icon,#{?#{m:*error*,$states},$error_icon,#{?#{m:*done*,$states},$done_icon,#{?#{m:*working*,$states},$working_icon,}}}}"
