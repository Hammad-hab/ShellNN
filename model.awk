{
    if ($0 == "END-BATCH") {
        printf "%s", batch
        fflush()
    } else {
        batch = batch $0 "\n"
    }
}
