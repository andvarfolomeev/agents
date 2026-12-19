#!/bin/sh
# next.sh CLIENT CURRENT_PANE: switch CLIENT to the agent that needs you
# most (blocked, then error, then done), other than the pane it is on.

. "$(dirname "$0")/lib.sh"

client=$1
current=$2

pane=$(agents_list | while IFS="$TAB" read -r id state _; do
  if [ "$id" != "$current" ] && agents_need_you "$state"; then
    echo "$id"
    break
  fi
done)

if [ -z "$pane" ]; then
  tmux display -c "$client" 'agent-status: no agent needs you'
else
  tmux switch-client -c "$client" -t "$pane"
fi
