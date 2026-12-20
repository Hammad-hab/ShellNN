read_int32() {
    file=$1
    offset=$2
    hex=$(xxd -p -s $offset -l 4 $file)
    echo $((16#$hex))
}

offsets() {
    file=$1

    magic=$(read_int32 "$file" 0)

    if [ "$magic" != 2051 ]; then
        echo "Error, magic number of $file doesn't match. Either the file is corrupted or you selected the wrong file"
        exit 1
    fi

    count=$(read_int32 "$file" 4)
    rows=$(read_int32 "$file" 8)
    cols=$(read_int32 "$file" 12)

    get_image "./data/mnist/MNIST/raw/t10k-images-idx3-ubyte" 0 | wc -l
}


get_image() {
    local file=$1
    local idx=$2
    local magic=$(read_int32 "$file" 0)

    if [ "$magic" != 2051 ]; then
        echo "Error, magic number of $file doesn't match. Either the file is corrupted or you selected the wrong file"
        exit 1
    fi

    # count=$(read_int32 "$file" 4)
    local rows=$(read_int32 "$file" 8)
    local cols=$(read_int32 "$file" 12)

    local START=$((16 + idx*rows*cols))
    local LENGTH=$((rows*cols))
    
    od -An -v -tu1 -j $START -N $LENGTH "$file" | xargs -n $cols
}

get_image "./t10k-images-idx3-ubyte" 0 