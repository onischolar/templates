#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures
  let src(k) = slots.at(k, default: none)
  let present(k) = src(k) not in (none, "", [], [ ])
  let selected = meta.at("attachment", default: "draft")
  let career = meta.at("program_type", default: "training") == "career"
  let title = meta.at("title", default: "")
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  // NIH assembles the final application with its own headers, pagination and bookmarks.
  set document(title: title, author: ())
  set page(paper: "us-letter", margin: 0.5in, numbering: none, header: none, footer: none)
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show link: set text(fill: black)
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: table): set figure(numbering: "A")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt)
  set math.equation(numbering: "(1)")
  let label(name, depth: 1) = heading(numbering: none, level: depth, outlined: false, name)
  let section(k, name, depth: 1, required: false) = if present(k) or required {
    label(name, depth: depth)
    if present(k) { src(k) }
  }
  let program = if career {
    label([Research Career Development Program Plan])
    // Institutional K programs follow the structure specified by their NOFO.
    for k in ("background", "abstract", "administration", "program-faculty", "proposed-training", "body", "acknowledgements", "evaluation", "candidates-retention", "institution-environment", "training-outcomes") {
      if present(k) { src(k) }
    }
  } else {
    label([A. Background])
    if present("background") { src("background") }
    if present("abstract") { src("abstract") }
    label([B. Program Plan])
    section("administration", [a. Program Administration (Training Program Director(s)/Principal Investigator(s))], depth: 2)
    section("program-faculty", [b. Program Faculty], depth: 2)
    label([c. Proposed Training], depth: 2)
    if present("proposed-training") { src("proposed-training") }
    if present("body") { src("body") }
    if present("acknowledgements") { src("acknowledgements") }
    section("evaluation", [d. Training Program Evaluation], depth: 2)
    section("candidates-retention", [e. Trainee Candidates and Retention Plans], depth: 2)
    section("institution-environment", [f. Institutional Environment and Commitment to Training], depth: 2)
    section("training-outcomes", [g. Training Outcomes], depth: 2)
  }
  let progress = {
    section("progress-overview", [Program Overview], required: true)
    section("trainee-progress", [Progress of Those Appointed to the Grant], required: true)
  }
  let references = {
    label([Bibliography & References Cited])
    if bib { render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 6pt) }
  }
  let attachments = (
    (key: "program", exists: ("background", "abstract", "administration", "program-faculty", "proposed-training", "body", "acknowledgements", "evaluation", "candidates-retention", "institution-environment", "training-outcomes").any(present), value: program),
    (key: "conduct", exists: present("conduct"), value: section("conduct", [Plan for Instruction in the Responsible Conduct of Research], required: true)),
    (key: "reproducibility", exists: present("reproducibility"), value: section("reproducibility", [Plan for Instruction in Methods for Enhancing Reproducibility], required: true)),
    (key: "leadership", exists: present("leadership"), value: section("leadership", [Multiple PD/PI Leadership Plan], required: true)),
    (key: "progress", exists: ("progress-overview", "trainee-progress").any(present), value: progress),
    (key: "introduction", exists: present("introduction"), value: section("introduction", [Introduction to Application], required: true)),
    (key: "support", exists: present("support-letters"), value: {
      // Support letters are provided by the institutions/signatories, not generated here.
      if present("support-letters") { src("support-letters") }
    }),
    (key: "appendix", exists: present("appendix"), value: {
      // Only materials explicitly permitted by NIH or the NOFO may be submitted.
      if present("appendix") { src("appendix") }
    }),
    (key: "references", exists: bib, value: references),
  )
  if selected == "draft" {
    if title != "" { label(title) }
    let used = attachments.filter(a => a.exists)
    for (i, a) in used.enumerate() {
      if i > 0 { pagebreak(weak: true) }
      a.value
    }
  } else {
    let a = attachments.find(a => a.key == selected)
    if a != none { a.value }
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
  if selected == "program" {
    oni-omission-notice("appendix", "Appendix not included in this export — choose Appendix (permitted materials only) to review it before submission.", "此导出件不包含附录，提交前请切换至附录（仅获准材料）查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至附錄（仅获准材料）查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Appendix (permitted materials only) pour le vérifier avant soumission.")
  }
  if meta.at("attachment", default: "draft") in ("program", "conduct", "reproducibility", "leadership", "progress", "introduction", "support", "appendix",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Bibliography & References Cited » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Bibliography & References Cited」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “Bibliography & References Cited” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
