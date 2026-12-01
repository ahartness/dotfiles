#!/usr/bin/env python3
"""Print one lightweight desktop statistic in the bar's JSON format."""

import json
import os
from pathlib import Path
import shutil
import sys


def statistic(kind):
    if kind == "load":
        loads = os.getloadavg()
        return f"LOAD {loads[0]:.1f}", (
            f"System load (1 / 5 / 15 min): {loads[0]:.2f} / "
            f"{loads[1]:.2f} / {loads[2]:.2f}\n"
            f"{os.cpu_count()} logical CPUs — click to open btop"
        )
    if kind == "memory":
        memory = {}
        for line in Path("/proc/meminfo").read_text().splitlines():
            key, value = line.split(":", 1)
            memory[key] = int(value.split()[0])
        total = memory["MemTotal"]
        used = total - memory["MemAvailable"]
        return f"RAM {used / total:.0%}", (
            f"Memory: {used / 1048576:.1f} / {total / 1048576:.1f} GiB used\n"
            "Based on available memory — click to open btop"
        )
    if kind == "disk":
        disk = shutil.disk_usage(Path.home())
        return f"FREE {disk.free / 2**30:.0f}G", (
            f"Home filesystem: {disk.free / 2**30:.1f} GiB free "
            f"of {disk.total / 2**30:.1f} GiB\nClick to open btop"
        )
    raise ValueError(f"Unknown statistic: {kind}")


if __name__ == "__main__":
    text, tooltip = statistic(sys.argv[1])
    print(json.dumps({"text": text, "tooltip": tooltip}))
