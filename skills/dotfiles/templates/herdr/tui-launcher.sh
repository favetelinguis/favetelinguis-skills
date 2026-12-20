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
add_entry "bv" "bv" "" "bv"
add_entry "emacs" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
add_entry "pass" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
add_entry "git" "emacsclient -nw" "TERM=${emacs_term}" "emacsclient"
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

cwd=$(herdr pane current ${HERDR_ACTIVE_PANE_ID:+--pane "$HERDR_ACTIVE_PANE_ID"} 2>/dev/null | jq -r '.result.pane.cwd // empty')
[ -n "$cwd" ] || cwd="$PWD"

register_emacs_hook() {
  emacsclient -w 5 -e "(progn (defun herdr/tui-once () (remove-hook 'server-after-make-frame-hook #'herdr/tui-once) (run-at-time 0 nil (lambda (f) (when (frame-live-p f) (with-selected-frame f $1 (delete-other-windows)))) (selected-frame))) (add-hook 'server-after-make-frame-hook #'herdr/tui-once))" >/dev/null
}

case "$name" in
  emacs)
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

pane_id=$(herdr "$@" | jq -r '.result.root_pane.pane_id')

[ -n "$pane_id" ] && [ "$pane_id" != "null" ] || exit 1

herdr pane wait-output "$pane_id" --regex '\S' --timeout 5000 >/dev/null 2>&1 || true
herdr pane run "$pane_id" "$cmd; exit" >/dev/null
