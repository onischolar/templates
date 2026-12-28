#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let title = meta.at("title", default: "")
  let present(k) = has(s(k))
  let put(k, parent:2) = if present(k) {
    set heading(offset:parent)
    show heading: set text(size:10pt,fill:black,weight:"bold")
    show heading.where(level:1): set text(size:10pt,fill:black,weight:"bold")
    show heading.where(level:2): set text(size:10pt,fill:black,weight:"bold")
    show heading: set block(above:8pt,below:4pt,sticky:true)
    s(k)
    parbreak()
  }
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let author = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  set document(title: if has(title) { title } else { "Research proposal" })
  let mode = meta.at("scheme", default: "veni")
  let vidi = mode.starts-with("vidi")
  let lit = mode == "vidi-literature"
  let vici = mode == "vici"
  let fontsize = if vidi { 9.5pt } else { 10pt }
  let fontset = ("Calibri",) + latin-sans
  let blue = rgb("#18657c")
  let name = meta.at("applicant_initials", default: "")
  let val(k) = meta.at(k, default: "")
  set page(paper: "a4", margin: (top:25mm, bottom:25mm, x:25mm), numbering: "1", number-align: center + bottom)
  set text(font: fontset, size: fontsize, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: fontsize, weight: "bold")
  show heading: set block(above: 10pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(leading: 2pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: fontsize)
  show footnote.entry: set text(size: fontsize)
  set math.equation(numbering: "(1)")
  let h1(label) = heading(level: 1, label)
  let h2(label) = heading(level: 2, label)
  let sec(k, label) = if present(k) { h2(label); put(k) }
  let refs() = if bib { h2("References"); render-bib(slots.bibliography, size: fontsize, leading: 2pt, entry-spacing: 3pt) }
  show heading.where(level: 1): set text(size: if vidi {18pt} else {24pt}, weight: "regular", fill: blue)
  show heading.where(level: 2): set text(size: if vidi {12pt} else {18pt}, weight: "regular", fill: blue)
  let field(label, value) = [
    #block(width: 100%, inset: (x: 4pt, y: 4pt), stroke: .5pt + luma(150), grid(columns:(1.1fr,2fr), gutter:6pt, text(fill: blue, label), value))
  ]
  let main-title(label, subtitle) = {
    text(size:18pt, fill:blue, label)
    parbreak()
    text(size:14pt, weight:"bold", fill:blue, subtitle)
    parbreak()
    text(size:9pt, [Health Research and Development (ZonMw)])
    v(8pt)
  }
  let bibliography-block() = if bib { render-bib(slots.bibliography, size: if vidi {9.5pt}else{9pt}, leading: 2pt, entry-spacing: 3pt) }
  if lit {
    main-title("Literature list", "Vidi pre-proposal 2026")
    h1("Administrative details")
    field("Applicant title(s), initial(s) and surname(s)", name)
    field("Title of the proposal", title)
    h1("Literature list")
    text(size:9.5pt, [List up to ten relevant items with complete bibliographic details.])
    put("literature-details",parent:1)
    if not present("literature-details") { put("body",parent:1) }
    bibliography-block()
  } else if vidi {
    main-title("Grant application pre-proposal form 2026", "NWO Talent Programme – Vidi scheme")
    h1("1. NWO domain and field of research")
    text([This section is part of the online application form.])
    h1("2. Evidence-based curriculum vitae")
    h2("2a. Academic profile")
    put("academic-profile")
    put("body")
    field("Word count 2a (max. 1200)",val("profile_word_count"))
    h2("2b. Key output")
    sec("field-culture", "Information about the culture and standards of the scientific field (optional, max. 50 words)")
    if present("key-output") { put("key-output") } else {
      table(columns:(1fr,2.2fr), [Reference:], [ ], [URL:], [ ], [Type:], [ ], [Quality indicators:], [ ], [Motivation:], [ ])
    }
    field("Word count 2b (max. 700)",val("key_output_word_count"))
    h1("3. Research idea")
    field("Title", underline(title))
    field("Key words (max. 5)",val("keywords"))
    put("abstract",parent:1)
    put("research-idea",parent:1)
    field("Word count 3 (max. 150; plain text)",val("idea_word_count"))
    h1("4. Administrative details")
    h2("4a. Personal details")
    if name != "" { field("Title(s), initial(s), surname(s)", name) }
    put("personal-details")
    h2("4b. Doctorate")
    put("doctorate")
    h2("4c. Prospective host institution")
    field("Host institution", val("host_institution"))
    field("Research group", val("research_group"))
    h2("4d. Work experience since completing your (first) PhD")
    put("work-experience")
    put("signature")
    // The pre-proposal literature file is separately exportable; never suppress a filled bibliography in the drafting view.
    if mode == "vidi-draft" and (bib or present("literature-details")) { pagebreak(weak:true); h1("Literature list (separate attachment draft)"); put("literature-details"); bibliography-block() }
  } else {
    main-title("Grant application full proposal form 2026", if vici {"NWO Talent Programme – Vici scheme"} else {"NWO Talent Programme – Veni scheme"})
    h1("1. General information")
    if vici { h2("1a. Title of research proposal"); field("Title", title) }
    else if title != "" { field("Title", title) }
    h2(if vici {"1b. Prospective host institution"} else {"1d. Prospective host institution"})
    field("Host institution", val("host_institution"))
    field("Research group", val("research_group"))
    h1("2. Research proposal")
    h2("2a. Description of proposed research")
    text(size:9pt, fill:blue, if vici {[Maximum 14 pages]} else {[Maximum 2000 words]})
    sec("objectives", "2a1. Overall aim and key objective")
    put("abstract")
    sec("research-plan", "2a2. Research plan")
    put("body")
    sec("expertise-alignment", "2a3. Alignment between research proposal and expertise of the applicant")
    sec("host-motivation", "2a4. Motivation for the choice of host institution")
    field(if vici {"Page count (max. 14)"}else{"Word count 2a (max. 2000)"},val("proposal_count"))
    h2("2b. Scientific and/or societal impact of proposed research")
    text(size:9pt, fill:blue, if vici {[Maximum 2.5 pages]} else {[Maximum 850 words]})
    if val("impact_focus") != "" { field("Impact focus", val("impact_focus")) }
    put("impact")
    field(if vici {"Page count (max. 2.5)"}else{"Word count 2b (max. 850)"},val("impact_count"))
    h1("3. Literature references")
    put("literature-details")
    bibliography-block()
    h1(if vici {"4. Additional (applications for) funding for overlapping project(s)"} else {"4. Budget justification"})
    h2(if vici {"4a. Additional (applications for) funding for overlapping project(s)"} else {"4c. Additional (applications for) funding for overlapping project(s)"})
    put("overlapping-funding")
    h1("5. Data management plan")
    sec("data-reuse", "5a. Re-use of existing research data")
    sec("data-generation", "5b. Data suitable for re-use")
    sec("data-preservation", "5c. Long-term storage and availability")
    sec("data-costs", "5d. Costs of data management and sharing")
    h1("6. Personal information and declarations")
    put("ethics")
    put("declarations")
    if not meta.at("is_blind", default:false) {
      put("personal-details")
      if name!="" { field("Title(s), initial(s) and surname(s)", name) }
      put("signature")
    }
  }

  // Filled fields belonging to another official form or attachment remain in the manuscript.
  let omitted-field-notice(keys, en, zh, tw, ko, ar, private:false) = {
    if (not private or not meta.is_blind) and keys.any(k => slots.at(k,default:none) not in (none,"",[],[ ],())) {
      let lang = meta.at("lang", default:"en")
      let code = meta.at("lang_code", default:"en")
      let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { "目前匯出稿未包含已填寫的其他欄目。" + tw }
      else if code == "zh" { "当前导出件不包含已填写的其他栏目。" + zh }
      else if code == "ko" and ko != en { "현재 내보내기에 다른 양식의 입력 내용이 포함되어 있지 않습니다. " + ko }
      else if code == "ar" and ar != en { "هذا التصدير لا يتضمن محتوى النموذج الآخر. " + ar }
      else { "Content entered for another form is not included in this export. " + en }
      block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,breakable:true,text(notice))
    }
  }
  if meta.at("scheme",default:"veni") not in ("vidi","vidi-draft") {
    omitted-field-notice(
      (
      "academic-profile",
      "field-culture",
      "key-output",
      "doctorate",
      "work-experience",
    ),
      "Choose Vidi pre-proposal or Vidi combined working draft to review the profile sections.",
      "请切换“Vidi预申请”或“Vidi合并工作稿”查看个人研究经历。",
      "請切換“Vidi預申請”或“Vidi合併工作稿”查看個人研究經歷。",
      "Choose Vidi pre-proposal or Vidi combined working draft to review the profile sections.",
      "Choose Vidi pre-proposal or Vidi combined working draft to review the profile sections.",
      private:true,
    )
  }
  if meta.at("scheme",default:"veni") not in ("vidi","vidi-draft") {
    omitted-field-notice(
      (
      "research-idea",
    ),
      "Choose Vidi pre-proposal or Vidi combined working draft to review the research idea.",
      "请切换“Vidi预申请”或“Vidi合并工作稿”查看研究构想。",
      "請切換“Vidi預申請”或“Vidi合併工作稿”查看研究構想。",
      "Choose Vidi pre-proposal or Vidi combined working draft to review the research idea.",
      "Choose Vidi pre-proposal or Vidi combined working draft to review the research idea.",
    )
  }
}
