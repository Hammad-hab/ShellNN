# ShellNN
A neural network implemented in AWK and Bash.

<img src="docs/ss1.png" width="100%" />

This is an implementation of a fully connected neural network, written almost entirely in AWK and Bash. The actual neural network computations (forward propagation, backpropagation, matrix operations etc.) are handled by AWK, while Bash takes care of the training pipeline and communication between processes.

It currently uses the MNIST dataset for handwritten digit recognition.

## The network

The network consists of three fully connected layers:

| Layer | Neurons | Activation |
|---|---:|---|
| Input | 784 | - |
| Hidden 1 | 256 | ReLU |
| Hidden 2 | 128 | ReLU |
| Output | 10 | Softmax |

The input is a flattened 28x28 image, and the output represents the probabilities of each digit (0-9).

Training uses mini-batch gradient descent with cross-entropy loss. Weights are initialized using He initialization.

## Running it

You'll need Bash, AWK, `xxd`, and a few standard Unix utilities.

Make sure the MNIST dataset is available in the directory expected by `train.sh`, then run:

```sh
./train.sh
```

Once trained, the model parameters are saved to `model.csv`.

For inference:

```sh
./inference.sh
```

This launches a little interactive drawing interface in your terminal. You can draw a digit using your mouse, and the network will attempt to recognize it.

Press `c` to clear the canvas.

## A walkthrough of what everything is:

- `model.awk` contains the actual neural network implementation. Forward propagation, backpropagation, weight updates, loss calculation, and all that stuff.
- `util.awk` contains the mathematical utilities, primarily matrix operations used by the network.
- `train.sh` handles the training loop, dataset loading, and communication with the AWK process.
- `load_data.sh` contains utilities for reading the MNIST dataset.
- `inference.awk` contains the inference implementation.
- `inference.sh` provides the interactive terminal interface for drawing digits and passing them to the network.
- `graph.sh` contains utilities for plotting training loss directly in the terminal.
- `index.sh` contains some general project utilities.

## A note on Bash and AWK communication

One slightly interesting part of this project is how the two languages communicate.

Rather than having Bash repeatedly invoke AWK for every operation, the training process uses named pipes (FIFOs) to keep communication between the processes going. Bash handles the orchestration and sends data to AWK, which performs the actual computations and returns the results.

It's a little unconventional, but it works!

## Performance / limitations

This is obviously not going to compete with NumPy or any other optimized numerical library. AWK isn't exactly designed for large-scale matrix operations, and the implementation isn't particularly optimized either.

The point was mostly to get the entire thing working, rather than to make it fast.

There is also quite a bit of overhead involved in passing data around between Bash and AWK, especially when dealing with large batches.

Still, it does the job, and that's good enough for me :D

## Why?

Honestly, there is no justification for this.
AWK is generally used for text processing, and Bash is mostly used for scripting and automation. Neither is particularly suited for machine learning.
I just wanted to see if I could implement the entire thing anyway. Turns out, you can get a neural network running with surprisingly little beyond these two languages.
