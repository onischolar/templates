#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (generative_ai_declaration: meta.at("generative_ai_declaration_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  show: oni-figures
  let mode = meta.at("file_content", default: "manuscript")
  let title-page = mode == "title-page"
  let supp-file = mode == "supplemental"
  let numbered = meta.at("section_numbering", default: "numbered") == "numbered"
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(s => s != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let emails = authors.filter(a => a.at("email", default: "") != "")
  let contacts = emails.filter(a => a.at("corresponding", default: false))
  let selected = if contacts.len() > 0 { contacts } else { emails }
  let ids = authors.filter(a => a.at("orcid", default: "") != "")
  let author(a) = {
    let numbers = aff(a).map(u => str(units.position(x => x == u) + 1)).join(",")
    let star = if a.at("corresponding", default: false) { "*" } else { "" }
    [#a.name#if numbers != "" or star != "" { super(numbers + star) }]
  }
  let summary = meta.at("plain_language_summary", default: "")
  let data = if meta.is_blind {meta.at("anonymous_data_availability",default:"")} else {meta.at("data_availability", default: "")}
  let conflict = if meta.is_blind { meta.at("anonymous_conflict_of_interest", default: "") } else { meta.at("conflict_of_interest", default: "") }
  let contrib = if meta.is_blind { "" } else { meta.at("author_contributions", default: "") }
  let supplemental = if meta.is_blind {meta.at("anonymous_supplemental_material",default:"")} else {meta.at("supplemental_material", default: "")}
  let ai = meta.at("generative_ai_declaration", default: "")
  let funding = if meta.is_blind { "" } else { meta.at("funding", default: "") }
  let serif = ("Times New Roman",) + latin-serif
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: if supp-file {"S1"} else {"1"}, number-align: center + bottom)
  set text(font: serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 36pt, all: true), leading: 15.6pt, spacing: 21.6pt, justify: false)
  set par.line(numbering: if supp-file or not meta.at("line_numbers",default:true) {none} else {n => text(font: serif, size: 10pt, str(n))}, numbering-scope: "document", number-margin: left, number-clearance: 12pt, number-align: right)
  set heading(numbering: if numbered { "1.1" } else { none })
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 27.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 1): it => context {
    block(width: 100%, sticky: true, align(center, if it.numbering == none { upper(it.body) } else {
      [#numbering(it.numbering, ..counter(heading).at(it.location())) #upper(it.body)]
    }))
  }
  show heading.where(level: 2): it => context {
    block(width: 100%, sticky: true, align(center, if it.numbering == none { it.body } else {
      [#numbering(it.numbering, ..counter(heading).at(it.location())) #it.body]
    }))
  }
  show heading.where(level: 4): set text(size: 10pt)
  show heading.where(level: 5): set text(size: 10pt)
  show heading.where(level: 6): set text(size: 10pt)
  set table(align: (x, y) => if x == 0 { left + top } else { center + top }, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: 12pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 2.4pt)
  show table: set par.line(numbering: none)
  set figure(gap: 6pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  show figure.caption: c => context {
    let lab = if c.numbering == none { [] } else { [#c.supplement #c.counter.display(c.numbering).] }
    block(width: 100%, sticky: c.kind == table, align(left, if c.kind == table { strong[#lab #c.body] } else { [#lab #c.body] }))
  }
  set math.equation(numbering: "(1)")
  // The societies' pre-submission checklist asks authors to incorporate notes into the text.
  // Preserve authored note content at its point of mention rather than drop it.
  show footnote: it => [ (#it.body)]
  show footnote.entry: _ => []
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  let info(label, content, required:false) = if content != "" or (required and slots.at("body",default:none) not in (none,[],[ ],"")) {
    heading(numbering: none, outlined: false, label)
    block({
      set par(first-line-indent: 0pt)
      content
    })
  }
  let core-ideas()={
    let core=slots.at("core-ideas",default:none)
    if not title-page and not supp-file and core not in (none,[],[ ],""){
      info([Core Ideas],core)
    }
  }
  v(12pt)
  block(width: 100%, sticky: true, {
    set par(first-line-indent: 0pt)
    align(center, strong(meta.title))
  })
  if authors.len() > 0 {
    v(12pt)
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
      align(center, authors.map(author).join([, ]))
      core-ideas()
      if units.len() > 0 {
        v(12pt)
        [Affiliations: ]
        units.enumerate().map(((i, u)) => [#super(str(i + 1)) #u]).join(linebreak())
      }
      if selected.len() > 0 {
        parbreak()
        [Correspondence: #selected.map(a => [#a.name, #a.email]).join([; ])]
      }
    })
  }
  if authors.len()==0{core-ideas()}
  let supplement-body() = {
    heading(numbering:none)[Supplemental Material]
    if supp-file {
      context [Pages: #counter(page).final().first(); figures: #counter(figure.where(kind:image)).final().first(); tables: #counter(figure.where(kind:table)).final().first().]
      parbreak()
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplemental Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Supplemental Table],numbering:"S1")
    set math.equation(numbering:"(S1)")
    if "supplemental-content" in slots {slots.at("supplemental-content")}
  }
  if supp-file {
    supplement-body()
    if slots.bibliography != none and slots.bibliography !=[] {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:2.4pt,entry-spacing:8.4pt,hanging-indent:18pt)
    }
  } else if title-page {
    if "acknowledgements" in slots and not meta.is_blind {
      heading(numbering: none)[Acknowledgments]
      slots.acknowledgements
    }
    info([Funding], funding)
    info([Author Contributions], contrib)
    info([Conflict of Interest], conflict)
    info([Data Availability], data)
    info([Supplemental Material Statement], supplemental)
    if ids.len() > 0 {
      heading(numbering: none)[ORCID]
      block({
        set par(first-line-indent: 0pt)
        ids.map(a => [#a.name: #a.orcid]).join(linebreak())
      })
    }
  } else {
    if "symbols" in slots {
      [Abbreviations: #slots.symbols]
      parbreak()
    }
    info([Plain Language Summary], summary)
    if "abstract" in slots {
      heading(numbering: none, outlined: false)[Abstract]
      slots.abstract
    }
    if meta.keywords_list.len() > 0 {
      block({
        set par(first-line-indent: 0pt)
        [Keywords: #meta.keywords_list.join(", ")]
      })
    }
    slots.body
    info([Data Availability], data)
    if "acknowledgements" in slots and not meta.is_blind {
      heading(numbering: none)[Acknowledgments]
      block({
        set par(first-line-indent: 0pt)
        slots.acknowledgements
      })
    }
    info([Funding], funding)
    info([Author Contributions], contrib)
    info([Conflict of Interest], conflict, required:true)
    if ids.len() > 0 {
      heading(numbering: none)[ORCID]
      block({
        set par(first-line-indent: 0pt)
        ids.map(a => [#a.name: #a.orcid]).join(linebreak())
      })
    }
    info([Supplemental Material Statement], supplemental)
    info([Declaration of Generative AI and AI-Assisted Technologies], ai)
    if "appendix" in slots {
      counter(heading).update(0)
      set heading(numbering: if numbered {"A.1"} else { none }, supplement: [Appendix])
      slots.appendix
    }
    if mode == "manuscript" {
      if slots.at("supplemental-content", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplemental material: Not included in this submission — export File type → Supplemental material.]))
      }
    }
    if mode=="complete" and "supplemental-content" in slots {supplement-body()}
    if slots.bibliography != none {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 2.4pt, entry-spacing: 8.4pt, hanging-indent: 18pt)
    }
  }
}
