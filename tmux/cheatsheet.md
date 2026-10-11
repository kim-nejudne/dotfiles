# tmux cheat sheet

Prefix is `C-\` (Ctrl+backslash). Keys follow the prefix unless a section
says otherwise. Here `/` searches this sheet and `q` closes it.

## Sessions
`d`            detach (the session keeps running)
`s`            pick a session from a tree
`$`            rename the session
`(`  `)`       previous / next session
`L`            last session
`C-s`          save every session (resurrect)
`C-r`          restore saved sessions (continuum also saves every 15 min)

## Windows
`c`            new window
`,`            rename the window
`1`..`9`       go to window N (numbered from 1)
`n`  `p`       next / previous window (also `C-n`  `C-p`)
`l`  `\`       last window
`w`            pick a window from a tree
`f`            find a window by its text
`.`            move the window to another index
`&`            kill the window

## Panes
`%`            split into left | right
`"`            split into top / bottom
arrows         move to the pane in that direction
`o`  `;`       next pane / last pane
`q`            show pane numbers (press one to jump to it)
`z`            zoom the pane / unzoom
`{`  `}`       swap with the previous / next pane
`!`            break the pane out into its own window
`x`            kill the pane
`Space`        cycle through layouts
`M-1`..`M-5`   layout: side by side, stacked, big top, big left, tiled
`C-h/j/k/l`    resize by 5 (repeat: press again within 0.5 s, no prefix)
`M-arrows`     resize by 5 (repeats the same way)
mouse          click to focus, drag a border to resize, wheel to scroll

## Copy mode (vi keys, no prefix once inside)
`[`            enter copy mode (with the prefix; scrolling up also enters)
`h j k l`      move            `w`  `b`  next / previous word
`C-u`  `C-d`   half a page up / down
`g`  `G`       top / bottom of the history
`/`  `?`       search down / up; `n`  `N`  next / previous match
`Space`        start a selection
`v`            toggle block (rectangle) selection
`Enter`        copy and exit (reaches the system clipboard too)
mouse drag     select; releasing the button copies
`q`            exit copy mode
`]`            paste the last copy (with the prefix)
`=`            pick a copy to paste (with the prefix)
Shift+drag     select with Alacritty instead of tmux

## Config, plugins, help
`r`            reload ~/.tmux.conf
`:`            command prompt (any tmux command, e.g. `kill-session`)
`?`            this sheet
`/`            press a key to see what it does
`~`            show tmux's messages
`t`            big clock (any key closes it)
`I`            install the plugins listed in ~/.tmux.conf (tpm)
`U`            update plugins
`M-u`          remove plugins that are no longer listed
`C-\`          (pressed twice) send Ctrl+\ to the program in the pane
`C-Enter`      (no prefix) sends Ctrl+Enter to the program as \e[13;5u
`:list-keys -N`  every key with a description; `:list-keys` for all

## From the shell
`tmux`                       start a new session
`tmux new -s NAME`           start a session called NAME
`tmux ls`                    list sessions
`tmux a`                     attach to the last session
`tmux a -t NAME`             attach to session NAME
`tmux kill-session -t NAME`  end a session
`tmux kill-server`           end every session
`tmux source ~/.tmux.conf`   reload the config without the prefix
