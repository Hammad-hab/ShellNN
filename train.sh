. load_data.sh
. graph.sh

data_path="./data/mnist/MNIST/raw/t10k-images-idx3-ubyte"
label_path="./data/mnist/MNIST/raw/t10k-labels-idx1-ubyte"

EPOCHS=100
train() {
    rm model_batch_pipe model_response_pipe
    mkfifo model_batch_pipe;
    mkfifo model_response_pipe;

    awk -f util.awk -f model.awk < model_batch_pipe >  model_response_pipe &
    processid=$!

    cleanup() {
            echo "Cleaning up..."
            kill "$processid" 2>/dev/null
            wait "$processid" 2>/dev/null
            exec 3>&-
            exec 4>&-
            rm -f model_batch_pipe model_response_pipe
    }
    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    exec 3>model_batch_pipe
    exec 4<>model_response_pipe


    START=0
    BATCH_SIZE=16
    losses=(0 0 0)
    height=$(( $(tput lines) - 4 ))
    for ((i=0; i<EPOCHS;i++)) {
        ((START=i*BATCH_SIZE))
        img_batch=$(get_n_images "$data_path" $START $BATCH_SIZE)
        label_batch=$(get_n_labels "$label_path" $START $BATCH_SIZE)
        # show_images "$img_batch" $BATCH_SIZE
        # printf "Running EPOCH%s\n" "$i"
        printf "%s\nEND-BATCH\n" "$img_batch-$label_batch" >&3
        clear
        create_graph -h "$height" -o 12 "${losses[@]}"
        
        read -r RESPONSE <&4
        if [[ "$RESPONSE" != DONE-* ]]; then
            printf "Train loop encountered unexpected output from process %s. Epoch %s, Response %s\n" "$processid" "$i" "$RESPONSE"
            # exit 1
        else
            loss="${RESPONSE#DONE-}"
            losses+=("$loss")
            
            # printf "Epoch %s loss: %s\n" "$i" "$loss"
        fi
    }

    exec 3>&-
    exec 4>&-
    wait "$processid"

    rm model_batch_pipe model_response_pipe
 }

train
