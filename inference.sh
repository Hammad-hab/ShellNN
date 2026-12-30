# Note: mouse tracking and drawing segment using:
# https://dannywillems.github.io/blog/2026/03/17/mouse-tracking-terminal-escape-sequences/
SIZE=28
pixels=()

cleanup() {
    printf '\033[?1002l\033[?1006l\033[?25h\033[0m\033[2J\033[H'
    stty "$old"
}

draw_canvas() {
    line=""
    for ((i = 0; i < SIZE; i++)); do line+="──"; done

    printf '\033[2J\033[H┌%s┐\n' "$line"

    for ((i = 0; i < SIZE; i++)); do
        printf '│%*s│\n' $((SIZE * 2)) ""

    done

    printf '└%s┘\n' "$line"
}

clr() {
    local i
    for ((i = 0; i < SIZE * SIZE; i++)); do pixels[i]=0; done
}

set_px() {
    (( $1 >= 2 && $1 <= SIZE * 2 + 1 && $2 >= 2 && $2 <= SIZE + 1 )) || return

    local px=$(( ($1 - 2) / 2 ))
    local py=$(( $2 - 2 ))
    local color=$(( 232 + $3 * 23 / 255 ))

    pixels[py * SIZE + px]=$3

    printf '\033[%d;%dH\033[48;5;%dm  \033[0m' \
        "$2" "$((px * 2 + 2))" "$color"
}

predict() {
    row=2
    result=$(printf '%s\n' "${pixels[*]}" |
        awk -f util.awk -f inference.awk 2>&1)

    
    while IFS= read -r line; do
        printf '\033[%d;%dH\033[K%s' "$row" $((SIZE * 2 + 5)) "$line"
        ((row++))
    done <<< "$result"
}

old=$(stty -g)
stty -echo -icanon
printf '\033[?25l\033[?1002h\033[?1006h' # https://dannywillems.github.io/blog/2026/03/17/mouse-tracking-terminal-escape-sequences/#enable-mouse-tracking
# note to self: I changed it from 103 to 1002 because it just seemed right given what the "The tracking modes" section said

clr
draw_canvas

while IFS= read -r -n 1 key; do

    case $key in
        c) clr; draw_canvas ;;

        $'\033')
            seq=""
            while IFS= read -rn1 character; do
                seq+=$character
                [[ $character == [Mm] ]] && break
            done

            seq=${seq#"[<"}
            seq=${seq%[Mm]}

            IFS=';' read -r button x y <<< "$seq"
            
            if (( button == 0 || button == 32 )); then # 0 means left click, 32 menas left click and drag
                set_px "$x" "$y" 255  # Lightest grey
                set_px "$x" "$((y+1))" 255
                set_px "$x" "$((y-1))" 255
                set_px "$((x+1))" "$y" 255
                set_px "$((x-1))" "$y" 255
                
            elif (( button == 2 || button == 34 )); then # 2 means right clkc, 35 means right click and drag
                set_px "$x" "$y" 0
            fi

             [[ $character == m ]] && predict
    esac
done
