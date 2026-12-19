#!/bin/sh
# picker.sh CLIENT: pick an agent pane with fzf (preview = its screen) and
# switch CLIENT to it. Runs inside a borderless display-popup.

. "$(dirname "$0")/lib.sh"

client=$1

list=$(agents_list)
if [ -z "$list" ]; then
  tmux display -c "$client" 'agent-status: no agents'
  exit 0
fi

# One line per agent: hidden pane id, then
#   ● state  app  age  title  session:window  path
# The title is what the agent set (Claude: the conversation topic) minus its
# status glyph, or the window name while it is a default (hostname, the path).
# Byte-wise (LC_ALL=C): the glyphs are matched by their UTF-8 bytes.
pane=$(
  printf '%s\n' "$list" |
    LC_ALL=C awk -F "$TAB" -v now="$(date +%s)" -v home="$HOME" \
      -v host="$(tmux display -p '#{host}')" -v host_short="$(tmux display -p '#{host_short}')" '
      function age(s, d) {
        if (s == "") return ""
        d = now - s
        return d < 60 ? d "s" : d < 3600 ? int(d / 60) "m" : d < 86400 ? int(d / 3600) "h" : int(d / 86400) "d"
      }
      function title(t, path, g) {
        if (t == "" || t == host || t == host_short || t == path || t == $8) return $7
        # Claude: "✳ topic" when idle, a braille spinner while working
        g = substr(t, 1, 3)
        if (substr(t, 4, 1) == " " && (g == "\342\234\263" || (g >= "\342\240\200" && g <= "\342\243\277")))
          t = substr(t, 5)
        return t
      }
      {
        color = $2 == "blocked" ? "33" : $2 == "error" ? "31" : $2 == "done" ? "32" : $2 == "working" ? "34" : "37"
        path = $8
        if (index(path, home) == 1) path = "~" substr(path, length(home) + 1)
        printf "%s\t\033[%sm● %-7s\033[0m  %-6s %4s  \033[1m%s\033[0m  \033[2m%s:%s  %s\033[0m\n",
          $1, color, $2, $3, age($4), title($9, path), $5, $6, path
      }' |
    fzf --ansi --no-sort --reverse --height 100% \
      --border rounded --border-label ' agents ' \
      --delimiter "$TAB" --with-nth 2.. --prompt '> ' \
      --preview 'tmux capture-pane -ep -t {1}' \
      --preview-window 'down,65%,follow,border-top' |
    cut -f1
)

[ -n "$pane" ] && tmux switch-client -c "$client" -t "$pane"
exit 0
