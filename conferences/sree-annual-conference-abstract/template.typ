#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let mode = get("output_part", default: "abstract")
  let kind = get("session_type", default: "paper")
  let named =not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let title = meta.title
  let lead = 6pt
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set par(first-line-indent: 0pt, leading: lead, spacing: 6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(width: 100%, sticky: true, above: 12pt, below: 6pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: "(1)")
  let sec(k, label) = if has(slot(k)) {
    heading(numbering: none, label)
    slot(k)
    parbreak()
  }
  let notice(en, zh, tw) = {
    let lan = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    block(width: 100%, above: 8pt, below: 8pt, text(style: "italic", if lan in ("zh-TW","zh-HK","zh-Hant") { tw } else if code == "zh" { zh } else { en }))
  }
  if has(title) { align(center, strong(title)) }
  if named and authors.len() > 0 { align(center, authors.map(a => a.name).join(", ")) }
  if mode == "perspectives" {
    sec("perspectives", [Perspectives statement])
    if has(slot("bibliography")) or has(slot("bib_manual")) {
      notice("The separate perspectives statement does not include the reference list. Select “Review abstract” or “Complete checking copy” to export it.", "多元视角陈述不包含文末参考文献。请选择“投稿摘要”或“完整核对稿”导出。", "多元視角陳述不包含文末參考文獻。請選擇「投稿摘要」或「完整核對稿」匯出。")
    }
    if ("abstract","body","figures","tables","appendix","background","purpose","findings").any(k=>has(slot(k))) {
      notice("The other manuscript sections are in “Review abstract” or “Complete checking copy”.", "其余稿件栏目请在“投稿摘要”或“完整核对稿”导出。", "其餘稿件欄目請在「投稿摘要」或「完整核對稿」匯出。")
    }
  } else {
    if has(slot("abstract")) { slot("abstract"); parbreak() }
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")]; parbreak() }
    sec("session-justification", [Session justification])
    sec("background", [Background / Context])
    sec("purpose", [Purpose / Objective / Research question])
    sec("setting", [Setting])
    sec("population", [Population / Participants / Subjects])
    sec("intervention", [Intervention / Program / Practice])
    sec("research-design", [Research design])
    sec("data-analysis", [Data collection and analysis])
    sec("findings", if kind == "pipeline" { [Preliminary findings] } else { [Findings / Results] })
    sec("conclusions", [Conclusions])
    if has(slot("body")) { slot("body") }
    if has(slot("figures")) { slot("figures") }
    if has(slot("tables")) { slot("tables") }
    if has(slot("bibliography")) {
      heading(numbering: none)[References]
      render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    }
    if has(slot("appendix")) {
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
    if mode == "proof" and has(slot("perspectives")) { sec("perspectives", [Perspectives statement]) }
    else if has(slot("perspectives")) {
      notice("Perspectives statement: Select “Perspectives statement” to export it separately.", "多元视角陈述：请选择“多元视角陈述”单独导出。", "多元視角陳述：請選擇「多元視角陳述」另行匯出。")
    }
    if named and (mode == "proof" or kind == "moderated") and has(slot("acknowledgements")) { sec("acknowledgements", [Acknowledgments]) }
    else if named and has(slot("acknowledgements")) {
      notice("Acknowledgments are not included in the ordinary submission abstract. Select Complete checking copy to inspect them.", "普通投稿摘要不包含致谢。请选择完整核对稿查看。", "一般投稿摘要不包含致謝。請選擇完整核對稿查看。")
    }
  }
}
