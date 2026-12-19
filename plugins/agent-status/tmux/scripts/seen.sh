#!/bin/sh
# seen.sh PANE: PANE came on screen, so a finished (or failed) agent in it
# no longer needs you. tmux hooks call it on every pane, window, session
# and focus change.

. "$(dirname "$0")/lib.sh"

pane=$1

case $(tmux display -p -t "$pane" '#{@agent_state}' 2>/dev/null) in
  done | error)
    tmux set -p -t "$pane" @agent_state idle
    agents_refresh
    ;;
esac
