init_scr() {
    old_term=$(stty -g)
    stty -echo -icanon min 0 time 0
}

get_scr_size() {
    stty size | awk '{print $2}'
}

set_cursor_position() {
    printf '\033[%d;%dH' "$2" "$1"
}

clear_screen() {
    printf '\033[2J\033[H'
}

hide_cursor() {
    printf '\033[?25l'
}

show_cursor() {
    printf '\033[?25h'
}

arr_len() {
    arr=$1
    echo "${#arr[@]}"
}

# usage: create_graph [-w cols] [-h rows] values...   (defaults to full screen)
create_graph() {
    local w="" h="" opt OPTIND=1
    while getopts "w:h:" opt; do
        case $opt in
            w) w=$OPTARG ;;
            h) h=$OPTARG ;;
        esac
    done
    shift $((OPTIND - 1))
    [[ -z $w ]] && w=$(( $(tput cols) - 12 ))    # room for the y labels
    [[ -z $h ]] && h=$(( $(tput lines) - 5 ))    # room for x axis and text

    printf '%s\n' "$@" | awk -v w="$w" -v h="$h" '
        NF { v[++n] = $1 + 0 }
        function row(x) { return int((x - min) / (max - min) * (h - 1) + 0.5) }
        END {
            min = 0; max = 1
            for (i = 1; i <= n; i++) {
                if (i == 1 || v[i] < min) min = v[i]
                if (i == 1 || v[i] > max) max = v[i]
            }
            if (max == min) { max += 1; min -= 1 }

            # spread the points across the whole width
            if (n == 1) g[row(v[1]), 0] = "•"
            prev = -1
            for (c = 0; n > 1 && c < w; c++) {
                p = 1 + c * (n - 1) / (w - 1)
                i = int(p); if (i >= n) i = n - 1
                r = row(v[i] + (p - i) * (v[i+1] - v[i]))
                if (prev < 0 || r == prev) g[r, c] = "─"
                else {
                    up = r > prev
                    g[prev, c] = up ? "╯" : "╮"
                    g[r, c]    = up ? "╭" : "╰"
                    for (k = (up ? prev : r) + 1; k < (up ? r : prev); k++) g[k, c] = "│"
                }
                prev = r
            }

            for (r = h - 1; r >= 0; r--) {
                line = sprintf("%9.2f ┤", min + (max - min) * r / (h - 1))
                for (c = 0; c < w; c++) line = line (((r, c) in g) ? g[r, c] : " ")
                print line
            }

            # x-axis ticks: label point numbers, spaced so they do not collide
            m = n > 1 ? n : 1
            slots = int(w / 8); if (slots < 1) slots = 1
            step = int((m + slots - 1) / slots)
            for (i = 1; n && i <= m; i += step) {
                c = m > 1 ? int((i - 1) * (w - 1) / (m - 1) + 0.5) : 0
                tick[c] = i
            }
            if (!n) for (c = 0; c < w; c += 10) tick[c] = ""

            axis = sprintf("%9s └", ""); labels = sprintf("%11s", ""); used = 0
            for (c = 0; c < w; c++) {
                axis = axis ((c in tick) ? "┬" : "─")
                if ((c in tick) && c >= used) {
                    labels = labels sprintf("%*s%s", c - used, "", tick[c])
                    used = c + length(tick[c] "")
                }
            }
            print axis
            print labels
        }'
}
# create_graph() {
#     # NOTE: All of this is directly ported off of https://github.com/kroitor/asciichart/blob/master/asciichart.js
#     local height="" offset=3 opt
#     OPTIND=1
#     while getopts "h:o:" opt; do
#         case $opt in
#             h) height=$OPTARG ;;
#             o) offset=$OPTARG ;;
#         esac
#     done
#     shift $((OPTIND - 1))

#     local -a values=("$@")
#     local n=${#values[@]}
#     (( n == 0 )) && return 1

#     local sym_cross='┼' sym_axis='┤' sym_flat='─'
#     local sym_dl='└' sym_ul='┌' sym_dr='┐' sym_ur='┘' sym_vert='│'

#     local min=${values[0]} max=${values[0]} v i
#     for v in "${values[@]}"; do
#         (( v < min )) && min=$v
#         (( v > max )) && max=$v
#     done
#     local range=$(( max - min ))
#     [[ -z $height ]] && height=$range

#     local num den q
#     _scale() {
#         if (( range == 0 )); then
#             REPLY=$1
#         else
#             num=$(( 2 * $1 * height + range ))
#             den=$(( 2 * range ))
#             q=$(( num / den ))
#             (( num % den != 0 && num < 0 )) && (( q-- ))
#             REPLY=$q
#         fi
#     }

#     _scale "$min"; local min2=$REPLY
#     _scale "$max"; local max2=$REPLY
#     local rows=$(( max2 - min2 ))
#     local width=$(( n + offset ))

#     local -a sc
#     for ((i = 0; i < n; i++)); do
#         _scale "${values[i]}"
#         sc[i]=$REPLY
#     done

#     # empty grid
#     local -a grid
#     local r c
#     for ((r = 0; r <= rows; r++)); do
#         for ((c = 0; c < width; c++)); do
#             grid[r * width + c]=' '
#         done
#     done

#     # axis + labels
#     local y label pos
#     for ((y = min2; y <= max2; y++)); do
#         r=$(( y - min2 ))
#         if (( rows > 0 )); then
#             label=$(awk -v m="$max" -v r="$r" -v R="$range" -v n="$rows" \
#                 'BEGIN { printf "%11.2f", m - r * R / n }')
#         else
#             label=$(awk -v y="$y" 'BEGIN { printf "%11.2f", y }')
#         fi
#         pos=$(( offset - ${#label} ))
#         (( pos < 0 )) && pos=0
#         grid[r * width + pos]=$label
#         if (( y == 0 )); then
#             grid[r * width + offset - 1]=$sym_cross
#         else
#             grid[r * width + offset - 1]=$sym_axis
#         fi
#     done

#     # plot the line
#     local y0 y1 x from to
#     y0=$(( sc[0] - min2 ))
#     grid[(rows - y0) * width + offset - 1]=$sym_cross

#     for ((x = 0; x < n - 1; x++)); do
#         y0=$(( sc[x] - min2 ))
#         y1=$(( sc[x + 1] - min2 ))
#         if (( y0 == y1 )); then
#             grid[(rows - y0) * width + x + offset]=$sym_flat
#         else
#             if (( y0 > y1 )); then
#                 grid[(rows - y1) * width + x + offset]=$sym_dl
#                 grid[(rows - y0) * width + x + offset]=$sym_dr
#             else
#                 grid[(rows - y1) * width + x + offset]=$sym_ul
#                 grid[(rows - y0) * width + x + offset]=$sym_ur
#             fi
#             from=$(( y0 < y1 ? y0 : y1 ))
#             to=$(( y0 > y1 ? y0 : y1 ))
#             for ((y = from + 1; y < to; y++)); do
#                 grid[(rows - y) * width + x + offset]=$sym_vert
#             done
#         fi
#     done

#     # print
#     local line
#     for ((r = 0; r <= rows; r++)); do
#         line=""
#         for ((c = 0; c < width; c++)); do
#             line+=${grid[r * width + c]}
#         done
#         printf '%s\n' "$line"
#     done

#     printf '%*s└' $((offset + 9)) ''
#     for ((c = 0; c < $((n+5)); c++)); do printf '─'; done
#     printf '\n'

#     unset -f _scale
# }


# plot_loss() {   # usage: plot_loss WIDTH HEIGHT values...
#     local w=$1 h=$2
#     shift 2
#     printf '%s\n' "$@" | awk -v w="$w" -v h="$h" '
#         NF { v[++n] = $1 }
#         END {
#             first = n > w ? n - w + 1 : 1     # keep only the latest w points
#             for (i = first; i <= n; i++) {
#                 if (i == first || v[i] < min) min = v[i]
#                 if (i == first || v[i] > max) max = v[i]
#             }
#             for (i = first; i <= n; i++) {
#                 r = max > min ? int((v[i] - min) / (max - min) * (h - 1) + 0.5) : int(h / 2)
#                 dot[r, i - first] = 1
#             }
#             for (r = h - 1; r >= 0; r--) {
#                 label = ""
#                 if (n) label = sprintf("%.0f", min + (max - min) * r / (h - 1))
#                 line = sprintf("%8s ┤", label)
#                 for (c = 0; c < w; c++) line = line (((r, c) in dot) ? "•" : " ")
#                 print line
#             }
#             line = sprintf("%8s └", "")
#             for (c = 0; c < w; c++) line = line "─"
#             print line
#         }'
# }
