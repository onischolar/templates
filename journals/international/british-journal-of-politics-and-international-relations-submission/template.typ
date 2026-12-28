#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let decl-empty(k)={
    if k=="ethics" {
      if meta.at("ethics_status",default:"unspecified")=="not-required"{[Ethical approval was not required for this study.]} else{[Not applicable]}
    }else if k in ("conflicts","conflict-of-interest","competing-interests"){
      if meta.at("conflict_status",default:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else if k=="funding"{
      if meta.at("funding_status",default:"unspecified")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else{[Not applicable]}
  }

  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "manuscript")
  let named = not meta.is_blind and mode in ("title","complete","manuscript")
  let lead = 12pt
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + center)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, sticky: true, above: lead + 10pt, below: lead)
  show heading.where(level: 2): set text(style: "italic", weight: "regular")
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
  let note-anchor(n) = label("bjpir-endnote-" + str(n))
  set footnote.entry(separator: none, gap: 0pt, clearance: 0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    link(note-anchor(n), super(str(n)))
    [#metadata((number: n, body: f.body)) <bjpir-endnote-record>]
  }
  let endnotes() = context {
    let notes = query(<bjpir-endnote-record>)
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
    sec("acknowledgements", [Acknowledgments])
    sec("author-contributions", [Author contributions])
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      let value=if has(slot(k)){slot(k)} else{decl-empty(k)}
      if value not in (none,[],[ ],""){heading(level:2,numbering:none,label);value;parbreak()}
    }
    sec("ai-declaration", [AI use statement])
  }
  let abstract() = {
    sec("abstract", [Abstract])
    if has(slot("trial-registration")) {
      [#strong[Trial registration:] #slot("trial-registration")]
      parbreak()
    }
    if meta.keywords_list.len() > 0 {
      [#emph[Keywords:] #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let anonymous-declarations()={
    let items=(("anonymous-ethics",[Ethical considerations]),("anonymous-consent",[Consent to participate]),("anonymous-consent-publication",[Consent for publication]),("anonymous-data-availability",[Data availability]),("anonymous-ai-declaration",[AI use declaration]))
    if items.any(x=>has(slot(x.first()))) {
      heading(level:1,numbering:none)[Statements and Declarations]
      for (key,label) in items {
        if has(slot(key)){heading(level:2,numbering:none,label);slot(key);parbreak()}
      }
    }
  }
  if mode == "title" {
    title-page()
    if named { declarations() }
  } else if mode == "supplement" {
    title-page()
    heading(numbering: none)[Supplementary material]
    slot("supplementary")
    
    endnotes()
    print-bib()
  } else {
    let title-info = authors.len() > 0 or ("acknowledgements", "author-contributions", "ethics", "consent-participate", "consent-publication", "conflicts", "funding", "data-availability", "ai-declaration").any(k => has(slot(k)))
    if mode == "complete" and named and title-info {
      title-page()
      if ("abstract", "body", "figures", "tables", "bibliography", "appendix", "supplementary", "trial-registration").any(k => has(slot(k))) or meta.keywords_list.len() > 0 {
        pagebreak(weak: true)
        if has(title) { align(center, text(size:14pt, weight:"bold", title)) }
      }
    } else { title-page() }
    abstract()
    sec("key-findings", [Key Findings])
    slot("body")
    slot("figures")
    slot("tables")
    appendix()
    if mode == "complete" {
      slot("supplementary")
      
    } else if has(slot("supplementary"))  {
      notice("Supplementary material is submitted separately. Select “Supplementary material” to export it.",
        "补充材料须另交，请选择“补充材料”导出。","補充資料須另交，請選擇「補充資料」匯出。")
    }
    if mode == "manuscript" and named and ("acknowledgements", "author-contributions", "ethics", "consent-participate", "consent-publication", "conflicts", "funding", "data-availability", "ai-declaration").any(k=>has(slot(k))) {
      notice("Author declarations are prepared in the separate title page. Select “Title page” to export them.",
        "作者声明在独立题名页，请选择“题名页”导出。","作者聲明在獨立題名頁，請選擇「題名頁」匯出。")
    }
    if mode=="complete" and named {declarations()}else{anonymous-declarations()}
    endnotes()
    print-bib()
  }
}
