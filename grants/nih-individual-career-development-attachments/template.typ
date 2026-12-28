#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures
  let src(k) = slots.at(k, default: none)
  let present(k) = src(k) not in (none, "", [], [ ])
  let selected = meta.at("attachment", default: "draft")
  let title = meta.at("title", default: "")
  let bib = present("bibliography") or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0
  set document(title: title, author: ())
  // NIH Format Attachments: no header or footer; Letter, at least 0.5-inch margins.
  // 12 pt standard sans with 15 pt baseline; neither tracking nor glyph scaling.
  set page(paper: "us-letter", margin: 0.5in, numbering: none, header: none, footer: none)
  set text(font: latin-sans, size: 12pt, fill: black, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: "1.1")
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
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt)
  let label(body) = block(width: 100%, sticky: true, above: 8pt, below: 5pt, strong(body))
  let section(k, name, required: false) = if present(k) or required {
    label(name)
    if present(k) { src(k) }
  }
  let candidate = {
    section("candidate-background", [Candidate's Background], required: true)
    section("career-goals", [Career Goals and Objectives], required: true)
    section("career-development", [Candidate's Plan for Career Development/Training Activities During Award Period], required: true)
  }
  let aims = {
    label([Specific Aims])
    if present("specific-aims") { src("specific-aims") }
    else if present("abstract") { src("abstract") }
  }
  let strategy = {
    section("significance", [Significance], required: true)
    section("innovation", [Innovation], required: true)
    label([Approach])
    if present("approach") { src("approach") }
    if present("body") { src("body") }
  }
  let references = {
    label([Bibliography & References Cited])
    if bib { render-bib(slots.bibliography, size: 12pt, leading: 3pt, entry-spacing: 6pt) }
  }
  let attachments = (
    (key: "candidate", exists: ("candidate-background", "career-goals", "career-development").any(present), value: candidate),
    (key: "aims", exists: ("specific-aims", "abstract").any(present), value: aims),
    (key: "strategy", exists: ("significance", "innovation", "approach", "body").any(present), value: strategy),
    (key: "conduct", exists: present("conduct"), value: section("conduct", [Training in the Responsible Conduct of Research], required: true)),
    (key: "mentoring", exists: present("mentoring"), value: section("mentoring", [Candidate's Plan to Provide Mentoring], required: true)),
    (key: "mentor", exists: present("mentor-statement"), value: section("mentor-statement", [Plans and Statements of Mentor and Co-mentor(s)], required: true)),
    (key: "support", exists: present("support-letters"), value: section("support-letters", [Letters of Support from Collaborators, Contributors, and Consultants], required: true)),
    (key: "environment", exists: present("environment"), value: section("environment", [Description of Institutional Environment], required: true)),
    (key: "commitment", exists: present("commitment"), value: {
      if present("institution-letterhead") { src("institution-letterhead") }
      section("commitment", [Institutional Commitment to Candidate's Research Career Development], required: true)
      if present("commitment-signature") { src("commitment-signature") }
    }),
    (key: "introduction", exists: present("introduction"), value: section("introduction", [Introduction to Resubmission or Revision Application], required: true)),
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
  if meta.at("attachment", default: "draft") in ("candidate", "aims", "strategy", "conduct", "mentoring", "mentor", "support", "environment", "commitment", "introduction",) and (slots.at("bibliography", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_manual", default: none) not in (none, "", [], [ ], ()) or slots.at("bib_entries", default: ()).len() > 0) {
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
