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
    local start=$2
    local count=$3
    local magic=$(read_int32 "$file" 0)

    if [ "$magic" != 2051 ]; then
        echo "Error, magic number of $file doesn't match. Either the file is corrupted or you selected the wrong file"
        exit 1
    fi

    local max_count=$(read_int32 "$file" 4)
    local rows=$(read_int32 "$file" 8)
    local cols=$(read_int32 "$file" 12)

    if [ $count -gt $max_count ]; then
        echo "Error, get_n_images attempted to load $count samples even though dataset only had $max_count"
        exit 1
    fi
    imgs=""
    for ((i=start; i<start+count; i++)); do
        local START=$((16 + i*rows*cols))
        local LENGTH=$((rows*cols))

        img=$(od -An -v -tu1 -j $START -N $LENGTH "$file" |
            awk -v cols="$cols" '
            {
                for (i = 1; i <= NF; i++) {
                    printf "%d", $i
                    if (++n % cols == 0)
                        printf ")"
                    else
                        printf " "
                }
            }')
        imgs+="$img"
        if [[ $((i+1)) -lt $((start+count)) ]]; then
            imgs+="]"
        fi
    done

    printf -- '%s' "$imgs"
}



get_n_labels() {
    local file=$1
    local start=$2
    local count=$3
    local magic=$(read_int32 "$file" 0)

    if [ "$magic" != 2049 ]; then
        echo "Error, magic number of $file doesn't match. Either the file is corrupted or you selected the wrong file"
        exit 1
    fi

    local max_count=$(read_int32 "$file" 4)
    local rows=$(read_int32 "$file" 8)
    local cols=$(read_int32 "$file" 12)

    if [ $((start+count)) -gt "$max_count" ]; then
            echo "Error, attempted to load samples beyond dataset size."
            exit 1
    fi

    local START=$((8 + start))
    # labels=""
    od -An -v -tu1 -j "$START" -N "$count" "$file" |
         awk '{
             for (i=1; i<=NF; i++) {
                 printf "%d", $i
                 if (i < NF) printf " "
             }
         }'
    # for ((i=start; i<start+count; i++)); do
    #     local START=$((16 + i*rows*cols))
    #     local LENGTH=$((rows*cols))

    #     label=$(od -An -v -tu1 -j $START -N $LENGTH "$file" |
    #         awk -v cols="$cols" '
    #         {
    #             for (i = 1; i <= NF; i++) {
    #                 printf "%d", $i
    #                 if (++n % cols == 0)
    #                     printf ")"
    #                 else
    #                     printf " "
    #             }
    #         }')
    #     if [[ $((i+1)) -lt $((start+count)) ]]; then
    #         labels+="$label"
    #     fi
    # done

    printf -- '%s' "$labels"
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


show_images() {
    N_IMAGES=$2
    awk -v nimages="$N_IMAGES" '
        {
            split($0, values, ";")
            for (i=1;i<=nimages;i++) {
                img=values[i]
                split($0, rgbs, " ")
                for (i=1;i<=28;i++) {
                    printf "\033[38;2;%d;%d;%dm█", rgbs[i], rgbs[i], rgbs[i]
                }
            }
            printf "\n"
        }
    ' <<< "$1"
}


# note: it'll be a challenge to pass images to and from awk. Currently I'm
# just going to concatenate the images and divide the in awk. However there is
# another, better way that I'll implement in the future:
# Essentially, my better idea is to put the loop outside of awk. I'll
# run the epoch loop in bash, and pass 1 image per iteration into awk
# This would allow me to make gradient descent without batching. I can combine
# both the concatenation AND this idea to create mini-batch later too, but that's a different
# process!.

# get_n_labels "data/mnist/MNIST/raw/t10k-labels-idx1-ubyte" 0 16
