read_int32() {
    file=$1
    offset=$2
    hex=$(xxd -p -s $offset -l 4 $file)
    echo $((16#$hex))
}

get_image() {
    local file=$1
    local idx=$2
    local magic=$(read_int32 "$file" 0)

    if [ "$magic" != 2051 ]; then
        echo "Error, magic number of $file doesn't match. Either the file is corrupted or you selected the wrong file"
        exit 1
    fi

    local rows=$(read_int32 "$file" 8)
    local cols=$(read_int32 "$file" 12)

    local START=$((16 + idx*rows*cols))
    local LENGTH=$((rows*cols))

    od -An -v -tu1 -j $START -N $LENGTH "$file" | xargs -n "$cols"
}



get_n_images() {
    local file=$1
    local count=$2
    local magic=$(read_int32 "$file" 0)

    if [ "$magic" != 2051 ]; then
        echo "Error, magic number of $file doesn't match. Either the file is corrupted or you selected the wrong file"
        exit 1
    fi

    local max_count=$(read_int32 "$file" 4)
    local rows=$(read_int32 "$file" 8)
    local cols=$(read_int32 "$file" 12)
    
    if [ $max_count -gt $count ]; then
        echo "Error, get_n_images attempted to load $count samples even though dataset only had $max_count"
        exit 1
    fi
    for ((i=0; i<count; i++)); do
        local START=$((16 + i*rows*cols))
        local LENGTH=$((rows*cols))
    
        img=$(od -An -v -tu1 -j $START -N $LENGTH "$file" | xargs -n "$cols")
    done
}


show_image() {
    awk '
        {   
            split($0, values, " ")
            for (i=1;i<=28;i++) {
                printf "\033[38;2;%d;%d;%dm█", values[i], values[i], values[i]
            }
            printf "\n"
        }
    ' <<< "$1"
}

img=$(get_image "./data/mnist/MNIST/raw/t10k-images-idx3-ubyte" 4)
show_image "$img"

    