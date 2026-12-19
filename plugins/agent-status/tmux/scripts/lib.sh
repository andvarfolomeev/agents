# Shared by the agent-status tmux scripts; source it, don't run it.

TAB=$(printf '\t')

# One line per pane that has an agent state, the ones that need you first
# (blocked, error, done, working, idle), the latest change first within each:
# pane_id state app since session window_index window_name path title
agents_list() {
  tmux list-panes -a -F "#{pane_id}$TAB#{@agent_state}$TAB#{@agent_app}$TAB#{@agent_since}$TAB#{session_name}$TAB#{window_index}$TAB#{window_name}$TAB#{pane_current_path}$TAB#{pane_title}" |
    awk -F "$TAB" -v OFS="$TAB" '
      function rank(s) {
        return s == "blocked" ? 0 : s == "error" ? 1 : s == "done" ? 2 : s == "working" ? 3 : 4
      }
      $2 != "" { print rank($2), $0 }' |
    sort -t "$TAB" -k1,1n -k5,5nr |
    cut -f2-
}

# States that ask for you; the rest are working or idle
agents_need_you() {
  case $1 in blocked | error | done) return 0 ;; *) return 1 ;; esac
}

# Pane options don't redraw the status line on their own
agents_refresh() {
  tmux list-clients -F '#{client_name}' | while IFS= read -r client; do
    tmux refresh-client -S -t "$client"
  done
}
