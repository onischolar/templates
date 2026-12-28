#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let supplement = g("document_type") == "supplement"
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let aff(a) = a.at("affiliation_list", default: ()).map(u => u.name).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: "")))
  let names = authors.map(a => {
    let nums = aff(a).map(u => str(units.position(v => v == u) + 1))
    let mark = if a.at("corresponding", default: false) { "*" } else { "" }
    let ids = (nums + (mark,)).filter(has).join(",")
    [#a.name#if ids != "" { super(ids) }]
  }).join([, ])
  let section(name, value) = if has(value) {
    heading(numbering: none, level: 1, name)
    value
  }
  set document(title: g("title"), author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, lang: "en", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 6pt, spacing: 9pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  // The journal prohibits footnotes. Preserve the author's note as parenthetical text.
  show footnote: f => [ (#f.body)]
  show footnote.entry: none
  set footnote.entry(separator: none, clearance: 0pt)
  set math.equation(numbering: if supplement { "(S1)" } else { "(1)" }, supplement: [equation])
  show figure.where(kind: image): set figure(numbering: if supplement { "S1" } else { "1" }, supplement: if supplement { [Supplementary Fig.] } else { [Figure] })
  show figure.where(kind: table): set figure(numbering: if supplement { "S1" } else { "1" }, supplement: if supplement { [Supplementary Table] } else { [Table] })
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(leading: 3pt, spacing: 4pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 9pt, below: 9pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 4pt, spacing: 4pt)
  if supplement { block(sticky: true)[#strong[Supplementary Information]] }
  block(width: 100%, sticky: true, below: 14pt)[#text(size: 20pt, weight: "bold", g("title"))]
  if authors.len() > 0 {
    block(width: 100%, below: 5pt, names)
    for (i, u) in units.enumerate() {
      block(width: 100%, above: 0pt, below: 4pt)[#super(str(i + 1)) #u]
    }
    if contacts.len() > 0 {
      block(width: 100%, below: 4pt)[\* Correspondence: #contacts.map(a => [#a.name (#a.email)]).join("; ")]
    }
    if has(g("independent_author_note")) { block(width: 100%, g("independent_author_note")) }
  }
  if supplement {
    set heading(numbering: none)
    if has(s("appendix")) { s("appendix") } else { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      render-bib(s("bibliography"), size: 11pt, leading: 4pt, entry-spacing: 5pt)
    }
  } else {
    if has(s("abstract")) or has(s("body")) { pagebreak(weak: true) }
    if has(s("abstract")) { section([Abstract], s("abstract")) }
    if meta.at("keywords_list", default: ()).len() > 0 {
      block(width: 100%, below: 6pt)[#strong[Keywords:] #meta.keywords_list.join(", ")]
    }
    s("body")
    if has(s("appendix")) {
        let lang = meta.at("lang", default: "en")
        let code = meta.at("lang_code", default: "en")
        let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { [附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。] }
          else if code == "zh" { [附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。] }
          else { [The appendix is submitted separately. Select “Separate supplement (appendix)” under Export file to create it.] }
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", notice))
      }
    section([Data availability], g("data_availability"))
    section([Code availability], g("code_availability"))
    if has(s("bibliography")) or has(s("bib_manual")) or slots.at("bib_entries", default: ()).len() > 0 {
      heading(numbering: none)[References]
      render-bib(s("bibliography"), size: 11pt, leading: 4pt, entry-spacing: 5pt)
    }
    if not meta.at("is_blind", default: false) {
      section([Acknowledgements], s("acknowledgements"))
      section([Funding], g("funding"))
      section([Author contributions], g("author_contributions"))
      section([Competing interests], g("competing_interests"))
    }
  }
}
