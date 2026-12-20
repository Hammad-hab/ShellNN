from torchvision.datasets import MNIST
from torchvision.transforms.v2 import ToTensor
from torch.utils.data.dataloader import DataLoader
from torch.optim import SGD
from torch.nn import CrossEntropyLoss
from torch import nn
import torch
import numpy as np

model = nn.Sequential(
    nn.Flatten(),
    nn.Linear(784, 256),
    nn.ReLU(),
    nn.Linear(256, 128),
    nn.ReLU(),
    nn.Linear(128, 10),
)

ds = MNIST("./data/mnist", download=True, transform=ToTensor())
loader = DataLoader(ds, batch_size=32, drop_last=True)
optim = SGD(params=model.parameters())
criterion = CrossEntropyLoss()

for _ in range(500):
    avg_loss = []
    for x, y in loader:
        optim.zero_grad()
        pred = model(x)
        loss = criterion(pred, y)
        loss.backward()
        optim.step()
        avg_loss.append(loss.item())
        
    print("MEAN:", np.mean(avg_loss))

torch.save(model, "mnist.pt")