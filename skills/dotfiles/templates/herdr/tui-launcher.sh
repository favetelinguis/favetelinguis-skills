#!/usr/bin/env sh
set -eu

emacs_term="${TERM:-xterm-256color}"
if infocmp xterm-direct >/dev/null 2>&1; then
  emacs_term="xterm-direct"
fi

entries=""
add_entry() {
  name="$1"
  cmd="$2"
  extra_env="${3:-}"
  bin="$4"
  if command -v "$bin" >/dev/null 2>&1; then
    entries="${entries}${name}	${cmd}	${extra_env}
"
  fi
}

add_entry "netpala" "netpala" "" "netpala"
add_entry "bluetui" "bluetui" "" "bluetui"
add_entry "wiremix" "wiremix" "" "wiremix"
add_entry "btop" "btop" "" "btop"
add_entry "k9s" "k9s" "" "k9s"
add_entry "talosctl" "talosctl dashboard" "" "talosctl"
bv_cmd="bv"
if [ -x "$HOME/.local/share/bv-editor/emacs" ]; then
  bv_cmd='PATH="$HOME/.local/share/bv-editor:$PATH" EDITOR=emacs bv'
fi
add_entry "issues" "$bv_cmd" "NO_COLOR=1" "bv"
add_entry "voxtype" "voxtype configure" "" "voxtype"
add_entry "editor" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
add_entry "pass" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
add_entry "git" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
add_entry "diff" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
add_entry "agenda" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
add_entry "journal" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"

[ -n "$entries" ] || exit 0

choice=$(printf '%s' "$entries" | fzf \
  --prompt='TUI > ' \
  --layout=reverse \
  --delimiter='	' \
  --with-nth=1 \
  --color='bg:#fbf7f0,fg:#000000,hl:#0031a9,bg+:#dfd5cf,fg+:#000000,hl+:#0031a9,prompt:#0031a9,pointer:#d00000,marker:#721045,info:#595959,spinner:#005e8b,border:#9f9690,gutter:#fbf7f0') || exit 0

[ -n "$choice" ] || exit 0

tab=$(printf '\t')
IFS="$tab" read -r name cmd extra_env <<EOF
$choice
EOF

pane_json=$(herdr pane current ${HERDR_ACTIVE_PANE_ID:+--pane "$HERDR_ACTIVE_PANE_ID"} 2>/dev/null || true)
cwd=$(printf '%s' "$pane_json" | jq -r '.result.pane.cwd // empty')
origin_ws=$(printf '%s' "$pane_json" | jq -r '.result.pane.workspace_id // empty')
origin_tab=$(printf '%s' "$pane_json" | jq -r '.result.pane.tab_id // empty')
[ -n "$cwd" ] || cwd="$PWD"
[ -n "$origin_ws" ] || origin_ws="${HERDR_WORKSPACE_ID:-}"
[ -n "$origin_tab" ] || origin_tab="${HERDR_TAB_ID:-}"

register_emacs_hook() {
  emacsclient -w 5 -e "(progn (defun herdr/tui-once () (remove-hook 'server-after-make-frame-hook #'herdr/tui-once) (run-at-time 0 nil (lambda (f) (when (frame-live-p f) (with-selected-frame f $1 (delete-other-windows)))) (selected-frame))) (add-hook 'server-after-make-frame-hook #'herdr/tui-once))" >/dev/null
}

case "$name" in
  editor)
    elisp_cwd=$(printf '%s' "$cwd" | sed 's/\\/\\\\/g; s/"/\\"/g')
    register_emacs_hook "(dired \"$elisp_cwd\")"
    ;;
  pass)
    register_emacs_hook "(pass)"
    ;;
  git)
    elisp_cwd=$(printf '%s' "$cwd" | sed 's/\\/\\\\/g; s/"/\\"/g')
    register_emacs_hook "(magit-status \"$elisp_cwd\")"
    ;;
  diff)
    elisp_cwd=$(printf '%s' "$cwd" | sed 's/\\/\\\\/g; s/"/\\"/g')
    register_emacs_hook "(my/magit-diff-working-tree \"$elisp_cwd\")"
    ;;
  agenda)
    register_emacs_hook "(my/org-agenda-with-todos)"
    ;;
  journal)
    register_emacs_hook "(denote-journal-new-or-existing-entry)"
    ;;
esac

set -- tab create --label "$name" --focus
[ -n "$cwd" ] && set -- "$@" --cwd "$cwd"
[ -n "${extra_env:-}" ] && set -- "$@" --env "$extra_env"

created_json=$(herdr "$@")
new_tab_id=$(printf '%s' "$created_json" | jq -r '.result.tab.tab_id // empty')
pane_id=$(printf '%s' "$created_json" | jq -r '.result.root_pane.pane_id // empty')

[ -n "$pane_id" ] && [ "$pane_id" != "null" ] || exit 1

if [ -n "$new_tab_id" ] && [ -n "$origin_tab" ] && [ -n "$origin_ws" ] && command -v python3 >/dev/null 2>&1; then
  move_idx=$(herdr tab list --workspace "$origin_ws" 2>/dev/null | jq -r --arg origin "$origin_tab" --arg new "$new_tab_id" '
    (.result.tabs // []) as $tabs
    | ($tabs | map(.tab_id) | index($origin)) as $oi
    | ($tabs | map(.tab_id) | index($new)) as $ni
    | if $oi != null and $ni != null and ($oi + 1) < $ni then ($oi + 1) else empty end
  ')
  sock_path="${HERDR_SOCKET_PATH:-${XDG_CONFIG_HOME:-$HOME/.config}/herdr/herdr.sock}"
  if [ -n "$move_idx" ] && [ -S "$sock_path" ]; then
    python3 - "$sock_path" "$new_tab_id" "$move_idx" <<'PY' >/dev/null 2>&1 || true
import json, socket, sys

sock_path, tab_id, insert_index = sys.argv[1], sys.argv[2], int(sys.argv[3])
with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
    s.settimeout(2)
    s.connect(sock_path)
    req = {
        "id": "tui-launcher:tab:move",
        "method": "tab.move",
        "params": {"tab_id": tab_id, "insert_index": insert_index},
    }
    s.sendall((json.dumps(req) + "\n").encode())
    s.recv(4096)
PY
  fi
fi

herdr pane wait-output "$pane_id" --regex '\S' --timeout 5000 >/dev/null 2>&1 || true
herdr pane run "$pane_id" "$cmd; exit" >/dev/null
