"""Print the UDID of an available iPad simulator: the newest iOS runtime, preferring a 13-inch iPad Pro."""
import json
import re
import subprocess

devices = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"]))["devices"]


def version(runtime):
    m = re.search(r"iOS-(\d+)-(\d+)", runtime)
    return (int(m.group(1)), int(m.group(2))) if m else (0, 0)


ipads = [(version(runtime), d) for runtime, ds in devices.items() if "iOS" in runtime for d in ds if "iPad" in d["name"]]
ipads.sort(key=lambda vd: (tuple(-x for x in vd[0]), "Pro" not in vd[1]["name"], "13" not in vd[1]["name"], vd[1]["name"]))
v, d = ipads[0]
print(f"{d['name']} iOS {v[0]}.{v[1]}", file=__import__("sys").stderr)
print(d["udid"])
