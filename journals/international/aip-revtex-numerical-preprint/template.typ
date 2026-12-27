#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let label-stop(..c) = {
    let seq = c.pos()
    numbering(("I.", "A.", "1.", "a.").at(calc.min(seq.len(), 4) - 1), seq.last())
  }
  let sect(k, title) = {
    if k in slots {
      if k=="conclusion"{let section-content=slots.at(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      for it in section-nodes {
        if it.func()==heading and it.depth==1 { {set heading(numbering:none,outlined:false);it} } else {it}
      }
    } else { heading(outlined:false,numbering:none,title);section-content }}else{heading(outlined: false, numbering: none, title)
      slots.at(k)}
    }
  }
  let note-section(k, title) = {
    if k in slots {
      heading(level: 2, outlined: false, numbering: none, title)
      slots.at(k)
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 1in, top: 1in, bottom: 55pt), numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 12pt, all: false), justify: true, leading: 9pt, spacing: 6pt)
  set heading(numbering: label-stop)
  show heading: set block(sticky: true, above: 15pt, below: 8pt)
  show heading: set text(weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(font: latin-sans)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show footnote: f => [ (#f.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  show figure.where(kind: image): set figure(supplement: [FIG.])
  set figure.caption(separator: [. ])
  show figure.caption.where(kind:table): set align(left)
  show figure.caption.where(kind:table): it => block(width:100%,sticky:true,it)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: true, leading: 5pt)
  set table(inset: (x: 3pt, y: 3pt))
  show table: set text(size: 10pt)
  show figure.where(kind: image): f => f
  show regex("[!-~]{53,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  let supplement-only = meta.at("supplement_only", default: false)
  let named = {
    if authors.len() > 0 {
      block(below: 7pt, authors.map(a => {
        let refs = affiliations(a).sorted(key: u => units.position(x => x == u)).map(n)
        [#a.name#if refs.len() > 0 { super(refs.join(",")) }]
      }).join(", ", last: ", and "))
      for u in units { block(below: 3pt, emph[#super(n(u) + ")")#h(2pt)#u]) }
      if "title-note" in slots { block(below: 4pt)[#strong[Note:] #slots.at("title-note")] }
      for (i, a) in contacts.enumerate() {
        let mail = a.at("email", default: "")
        if mail != "" { block(below: 6pt)[#super(numbering("a)", i + 1)) Electronic mail: #link("mailto:" + mail, mail)] }
      }
      slots.at("author-notes", default: [])
    }
  }
  if supplement-only {
    block(sticky: true, below: 12pt, text(size: 15pt, weight: "bold")[Supplementary Material for])
    block(below: 10pt, strong(meta.title))
    pad(left: .5in, named)
    if "supplementary-content" in slots { slots.at("supplementary-content") }
    else if "appendix" in slots { slots.appendix }
    else { slots.body }
    if slots.at("bibliography",default:none) not in (none,[]) {
      heading(outlined:false,numbering:none)[References]
      render-bib(slots.bibliography, size:12pt, leading:6pt, entry-spacing:4pt)
    }
  } else {
    if meta.at("preprint_identifier", default: "") != "" {
      align(right, text(size: 10pt, meta.preprint_identifier))
      v(10pt)
    }
    if meta.title != "" { block(sticky: true, below: 6pt, text(font: latin-sans, weight: "bold", meta.title)) }
    pad(left: .5in, {
      set par(first-line-indent: 0pt, justify: false, leading: 7pt)
      named
      if meta.at("manuscript_date", default: "") != "" {
        block(below: 9pt, text(size: 10pt)[(Dated: #meta.manuscript_date)])
      }
      if "abstract" in slots { block(below: 6pt, slots.abstract) }
      if meta.keywords != "" { block(above: 7pt)[#strong[Keywords:] #meta.keywords] }
    })
    if (meta.title != "" or authors.len() > 0 or meta.at("preprint_identifier", default: "") != "" or meta.at("manuscript_date", default: "") != "" or slots.at("abstract", default: none) not in (none, [], [ ]) or meta.keywords != "") and slots.body != [] { pagebreak(weak: true) }
    slots.body
    sect("conclusion", [CONCLUSIONS])
    sect("supplementary-material", [SUPPLEMENTARY MATERIAL])
    if not meta.is_blind { sect("acknowledgements", [ACKNOWLEDGMENTS]) }
    if "ethics-approval" in slots or (not meta.is_blind and ("competing-interests" in slots or "author-contributions" in slots)) {
      heading(outlined: false, numbering: none)[AUTHOR DECLARATIONS]
      if not meta.is_blind { note-section("competing-interests", [Conflict of Interest]) }
      note-section("ethics-approval", [Ethics Approval])
      if not meta.is_blind { note-section("author-contributions", [Author Contributions]) }
    }
    sect("data-availability", [DATA AVAILABILITY])
    if "appendix" in slots {
      heading(outlined: false, numbering: none)[Appendix A]
      set math.equation(numbering: i => "(A" + str(i) + ")")
      counter(math.equation).update(0)
      set heading(numbering: none)
      slots.appendix
    }
    if slots.at("bibliography",default:none) not in (none,[]) {
      render-bib(slots.bibliography, size: 12pt, leading: 6pt, entry-spacing: 4pt)
    }
  }
}
