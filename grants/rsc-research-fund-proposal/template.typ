#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let title = meta.at("title", default: "")
  let present(k) = has(s(k))
  let put(k) = if present(k) { s(k); parbreak() }
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let author = if authors.len() > 0 { authors.first().at("name", default: "") } else { "" }
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  set document(title: if has(title) { title } else { "Research proposal" })
  let part = meta.at("part", default: "project")
  let fontsize = 10pt
  let fontset = ("Arial",) + latin-sans
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align:center+bottom)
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
  let project() = {
    h1(if title!="" {title}else{"Research project"})
    h2("Context of the work")
    put("abstract")
    put("background")
    h2("Hypotheses and objectives")
    put("objectives")
    h2("Methodology")
    put("methods")
    put("body")
    h2("Outcomes")
    put("outcomes")
    put("appendix")
    refs()
  }
  let cv(co:false) = {
    if not meta.at("is_blind",default:false) {
      let i = if co {1} else {0}
      if authors.len() > i and has(authors.at(i).at("name",default:"")) { h1(authors.at(i).at("name",default:"")) } else { h1("Curriculum vitae") }
    } else { h1("Curriculum vitae") }
    if co { put("co-cv") }
    else {
      put("lead-cv")
      sec("employment","Current and previous employment")
      sec("education","Education and qualifications")
      sec("awards","Previous funds and awards")
      sec("current-funding","Current grant income")
      sec("publications","Relevant publications (up to five)")
    }
  }
  if part == "project" { project() }
  else if part == "cv" { cv(); if not present("lead-cv") and not ("employment","education","awards","current-funding","publications").any(present) { put("body") } }
  else if part == "co-cv" { cv(co:true); if not present("co-cv") { put("body") } }
  else {
    project()
    if ( "lead-cv", "employment","education","awards","current-funding","publications").any(present) { pagebreak(weak:true); cv() }
    if present("co-cv") { pagebreak(weak:true); cv(co:true) }
    if ("case-support","career-benefit","expenditure","other-expenses").any(present) {
      pagebreak(weak:true)
      h1("Online application working notes")
      sec("case-support","Case for support")
      sec("career-benefit","Career benefit")
      sec("expenditure","Proposed expenditure (GBP)")
      sec("other-expenses","Other expenses")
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
  if part not in ("cv","draft") {
    omitted-field-notice(
      (
      "lead-cv",
      "employment",
      "education",
      "awards",
      "publications",
    ),
      "Choose Lead applicant CV or Combined working draft to review the lead applicant CV.",
      "请切换“申请人简历”或“合并工作稿”查看。",
      "請切換“申請人簡歷”或“合併工作稿”查看。",
      "Choose Lead applicant CV or Combined working draft to review the lead applicant CV.",
      "Choose Lead applicant CV or Combined working draft to review the lead applicant CV.",
      private:true,
    )
  }
  if part not in ("co-cv","draft") {
    omitted-field-notice(
      (
      "co-cv",
    ),
      "Choose Co-applicant CV or Combined working draft to review the co-applicant CV.",
      "请切换“共同申请人简历”或“合并工作稿”查看。",
      "請切換“共同申請人簡歷”或“合併工作稿”查看。",
      "Choose Co-applicant CV or Combined working draft to review the co-applicant CV.",
      "Choose Co-applicant CV or Combined working draft to review the co-applicant CV.",
      private:true,
    )
  }
  if part != "draft" {
    omitted-field-notice(
      (
      "case-support",
      "career-benefit",
      "expenditure",
      "other-expenses",
    ),
      "Choose Combined working draft to review the online application working notes.",
      "请切换“合并工作稿”查看在线申请工作说明。",
      "請切換“合併工作稿”查看在線申請工作說明。",
      "Choose Combined working draft to review the online application working notes.",
      "Choose Combined working draft to review the online application working notes.",
    )
  }
}
