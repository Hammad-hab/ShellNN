. load_data.sh

data_path="./data/mnist/MNIST/raw/t10k-images-idx3-ubyte"

EPOCHS=1
train() {
    mkfifo model_batch_pipe;
    awk -f model.awk < model_batch_pipe &
    processid=$!
    exec 3>model_batch_pipe
    
    START=0
    BATCH_SIZE=16
    for ((i=0; i<EPOCHS;i++)) {
        img_batch=$(get_n_images "$data_path" $START $BATCH_SIZE)
        # show_images "$img_batch" $BATCH_SIZE
        printf "%s\nEND-BATCH\n" "$img_batch" >&3
        ((SIZE+=BATCH_SIZE))
    }

    rm model_batch_pipe
 }

train