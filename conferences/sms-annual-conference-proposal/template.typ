#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "proposal")
  let kind = get("session_type", default: "research")
  let named = (mode in ("proof", "abstract") or kind == "panel") and not meta.is_blind
  let two = get("column_count", default: "one") == "two" and mode != "abstract"
  let lead = 2.4pt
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
    if has(title) { align(center, text(size: 12pt, weight: "bold", title)) }
    if authors.len() > 0 {
      align(center, authors.map(a => a.name).join(", "))
      for a in authors {
        let units = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).dedup()
        if units.len() > 0 { align(center, [#a.name — #units.join("; ")]) }
      }
    }
  }
  let print-bib() = if has(slot("bibliography")) {
    heading(numbering: none)[References]
    render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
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
  if mode == "abstract" {
    title-page()
    sec("abstract", [Program abstract])
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")] }
    if has(slot("bibliography")) or has(slot("bib_manual")) {
      notice("The program abstract has no separate reference list. Select “Submission proposal” or “Named checking copy” to export the references.", "会议摘要没有独立参考文献栏目。请选择“投稿提案”或“具名核对稿”导出文献。", "會議摘要沒有獨立參考文獻欄目。請選擇「投稿提案」或「具名核對稿」匯出文獻。")
    }
    if has(slot("body")) or has(slot("figures")) or has(slot("tables")) or has(slot("appendix")) or has(slot("agenda")) or (named and (has(slot("acknowledgements")) or has(slot("panelists")))) {
      notice("Select “Submission proposal” for the proposal or “Named checking copy” for all manuscript content.",
        "提案请选择“投稿提案”导出；完整内容请选择“具名核对稿”。","提案請選擇「投稿提案」匯出；完整內容請選擇「具名核對稿」。")
    }
  } else {
    set page(columns: if two { 2 } else { 1 })
    if two {
      place(top, scope: "parent", float: true, title-page())
    } else {
      title-page()
    }
    if mode == "proof" or kind == "panel" {
      sec("abstract", [Abstract])
      if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")] }
    } else if has(slot("abstract")) or meta.keywords_list.len() > 0 {
      notice("Abstract is submitted separately. Select “Program abstract” to export it.",
        "摘要另交：请选择“会议摘要”导出。","摘要另交：請選擇「會議摘要」匯出。")
    }
    if kind == "panel" {
      if named { sec("panelists", [Panelists]) }
      sec("agenda", [Panel agenda])
    } else if mode == "proof" {
      if named { sec("panelists", [Panelists]) }
      sec("agenda", [Panel agenda])
    } else if has(slot("agenda")) {
      notice("The research proposal does not include a panel agenda. Choose “Panel proposal” to export it.",
        "研究提案不含讨论组议程，请选择“讨论组提案”导出。","研究提案不含討論組議程，請選擇「討論組提案」匯出。")
    }
    slot("body")
    slot("figures")
    slot("tables")
    if named { sec("acknowledgements", [Acknowledgments]) }
    print-bib()
    appendix()
  }
}
