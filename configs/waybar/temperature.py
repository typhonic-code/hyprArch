"""Waybar readings inspired by HyDE cpuinfo.sh and gpuinfo.sh."""
import json
from pathlib import Path
import shutil
import subprocess
import sys


def read(path):
    try:
        return path.read_text().strip()
    except OSError:
        return ""


def temperature(device, root=Path("/sys/class/hwmon")):
    drivers = {
        "cpu": ("coretemp", "k10temp", "zenpower", "cpu_thermal"),
        "gpu": ("amdgpu", "nouveau", "nvidia", "i915", "xe"),
    }
    readings = []
    for chip in root.glob("hwmon*"):
        if read(chip / "name") not in drivers[device]:
            continue
        for sensor in chip.glob("temp*_input"):
            label = read(sensor.with_name(sensor.name.replace("_input", "_label")))
            if device == "cpu" and label and not label.startswith(("Package", "Tctl", "Tdie", "Core ")):
                continue
            if device == "gpu" and label and label.lower() not in ("edge", "gpu", "gpu core"):
                continue
            try:
                readings.append(round(int(read(sensor)) / 1000))
            except ValueError:
                continue
    if readings:
        return max(readings)
    if device == "gpu" and shutil.which("nvidia-smi"):
        try:
            output = subprocess.check_output(
                ["nvidia-smi", "--query-gpu=temperature.gpu", "--format=csv,noheader,nounits"],
                text=True, stderr=subprocess.DEVNULL, timeout=3,
            )
            return max((int(v) for v in output.splitlines() if v.isdigit()), default=None)
        except (OSError, subprocess.SubprocessError):
            return None


def module(device, degrees):
    if degrees is None:
        return {"text": ""}
    bucket = min(100, max(0, degrees // 5 * 5))
    icon = "" if device == "cpu" else ""
    return {
        "text": f"{icon} {degrees}°C",
        "tooltip": f"{device.upper()} temperature: {degrees}°C",
        "class": f"temp-{bucket}",
    }


if __name__ == "__main__":
    device = sys.argv[1]
    print(json.dumps(module(device, temperature(device))))
