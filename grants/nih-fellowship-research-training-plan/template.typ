#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let title = meta.at("title", default: "")
  let mode = meta.at("attachment", default: "draft")
  set document(title: if has(title) { title } else { "" }, author: ())
  set page(paper: "us-letter", margin: 0.5in, numbering: none)
  set text(font: ("Arial",) + latin-sans, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  let narrative(c) = {
    set par(first-line-indent: 1.2em)
    show heading: set par(first-line-indent: 0pt)
    c
  }
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 13pt, below: 2pt)
  show heading.where(level: 2): set text(style: "italic")
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Figure], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: "(1)")
  let sections = (
    candidate: (("overall-training-goals", [Overall Training Goals]), ("candidate-preparedness", [Candidate's Preparedness]), ("candidate-self-assessment", [Candidate Self-Assessment]), ("scientific-perspective", [Scientific Perspective])),
    timeline: (("training-activities", [Training Activities and Timeline]),),
    aims: (("specific-aims", [Specific Aims]),),
    strategy: (("scientific-foundation", [Scientific Foundation and Rationale]), ("approach", [Approach])),
    rcr: (("responsible-conduct", [Training in the Responsible Conduct of Research]),),
    sponsor: (("mentoring-plan", [A. Mentoring Approach and Candidate Mentoring Plan]), ("prior-mentoring", [B. Prior Commitment to Training and Mentoring]), ("research-training-commitment", [C. Commitment to the Candidate's Research Training Plan]), ("research-training-environment", [D. Research Training Environment]), ("candidate-potential", [E. Candidate's Potential])),
  )
  let fields = sections.at(if mode == "draft" { "strategy" } else { mode }, default: ())
  if mode != "references" {
    if mode == "sponsor" and (has(title) or has(s("body")) or fields.any(e => has(s(e.first())))) {
      heading(numbering: none, [Sponsor(s) Commitment])
    } else if has(title) {
      block(width: 100%, below: 13pt, sticky: true, text(weight: "bold", title))
    }
    if has(s("abstract")) { s("abstract"); parbreak() }
    for (key, label) in fields {
      if has(s(key)) { heading(numbering: none, label); narrative(s(key)) }
    }
    if has(s("body")) { narrative(s("body")) }
    if has(s("appendix")) { narrative(s("appendix")) }
  }
  if mode in ("draft", "references") {
    if has(s("bibliography")) {
      if mode == "draft" and (has(title) or has(s("body")) or fields.any(e => has(s(e.first()))) or has(s("abstract"))) { pagebreak(weak: true) }
      heading(numbering: none, [Bibliography and References Cited])
      render-bib(s("bibliography"), size: 11pt, leading: 2pt, entry-spacing: 2pt)
    }
  }
  if meta.at("attachment", default: "draft") in ("strategy", "aims", "candidate", "timeline", "rcr", "sponsor", "summary", "narrative", "resubmission",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
    let lang = meta.at("lang", default: "en")
    let code = meta.at("lang_code", default: "en")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "文獻表不列在此匯出稿中。請在匯出選項中選擇「參考文獻」產生。" }
      else if code == "zh" { "文献表不列在此导出件中。请在导出选项中选择“参考文献”生成。" }
      else if code == "fr" { "La liste des références ne figure pas dans cet export. Sélectionnez « References cited » dans les options d’export." }
      else if code == "ja" { "この出力には参考文献一覧がありません。出力設定から「References cited」を選択してください。" }
      else { "The reference list belongs in a separate export. Select “References cited” in the export options to create it." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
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
  if mode != "candidate" {
    omitted-field-notice(
      (
      "overall-training-goals",
      "candidate-preparedness",
      "candidate-self-assessment",
      "scientific-perspective",
    ),
      "Choose Candidate goals (3 pages) to review candidate statements.",
      "请切换“候选人陈述（3页）”查看。",
      "請切換“候選人陳述（3頁）”查看。",
      "Choose Candidate goals (3 pages) to review candidate statements.",
      "Choose Candidate goals (3 pages) to review candidate statements.",
      private:true,
    )
  }
  if mode != "timeline" {
    omitted-field-notice(
      (
      "training-activities",
    ),
      "Choose Training timeline (3 pages) to review training activities.",
      "请切换“培训与时间表（3页）”查看。",
      "請切換“培訓與時間表（3頁）”查看。",
      "Choose Training timeline (3 pages) to review training activities.",
      "Choose Training timeline (3 pages) to review training activities.",
    )
  }
  if mode != "aims" {
    omitted-field-notice(
      (
      "specific-aims",
    ),
      "Choose Specific aims (1 page) to review the aims attachment.",
      "请切换“研究目标（1页）”查看。",
      "請切換“研究目標（1頁）”查看。",
      "Choose Specific aims (1 page) to review the aims attachment.",
      "Choose Specific aims (1 page) to review the aims attachment.",
    )
  }
  if mode != "rcr" {
    omitted-field-notice(
      (
      "responsible-conduct",
    ),
      "Choose RCR training (1 page) to review responsible conduct training.",
      "请切换“科研诚信培训（1页）”查看。",
      "請切換“科研誠信培訓（1頁）”查看。",
      "Choose RCR training (1 page) to review responsible conduct training.",
      "Choose RCR training (1 page) to review responsible conduct training.",
    )
  }
  if mode != "sponsor" {
    omitted-field-notice(
      (
      "mentoring-plan",
      "prior-mentoring",
      "research-training-commitment",
      "research-training-environment",
      "candidate-potential",
    ),
      "Choose Sponsor commitment (6 pages) to review mentoring and commitment sections.",
      "请切换“导师承诺（6页）”查看导师承诺。",
      "請切換“導師承諾（6頁）”查看導師承諾。",
      "Choose Sponsor commitment (6 pages) to review mentoring and commitment sections.",
      "Choose Sponsor commitment (6 pages) to review mentoring and commitment sections.",
      private:true,
    )
  }
}
