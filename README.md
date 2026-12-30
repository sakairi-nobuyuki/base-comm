# rover-communication

Portable SPI smoke test for **Raspberry Pi 5 (SPI master)** and **ESP32-C3-DevKitM-1 (SPI slave)**. Planned next steps: ESP32-C3 SoftAP, second ESP32-C3 STA, and K24 UART command/telemetry bridge. Current repository is **SPI-only**, not yet a YAMCS or Wi-Fi bridge.

## Wiring (power OFF while wiring)

| Raspberry Pi 5 GPIO header | ESP32-C3 DevKitM-1 | Signal |
|---|---|---|
| Pin 19 / GPIO10 | J3 pin 8 / GPIO7 | MOSI -> slave input |
| Pin 21 / GPIO9 | GPIO3 (check board header/pinout) | MISO <- slave output |
| Pin 23 / GPIO11 | J3 pin 9 / GPIO6 | CLK |
| Pin 24 / GPIO8 | GPIO10 (check board header/pinout) | CE0 / CS |
| Any GND (e.g. pin 6) | GND | common GND |

ESP32-C3 powered separately from its USB. **Do not connect 5 V to SPI GPIOs.** Ensure prior MOSI/MISO loopback jumper is removed before connecting ESP32. On the Pi, I2C/ADS1015 and SPI can coexist.

**Pin naming note:** GPIO numbers are NOT physical header pin numbers. Verify ESP32 GPIO3/GPIO10 header positions from the board's own pinout. The project intentionally avoids ESP32-C3 boot strapping pins GPIO2/8/9.

## Development host (Ubuntu + Docker)

Requirements: Docker Engine, USB-connected ESP32-C3, Linux serial device permission. ESP-IDF pinned to `espressif/idf:v5.5.2` (override with `IDF_IMAGE`).

```bash
make set-target
make build
ESP_PORT=/dev/ttyACM0 make flash
ESP_PORT=/dev/ttyACM0 make monitor
```

If the device is `/dev/esp32` (udev alias), use `ESP_PORT=/dev/esp32`. The script resolves symlinks. If permission is denied, check `ls -l /dev/ttyACM0` and user group membership (`dialout` on many Ubuntu systems). Avoid committing credentials.

## On Raspberry Pi 5

Activate SPI under `sudo raspi-config` -> Interface Options -> SPI, reboot if required. Check `/dev/spidev0.0` exists. Connect the five wires and wait for the ESP32 monitor to show `Waiting for SPI transaction...`.

Host native run:

```bash
sudo apt install python3-spidev
python3 raspberrypi/spi_test.py --message HELLO
```

Or run fully in Docker **on the Raspberry Pi** (Docker Engine required):

```bash
make pi-image
make pi-test
```

Expected Pi output: `TX=b'HELLO\\x00\\x00\\x00', RX=b'READY\\x00\\x00\\x00'`.
Expected ESP32 log: `Received 8 bytes: HELLO`.

## Limitations / next steps

- SPI slave only transfers when the master clocks; **this prototype has no READY handshake GPIO**. Wait for slave log before first transfer and avoid rapid back-to-back transfers. For production add a READY GPIO or robust framing and retries.
- SPI mode 0, 100 kHz, exactly 8-byte transfers; responses are preloaded (same transaction). This is a connectivity test, not a command protocol.
- SPI accesses a hardware peripheral: running the Pi test Docker container on an ordinary Ubuntu PC without `/dev/spidev0.0` does not work.
- No Wi-Fi AP / YAMCS bridge implemented yet.

## Push to GitHub

```bash
git init
git add .
git commit -m 'Initial Pi5 ESP32-C3 SPI smoke test'
git branch -M main
git remote add origin git@github.com:YOUR_USER/rover-communication.git
git push -u origin main
```

Create the empty GitHub repository first. This repo intentionally ignores generated `build/`, `sdkconfig`, and environment files.
