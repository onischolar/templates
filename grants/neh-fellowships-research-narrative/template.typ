#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let legacy-part = meta.at("document_part", default: "")
  let mode = if legacy-part == "data-sample" { "data" } else if legacy-part == "data-management" { "dmp" } else if legacy-part != "" { legacy-part } else { meta.at("attachment", default: "draft") }
  let blind = meta.at("is_blind", default: false)
  let title = meta.at("title", default: "")
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let applicant = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  // Earlier and alternate draft section names share one official destination.
  let aliases = ("organization": ("methods",), "translated-text": ("translation",),)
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
  let put(k, parent: 1) = if has(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  set document(title: if title in (none, "") { "Research proposal" } else { title })
  // The 2026 programme explicitly prohibits running headers and cover pages in narrative.pdf.
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: 11pt, hyphenate: true)
  show table.cell: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.caption: set text(size: 11pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let section(name, key) = {
    heading(level: 1, name)
    put(key)
  }
  let optional(name, key) = if has(key) { section(name, key) }
  let narrative = {
    section("Significance and contribution", "significance")
    section("Organization, concepts, and methods", "organization")
    put("body")
    section("Competencies, skills, and access", "competencies")
    section("Final product and dissemination", "dissemination")
  }
  let workplan = {
    heading(level: 1, "Work Plan")
    put("workplan")
    if mode == "workplan" and not has("workplan") { put("body") }
  }
  let references = {
    heading(level: 1, "Bibliography")
    if bib { render-bib(slots.bibliography, size: 11pt, leading: 3pt, entry-spacing: 3pt) }
  }
  let resume = {
    if applicant != "" { align(center, text(weight: "bold", size: 12pt, applicant)) }
    put("resume")
    optional("Current and past positions", "positions")
    optional("Education", "education")
    optional("Awards and honors", "honors")
    optional("Publications", "publications")
    optional("Professional activities", "activities")
    optional("Skills and languages", "skills")
  }
  let translation = {
    if has("original-text") { section("Original text", "original-text") }
    if has("translated-text") {
      if has("original-text") { pagebreak(weak: true) }
      section("Edited or translated text", "translated-text")
    }
  }
  if mode == "narrative" { narrative }
  else if mode == "workplan" { workplan }
  else if mode == "bibliography" { references }
  else if mode == "resume" { resume }
  else if mode == "translation" { translation }
  else if mode == "visual" { if has("visual") { put("visual", parent: 0) } else { put("body", parent: 0) } }
  else if mode == "data" { if has("data-sample") { put("data-sample", parent: 0) } else { put("body", parent: 0) } }
  else if mode == "dmp" { section("Data Management Plan", "data-management") }
  else {
    if title != "" { align(center, text(weight: "bold", size: 14pt, title)) }
    if applicant != "" { align(center, applicant) }
    if has("abstract") { optional("Working summary (draft only)", "abstract") }
    narrative
    if has("workplan") { pagebreak(weak: true); workplan }
    if bib { pagebreak(weak: true); references }
    if ("resume", "positions", "education", "honors", "publications", "activities", "skills").any(has) { pagebreak(weak: true); resume }
    if has("original-text") or has("translated-text") { pagebreak(weak: true); translation }
    if has("visual") { pagebreak(weak: true); put("visual", parent: 0) }
    if has("data-sample") { pagebreak(weak: true); put("data-sample", parent: 0) }
    if has("data-management") { pagebreak(weak: true); section("Data Management Plan", "data-management") }
    if has("appendix") { pagebreak(weak: true); optional("Working appendix (draft only)", "appendix") }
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
  if mode == "narrative" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含摘要，提交前请切换至合并草稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並草稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
    oni-omission-notice("appendix", "Appendix not included in this export — choose Combined working draft to review it before submission.", "此导出件不包含附录，提交前请切换至合并草稿查看并按申请规定处理。", "此導出件不包含附錄，提交前請切換至合並草稿查看並按申請規定处理。", "Annexe ne figure pas dans cet export — choisissez Combined working draft pour le vérifier avant soumission.")
  }
  if meta.at("attachment", default: "draft") in ("narrative", "workplan", "resume", "translation", "visual", "data", "dmp",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Bibliography (1 page) » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Bibliography (1 page)」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “Bibliography (1 page)” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
