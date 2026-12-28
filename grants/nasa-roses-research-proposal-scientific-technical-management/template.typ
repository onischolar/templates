#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let legacy-part = meta.at("document_part", default: "")
  let attachment = if legacy-part == "resources" { "expertise" } else if legacy-part in ("standard", "anonymous") { "proposal" } else if legacy-part in ("draft", "budget") { legacy-part } else { meta.at("attachment", default: "proposal") }
  let combined = attachment == "draft"
  let anonymous = (legacy-part == "anonymous" or meta.at("review", default: "named") == "dapr" or meta.at("is_blind", default: false)) and attachment != "expertise"
  let title = meta.at("title", default: "")
  let authors = meta.at("authors", default: ())
  // Earlier and alternate draft section names share one official destination.
  let base-aliases = ("body": ("technical",), "work-effort-anonymous": ("effort-anon",), "work-effort": ("effort",), "biosketches": ("biosketch",), "current-pending": ("support",), "support-letters": ("letters",),)
  let aliases = if attachment == "budget" { base-aliases + ("total-budget": ("budget-details",)) } else if anonymous { base-aliases + ("redacted-budget": ("budget-justification", "budget-details")) } else { base-aliases }
  let src(k) = {
    let values = ((k,) + aliases.at(k, default: ())).map(key => slots.at(key, default: none))
    let unique = ()
    for value in values {
      if value not in (none, "", [], [ ]) and not unique.contains(value) {
        unique.push(value)
      }
    }
    if unique.len() == 0 { none } else { unique.join(parbreak()) }
  }
  let has(k) = src(k) not in (none, "", [], [ ])
  let bib = has("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let inline-plan = meta.at("osdmp_location", default: "separate") == "within"
  let put(k, parent: 1) = if has(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  let aff(a) = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }).filter(x => x != "").dedup().join("; ")
  set document(title: if title in (none, "") { "Research proposal" } else { title })
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: center + bottom)
  // The solicitation limits solid text to 15 characters/inch and 5.5 lines/inch.
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: 12pt, hyphenate: true)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let section(name, key) = if has(key) {
    heading(level: 1, name)
    put(key)
  }
  let personnel = {
    if anonymous {
      section("Table of Personnel and Work Effort", "work-effort-anonymous")
    } else if has("work-effort") {
      section("Table of Personnel and Work Effort", "work-effort")
    } else if authors.len() > 0 {
      heading(level: 1, "Table of Personnel and Work Effort")
      table(columns: (1.2fr, 1.3fr, 1fr, 1fr), align: left + top,
        table.header([*Personnel*], [*Institution*], [*NASA-funded effort*], [*Other effort*]),
        ..authors.map(a => (a.at("name", default: ""), aff(a), [], [])).flatten())
    }
  }
  let plan = section("Open Science and Data Management Plan", "osdmp")
  if attachment == "summary" {
    if title != "" { text(weight: "bold", title); parbreak() }
    if has("abstract") { src("abstract") }
    else if has("body") { src("body") }
  } else if attachment == "budget" {
    section("Total Budget", "total-budget")
  } else if attachment == "expertise" {
    heading(level: 1, "Expertise and Resources Not Anonymized")
    put("expertise")
    personnel
    section("Biographical Sketches / CVs", "biosketches")
    section("Current and Pending Support", "current-pending")
    section("Statements of Commitment and Support", "support-letters")
    section("Facilities and Equipment", "facilities")
  } else {
    if combined {
      heading(level: 1, "Combined working draft (not a submission attachment)")
      section("Online Summary", "abstract")
      if has("abstract") { pagebreak(weak: true) }
    }
    if meta.at("contents", default: false) {
      outline(title: "Table of Contents", depth: 2)
      pagebreak(weak: true)
    }
    if title != "" { text(weight: "bold", title); parbreak() }
    heading(level: 1, "Science/Technical/Management")
    put("body")
    if inline-plan { plan }
    if bib {
      heading(level: 1, "References")
      render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 3pt)
    }
    if not inline-plan and has("osdmp") {
      pagebreak(weak: true)
      plan
    }
    personnel
    if not anonymous {
      section("Biographical Sketches / CVs", "biosketches")
      section("Current and Pending Support", "current-pending")
      section("Statements of Commitment and Support", "support-letters")
    }
    if anonymous {
      section("Redacted Budget Narrative", "redacted-budget")
    } else {
      section("Budget Narrative", "budget-justification")
      section("Budget Details", "budget-details")
    }
    put("appendix")
    if combined and not anonymous {
      section("Anonymized Personnel and Work Effort (separate draft)", "work-effort-anonymous")
      section("Redacted budget (separate draft)", "redacted-budget")
      section("Expertise and Resources Not Anonymized (separate attachment)", "expertise")
      section("Total Budget (separate attachment)", "total-budget")
    }
    if not anonymous {
      section("Facilities and Equipment", "facilities")
      // Optional acknowledgement text is retained in an ordinary named proposal.
      put("acknowledgements")
    }
  }
  let oni-omission-notice(key, en, zh, hant, fr) = {
    if slots.at(key, default: none) not in (none, "", [], [ ], ()) {
      let code = meta.at("lang_code", default: "en")
      let lang = meta.at("lang", default: "en")
      let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { hant }
        else if code == "zh" { zh }
        else if code == "fr" { fr }
        else { en }
      block(width: 100%, above: 5pt, inset: 5pt, stroke: 0.5pt, breakable: true, text(weight: "bold", notice))
    }
  }
  if attachment == "proposal" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose NSPIRES summary draft to review it before submission.", "此导出件不包含摘要，提交前请切换至NSPIRES 摘要草稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至NSPIRES 摘要草稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez NSPIRES summary draft pour le vérifier avant soumission.")
  }
}
