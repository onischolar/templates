"""Package every template folder and write the two catalogs for OniScholar.

A template is a folder with a manifest.json, in the folder of its kind; its name is the template's id. It becomes
packages/<id>.zip, which the workflow commits to the `releases` branch, so main holds only the sources, and pins each
URL to that commit. The archive is byte-for-byte reproducible, so the catalog only changes when a template does.

catalog/catalog.json lists every template and is published on the `catalog` branch. catalog.json, on main, is for
OniScholar up to 0.18: it leaves out the templates whose manifest says they `requires` a later version.

OniScholar offers an update when a version is newer than the installed one. The version is the
date of the template's last change, with a counter for further changes on that day: 2026.12.22,
then 2026.12.22.2. Moving a folder is not a change, nor is a commit whose subject starts with 文案: it only
rewords descriptions, which the catalog shows without an update. Verified templates ship with the app and keep the version
they declare.

aliases.json holds what people call a school, a funder or a journal, in any language (浙大, 東大, HKUST, JACS). The
catalog gives each template the ones of its own, for the search; the packages do not carry them, so adding a name
updates no template. `schools` and `phrases` are looked for in the template's Chinese name, the longest school first
(岘港大学 is not 港大), and `templates` go by id.

journals.json lists the journals checked against their own author guidelines to use a template they share with
others: one row each, with the template id, the journal's full name, its ISSN where known and the guideline that
was checked. Each name joins its template's aliases, so an author finds the template by the journal they submit to.
"""
import hashlib
import json
import os
import pathlib
import re
import subprocess
import zipfile

root = pathlib.Path(__file__).resolve().parent.parent
packages = root / "packages"
published = "https://raw.githubusercontent.com/onischolar/templates/releases"
packages.mkdir(exist_ok=True)
for old in packages.glob("*.zip"):
    old.unlink()

manifests = sorted((file for file in root.rglob("*/manifest.json")), key=lambda file: file.parent.name)
ids = {file.parent.name for file in manifests}
assert len(ids) == len(manifests), "two templates have the same id"

# A moved file has the status R100, and only its neighbours that really changed are listed as A or M.
log = subprocess.run(
    ["git", "-c", "core.quotePath=false", "log", "--format=%x01%cd %s", "--date=format-local:%Y.%-m.%-d", "--name-status",
     "-M100%", "--diff-filter=AMD"],
    cwd=root, env={**os.environ, "TZ": "UTC"}, capture_output=True, text=True, check=True,
).stdout
changes = {}
for commit in log.split("\x01")[1:]:
    subject, *files = commit.split("\n")
    day, _, title = subject.partition(" ")
    if title.startswith("文案"):
        continue
    for folder in {part for file in files for part in file.split("\t")[-1].split("/")[:-1] if part in ids}:
        changes.setdefault(folder, []).append(day)


def version(folder):
    days = changes[folder]
    count = days.count(days[0])
    return days[0] if count == 1 else f"{days[0]}.{count}"


names = json.loads((root / "aliases.json").read_text(encoding="utf-8"))
school = re.compile("|".join(map(re.escape, sorted(names["schools"], key=len, reverse=True))))
assert not (unknown := set(names["templates"]) - ids), f"aliases.json names templates that do not exist: {unknown}"
journals = json.loads((root / "journals.json").read_text(encoding="utf-8"))
assert not (unknown := {j["template"] for j in journals} - ids), f"journals.json names templates that do not exist: {unknown}"
for journal in journals:
    names["templates"].setdefault(journal["template"], []).append(journal["name"])


def aliases(row):
    title = row["name"]["zh"]
    found = [*names["templates"].get(row["id"], [])]
    found += [name for key in school.findall(title) for name in names["schools"][key]]
    found += [name for key, own in names["phrases"].items() if key in title for name in own if name not in title]
    return list(dict.fromkeys(found))


catalog = []
for manifest in manifests:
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
    if known := aliases(row):
        row["aliases"] = known
    row["packageUrl"] = f"{published}/{package.name}"
    row["sha256"] = hashlib.sha256(package.read_bytes()).hexdigest()
    catalog.append(row)



def write(file, rows):
    lines = ",\n".join(json.dumps(row, ensure_ascii=False, separators=(",", ":")) for row in rows)
    file.parent.mkdir(exist_ok=True)
    file.write_text(f'{{"templates":[\n{lines}\n]}}\n', encoding="utf-8")


write(root / "catalog" / "catalog.json", catalog)
write(root / "catalog.json", [row for row in catalog if "requires" not in row])
print(f"{len(catalog)} templates")
unnamed = [row["name"]["zh"] for row in catalog if re.search("大学|大學|学院|學院", row["name"]["zh"]) and not school.search(row["name"]["zh"])]
if unnamed:
    print(f"{len(unnamed)} templates of a school aliases.json does not know:", *unnamed, sep="\n  ")
