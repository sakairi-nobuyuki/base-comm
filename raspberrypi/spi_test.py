#!/usr/bin/env python3
"""Pi 5 SPI0 CE0 -> ESP32-C3 SPI slave (8 bytes, mode 0)."""
import argparse
import time
import spidev


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--message", default="HELLO")
    parser.add_argument("--speed", type=int, default=100_000)
    parser.add_argument("--count", type=int, default=1)
    parser.add_argument("--interval", type=float, default=0.5)
    args = parser.parse_args()
    msg = args.message.encode("ascii")
    if len(msg) > 8:
        parser.error("--message must be at most 8 ASCII bytes")
    payload = msg.ljust(8, b"\x00")
    spi = spidev.SpiDev()
    try:
        spi.open(0, 0)
        spi.mode = 0
        spi.max_speed_hz = args.speed
        for idx in range(args.count):
            response = bytes(spi.xfer2(list(payload)))
            print(f"[{idx+1}] TX={payload!r}, RX={response!r}")
            if idx + 1 < args.count:
                time.sleep(args.interval)
    finally:
        spi.close()


if __name__ == "__main__":
    main()
