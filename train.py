import torch
import torch.nn as nn
from torch.utils.data import Dataset, DataLoader
import pandas as pd
import numpy as np

class UARTDataset(Dataset):
    def __init__(self, csv_file):
        data = pd.read_csv(csv_file, header=None).values
        self.conditions = data[:, 0]
        self.waveforms = data[:, 1:]

    def __len__(self):
        return len(self.conditions)

    def __getitem__(self, idx):
        cond = int(self.conditions[idx])
        cond_bits = [(cond >> i) & 1 for i in range(8)]
        return torch.tensor(cond_bits, dtype=torch.float32), torch.tensor(self.waveforms[idx], dtype=torch.float32)

class CVAE(nn.Module):
    def __init__(self, seq_len=640, cond_len=8, latent_dim=16):
        super(CVAE, self).__init__()
        self.enc1 = nn.Linear(seq_len + cond_len, 256)
        self.enc2 = nn.Linear(256, 128)
        self.fc_mu = nn.Linear(128, latent_dim)
        self.fc_logvar = nn.Linear(128, latent_dim)

        self.dec1 = nn.Linear(latent_dim + cond_len, 128)
        self.dec2 = nn.Linear(128, 256)
        self.dec3 = nn.Linear(256, seq_len)

    def encode(self, x, c):
        inputs = torch.cat([x, c], dim=1)
        h1 = torch.relu(self.enc1(inputs))
        h2 = torch.relu(self.enc2(h1))
        return self.fc_mu(h2), self.fc_logvar(h2)

    def reparameterize(self, mu, logvar):
        std = torch.exp(0.5 * logvar)
        eps = torch.randn_like(std)
        return mu + eps * std

    def decode(self, z, c):
        inputs = torch.cat([z, c], dim=1)
        h1 = torch.relu(self.dec1(inputs))
        h2 = torch.relu(self.dec2(h1))
        return torch.sigmoid(self.dec3(h2)) * 3.3

    def forward(self, x, c):
        mu, logvar = self.encode(x, c)
        z = self.reparameterize(mu, logvar)
        recon_x = self.decode(z, c)
        return recon_x, mu, logvar

class CVAEDecoder(nn.Module):
    def __init__(self, model):
        super(CVAEDecoder, self).__init__()
        self.model = model

    def forward(self, z, c):
        return self.model.decode(z, c)

def loss_function(recon_x, x, mu, logvar):
    MSE = nn.functional.mse_loss(recon_x, x, reduction='sum')
    KLD = -0.5 * torch.sum(1 + logvar - mu.pow(2) - logvar.exp())
    return MSE + KLD

dataset = UARTDataset("uart_cvae_training_data_severe.csv")
dataloader = DataLoader(dataset, batch_size=128, shuffle=True)

model = CVAE()
optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)

epochs = 20
for epoch in range(epochs):
    model.train()
    train_loss = 0
    for c, x in dataloader:
        optimizer.zero_grad()
        recon_batch, mu, logvar = model(x, c)
        loss = loss_function(recon_batch, x, mu, logvar)
        loss.backward()
        train_loss += loss.item()
        optimizer.step()
    print(f"Epoch {epoch+1}, Loss: {train_loss / len(dataloader.dataset)}")

torch.save(model.state_dict(), "cvae_weights.pth")

decoder = CVAEDecoder(model)
decoder.eval()
dummy_z = torch.randn(1, 16)
dummy_c = torch.zeros(1, 8)
torch.onnx.export(decoder, (dummy_z, dummy_c), "cvae_decoder.onnx", input_names=['z', 'c'], output_names=['waveform'])

hex_val = 0xA5
c_bits = [(hex_val >> i) & 1 for i in range(8)]
c_tensor = torch.tensor([c_bits], dtype=torch.float32)
z_tensor = torch.randn(1, 16)

with torch.no_grad():
    generated_waveform = model.decode(z_tensor, c_tensor).numpy().flatten()

df = pd.DataFrame([generated_waveform])
df.to_csv("example_A5_inference.csv", index=False, header=False)