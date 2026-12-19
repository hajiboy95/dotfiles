#!/usr/bin/python3 -I
"""StableBar stream: GPU load and network throughput history.

Prints one JSON line every INTERVAL seconds with `series.gpu`,
`series.down` and `series.up` (60 samples, 0..1) for the resources
popup's graphs. GPU is ioreg's "Device Utilization %" of the Apple
GPU (no sudo); network sums the en* interfaces' byte counters, as
StableBar's native network provider does, scaled to the window's
peak (at least 1 Mbit/s).
"""

import json
import re
import subprocess
import sys
import time

INTERVAL = 2.0
WINDOW = 60
FLOOR = 125_000.0  # bytes/s = 1 Mbit/s

GPU_RE = re.compile(rb'"Device Utilization %"=(\d+)')


def gpu_percent():
    try:
        out = subprocess.run(
            ["/usr/sbin/ioreg", "-r", "-d", "1", "-c", "IOAccelerator"],
            capture_output=True,
            timeout=2,
        ).stdout
    except Exception:
        return 0
    match = GPU_RE.search(out)
    return int(match.group(1)) if match else 0


def net_bytes():
    try:
        out = subprocess.run(
            ["/usr/sbin/netstat", "-ibn"],
            capture_output=True,
            text=True,
            timeout=2,
        ).stdout
    except Exception:
        return 0, 0
    down = up = 0
    for line in out.splitlines():
        cols = line.split()
        if len(cols) < 11 or not cols[0].startswith("en"):
            continue
        if not cols[2].startswith("<Link"):
            continue
        try:
            down += int(cols[6])
            up += int(cols[9])
        except ValueError:
            pass
    return down, up


def scaled(samples):
    peak = max(max(samples), FLOOR)
    return [round(s / peak, 4) for s in samples]


def main():
    gpu = [0.0] * WINDOW
    down = [0.0] * WINDOW
    up = [0.0] * WINDOW
    last = net_bytes()
    last_t = time.monotonic()
    while True:
        time.sleep(INTERVAL)
        now = net_bytes()
        now_t = time.monotonic()
        span = max(now_t - last_t, 0.001)
        rate_down = max(now[0] - last[0], 0) / span
        rate_up = max(now[1] - last[1], 0) / span
        last, last_t = now, now_t
        g = gpu_percent()
        gpu = gpu[1:] + [g / 100.0]
        down = down[1:] + [rate_down]
        up = up[1:] + [rate_up]
        line = {
            "text": "",
            "fields": {"gpu": str(g)},
            "values": {"gpu": g / 100.0, "down": rate_down, "up": rate_up},
            "series": {"gpu": gpu, "down": scaled(down), "up": scaled(up)},
        }
        sys.stdout.write(json.dumps(line) + "\n")
        sys.stdout.flush()


if __name__ == "__main__":
    main()
