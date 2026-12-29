SIZE=28
pixels=()

cleanup() {
    printf '\033[?1002l\033[?1006l\033[?25h\033[0m\033[2J\033[H'
    stty "$old"
}
