#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "manuscript")
  let named = mode in ("manuscript","title","complete") and not meta.is_blind
  let lead = 15.6pt
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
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
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show footnote.entry: set par(leading:2pt,spacing:2pt)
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
  let declarations() = {
    sec("acknowledgements", [Acknowledgments])
    sec("author-contributions", [Author contributions])
    if ("ethics", "consent-participate", "consent-publication", "conflicts", "funding", "data-availability").any(k => has(slot(k))) {
      heading(numbering: none)[Statements and Declarations]
    }
    sec("ethics", [Ethical considerations])
    sec("consent-participate", [Consent to participate])
    sec("consent-publication", [Consent for publication])
    sec("conflicts", [Declaration of conflicting interest])
    sec("funding", [Funding])
    sec("data-availability", [Data availability])
    sec("ai-declaration", [AI use statement])
  }
  let abstract() = {
    sec("abstract", [Abstract])

    if meta.keywords_list.len() > 0 {
      [#emph[Keywords:] #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  if mode == "title" {
    title-page()
    if named { declarations() }
  } else if mode == "supplement" {
    title-page()
    heading(numbering: none)[Online appendix]
    slot("supplementary")
    
    print-bib()
  } else {
    let title-info = authors.len() > 0 or ("acknowledgements", "author-contributions", "ethics", "consent-participate", "consent-publication", "conflicts", "funding", "data-availability", "ai-declaration").any(k => has(slot(k)))
    if mode == "complete" and named and title-info {
      title-page()
      declarations()
      if ("abstract", "body", "figures", "tables", "bibliography", "appendix", "supplementary").any(k => has(slot(k))) or meta.keywords_list.len() > 0 {
        pagebreak(weak: true)
        if has(title) { align(center, text(size:14pt, weight:"bold", title)) }
      }
    } else { title-page() }
    abstract()
    slot("body")
    slot("figures")
    slot("tables")
    appendix()
    if mode == "complete" {
      slot("supplementary")
      
    } else if has(slot("supplementary"))  {
      notice("Select “Online appendix” to export supporting material separately.",
        "在线补充材料请选择“在线附录”导出。","線上補充資料請選擇「線上附錄」匯出。")
    }
    if mode == "manuscript" and named { declarations() }
    if meta.is_blind {sec("conflicts-blind", [Declaration of conflicting interest]); sec("ai-declaration", [AI use statement])}
    print-bib()
  }
}
