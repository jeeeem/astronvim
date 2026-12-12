#!/bin/sh
# Live UI check in a real Rex pane (what the headless check can't see). Run from a Rex terminal:
#   sh scripts/check-ui.sh
# Opens nvim in a pane to the right, drives it with keys, reads the screen back, closes the pane.
# Prints PASS/FAIL per check, exits 1 on failure, and leaves a screenshot of the dashboard.
[ -n "$REX_BLOCK" ] || { echo "run this inside a Rex terminal (REX_BLOCK is unset)"; exit 2; }

out=$(mktemp -d)
printf 'version = 1\n-- remove version here\n' > "$out/star.txt"
fails=0
check() { # name, command that must succeed
  if eval "$2"; then echo "PASS  $1"; else echo "FAIL  $1"; fails=$((fails + 1)); fi
}

B=$(rex split -b "$REX_BLOCK" --split=right --ratio 50 --json -- env NVIM_APPNAME=astronvim nvim |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["block_ids"][0])')
screen() { rex capture -b "$B" --trim; }
status() { screen | grep -v '^[[:space:]]*$' | tail -1; }
sleep 4

screen > "$out/dashboard.txt"
{ printf '<html><body style="margin:0;background:#232136"><div style="font-family:Menlo,monospace;font-size:13px;line-height:1.0">'
  rex capture -b "$B" --format=html; printf '</div></body></html>'; } > "$out/dashboard.html"
check "dashboard renders"            'grep -q "Neovim loaded" "$out/dashboard.txt"'
check "dashboard shows the menu"     'grep -q "New File" "$out/dashboard.txt"'
check "no error on startup"          '! grep -qi "error" "$out/dashboard.txt"'

rex send -b "$B" 'n'; sleep 1
check "dashboard n opens a buffer"   'screen | grep -q Untitled'

rex send -b "$B" ":e $out/star.txt"; rex send-key -b "$B" Enter; sleep 1
rex send -b "$B" 'gg06l*'; sleep 1
check "* lands on same column (2:17)" 'status | grep -q "2:17"'

rex send -b "$B" 'gg0Q*Q'; sleep 1
check "statusline shows cursors"     'status | grep -q "2 cursors"'
rex send-key -b "$B" Escape; sleep 1
check "<Esc> clears cursors"         '! status | grep -q cursors'

rex send -b "$B" ':vsplit'; rex send-key -b "$B" Enter; sleep 1
check ":vsplit shows a separator"    'screen | grep -q "┃"'

rex send -b "$B" ':qa!'; rex send-key -b "$B" Enter
rex wait "$B" >/dev/null 2>&1
rex block close "$B" >/dev/null 2>&1

# screenshot for eyeballing colors/animation frame (macOS Quick Look renders the HTML capture)
qlmanage -t -s 1400 -o "$out" "$out/dashboard.html" >/dev/null 2>&1
echo "screenshot: $out/dashboard.html.png"
echo "$fails failed"
[ "$fails" -eq 0 ]
