{
    if ($0 == "END-BATCH") {
        split(batch, images, "]")
        for (i=1;i<=length(images);i++) {
            image = images[i]
            create_mat(image, tensor)
            shape(tensor, imageShape)
            flatten(tensor, tensor) 
            
            printf "Rows %d, Cols %d\n", shapeT[1], shapeT[2] > "/dev/stderr"
        }
        print "DONE"
        batch = ""
        fflush()
    } else {
        batch = batch $0
    }
}
