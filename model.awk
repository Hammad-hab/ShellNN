function create_layer(in_features, out_features, layer) { # https://github.com/pytorch/pytorch/blob/v2.16.0/torch/nn/modules/linear.py#L53
    kaiming_he(in_features, out_features, layer["weights"])
    kaiming_he(1, out_features, layer["biases"])
}

function do_forward(layer, x, layerOut,    _prod) {
    mat_mul(x, layer["weights"], _prod)
    mat_add(_prod, layer["biases"], layerOut)
}

function to_tensor(image, output,    tensor, shapeT, flatTensor) {
    create_mat(image, tensor, shapeT)
    flatten(tensor, flatTensor)
    transpose(flatTensor, output)
}

# function Linear(in_features, out_features, x, layerOut,      w, wT, shapeW, b, prod) {
#     # this was implemented from studying
#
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
    create_layer(256, 128, layer2)
    create_layer(128, 10, layer3)
}

{
    if ($0 == "END-BATCH") {
        split(batch, vals, "-")
        imageBatch = vals[1]
        labelBatch = vals[2]
        # printf "%s", labelBatch > "/dev/stderr"
        split(imageBatch, images, "]")
        split(labelBatch, labels, " ")
        printf "Images extracted: %d\n", length(images) > "/dev/stderr"
        printf "Labels extracted: %d\n", length(labels) > "/dev/stderr"
        
        for (i=1;i<=length(images);i++) {
            image = images[i]
            label =  labels[i]
            to_tensor(image, imageTensor)


            # kaiming_he(256, 784, w)
            # transpose(w, wT)
            # shape(wT, shapeW)
            # kaiming_he(1, 256, b)
            # # shape
            # printf "Matrix2 Rows %d, Cols %d\n", shapeW[1], shapeW[2] > "/dev/stderr"
            # mat_mul(tensorT, wT, prod)
            # mat_add(prod, b, l1)
            do_forward(layer1, imageTensor, layer1Out)
            relu_mat2d(layer1Out, layer1OutRectified)
            do_forward(layer2, layer1OutRectified, layer2Out)
            relu_mat2d(layer2Out, layer2OutRectified)
            do_forward(layer3, layer2OutRectified, layer3Out)
            sigmoid_mat2d(layer3Out, proba)

            loss = cross_enthropy_loss(proba[label+1]) # labels go from 0->9, if we add 1 we can use that in awk's arrays
            
            # Linear(784, 256, tensorT, l1)
            print_mat(proba)
            # printf "Matrix1 Rows %d, Cols %d\n", shapeF[1], shapeF[2] > "/dev/stderr"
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
