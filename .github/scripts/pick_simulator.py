"""Print the UDID of an available iPad simulator, preferring a large iPad Pro."""
import json
import subprocess

devices = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"]))["devices"]
ipads = [d for runtime, ds in devices.items() if "iOS" in runtime for d in ds if "iPad" in d["name"]]
ipads.sort(key=lambda d: ("Pro" not in d["name"], "13" not in d["name"], d["name"]))
print(ipads[0]["udid"])
