#!/usr/bin/env zsh

setopt pipe_fail

zoptions="${0:A:h:h}/shell/zoptions"
[[ -r $zoptions ]] || { print -u2 -- "FAIL: missing $zoptions"; exit 1; }
zsh -n -- "$zoptions" || exit 1

tmpdir=$(mktemp -d) || exit 1
[[ -n $tmpdir && -d $tmpdir ]] || exit 1
trap 'rm -rf -- "$tmpdir"' EXIT INT TERM

run_case() {
  local term_name="$1" test_home="$tmpdir/home-$1"
  mkdir -p -- "$test_home" || return 1

  env -i HOME="$test_home" ZDOTDIR="$test_home" PATH="$PATH" TERM="$term_name" ZOPTIONS="$zoptions" \
    zsh -f -c '
      fail=0
      check() {
        local out
        if [[ -n $1 ]]; then out=$(bindkey -M "$1" -- "$2"); else out=$(bindkey -- "$2"); fi
        [[ ${out##* } == "$3" ]] && return
        print -u2 -- "FAIL [$TERM] ${1:-main} ${(V)2}: expected=$3 got=${out##* }"
        (( fail++ ))
      }

      key="keep"; bind_key() { print -r -- "keep"; }
      source "$ZOPTIONS"
      source "$ZOPTIONS"

      [[ $key == "keep" && "$(bind_key)" == "keep" ]] || { print -u2 -- "FAIL [$TERM]: clobbered user name"; (( fail++ )); }
      (( ${+cap} || ${+seq} || ${+widget} || ${+kbs} )) && { print -u2 -- "FAIL [$TERM]: leaked local"; (( fail++ )); }

      for k w in \
        "^[[A" history-search-backward "^[OA" history-search-backward \
        "^[[B" history-search-forward  "^[OB" history-search-forward  \
        "^[[C" forward-char            "^[OC" forward-char            \
        "^[[D" backward-char           "^[OD" backward-char           \
        "^[[H" beginning-of-line       "^[OH" beginning-of-line       \
        "^[[1~" beginning-of-line      "^[[7~" beginning-of-line      \
        "^[[F" end-of-line             "^[OF" end-of-line             \
        "^[[4~" end-of-line            "^[[8~" end-of-line            \
        "^[[2~" overwrite-mode         "^[[3~" delete-char            \
        "^[[5~" beginning-of-buffer-or-history "^[[6~" end-of-buffer-or-history \
        "^?" backward-delete-char      "^H" backward-delete-char      \
        "^J" accept-line               "^K" kill-line                 \
        "^L" clear-screen              \
        "^I" _omarchy-route-complete-or-expand "^[[Z" reverse-menu-complete; do
        check "" "$k" "$w"
      done
      check menuselect "^[[Z" reverse-menu-complete

      if [[ $TERM == ansi ]]; then
        check "" "^[[L" overwrite-mode
      fi

      (( fail == 0 ))
    '
}

rc=0
for term_name in xterm-256color dumb ansi xterm-sco xterm-xf86-v33 wy60 tvi912c; do
  run_case "$term_name" || rc=1
done
exit $rc
