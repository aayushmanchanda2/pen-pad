"""Copy attachments exported by xcresulttool to <out>/<attachment name>.png."""
import json, pathlib, re, shutil, sys

src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
manifest = json.loads((src / "manifest.json").read_text())
for test in manifest:
    for a in test.get("attachments", []):
        name = a.get("suggestedHumanReadableName") or a["exportedFileName"]
        name = re.sub(r"_\d+_[0-9A-F-]{36}", "", pathlib.Path(name).stem) + ".png"
        if not (out / name).exists():
            shutil.copy(src / a["exportedFileName"], out / name)
            print(name)
