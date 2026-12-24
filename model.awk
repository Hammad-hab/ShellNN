function create_layer(in_features, out_features, layer) {
    kaiming_he(in_features, out_features, layer["weights"])
    kaiming_he(1, out_features, layer["biases"])

}

function do_forward(layer, x, layerOut,    _prod) {
    mat_mul(x, layer["weights"], _prod)
    mat_add(_prod, layer["biases"], layerOut)
}

# function Linear(in_features, out_features, x, layerOut,      w, wT, shapeW, b, prod) {
#     # this was implemented from studying
#     # https://github.com/pytorch/pytorch/blob/v2.16.0/torch/nn/modules/linear.py#L53
#     kaiming_he(256, 784, w)
#     transpose(w, wT)
#     shape(wT, shapeW)
#     kaiming_he(1, 256, b)

#     mat_mul(tensorT, wT, prod)
#     mat_add(prod, b, layerOut)
#     printf "Matrix2 Rows %d, Cols %d\n", shapeW[1], shapeW[2] > "/dev/stderr"
# }
BEGIN {
    srand()
    create_layer(784, 256, layer1)
}

{
    if ($0 == "END-BATCH") {
        split(batch, images, "]")
        printf "Images extracted: %d\n", length(images) > "/dev/stderr"
        for (i=1;i<=length(images);i++) {
            image = images[i]
            create_mat(image, tensor, shapeT)
            flatten(tensor, flatTensor)
            transpose(flatTensor, tensorT)
            shape(tensorT, shapeF)


            # kaiming_he(256, 784, w)
            # transpose(w, wT)
            # shape(wT, shapeW)
            # kaiming_he(1, 256, b)
            # # shape
            # printf "Matrix2 Rows %d, Cols %d\n", shapeW[1], shapeW[2] > "/dev/stderr"
            # mat_mul(tensorT, wT, prod)
            # mat_add(prod, b, l1)
            # do_forward(layer1, tensorT, layer1Out)
            # Linear(784, 256, tensorT, l1)
            # print_mat(layer1Out)
            printf "Matrix1 Rows %d, Cols %d\n", shapeF[1], shapeF[2] > "/dev/stderr"
        }
        # for (i = 1; i <= length(images); i++) {
        #     printf "BEFORE: i=%d\n", i > "/dev/stderr"

        #     image = images[i]
        #     create_mat(image, tensor, shapeT)
        #     flatten(tensor, flatTensor)
        #     transpose(flatTensor, tensorT)
        #     shape(tensorT, shapeF)

        #      printf "AFTER: i=%d\n", i > "/dev/stderr"
        # }
        print "DONE"
        batch = ""
        fflush()
    } else {
        batch = batch $0
    }
}
