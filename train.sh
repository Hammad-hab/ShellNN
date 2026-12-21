. load_data.sh
data_path="./data/mnist/MNIST/raw/t10k-images-idx3-ubyte"

EPOCHS=1
train() {
    START=0
    BATCH_SIZE=16
    for ((i=0; i<EPOCHS;i++)) {
        img_batch=$(get_n_images "$data_path" $START $BATCH_SIZE)
        show_images "$img_batch" $BATCH_SIZE
        ((SIZE+=BATCH_SIZE))
    }
 }

train