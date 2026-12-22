"""Package every template folder and write catalog.json for OniScholar.

Each folder with a manifest.json becomes packages/<id>.zip. The workflow publishes that folder
as the `packages` branch, so main holds only the sources. The archive is byte-for-byte
reproducible, so the catalog only changes when a template does.
"""
import hashlib
import json
import pathlib
import zipfile

root = pathlib.Path(__file__).resolve().parent.parent
packages = root / "packages"
published = "https://raw.githubusercontent.com/onischolar/templates/packages"
packages.mkdir(exist_ok=True)
for old in packages.glob("*.zip"):
    old.unlink()

catalog = []
for manifest in sorted(root.glob("*/manifest.json")):
    folder = manifest.parent
    row = json.loads(manifest.read_text(encoding="utf-8"))
    assert row["id"] == folder.name, f"{folder.name}: id must match the folder"
    assert (folder / "template.typ").is_file(), f"{folder.name}: template.typ missing"
    package = packages / f"{folder.name}.zip"
    with zipfile.ZipFile(package, "w", zipfile.ZIP_DEFLATED) as archive:
        for file in sorted(p for p in folder.rglob("*") if p.is_file() and p.name != ".DS_Store"):
            info = zipfile.ZipInfo(file.relative_to(folder).as_posix(), date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            archive.writestr(info, file.read_bytes())
    row["packageUrl"] = f"{published}/{package.name}"
    row["sha256"] = hashlib.sha256(package.read_bytes()).hexdigest()
    catalog.append(row)

rows = ",\n".join(json.dumps(row, ensure_ascii=False, separators=(",", ":")) for row in catalog)
(root / "catalog.json").write_text(f'{{"templates":[\n{rows}\n]}}\n', encoding="utf-8")
print(f"{len(catalog)} templates")
