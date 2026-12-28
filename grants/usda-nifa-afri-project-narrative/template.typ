#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let selected = meta.at("attachment", default: "draft")
  let grant = meta.at("grant_type", default: "standard")
  let program = meta.at("program", default: "fas")
  let application = meta.at("application_type", default: "new")
  let resubmission = application in ("resubmission", "renewal-resubmission")
  let renewal = application in ("renewal", "renewal-resubmission")
  let previous = meta.at("previous_number", default: "")
  let commodity = meta.at("commodity_topic", default: "")
  let title = meta.at("title", default: "")
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let src(k) = slots.at(k, default: none)
  let present(k) = src(k) not in (none, "", [], [ ])
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let affiliation(a) = {
    let names = a.at("affiliation_list", default: ()).map(u => {
    if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
    }).filter(x => x != "").dedup()
    if names.len() > 0 { names.join("; ") } else { a.at("affiliation", default: "") }
  }
  let put(k, parent: 1) = if present(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  let header = (
    draft: "AFRI – Combined working draft",
    summary: "Project Summary",
    narrative: "Project Narrative",
    references: "Bibliography & References Cited",
  ).at(selected, default: "Project Narrative")
  set document(title: title)
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: center + bottom,
    header: if selected == "summary" { none } else { align(center, text(size: 12pt, header)) })
  set text(font: latin-serif, size: 12pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show heading.where(level: 7): set text(weight: "regular", style: "italic")
  show heading.where(level: 8): set text(weight: "regular", style: "italic")
  show link: it => it.body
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
  let major(name) = heading(numbering: none, level: 1, outlined: false, name)
  let subsection(name, key) = {
    heading(numbering: none, level: 2, outlined: false, name)
    put(key, parent: 2)
  }
  let section(name, key) = {
    major(name)
    put(key)
  }
  let summary = {
    block(width: 100%, stroke: 1.5pt, inset: 9pt, align(center, text(size: 14pt, weight: "bold", [PROJECT SUMMARY])))
    v(4pt)
    grid(columns: (auto, 1fr), column-gutter: 5pt, text(weight: "bold", [Title:]), title)
    let rows = if authors.len() == 0 { (text(weight: "bold", [PD:]), [ ], text(weight: "bold", [Institution:]), [ ]) } else {
      authors.enumerate().map(((i, a)) => (
        text(weight: "bold", if i == 0 { [PD:] } else { [CO-PD:] }),
        a.at("name", default: ""),
        text(weight: "bold", [Institution:]),
        affiliation(a),
      )).flatten()
    }
    table(columns: (auto, 1fr, auto, 1.25fr), align: left + top, inset: (x: 3pt, y: 3pt),
      stroke: (bottom: 0.4pt + luma(180)), ..rows)
    block(width: 100%, stroke: 0.55pt, inset: 5pt, {
      if present("abstract") { src("abstract") }
      else if selected == "summary" and present("body") { src("body") }
      if program == "fas" and commodity != "" {
        parbreak()
        [This proposal is submitted in response to the commodity board topic: #commodity.]
      }
    })
  }
  let narrative = {
    if resubmission or present("previous-review") {
      if previous != "" { [Previous proposal number: #previous]; parbreak() }
      section("Response to Previous Review", "previous-review")
      // The required response is the first page and is excluded from the narrative limit.
      pagebreak(weak: true)
    }
    if title != "" { text(weight: "bold", title); parbreak() }
    if program == "fas" and (renewal or present("progress-report")) { section("Progress Report", "progress-report") }
    section("Introduction", "introduction")
    section("Rationale and Significance", "rationale")
    major("Approach")
    if program == "fas" and grant == "workshop" {
      subsection("Justification for the meeting", "workshop-justification")
      put("body", parent: 2)
      put("objectives", parent: 2)
      put("methods", parent: 2)
      put("timetable", parent: 2)
      subsection("Recent meetings", "previous-meetings")
      subsection("Organising committee and affiliations", "organising-committee")
      subsection("Proposed programme or agenda", "workshop-agenda")
      subsection("Announcement or invitation method", "workshop-announcement")
    } else if program == "fas" and grant == "sabbatical" {
      subsection("Applicant interests and goals", "sabbatical-interests")
      put("body", parent: 2)
      put("objectives", parent: 2)
      put("methods", parent: 2)
      put("timetable", parent: 2)
      subsection("Proposed sabbatical project", "sabbatical-project")
      subsection("Enhancement of capabilities", "sabbatical-capabilities")
      subsection("Future goals and objectives", "sabbatical-future")
    } else {
      subsection("Objectives", "objectives")
      subsection("Methods", "methods")
      put("body", parent: 2)
      subsection("Project Timetable", "timetable")
      if program == "fas" and grant == "equipment" { subsection("Equipment need and use", "equipment-need") }
      if program == "fas" and grant == "seed" { subsection("Future AFRI competitiveness", "seed-competitiveness") }
    }
    if present("additional-project-types") { section("Additional information for specific project and grant types", "additional-project-types") }
    if not meta.at("is_blind", default: false) { put("acknowledgements") }
    put("appendix")
    if present("center-of-excellence") { section("Center of Excellence", "center-of-excellence") }
  }
  let references = {
    if selected == "draft" { major("Bibliography & References Cited") }
    if bib { render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 3pt) }
  }
  if selected == "summary" { summary }
  else if selected == "narrative" { narrative }
  else if selected == "references" { references }
  else {
    if present("abstract") or authors.len() > 0 {
      summary
      pagebreak(weak: true)
    }
    narrative
    if bib { pagebreak(weak: true); references }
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
  if selected == "narrative" {
    oni-omission-notice("abstract", "Abstract not included in this export — choose Combined draft to review it before submission.", "此导出件不包含摘要，提交前请切换至合并草稿查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至合並草稿查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Combined draft pour le vérifier avant soumission.")
  }
  if meta.at("attachment", default: "draft") in ("summary", "narrative",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « Bibliography & References Cited » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「Bibliography & References Cited」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “Bibliography & References Cited” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (program!="fas" or grant!="workshop") and ("workshop-justification","previous-meetings","organising-committee","workshop-agenda","workshop-announcement",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "研討會欄目屬於基礎與應用科學（FAS）的研討會專案，請切換這兩個選項後匯出研究計劃。" }
      else if meta.at("lang_code",default:"en")=="zh" { "研讨会栏目属于基础与应用科学（FAS）的研讨会项目，请切换这两个选项后导出研究计划。" }
      else { "The workshop fields apply to FAS / Workshop. Choose those options in the application and export the Project Narrative." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (program!="fas" or grant!="sabbatical") and ("sabbatical-interests","sabbatical-project","sabbatical-capabilities","sabbatical-future",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "學術休假欄目屬於FAS學術休假專案，請切換對應選項後匯出研究計劃。" }
      else if meta.at("lang_code",default:"en")=="zh" { "学术休假栏目属于FAS学术休假项目，请切换对应选项后导出研究计划。" }
      else { "Sabbatical fields apply to FAS / Sabbatical. Choose those options and export the Project Narrative." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (program!="fas" or grant!="equipment") and ("equipment-need",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "裝置需求欄目屬於FAS裝置專案，請切換對應選項後匯出研究計劃。" }
      else if meta.at("lang_code",default:"en")=="zh" { "设备需求栏目属于FAS设备项目，请切换对应选项后导出研究计划。" }
      else { "Equipment need applies to FAS / Equipment. Choose those options and export the Project Narrative." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
  if (program!="fas" or grant!="seed") and ("seed-competitiveness",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "未來AFRI競爭力欄目屬於FAS種子專案，請切換對應選項後匯出研究計劃。" }
      else if meta.at("lang_code",default:"en")=="zh" { "未来AFRI竞争力栏目属于FAS种子项目，请切换对应选项后导出研究计划。" }
      else { "Future AFRI competitiveness applies to FAS / Seed. Choose those options and export the Project Narrative." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
