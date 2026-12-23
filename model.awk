function linear(InLen, outLen, layerOut) {

}

{
    if ($0 == "END-BATCH") {
        split(batch, images, "]")
        for (i=1;i<=length(images);i++) {
            image = images[i]
            create_mat(image, tensor, shapeT)
            shape(tensor, shapeT)
            flatten(tensor, tensor)

            kaiming_he(1, 784, Weight1)
            kaiming_he(1, 784, Bias1)

            L1=mat_add(mat_mul(tensor, transpose(Weight1)), Bias1)
            print_vec(L1)
            # printf "Rows %d, Cols %d\n", shapeT[1], shapeT[2] > "/dev/stderr"
        }
        print "DONE"
        batch = ""
        fflush()
    } else {
        batch = batch $0
    }
}
