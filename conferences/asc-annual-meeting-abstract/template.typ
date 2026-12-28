#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "proof")
  let kind = get("submission_type", default: "paper")
  let named = not meta.is_blind
  let lead = 5pt
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead + 4pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, sticky: true, above: lead + 10pt, below: lead)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 4pt)
  set math.equation(numbering: "(1)")
  let sec(k, label) = if has(slot(k)) {
    heading(numbering: none, label)
    slot(k)
    parbreak()
  }
  let title-page() = {
    if has(title) { align(center, text(size: 14pt, weight: "bold", title)) }
    if authors.len() > 0 {
      align(center, authors.map(a => a.name).join(", "))
      for a in authors {
        let units = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).dedup()
        if units.len() > 0 { align(center, [#a.name — #units.join("; ")]) }
      }
    }
  }
  let print-bib() = if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering: none)[References (complete checking copy)]
    if has(slot("bibliography")) { render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in) }
    else { slot("bib_manual") }
  }
  let appendix() = if has(slot("appendix")) {
      counter(heading).update(0)
      set heading(supplement: [Appendix], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) } else { numbering("A.1", ..ns) }
      })
      let doc = slot("appendix")
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(body, letter) = {
        for k in (image, table) { counter(figure.where(kind: k)).update(0) }
        counter(math.equation).update(0)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
        set math.equation(numbering: n => "(" + letter + str(n) + ")")
        body
      }
      if cuts.len() == 0 {
        heading(numbering: none)[Appendix A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
  }
  let notice(en, zh, tw) = {
    let lan = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    block(width: 100%, above: 8pt, below: 8pt, text(style: "italic", if lan in ("zh-TW","zh-HK","zh-Hant") { tw } else if code == "zh" { zh } else { en }))
  }
  title-page()
  let parts = ("purpose", "methods", "results", "implications").map(slot).filter(has)
  let body-as-abstract = mode == "abstract" and not has(slot("abstract")) and parts.len() == 0 and has(slot("body"))
  if body-as-abstract {
    heading(numbering: none)[Abstract]
    slot("body")
    parbreak()
  } else if has(slot("abstract")) or parts.len() > 0 {
    heading(numbering: none)[Abstract]
    if has(slot("abstract")) { slot("abstract") }
    if parts.len() > 0 { parts.join([ ]) }
    parbreak()
  }
  if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")]; parbreak() }
  if kind == "panel" or mode == "proof" { sec("panel-papers", [Panel papers]) }
  else if has(slot("panel-papers")) {
    notice("Select “Thematic panel” as submission type to include the individual panel papers.",
      "如需输出小组内各篇论文，请选择“主题研讨”。","如需輸出小組內各篇論文，請選擇「主題研討」。")
  }
  if mode == "abstract" {
    if (not body-as-abstract and has(slot("body"))) or has(slot("figures")) or has(slot("tables")) or has(slot("appendix")) or (named and has(slot("acknowledgements"))) {
      notice("This submission is the abstract only. Select “Complete checking copy” to export the remaining manuscript content.",
        "本次投稿仅需摘要。其余稿件内容请选择“完整核对稿”导出。","本次投稿僅需摘要。其他稿件內容請選擇「完整核對稿」匯出。")
    }
    if has(slot("bibliography")) or has(slot("bib_manual")) {
      notice("The abstract submission has no separate reference-list field. Your references remain in the manuscript; select “Complete checking copy” to export them.",
        "摘要投稿不设独立文献表栏。文献仍保存在稿件中；请选择“完整核对稿”导出。","摘要投稿不設獨立文獻表欄。文獻仍保存在稿件中；請選擇「完整核對稿」匯出。")
    }
  } else {
    slot("body")
    slot("figures")
    slot("tables")
    if named { sec("acknowledgements", [Acknowledgments]) }
    print-bib()
    appendix()
  }
}
