#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "manuscript")
  let named = mode in ("title","complete","manuscript") and not meta.is_blind
  let lead = 15.6pt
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
        let email = a.at("email", default: "")
        if has(email) { align(center, [#a.name — #email]) }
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
  let declarations() = {
    sec("acknowledgements", [Acknowledgements])
    sec("funding", [Funding statement])
    sec("competing-interests", [Competing interests])
    sec("ethics", [Ethical standards])
    sec("author-contributions", [Author contributions])
    sec("data-availability", [Data availability statement])
  }
  let abstract() = {
    sec("abstract", [Abstract])
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")]; parbreak() }
  }
  let marker() = notice("Display supplied in “Figures and tables”.", "图表另交。", "圖表另交。")
  if mode == "title" {
    title-page()
    if named { declarations() }
  } else if mode == "graphics" {
    set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
    show footnote.entry: _ => []
    let presentation = state("epsr-presentation", title)
    let record(f) = context {
      let p = oni-parts(f)
      if p != none {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        let num = if f.numbering == none { "" } else { numbering(f.numbering, n) }
        [#metadata((section: presentation.get(), kind: f.kind, body: p.body, caption: p.title, number: num, supplement: f.supplement, translated: p.translated, note: p.note)) <epsr-graphic>]
      }
    }
    {
      set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
      show text: _ => []
      show raw: _ => []
      show line: _ => []
      show heading: h => []
      show math.equation: _ => []
      show footnote: _ => []
      show ref: _ => []
      show figure.where(kind: image): set figure(alt: "Graphic supplied in the graphics file.")
      show figure.where(kind: table): set figure(alt: "Table supplied in the graphics file.")
      show figure.where(kind: image).or(figure.where(kind: table)): record
      show table: t => context {
        [#metadata((section: presentation.get(), kind: table, body: t, caption: none, number: "", supplement: [Table], translated: none, note: none)) <epsr-graphic>]
      }
      slot("abstract")
      slot("body")
      slot("figures")
      slot("tables")
    }
    context {
      let items = query(<epsr-graphic>).map(x => x.value)
      let previous = title
      let note-count = counter("epsr-graphics-note")
      for (i, p) in items.enumerate() {
        if i > 0 { pagebreak(weak: true) }
        if p.section != previous and has(p.section) {
          heading(numbering: none, p.section)
          previous = p.section
        }
        {
          show footnote: f => {
            note-count.step()
            context {
              let n = note-count.get().first()
              super(str(n))
              [#metadata((item: i, n: n, body: f.body)) <epsr-display-note>]
            }
          }
          let caption() = if p.caption != none {
            block(width: 100%, sticky: p.kind == table, below: 6pt, align(left, {
              if has(p.number) { strong([#p.supplement #p.number]); parbreak() }
              emph(p.caption)
            }))
          }
          if p.kind == table { caption() }
          align(center, p.body)
          if p.kind == image { caption() }
          if p.translated != none { p.translated }
          if p.note != none { p.note }
        }
        context {
          for note in query(<epsr-display-note>).map(e => e.value).filter(e => e.item == i) {
            block(width: 100%, above: 3pt, [#super(str(note.n)) #note.body])
          }
        }
        parbreak()
      }
    }
  } else if mode == "supplement" {
    show: oni-figures
    title-page()
    heading(numbering: none)[Supplementary material]
    slot("supplementary")
    appendix()
    print-bib()
  } else {
    if mode == "complete" {
      show: oni-figures
      title-page()
      abstract()
      slot("body")
      slot("figures")
      slot("tables")
      sec("anonymized-data-availability", [Data availability statement])
      sec("supplementary-statement", [Supplementary materials statement])
      sec("ai-declaration", [AI use declaration])
      if named { declarations() }
      slot("supplementary")
      appendix()
      print-bib()
    } else {
      title-page()
      abstract()
      {
        show figure.where(kind: image): set figure(alt: "Display supplied separately")
        show figure.where(kind: table): set figure(alt: "Display supplied separately")
        show figure.where(kind: image).or(figure.where(kind: table)): f => context {
          let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
          block(width:100%,above:5pt,below:5pt,align(center,[Insert #f.supplement #numbering(f.numbering,n) about here]))
        }
        show table: _ => [#metadata(true)<epsr-bare-table>]
        slot("body")
      }
      context { if query(<epsr-bare-table>).len() > 0 { marker() } }
      if has(slot("figures")) or has(slot("tables")) { marker() }
      sec("anonymized-data-availability", [Data availability statement])
      sec("supplementary-statement", [Supplementary materials statement])
      sec("ai-declaration", [AI use declaration])
      if has(slot("data-availability")) and not has(slot("anonymized-data-availability")) {
        notice("The data availability statement is in the named title page. Add an anonymized statement to the main manuscript if appropriate.", "数据可用性声明在具名题名页；如适用，请填写匿名稿的数据可用性声明。","資料可用性聲明在具名題名頁；如適用，請填寫匿名稿的資料可用性聲明。")
      }
      if has(slot("appendix")) or has(slot("supplementary")) {
        notice("Supplements and appendices are submitted separately.", "附录和补充材料须另交。","附錄和補充資料須另交。")
      }
      print-bib()
    }
  }
}
