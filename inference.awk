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

function center(s,    v, i, r, c, m, sr, sc, dr, dc, out) {
    split(s, v, " ")
    for (i = 0; i < 784; i++) {
        m += v[i+1]
        sr += int(i/28) * v[i+1]
        sc += (i%28) * v[i+1]
    }
    if (!m) return s
    dr = int(13.5 - sr/m + 100.5) - 100
    dc = int(13.5 - sc/m + 100.5) - 100
    for (i = 0; i < 784; i++) {
        r = int(i/28) - dr
        c = i%28 - dc
        out = out ((r >= 0 && r < 28 && c >= 0 && c < 28) ? v[r*28+c+1] : 0) " "
    }
    return out
}

BEGIN {
    if (!load_from_csv("model.csv", layer1, layer2, layer3)) {
        print "could not load model.csv"
        exit 1
    }
}

{
    split(center($0), v, " ")
    for (i = 1; i <= 784; i++) {
        printf "%s", (v[i] > 127 ? "#" : ".") > "seen.txt"
        if (i % 28 == 0) print "" > "seen.txt"
    }
    
    to_tensor(center($0), imageTensor)

    do_forward(layer1, imageTensor, layer1Out)
    relu_mat2d(layer1Out, layer1OutRectified)
    do_forward(layer2, layer1OutRectified, layer2Out)
    relu_mat2d(layer2Out, layer2OutRectified)
    do_forward(layer3, layer2OutRectified, layer3Out)
    softmax(layer3Out, proba)

    for (i = 1; i <= 10; i++)
        printf "%d: %5.1f%%\n", i-1, proba[i]*100
}
