function alacritty-font --description 'Interactively pick the Alacritty font (live preview with fzf)'
    if not command -q fzf; or not command -q fc-list; or not command -q alacritty
        echo "alacritty-font: needs fzf, fc-list (fontconfig) and alacritty" >&2
        return 1
    end

    set -l font_file ~/.config/alacritty/font.toml
    set -l current (string match -rg '^family\s*=\s*"(.*)"' <$font_file 2>/dev/null)[1]

    # monospace (spacing=100) and dual-width (spacing=90, e.g. Iosevka/Sarasa) families
    set -l fonts (fc-list ':spacing=100' family; fc-list ':spacing=90' family)
    set fonts (string split -f1 ',' -- $fonts | string match -rv '^\.' | sort -u)

    # live-apply the focused font to all alacritty windows (runtime override, not saved)
    # (alacritty's IPC on macOS intermittently reports "Socket is not connected", so retry)
    set -l apply 'f={}; for i in 1 2 3; do alacritty msg config -w -1 "font.normal.family=\"$f\"" "font.bold.family=\"$f\"" "font.italic.family=\"$f\"" "font.normal.style=\"Regular\"" "font.bold.style=\"Bold\"" "font.italic.style=\"Italic\"" 2>/dev/null && break; sleep 0.1; done'
    set -l sample 'printf "%s\n\n" {}; printf "%s\n" "The quick brown fox jumps over the lazy dog" "0O oO 1lI| (){[]} <= >= != -> => ::" "中文字体显示测试 日本語 한국어" "    "'

    set -l choice (printf '%s\n' $fonts | fzf \
        --with-shell 'bash -c' \
        --prompt 'alacritty font> ' \
        --header "current: $current  (enter: save, esc: restore)" \
        --query "$argv" \
        --bind "focus:execute-silent($apply)" \
        --preview $sample --preview-window 'right,50%,wrap')

    # drop runtime overrides; font.toml (old or new) takes effect again
    for i in 1 2 3
        alacritty msg config -w -1 --reset 2>/dev/null; and break
        sleep 0.2
    end

    test -n "$choice"; or return 0

    printf '%s\n' \
        '[font.normal]' "family = \"$choice\"" 'style = "Regular"' '' \
        '[font.bold]' "family = \"$choice\"" 'style = "Bold"' '' \
        '[font.italic]' "family = \"$choice\"" 'style = "Italic"' >$font_file
    echo "alacritty font -> $choice"
end
