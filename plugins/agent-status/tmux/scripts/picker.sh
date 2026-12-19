#!/bin/sh
# picker.sh CLIENT: pick an agent pane with fzf (preview = its screen) and
# switch CLIENT to it. Runs inside a display-popup.

. "$(dirname "$0")/lib.sh"

client=$1

list=$(agents_list)
if [ -z "$list" ]; then
  tmux display -c "$client" 'agent-status: no agents'
  exit 0
fi

# Column 1 (pane id) stays hidden; fzf shows the rest
pane=$(
  printf '%s\n' "$list" |
    awk -F "$TAB" -v now="$(date +%s)" -v home="$HOME" '
      function age(s, d) {
        if (s == "") return ""
        d = now - s
        return d < 60 ? d "s" : d < 3600 ? int(d / 60) "m" : d < 86400 ? int(d / 3600) "h" : int(d / 86400) "d"
      }
      {
        color = $2 == "blocked" ? 33 : $2 == "error" ? 31 : $2 == "done" ? 32 : $2 == "working" ? 34 : 90
        path = $8
        if (index(path, home) == 1) path = "~" substr(path, length(home) + 1)
        printf "%s\t\033[%sm● %-7s\033[0m  %-6s %4s  %s:%s %s  \033[90m%s\033[0m\n",
          $1, color, $2, $3, age($4), $5, $6, $7, path
      }' |
    fzf --ansi --no-sort --reverse --delimiter "$TAB" --with-nth 2.. \
      --prompt 'agents> ' \
      --preview 'tmux capture-pane -ep -t {1}' \
      --preview-window 'right,55%,follow' |
    cut -f1
)

[ -n "$pane" ] && tmux switch-client -c "$client" -t "$pane"
exit 0
