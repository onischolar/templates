"""Package every template folder and write the two catalogs for OniScholar.

A template is a folder with a manifest.json, in the folder of its kind; its name is the template's id. It becomes
packages/<id>.zip, which the workflow commits to the `releases` branch, so main holds only the sources, and pins each
URL to that commit. The archive is byte-for-byte reproducible, so the catalog only changes when a template does.

catalog/catalog.json lists every template and is published on the `catalog` branch. catalog.json, on main, is for
OniScholar up to 0.18.3, which does not read `requires`: it leaves out every template that has one.

`requires` is the first OniScholar version that can typeset the template. The catalog works it out from what
template.typ uses of the engine (see `features` below); a `requires` in the manifest is kept when it is later, for a
template that needs an engine fix rather than a new name.

OniScholar offers an update when a version is newer than the installed one. The version is the
date of the template's last change, with a counter for further changes on that day: 2026.12.22,
then 2026.12.22.2. Moving a folder is not a change, nor is a commit whose subject starts with 文案: it only
rewords descriptions, which the catalog shows without an update. Verified templates ship with the app and keep the version
they declare.

aliases.json holds what people call a school, a funder or a journal, in any language (浙大, 東大, HKUST, JACS). The
catalog gives each template the ones of its own, for the search; the packages do not carry them, so adding a name
updates no template. `schools` and `phrases` are looked for in the template's Chinese name, the longest school first
(岘港大学 is not 港大), and `templates` go by id.

checks/pdfua.json lists the templates whose sample manuscript exports as PDF/UA-1 (the check before each release
writes it); the catalog marks them "pdfua": true.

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


# What a template can use from /__oni__/prelude.typ and /__oni__/bib.typ, by the first OniScholar release that has it:
# a name, or a parameter of a name that is older (`name(param:`). From the git history of the engine
# (desktop/packages/manuscript/src/typst/prelude.typ and desktop/packages/typeset/src/std/bib.typ), back to 0.18.0.
# Add it under its release when the engine gains one: where the engine is at hand, the build stops at a name it
# defines that is neither here nor in `before`. A slot is not listed: templates read one with a default, so an
# older engine still typesets them.
features = {
    "0.18.1": ["oni-exceeds-page", "oni-table"],
    "0.18.2": ["cjk-faces", "env-kinds", "env-names", "latin-text", "manuscript-lang", "with-local-faces"],
    "0.18.3": ["oni-exceeds-page(share:"],
    "0.18.4": ["arranged-figures", "caption-en-above", "continued-table", "continued-tables", "entries-apart",
               "float-footnotes", "oni-academic-defaults(continued:", "oni-academic-defaults(mark-first:",
               "oni-academic-defaults(repeat-caption:", "oni-academic-defaults(table-align:", "oni-caption-en-above",
               "oni-figure-layout", "oni-figures", "oni-parts", "oni-passage", "oni-run-in-headings", "set-figure"],
    "0.18.5": ["oni-document"],
    "0.18.7": ["first-letter", "other-scripts", "own-direction"],
    "0.18.8": ["names-its-unit", "number-text"],
    "0.18.9": ["heading-name", "local-supplements"],
    "0.18.10": ["cross-reference", "lettered-number", "lettered-reference"],
    "0.18.17": ["page-footnotes"],
    "0.18.20": ["oni-document(titles:"],
}


# Names the engine had before 0.18.0 (prelude.typ and bib.typ at the 0.18.0 release): every template may use them.
before = ["latin-sans", "latin-serif", "mono-stack", "oni-academic-defaults", "oni-bib-default", "oni-chapter-numbering",
          "oni-embed-pdf-pages", "oni-env", "oni-figure", "oni-raw-block", "oni-subfigure", "oni-subfigures",
          "render-bib", "zh-fangsong", "zh-kai", "zh-sans", "zh-serif", "zh-strong"]


def release(text):
    return tuple(int(part) for part in text.split("."))


IDENT = r"[^\W\d][\w-]*"
OPEN, CLOSE = "([{", ")]}"


def brackets(code):
    """Where each bracket closes, and where each closing bracket opens. One left open closes with the bracket around
    it, or at the end."""
    shut, opened, stack = {}, {}, []
    for i, c in enumerate(code):
        if c in OPEN:
            stack.append(i)
        elif c in CLOSE:
            for k in range(len(stack) - 1, -1, -1):
                if code[stack[k]] == OPEN[CLOSE.index(c)]:
                    shut.update(dict.fromkeys(stack[k:], i))
                    opened[i] = stack[k]
                    del stack[k:]
                    break
    for i in stack:
        shut[i] = len(code)
    return shut, opened


def pattern(text, start, params):
    """The names a parameter list or a destructuring pattern binds, with where each is written. A parameter is the
    name before `:` (after it comes the default); in a destructuring pattern the name comes after `:`."""
    found, depth, item = [], 0, start
    for i in range(start, len(text) + 1):
        c = text[i] if i < len(text) else ","
        if c in OPEN:
            depth += 1
        elif c in CLOSE:
            depth -= 1
        if c != "," or depth:
            continue
        part = text[item:i]
        lead = len(part) - len(part.lstrip())
        body, at = part.strip(), item + lead
        if body.startswith(".."):
            body, at = body[2:], at + 2
        head = re.match(rf"({IDENT})\s*(:)?", body)
        if body.startswith("("):
            found += pattern(text[:at + len(body) - 1], at + 1, params)
        elif head and head.group(2) and not params:
            rest = body[head.end():]
            r = at + head.end() + len(rest) - len(rest.lstrip())
            if rest.strip().startswith("("):
                found += pattern(text[:r + len(rest.strip()) - 1], r + 1, params)
            elif name := re.fullmatch(IDENT, rest.strip()):
                found.append((name.group(), r))
        elif head:
            found.append((head.group(1), at))
        item = i + 1
    return [(name, at) for name, at in found if name != "_"]


class Scopes:
    """Which names a template file binds itself, and where in the file each binding holds."""

    def __init__(self, code):
        self.code = code
        self.shut, self.opened = brackets(code)
        self.blocks = sorted((o, e) for o, e in self.shut.items() if code[o] in "[{")
        self.held, self.sites = {}, set()
        for m in re.finditer(rf"\blet\s+(?:({IDENT})|\()", code):
            if m.group(1):
                self.bind(m.group(1), m.start(1), None)
                after = m.end()
                if code.startswith("(", after):
                    end = self.shut[after]
                    body = self.expression(self.equals(end + 1))
                    self.bind(m.group(1), m.start(1), m.start(1) + len(m.group(1)))
                    for name, at in pattern(code[:end], after + 1, True):
                        self.bind(name, at, *body)
                else:
                    start = self.expression(self.equals(after))[1]
                    self.bind(m.group(1), m.start(1), start)
            else:
                end = self.shut[m.end() - 1]
                start = self.expression(self.equals(end + 1))[1]
                for name, at in pattern(code[:end], m.end(), False):
                    self.bind(name, at, start)
        for m in re.finditer(rf"\bfor\s+(?:({IDENT})|\()", code):
            if m.group(1):
                names, end = [(m.group(1), m.start(1))], m.end()
            else:
                end = self.shut[m.end() - 1]
                names = pattern(code[:end], m.end(), False)
                end += 1
            if inn := re.compile(r"\s*in\b").match(code, end):
                for name, at in names:
                    self.bind(name, at, *self.expression(inn.end()))
        for m in re.finditer(r"=>", code):
            head = code[:m.start()].rstrip()
            if head.endswith(")"):
                close = len(head) - 1
                names = pattern(code[:close], self.opened.get(close, close) + 1, True)
            elif one := re.search(rf"(?<![\w.-])({IDENT})$", head):
                names = [(one.group(1), one.start(1))]
            else:
                continue
            for name, at in names:
                self.bind(name, at, *self.expression(m.end()))

    def equals(self, i):
        m = re.compile(r"\s*=(?!=)").match(self.code, i)
        return m.end() if m else i

    def expression(self, i):
        """Where the expression from i holds: up to the end of its line, a `,` or `;`, or the bracket around it."""
        code, end = self.code, len(self.code)
        while i < end and code[i] in " \t":
            i += 1
        start, j = i, i
        while j < end:
            c = code[j]
            if c in OPEN:
                j = self.shut[j] + 1
                continue
            if c in CLOSE or c in ",;\n":
                break
            j += 1
        return start, j

    def bind(self, name, at, start, end=None):
        """A binding written at `at`, which holds from start to end; a `let` holds to the end of its block."""
        self.sites.add((name, at))
        if start is None:
            return
        if end is None:
            end = min((e for o, e in self.blocks if o < at < e), default=len(self.code))
        self.held.setdefault(name, []).append((start, end))

    def engine(self, name, at):
        """Whether the name written at `at` is the engine's, not one the file binds there."""
        return (name, at) not in self.sites and not any(s <= at < e for s, e in self.held.get(name, ()))


def arguments(code, at, shut):
    """The argument list of the call that opens at `at`, with nested brackets left out."""
    outer, depth = [], 0
    for i in range(at + 1, shut[at]):
        c = code[i]
        if depth == 0 and c not in OPEN:
            outer.append(c)
        depth += (c in OPEN) - (c in CLOSE)
    return "".join(outer)


def uses(scopes, feature):
    name, _, param = feature.partition("(")
    code = scopes.code
    if name not in code:
        return False
    for m in re.finditer(rf"(?<![\w-]){re.escape(name)}(?![\w-])", code):
        if not scopes.engine(name, m.start()):
            continue
        if not param:
            return True
        call = re.compile(r"(?:\.with)?\(").match(code, m.end())
        if call and re.search(rf"(?<![\w-]){re.escape(param[:-1])}\s*:", arguments(code, call.end() - 1, scopes.shut)):
            return True
    return False


def requires(folder, written):
    """The latest release whose feature a file of the template uses. Comments and strings name no feature."""
    found = []
    for file in sorted(folder.rglob("*.typ")):
        raw = file.read_text(encoding="utf-8")
        code = re.sub(r'"(?:\\.|[^"\\\n])*"', '""', re.sub(r"/\*.*?\*/|(?<![:\w])//[^\n]*", "", raw, flags=re.S))
        if not any(f.partition("(")[0] in code for names in features.values() for f in names):
            continue
        scopes = Scopes(code)
        found += [v for v, names in features.items() for f in names if uses(scopes, f)]
    return max([*found, *([written] if written else [])], key=release, default=None)


def engine_names():
    """Every name prelude.typ and bib.typ define, from $ONI_ENGINE (the engine's desktop folder) or an engine checked
    out beside this repository or a folder above it, within the home folder. None when there is none, as on the
    workflow's runner."""
    own = "packages/manuscript/src/typst/prelude.typ", "packages/typeset/src/std/bib.typ"
    if os.environ.get("ONI_ENGINE"):
        found = [pathlib.Path(os.environ["ONI_ENGINE"])]
    else:
        inside = [parent for parent in root.parents if pathlib.Path.home() in parent.parents]
        found = [p / "desktop" for parent in inside for p in parent.iterdir() if (p / "desktop" / own[0]).is_file()][:1]
    if not found:
        return None
    names = set()
    for file in own:
        text = (found[0] / file).read_text(encoding="utf-8")
        for m in re.finditer(rf"^#let\s+(?:({IDENT})|\(([^)]*)\))", text, flags=re.M):
            names.update([m.group(1)] if m.group(1) else (n for n, _ in pattern(m.group(2), 0, False)))
    return {n for n in names if not n.startswith("__")}


if (defined := engine_names()) is None:
    print("No OniScholar engine here (set ONI_ENGINE to its desktop folder): its names are not checked against features")
else:
    listed = set(before) | {f.partition("(")[0] for names in features.values() for f in names}
    assert not (missing := defined - listed), f"the engine defines names that features does not list: {sorted(missing)}"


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
pdfua_file = root / "checks" / "pdfua.json"
pdfua = set(json.loads(pdfua_file.read_text(encoding="utf-8"))) if pdfua_file.is_file() else set()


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
    if needed := requires(folder, row.get("requires")):
        row["requires"] = needed
    if known := aliases(row):
        row["aliases"] = known
    if row["id"] in pdfua:
        row["pdfua"] = True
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
counts = {}
for row in catalog:
    counts[row.get("requires", "-")] = counts.get(row.get("requires", "-"), 0) + 1
print("requires:", ", ".join(f"{v} {n}" for v, n in sorted(counts.items(), key=lambda c: release(c[0]) if c[0] != "-" else ())))
unnamed = [row["name"]["zh"] for row in catalog if re.search("大学|大學|学院|學院", row["name"]["zh"]) and not school.search(row["name"]["zh"])]
if unnamed:
    print(f"{len(unnamed)} templates of a school aliases.json does not know:", *unnamed, sep="\n  ")
