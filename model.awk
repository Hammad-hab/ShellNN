function create_layer(in_features, out_features, name) {
    layer["weights"] =
}

function Linear(in_features, out_features, x, layerOut,      w, wT, shapeW, b, prod) {
    # this was implemented from studying 
    # https://github.com/pytorch/pytorch/blob/v2.16.0/torch/nn/modules/linear.py#L53
    kaiming_he(256, 784, w)
    transpose(w, wT)
    shape(wT, shapeW)
    kaiming_he(1, 256, b)

    mat_mul(tensorT, wT, prod)
    mat_add(prod, b, layerOut)
    printf "Matrix2 Rows %d, Cols %d\n", shapeW[1], shapeW[2] > "/dev/stderr"
}

{
    if ($0 == "END-BATCH") {
        split(batch, images, "]")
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
            printf "Matrix1 Rows %d, Cols %d\n", shapeF[1], shapeF[2] > "/dev/stderr"
            # printf "Matrix2 Rows %d, Cols %d\n", shapeW[1], shapeW[2] > "/dev/stderr"
            # mat_mul(tensorT, wT, prod)
            # mat_add(prod, b, l1)
            Linear(784, 256, tensorT, l1)
            print_mat(l1)
        }
        print "DONE"
        batch = ""
        fflush()
    } else {
        batch = batch $0
    }
}
