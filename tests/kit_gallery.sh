#!/bin/bash
# Drives tests/kit_gallery.zn with a real mouse and keyboard, on a screen of its
# own, and looks at what came of it.
#   tests/kit_gallery.sh <built gallery> [screen number]
# Needs Xvfb and xdotool. With SHOTS=folder it also saves pictures (ImageMagick).
gallery=$(realpath "$1"); export DISPLAY=:${2:-92}
work=$(mktemp -d); cd "$work" || exit 1
export HOME=$work/home; mkdir -p "$HOME/sub"; echo x > "$HOME/a.png"; echo x > "$HOME/old.galva"
Xvfb "$DISPLAY" -screen 0 1180x760x24 >/dev/null 2>&1 & screen=$!; sleep 1
SDL_VIDEODRIVER=x11 "$gallery" watch 2>/dev/null & program=$!; sleep 2
bad=0
move() { xdotool mousemove "$1" "$2"; sleep .15; }
click() { xdotool mousemove "$1" "$2" click "${3:-1}"; sleep .35; }
twice() { xdotool mousemove "$1" "$2" click --repeat 2 --delay 80 1; sleep .4; }
drag() {
    xdotool mousemove "$1" "$2" mousedown 1
    for i in 1 2 3 4 5; do xdotool mousemove $(($1 + ($3 - $1) * i / 5)) $(($2 + ($4 - $2) * i / 5)); sleep .04; done
    xdotool mouseup 1; sleep .25
}
key() { for k in "$@"; do xdotool key "$k"; sleep .15; done; sleep .25; }
write() { xdotool type --delay 30 -- "$1"; sleep .2; }
shot() { [ -n "$SHOTS" ] && import -window root "$SHOTS/$1.png"; }
# The gallery writes the file anew at every change, so a look can come while it
# is empty: then look again.
is() {
    for i in 1 2 3 4 5; do
        if grep -qxF -- "$2" gallery.txt; then echo "ok   $1"; return; fi
        sleep .1
    done
    echo "BAD  $1: wanted '$2', got '$(grep "^${2%% *} " gallery.txt)'"; bad=1
}

click 505 260; write '12*3'; key Return;                 is 'number takes sums' 'x 36'
click 505 260; write '99'; key Escape;                   is 'escape takes it back' 'x 36'
drag 490 260 510 260;                                    is 'number drag' 'x 56'
drag 600 294 640 294; click 490 294; write 50; key Return; is 'typed percent' 'opacity 50'
click 620 328; write '0:00:02:00'; key Return;           is 'time field' 'time 60'
click 400 468; key ctrl+a; write 'Hello'; key Tab;       is 'text field' 'name Hello'
key shift+Tab; write 'Again'; click 505 700;             is 'leaving hands in' 'name Again'
click 400 530; key ctrl+End Return; write '5+5'; click 505 700; is 'text area' '5+5'
click 500 430; write 'scr'; key Return;                  is 'list with search' 'blend 7'
click 620 430; key Down Return;                          is 'list by keys' 'font Mono'
click 100 148 3; is 'right click' 'row 3'; move 150 285; sleep .4; shot menu
click 380 285;                                           is 'submenu by mouse' 'action 5'
click 100 148 3; key Down Down Return;                   is 'menu by keys' 'action 2'
click 100 148 3; move 150 285; sleep .4; key Escape Escape; click 435 108; is 'escape closes both' 'action 102'
click 65 21; key Right; shot bar; key Down Return;       is 'menu bar' 'action 1'
click 65 21; click 435 108;                              is 'press beside only closes' 'action 1'
click 620 396; sleep .3; shot color; twice 790 642; key ctrl+a; write 'ff0000'; key Return; shot hex
is 'colour by hex' 'tint 16711680'
click 587 611; click 102 562;                            is 'colour from the window' 'tint 2302755'
key Escape
click 940 700; write 'Vv'; key BackSpace;                is 'typing in a panel' 'canvas V'
key ctrl+s;                                              is 'shortcuts still work there' 'action 500'
key Escape v;                                            is 'and letters after it' 'action 501'
key F3; shot dialog; click 435 108; key Return; is 'dialog blocks and enter' 'action 90'
key F4; shot ask; key Escape;                            is 'ask escape' 'answer 3'
key F4 Return;                                           is 'ask enter' 'answer 1'
key F6; shot toast; click 648 672;                       is 'message button' 'action 300'
key F5; shot files; twice 640 228;                       is 'open a file' "picked $HOME/a.png"
key F8; click 640 200; key Return; shot folder;          is 'choose a folder' "picked $HOME/sub"
key F7; twice 560 553; key ctrl+a; write 'new'; key Return; is 'save adds the ending' "picked $HOME/new.galva"
key F7; twice 560 553; key ctrl+a; write 'old'; key Return; shot replace; is 'asks before replacing' "picked $HOME/new.galva"
key Return;                                              is 'replaces' "picked $HOME/old.galva"
drag 150 64 150 134;                                     is 'reorder' 'action 402'
click 179 148;                                           is 'button only under the mouse' 'action 703'
key F2; shot light; drag 1 1 1 1
if kill -0 $program 2>/dev/null; then echo 'ok   still running'; else echo 'BAD  it crashed'; bad=1; fi
kill $program $screen 2>/dev/null; wait 2>/dev/null
cd /; rm -r "$work"
[ $bad = 0 ] && echo 'kit_gallery ok'
exit $bad
