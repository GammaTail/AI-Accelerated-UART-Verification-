import numpy as np
import pandas as pd
from scipy.ndimage import gaussian_filter1d

def generate_uart_frame(data_byte):
    bits = [0]
    for i in range(8):
        bits.append((data_byte >> i) & 1)
    bits.append(1)
    
    ideal_signal = np.repeat(bits, 64) * 3.3
    
    degraded_signal = gaussian_filter1d(ideal_signal, sigma=3.0)
    
    noise = np.random.normal(0, 0.08, 640)
    degraded_signal += noise
    
    if np.random.rand() < 0.2:
        glitch_idx = np.random.randint(0, 630)
        glitch_duration = np.random.randint(3, 15)
        
        if ideal_signal[glitch_idx] > 1.8:
            degraded_signal[glitch_idx : glitch_idx + glitch_duration] -= np.random.uniform(1.8, 2.5)
        else:
            degraded_signal[glitch_idx : glitch_idx + glitch_duration] += np.random.uniform(1.8, 2.8)
            
    return np.clip(degraded_signal, 0.0, 3.3)

def generate_csv(filename, num_rows):
    data = np.zeros((num_rows, 641))
    
    for i in range(num_rows):
        data_byte = np.random.randint(0, 256)
        data[i, 0] = data_byte
        data[i, 1:] = generate_uart_frame(data_byte)
        
    df = pd.DataFrame(data)
    df.to_csv(filename, index=False, header=False)

if __name__ == "__main__":
    generate_csv("uart_cvae_training_data_severe.csv", 50000)