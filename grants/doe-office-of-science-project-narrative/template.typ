#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let mode = meta.at("attachment", default: "draft")
  let blind = meta.at("is_blind", default: false)
  let title = meta.at("title", default: "")
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let lead = if authors.len() > 0 { authors.first() } else { (:) }
  let kv(k) = meta.at(k, default: "")
  let src(k) = slots.at(k, default: none)
  let has(k) = src(k) not in (none, "", [], [ ])
  let bib = has("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  let aff(a) = {
    let names = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }).filter(x => x != "").dedup()
    if names.len() > 0 { names.join("; ") } else { a.at("affiliation", default: "") }
  }
  let put(k, parent: 1) = if has(k) {
    set heading(offset: parent)
    src(k)
    parbreak()
  }
  let institution = if not blind { kv("institution") } else { "" }
  let pi-email = if not blind and kv("pi_email") != "" { kv("pi_email") } else { lead.at("email", default: "") }
  let info(label, value) = if value != "" {
    text(weight: "bold", label)
    [: ]
    value
    parbreak()
  }
  set document(title: title)
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 11pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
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
  show footnote.entry: set text(size: 10pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let section(name, key) = if has(key) {
    heading(level: 1, name)
    put(key)
  }
  let appendix(name, key) = if has(key) {
    pagebreak(weak: true)
    section(name, key)
  }
  let titlepage = {
    align(center, text(weight: "bold", size: 12pt, title))
    v(10pt)
    if not blind {
      info("Applicant / Institution", institution)
      info("Street address", kv("street_address"))
      info("Postal address", kv("postal_address"))
      info("Lead PI", lead.at("name", default: ""))
      info("PI telephone", kv("pi_phone"))
      info("PI email", pi-email)
      info("Administrative point of contact", kv("administrative_contact"))
    }
    info("NOFO number", meta.at("nofo_number", default: "DE-FOA-0003665"))
    info("DOE/SC program office", kv("program_office"))
    info("DOE/SC technical contact", kv("technical_contact"))
    if meta.at("application_type", default: "new") == "renewal" { info("DOE award number", kv("award_number")) }
    info("PAMS pre-application tracking number", kv("pams_number"))
    info("Research area", kv("research_area"))
    if authors.len() > 0 {
      heading(level: 1, "Senior/Key Personnel")
      table(columns: (1fr, 2fr), align: left + top,
        table.header([*Name*], [*Institution*]),
        ..authors.map(a => (a.at("name", default: ""), aff(a))).flatten())
    }
    if has("budget-summary") { put("budget-summary") }
  }
  let summary = {
    align(center, {
      text(weight: "bold", size: 12pt, title)
      parbreak()
      for (i, a) in authors.enumerate() {
        let role = if i == 0 { "(Principal Investigator)" } else { "(Co-Investigator)" }
        let unit = aff(a)
        [#a.at("name", default: "")#if unit != "" { [, #unit] } #role]
        parbreak()
      }
    })
    if has("abstract") { put("abstract", parent: 0) }
    else if mode == "summary" and has("body") { put("body", parent: 0) }
  }
  let supplement = {
    heading(level: 1, "Title Page Supplement for Collaborative Applications")
    if authors.len() > 0 {
      table(columns: (1fr,1.5fr,2fr), align: left + top,
        table.header([*Role*], [*Name*], [*Institution*]),
        ..authors.enumerate().map(((i, a)) => (if i == 0 { "Lead PI" } else { "Co-PI" }, a.at("name", default: ""), aff(a))).flatten())
    }
    section("Leadership structure", "collaboration-leadership")
    section("Institutional facilities and resources", "collaboration-resources")
    section("Training and mentoring", "collaboration-training")
    section("Collaborative budget summary", "collaboration-budget")
  }
  let refs(label) = if bib {
    heading(level: 1, label)
    // Keep the full author list in Appendix 1; citations use native notes.
    render-bib(slots.bibliography, size: 11pt, leading: 3pt, entry-spacing: 3pt)
  }
  let narrative = {
    titlepage
    if meta.at("collaborative", default: false) {
      pagebreak(weak: true)
      supplement
    }
    let has-narrative = has("body") or has("background") or has("objectives") or has("progress-report") or has("timetable") or bib or has("appendix") or has("facilities") or has("equipment") or has("dmsp") or has("synergistic-activities") or has("foreign-connections") or kv("infrastructure") in ("yes", "no")
    if has-narrative {
      pagebreak(weak: true)
      heading(level: 1, "Project Narrative")
      let infra = kv("infrastructure")
      if infra == "yes" {
        [The project will involve the construction, alteration, maintenance and/or repair of public infrastructure in the United States.]
        parbreak()
      } else if infra == "no" {
        [The project will not involve the construction, alteration, maintenance or repair of public infrastructure in the United States.]
        parbreak()
      }
      section("Background / Introduction", "background")
      section("Project Objectives", "objectives")
      if meta.at("application_type", default: "new") == "renewal" or has("progress-report") {
        section("Progress Report", "progress-report")
      }
      put("body")
      section("Project Timetable", "timetable")
      if not blind { put("acknowledgements") }
      if bib {
        pagebreak(weak: true)
        refs("Appendix 1: Bibliography & References Cited")
      }
      appendix("Appendix 2: Facilities and Other Resources", "facilities")
      appendix("Appendix 3: Equipment", "equipment")
      appendix("Appendix 4: Data Management and Sharing Plan", "dmsp")
      appendix("Appendix 5: Synergistic Activities", "synergistic-activities")
      appendix("Appendix 6: Transparency of Foreign Connections", "foreign-connections")
      appendix("Appendix 7: Other Attachment", "appendix")
    }
  }
  let preapplication = {
    align(center, {
      text(weight: "bold", size: 12pt, title)
      parbreak()
      if not blind {
        if lead.at("name", default: "") != "" { [#lead.at("name", default: "")#if kv("pi_job_title") != "" { [, #kv("pi_job_title")] }]; parbreak() }
        if institution != "" { institution; parbreak() }
        if kv("pi_phone") != "" { kv("pi_phone"); parbreak() }
        if pi-email != "" { pi-email; parbreak() }
      }
      [NOFO Number: #meta.at("nofo_number", default: "DE-FOA-0003665")]
    })
    if authors.len() > 0 {
      heading(level: 1, "Senior/Key Personnel")
      for a in authors {
        [#a.at("name", default: "")#if aff(a) != "" { [, #aff(a)] }]
        parbreak()
      }
    }
    if has("body") or has("objectives") or bib {
      pagebreak(weak: true)
      section("Project Objectives", "objectives")
      put("body")
      refs("References")
    }
  }
  if mode == "summary" { summary }
  else if mode == "preapplication" { preapplication }
  else if mode == "narrative" { narrative }
  else {
    if has("abstract") {
      summary
      pagebreak(weak: true)
    }
    narrative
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
    oni-omission-notice("abstract", "Abstract not included in this export — choose Project Summary / Abstract to review it before submission.", "此导出件不包含摘要，提交前请切换至项目摘要查看并按申请规定处理。", "此導出件不包含摘要，提交前請切換至項目摘要查看並按申請規定处理。", "Résumé ne figure pas dans cet export — choisissez Project Summary / Abstract pour le vérifier avant soumission.")
  }
  if (not meta.at("collaborative",default:false) or mode in ("summary","preapplication")) and ("collaboration-leadership","collaboration-resources","collaboration-training","collaboration-budget",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "合作申請欄目未列入本匯出件。請選擇研究計劃或合併草稿，並開啟合作申請。" }
      else if code=="zh" { "合作申请栏目未列入本导出件。请选择研究计划或合并草稿，并开启合作申请。" }
      else if code=="ja" { "Collaborative application sections are not in this export. Select Project Narrative or Combined draft and turn on Collaborative application." }
      else if code=="de" { "Collaborative application sections are not in this export. Select Project Narrative or Combined draft and turn on Collaborative application." }
      else { "Collaborative application sections are not in this export. Select Project Narrative or Combined draft and turn on Collaborative application." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
