BEGIN {
    while ((getline line) > 0) {
        if (line == "END")
            break

        print "Received:", line
    }
}