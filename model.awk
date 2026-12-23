function linear(InLen, outLen, layerOut) {

}

{
    if ($0 == "END-BATCH") {
        split(batch, images, "]")
        for (i=1;i<=length(images);i++) {
            image = images[i]
            create_mat(image, tensor, shapeT)
            shape(tensor, shapeT)
            flatten(tensor, flatTensor)

            kaiming_he(784, 256, w)
            transpose(w, wT)
            shape(w, wTshape)
            # kaiming_he(1, 256, Bias1)
            # shape`
            # L1=mat_add(mat_mul(tensor, transpose(Weight1)), Bias1)
            # print_vec(L1)
            printf "Rows %d, Cols %d\n", wTshape[1], wTshape[2] > "/dev/stderr"
        }
        print "DONE"
        batch = ""
        fflush()
    } else {
        batch = batch $0
    }
}
