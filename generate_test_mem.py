"""Generate deterministic ROM test vectors for the 784 -> 32 -> 10 FPGA NN.

All hidden-layer weights = 1; all biases = 0.
Only output neuron 5 has weights = 1; all other output weights = 0.
Expected for input pixels all 1 and SHIFT=8:
  hidden activations = 3, output score[5] = 96, prediction = 5.
"""
from pathlib import Path

out_dir = Path(__file__).resolve().parent
weights = []
for group in range(4):
    for pixel in range(784):
        weights.append('01' * 8)
for group in range(2):
    for hidden_idx in range(32):
        lane_weights = [1 if (group * 8 + lane) == 5 else 0
                        for lane in range(8)]
        # Lane 0 is bits [7:0], so it is rightmost in hex.
        weights.append(''.join(f'{w:02x}' for w in reversed(lane_weights)))
assert len(weights) == 3200
(out_dir / 'weights.mem').write_text('\n'.join(weights) + '\n')
(out_dir / 'biases.mem').write_text(('0' * 64 + '\n') * 6)
print('Generated weights.mem (3200 lines) and biases.mem (6 lines).')
