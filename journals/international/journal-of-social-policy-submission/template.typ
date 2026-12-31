#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let selected-file=get("output_part", default: "manuscript")
  let mode=selected-file
  let named = mode in ("title","complete","manuscript") and not meta.is_blind
  let lead = 12pt
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + center)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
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
      for a in authors {
        if a.at("corresponding", default: false) {
          let email = a.at("email", default: "")
          [#strong[Correspondence:] #a.name]
          for value in (a.at("address", default: ""), a.at("phone", default: ""), email) {
            if has(value) { linebreak(); value }
          }
          parbreak()
        }
        let orcid = a.at("orcid", default: "")
        if has(orcid) { [#a.name — ORCID: #orcid]; parbreak() }
      }
    }
  }
  let print-bib() = if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering: none)[References]
    if has(slot("bibliography")) {
      render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
    } else { slot("bib_manual") }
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
  let note-anchor(n) = label("jsp-endnote-" + str(n))
  set footnote.entry(separator: none, gap: 0pt, clearance: 0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    link(note-anchor(n), super(str(n)))
    [#metadata((number: n, body: f.body)) <jsp-endnote-record>]
  }
  let endnotes() = context {
    let notes = query(<jsp-endnote-record>)
    if notes.len() > 0 {
      heading(numbering:none)[Notes]
      for item in notes {
        let n = item.value.number
        [#metadata(none)#note-anchor(n)#super(str(n)) #item.value.body]
        parbreak()
      }
    }
  }
  let declarations() = {
    sec("acknowledgements", [Acknowledgements])
    sec("competing-interests", [Competing interests])
    sec("funding", [Funding])
    sec("ethics", [Ethics statement])
    sec("author-contributions", [Author contributions])
  }
  let abstract() = {
    sec("abstract", [Abstract])
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")]; parbreak() }
  }
  show: oni-figures
  if mode == "title" {
    title-page()
    if named { declarations() }
    abstract()
  } else if mode == "supplement" {
    title-page()
    heading(numbering:none)[Supplementary material]
    slot("supplementary")
    appendix()
    endnotes()
    print-bib()
  } else {
    title-page()
    abstract()
    slot("body")
    slot("figures")
    slot("tables")
    sec("data-availability", [Data availability])
    sec("ai-declaration", [AI use declaration])
    appendix()
    if named { declarations() }
    if mode == "complete" { slot("supplementary") }
    else if has(slot("supplementary")) {
      notice("Select “Supplementary material” to export supporting material separately.", "请选择“补充材料”单独导出。","請選擇「補充資料」單獨匯出。")
    }
    endnotes()
    print-bib()
  }
}
