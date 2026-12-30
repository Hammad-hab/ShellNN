function create_layer(in_features, out_features, layer) { # https://github.com/pytorch/pytorch/blob/v2.16.0/torch/nn/modules/linear.py#L53
    kaiming_he(in_features, out_features, layer["weights"])
    # kaiming_he(1, out_features, layer["biases"])
    create_mat_zeros(1, out_features, layer["biases"])
}

function do_forward(layer, x, layerOut,    _prod) {
    mat_mul(x, layer["weights"], _prod)
    mat_add(_prod, layer["biases"], layerOut)
}

function save_to_csv(A, layer, type, file,      i, j, sA) {
    shape(A, sA)
    for (i = 1; i <= sA[1]; i++) {
        for (j = 1; j <= sA[2]; j++) {
            printf "%d,%s,%d,%d,%.17g\n", layer, type, i, j, A[i, j] > file
        }
    }
}

function to_tensor(image, output,    tensor, shapeT, flatTensor) {
    clear_array(output)
    create_mat(image, tensor, shapeT)
    flatten(tensor, flatTensor)
    vec_to_row(flatTensor, output)
    # shape(output, sO)
    # printf "%d %d", sO[1], sO[2] > "/dev/stderr"
}

function dRelu(z) {
    return z > 0 ? 1 : 0
}

function dReluMat2d(A, Out,   sA,i,j) {
     shape(A, sA)
     for (i=1;i<=sA[1];i++) {
         for (j=1;j<=sA[2];j++) {
             Out[i,j] = dRelu(A[i,j])
         }
     }
}

function dL3(y_proba, y_label, delta_3,    i,j,s) {
    clear_array(delta_3)
    for (i in y_proba)
        delta_3[i,1] = y_proba[i]

    delta_3[y_label+1,1] -= 1

}

function dL2(layer3, delta3, z2, delta_2,       W3, W3t, W3t_delta3, dReluMat, dReluMatT) {
    # W3=layer3["weights"]
    # transpose(layer3["weights"], W3t) Why isn't it wrking with a transpose?
    dReluMat2d(z2, dReluMat)
    transpose(dReluMat, dReluMatT) # I need this step for matching dimensions.
    mat_mul(layer3["weights"], delta3, W3t_delta3)
    element_mul_mat2d(W3t_delta3, dReluMatT, delta_2)
}

function dL1(layer2, delta2, z1, delta_1,       W2, W2t, W2t_delta2, dReluMat, dReluMatT) {    # W2=layer2["weights"]
    # transpose(W2, W2t)
    dReluMat2d(z1, dReluMat)
    transpose(dReluMat, dReluMatT) # same REASON as dL2
    mat_mul(layer2["weights"], delta2, W2t_delta2)
    element_mul_mat2d(W2t_delta2, dReluMatT, delta_1)
}

# NOTE: this is one of the few functions that
# whose intentional behavior is to write to the same variable
# that was supplied as input.
# If any overriding issues arise later, inspect THIS FUNCTION first
function updateWeights(W, eta0, dW,    sW,i,j) {
    shape(W, sW)
    for (i=1;i<=sW[1];i++)
        for (j=1;j<=sW[2];j++)
            W[i, j] -= eta0*dW[i, j]
}


function updateBiases(B, eta0, dB,    sB,j) {
    shape(B, sB)
    for (j=1;j<=sB[2];j++)
        B[1, j] -= eta0*dB[1, j]
}


BEGIN {
    srand()
    if (!load_from_csv("model.csv", layer1, layer2, layer3)) {
        print "could not load model.csv" > "/dev/stderr"
        create_layer(784, 256, layer1)
        create_layer(256, 128, layer2)
        create_layer(128, 10, layer3)
    }

    eta0=0.001
}

{
    if ($0 == "END-BATCH") {
        split(batch, vals, "-")
        imageBatch = vals[1]
        labelBatch = vals[2]
        # printf "%s", labelBatch > "/dev/stderr"
        split(imageBatch, images, "]")
        split(labelBatch, labels, " ")

        # printf "Images extracted: %d\n", length(images) > "/dev/stderr"
        # printf "Labels extracted: %d\n", length(labels) > "/dev/stderr"

        for (i=1;i<=length(images);i++) {
            image = images[i]
            label =  labels[i]
            to_tensor(image, imageTensor)

            do_forward(layer1, imageTensor, layer1Out)

            relu_mat2d(layer1Out, layer1OutRectified)

            do_forward(layer2, layer1OutRectified, layer2Out)

            relu_mat2d(layer2Out, layer2OutRectified)

            do_forward(layer3, layer2OutRectified, layer3Out)
            # row_to_vec(layer3Out, layer3vec)
            softmax(layer3Out, proba)
            # sigmoid_mat2d(layer3Out, proba)

            loss = cross_enthropy_loss(proba[label+1]) # labels go from 0->9, if we add 1 we can use that in awk's arrays

            dL3(proba, label, delta_3_out)
            dL2(layer3, delta_3_out, layer2Out, delta_2_out)
            dL1(layer2, delta_2_out, layer1Out, delta_1_out)

            # transpose(layer3Out, layer3OutT)
            transpose(layer2OutRectified, layer2OutT)
            transpose(delta_3_out, delta_3T)
            mat_mul(layer2OutT, delta_3T, dL3dWij)

            transpose(layer1OutRectified, layer1OutT)
            transpose(delta_2_out, delta_2T)
            mat_mul(layer1OutT, delta_2T, dL2dWij)

            transpose(imageTensor, imageTensorT)
            transpose(delta_1_out, delta_1T)
            mat_mul(imageTensorT, delta_1T, dL1dWij)


            updateWeights(layer3["weights"], eta0, dL3dWij)
            updateWeights(layer2["weights"], eta0, dL2dWij)
            updateWeights(layer1["weights"], eta0, dL1dWij)


            updateBiases(layer3["biases"], eta0, delta_3T)
            updateBiases(layer2["biases"], eta0, delta_2T)
            updateBiases(layer1["biases"], eta0, delta_1T)

            printf "%.6f\n", loss > "/dev/stderr"

            # Linear(784, 256, tensorT, l1)
            # print_mat(proba)
            # break
            losses[i]=loss
            # printf "Matrix1 Rows %d, Cols %d\n", shapeF[1], shapeF[2] > "/dev/stderr"
        }

        # printf "Average: %.6f\n", avg(losses) > "/dev/stderr"
        # print "awk: computing avg" > "/dev/stderr"
        printf "DONE-%.6f\n", avg(losses)

        printf "Saving model", loss > "/dev/stderr"
        save = "model.csv"
        print "layer,type,row,col,value" > save
        save_to_csv(layer1["weights"], 1, "w", save)
        save_to_csv(layer1["biases"],  1, "b", save)
        save_to_csv(layer2["weights"], 2, "w", save)
        save_to_csv(layer2["biases"],  2, "b", save)
        save_to_csv(layer3["weights"], 3, "w", save)
        save_to_csv(layer3["biases"],  3, "b", save)
        close(save)

        batch = ""
        fflush("/dev/stdout")
        # print "awk: DONE sent" > "/dev/stderr"
    } else {
        batch = batch $0
    }
}
