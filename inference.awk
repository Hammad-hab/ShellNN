function do_forward(layer, x, layerOut,    _prod) {
    mat_mul(x, layer["weights"], _prod)
    mat_add(_prod, layer["biases"], layerOut)
}

function to_tensor(image, output,    tensor, shapeT, flatTensor) {
    clear_array(output)
    create_mat(image, tensor, shapeT)
    flatten(tensor, flatTensor)
    vec_to_row(flatTensor, output)
}

BEGIN {
    if (!load_from_csv("model.csv", layer1, layer2, layer3)) {
        print "could not load model.csv"
        exit 1
    }
}

{
    to_tensor($0, imageTensor)

    do_forward(layer1, imageTensor, layer1Out)
    relu_mat2d(layer1Out, layer1OutRectified)
    do_forward(layer2, layer1OutRectified, layer2Out)
    relu_mat2d(layer2Out, layer2OutRectified)
    do_forward(layer3, layer2OutRectified, layer3Out)
    softmax(layer3Out, proba)

    for (i=1;i<=10;i++)
        printf "%d: %5.1f%%%s\n", i-1, proba[i]*100, (i == best ? " <" : "  ")
}
