import serial
import time
import sys

def wait_for_ok(ser):
    """Wait until 'ok' or 'done' response received."""
    while True:
        if ser.in_waiting > 0:
            line = ser.readline().decode(errors='ignore').strip()
            if line:
                print(f"Received: {line}", flush=True)
                if "ok" in line.lower() or "done" in line.lower():
                    break
        else:
            time.sleep(0.01)

def main():
    port_name = 'COM7'       # Replace with your correct port
    baud_rate = 115200       # Match your machine’s baud rate

    try:
        with serial.Serial(port=port_name, baudrate=baud_rate, timeout=1) as ser:
            time.sleep(2)
            ser.reset_input_buffer()

            # Read full G-code command block from Flutter (single line)
            code = sys.stdin.readline().strip()
            print(f"Received command block: {code}", flush=True)

            # Convert " - " separators into line breaks
            command = code.replace(" - ", "\n").strip()

            # Split into individual G-code lines
            lines = [ln.strip() for ln in command.split("\n") if ln.strip()]

            for i, line in enumerate(lines):
                ser.write((line + '\n').encode())
                print(f"Sent: {line}", flush=True)
                wait_for_ok(ser)
                print(f"LineExecuted: {line}", flush=True)  # Notify Flutter that this line executed

            print("All G-code lines executed successfully.", flush=True)

    except serial.SerialException as e:
        print(f"SerialError: {e}", flush=True)
    except Exception as e:
        print(f"Error: {e}", flush=True)

if __name__ == '__main__':
    main()
