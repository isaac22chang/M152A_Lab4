import serial
import time

PORT = "COM14"
BAUD = 9600

with open("test_pixels.mem") as f:
    pixels = [int(x, 16) for x in f.read().split()]

with open("expected_digits.mem") as f:
    expected = [int(x, 16) for x in f.read().split()]

with open("test_labels.mem") as f:
    labels = [int(x, 16) for x in f.read().split()]

with serial.Serial(PORT, BAUD, timeout=3) as ser:
    time.sleep(0.5)
    ser.reset_input_buffer()

    for i in range(5):
        image = bytes(pixels[i * 784:(i + 1) * 784])

        assert len(image) == 784

        print(f"Sending image {i}...")

        ser.write(image)
        ser.flush()

        result = ser.read(1)

        if not result:
            print("FAIL: No response from FPGA")
            break

        prediction = result[0]

        status = "PASS" if prediction == expected[i] else "FAIL"

        print(f"Label: {labels[i]}")
        print(f"Expected: {expected[i]}")
        print(f"FPGA: {prediction}")
        print(status)
        print()

        time.sleep(1)

