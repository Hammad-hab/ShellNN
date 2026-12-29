BEGIN {
    if (!load_from_csv("model.csv", layer1, layer2, layer3)) {
        print "could not load model.csv"
        exit 1
    }

    # print "weights:", layer1["weight"]
    # print "biases:", layer2["bias"]
}
