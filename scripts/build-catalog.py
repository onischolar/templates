"""Package every template folder and write catalog.json for OniScholar.

Each folder with a manifest.json becomes packages/<id>.zip. The workflow commits that folder
to the `releases` branch, so main holds only the sources, and pins each URL to that commit. The archive is byte-for-byte
reproducible, so the catalog only changes when a template does.

OniScholar offers an update when a version is newer than the installed one. The version is the
date of the template's last change, with a counter for further changes on that day: 2026.12.22,
then 2026.12.22.2. Verified templates ship with the app and keep the version they declare.
"""
import hashlib
import json
import os
import pathlib
import subprocess
import zipfile

root = pathlib.Path(__file__).resolve().parent.parent
packages = root / "packages"
published = "https://raw.githubusercontent.com/onischolar/templates/releases"
packages.mkdir(exist_ok=True)
for old in packages.glob("*.zip"):
    old.unlink()

log = subprocess.run(
    ["git", "log", "--format=@%cd", "--date=format-local:%Y.%-m.%-d", "--name-only"],
    cwd=root, env={**os.environ, "TZ": "UTC"}, capture_output=True, text=True, check=True,
).stdout
changes = {}
for commit in log.split("@")[1:]:
    day, *files = commit.split("\n")
    for folder in {file.split("/")[0] for file in files if "/" in file}:
        changes.setdefault(folder, []).append(day)


def version(folder):
    days = changes[folder]
    count = days.count(days[0])
    return days[0] if count == 1 else f"{days[0]}.{count}"


catalog = []
for manifest in sorted(root.glob("*/manifest.json")):
    folder = manifest.parent
    row = json.loads(manifest.read_text(encoding="utf-8"))
    assert row["id"] == folder.name, f"{folder.name}: id must match the folder"
    assert (folder / "template.typ").is_file(), f"{folder.name}: template.typ missing"
    if row.get("status") != "verified":
        row["version"] = version(folder.name)
    package = packages / f"{folder.name}.zip"
    with zipfile.ZipFile(package, "w", zipfile.ZIP_DEFLATED) as archive:
        for file in sorted(p for p in folder.rglob("*") if p.is_file() and p.name != ".DS_Store"):
            info = zipfile.ZipInfo(file.relative_to(folder).as_posix(), date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            packed = json.dumps(row, ensure_ascii=False, indent=2).encode() if file == manifest else file.read_bytes()
            archive.writestr(info, packed)
    row["packageUrl"] = f"{published}/{package.name}"
    row["sha256"] = hashlib.sha256(package.read_bytes()).hexdigest()
    catalog.append(row)

rows = ",\n".join(json.dumps(row, ensure_ascii=False, separators=(",", ":")) for row in catalog)
(root / "catalog.json").write_text(f'{{"templates":[\n{rows}\n]}}\n', encoding="utf-8")
print(f"{len(catalog)} templates")
