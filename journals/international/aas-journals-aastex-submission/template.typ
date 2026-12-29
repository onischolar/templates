#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let pasp = meta.at("submission_profile",default:"aas") == "pasp"
  let pasp-table(t) = {
    let head = t.children.first(default:none)
    if head == none or head.func() != table.header or t.children.any(x=>x.func() in (table.hline,table.footer)) { return t }
    let fields=t.fields()
    let children=fields.remove("children")
    let hdr=head.fields()
    let cells=hdr.remove("children")
    let n=t.columns.len()
    fields.insert("stroke",none)
    let space=table.cell(colspan:n,inset:0pt,box(height:1.5pt))
    table(..fields,table.header(..hdr,table.hline(stroke:.45pt),space,table.hline(stroke:.45pt),..cells,table.hline(stroke:.45pt)),..children.slice(1),table.footer(repeat:false,table.hline(stroke:.45pt)))
  }
  let pasp-table-body(body) = context {
    let start=here()
    counter("pasp-table-note").update(0)
    {
      show footnote:f=>{
        counter("pasp-table-note").step()
        context {
          let mark=numbering("a",counter("pasp-table-note").get().first())
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body)) <pasp-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<pasp-table-note>).after(start).before(here())) {
      block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show footnote.entry:e=>context {
    if not pasp or not query(<pasp-table-note>).any(m=>m.value.loc==e.note.location()){e}
  } 
  show: oni-figures.with(layout: parts=>{
    if pasp and parts.kind==table {
      parts.words
      if parts.above {parts.captions;v(6pt,weak:true)}
      pasp-table-body(if parts.body.func()==table{pasp-table(parts.body)}else{parts.body})
      if not parts.above {v(6pt,weak:true);parts.captions}
      if parts.note!=none {block(above:3pt,parts.note)}
      parts.footnotes
    }else{oni-figure-layout(parts)}
  })
  let draft = meta.at("layout", default: "compact") == "draft"
  let size = if draft { 12pt } else { 10pt }
  let lead = if draft { 6pt } else { 2.45pt }
  let font = if draft { latin-serif } else { ("New Computer Modern",) + latin-serif }
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let emails = authors.filter(a => a.at("email", default: "") != "")
  let primary = authors.find(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let selected = if pasp { emails } else if primary != none { (primary,) } else if emails.len() > 0 { (emails.first(),) } else { () }
  let short-title = meta.at("short_title", default: "")
  let short-authors = if meta.is_blind { "" } else { meta.at("short_authors", default: "") }
  let collab = if meta.is_blind { "" } else { meta.at("collaboration", default: "") }
  let author(a) = {
    let ids = aff(a).map(x => str(units.position(y => y == x) + 1))
    [#if draft { a.name } else { smallcaps(a.name) }#if ids.len() > 0 { super(ids.join(", ")) }#if a.at("orcid", default: "") != "" { h(2pt); super("[" + a.orcid + "]") }]
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: if draft { 1in } else { (left: 50.7pt, right: 50pt, top: 66pt, bottom: 55pt) }, numbering: none,
    header: context {
      let n = counter(page).get().first()
      if n > 1 or draft {
        set text(font: font, size: if draft { 12pt } else { 10pt })
        set par.line(numbering: none)
        grid(columns: (1fr, 5fr, 1fr), align: (left, center, right), 
          if calc.even(n) { str(n) } else { [] },
          if calc.even(n) { short-authors } else { short-title },
          if calc.odd(n) { str(n) } else { [] },
        )
      }
    })
  set text(font: font, size: size, lang: "en", top-edge: 0.8em, bottom-edge: 0.2em)
  set par(first-line-indent: (amount: if draft { 18pt } else { 9pt }, all: true), leading: lead, spacing: lead, justify: not draft)
  set par.line(numbering: n => text(font: latin-sans, size: if draft { 8pt } else { 5pt }, str(n)), numbering-scope: "document", number-margin: left, number-clearance: 9pt, number-align: right) if not pasp
  set heading(numbering: "1.1.")
  show heading: set text(size: size, weight: "regular")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: if draft { 18pt } else { 10pt }, below: if draft { 12pt } else { 4pt }, sticky: true)
  show heading.where(level: 1): hdr => context {
    block(width: 100%, sticky: true, align(center, if hdr.numbering == none { upper(hdr.body) } else { [#numbering(hdr.numbering, ..counter(heading).at(hdr.location())) #upper(hdr.body)] }))
  }
  show heading.where(level: 2): hdr => context {
    block(width: 100%, sticky: true, align(center, if hdr.numbering == none { emph(hdr.body) } else { [#numbering(hdr.numbering, ..counter(heading).at(hdr.location())) #emph(hdr.body)] }))
  }
  show heading.where(level: 3): set text(size: if draft { 12pt } else { 9pt }, style: "italic")
  show heading.where(level: 4): set text(size: if draft { 12pt } else { 9pt }, style: "italic")
  show heading.where(level: 5): set text(size: if draft { 12pt } else { 9pt }, style: "italic")
  show heading.where(level: 6): set text(size: if draft { 12pt } else { 9pt }, style: "italic")
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)).or(heading.where(level: 6)): set align(center)
  set table(align: left + top, inset: (x: 3pt, y: 4pt))
  show table.cell: set text(size: if draft { 11pt } else { 9pt })
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show table: set par.line(numbering: none)
  set figure(gap: 6pt)
  show figure: set block(above: 9pt, below: 9pt)
  show figure: set par.line(numbering: none)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: if draft { 11pt } else { 9pt })
  show figure.caption: c => context {
    let label = if c.numbering == none { [] } else { strong[#c.supplement #c.counter.display(c.numbering).] }
    block(width: 100%, sticky: c.kind == table, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: true)
      set par.line(numbering: none)
      if c.kind == table { align(center, [#label #c.body]) } else { [#label #c.body] }
    })
  }
  set math.equation(numbering: "(1)")
  set footnote.entry(separator:none) if pasp
  show footnote.entry: set text(size: if draft { 10pt } else { 8pt })
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show footnote.entry: set par.line(numbering: none)
  if not draft { v(40pt) }
  block(width: 100%, sticky: true, {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
    align(center, strong(meta.title))
  })
  if authors.len() > 0 {
    v(10pt)
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: if draft { 6pt } else { 2.5pt }, spacing: lead, justify: false)
      set text(size: if draft { 12pt } else { 9pt })
      align(center, authors.map(author).join([, ], last: [ and ]))
      if collab != "" { v(3pt); align(center, collab) }
      if units.len() > 0 {
        v(20pt)
        set text(size: if draft { 12pt } else { 8pt }, style: "italic")
        align(center, units.enumerate().map(((i, u)) => [#super(str(i + 1)) #u]).join(linebreak()))
      }
      if selected.len() > 0 and (draft or pasp) {
        v(6pt)
        set text(size: 10pt)
        if pasp { for a in selected { block(width:100%,align(center,[#if a==primary or (primary==none and a==selected.first()) { [Corresponding author: ] }#a.name, #a.email])) } } else {align(center, [Email: #selected.map(a => a.email).join("; ")])}
      }
    })
  }
  if selected.len() > 0 and not draft and not pasp {
    place(bottom, float: true, clearance: 6pt, block(width: 100%, {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      set par.line(numbering: none)
      [Email: #selected.map(a => a.email).join("; ")]
    }))
  }
  if "abstract" in slots {
    v(14pt)
    heading(numbering: none)[Abstract]
    pad(x: if draft { 0pt } else { 36pt }, {
      set par(first-line-indent: 0pt, justify: not draft, leading: lead, spacing: lead)
      slots.abstract
    })
  }
  if meta.keywords != "" {
    v(12pt)
    pad(x: if draft { 0pt } else { 36pt }, [*Keywords:* #meta.keywords])
  }
  slots.body
  if "acknowledgements" in slots and not meta.is_blind {
    heading(numbering: none)[Acknowledgments]
    slots.acknowledgements
  }
  if "author-contributions" in slots and not meta.is_blind {
    heading(numbering: none)[Author Contributions]
    slots.at("author-contributions")
  }
  if "facilities" in slots { block(width: 100%, above: 8pt, [#emph[Facilities:] #slots.facilities]) }
  if "software" in slots { block(width: 100%, above: 8pt, [#emph[Software:] #slots.software]) }
  if "appendix" in slots {
    heading(numbering: none)[Appendix]
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering: "A.1.")
    if pasp { counter(figure.where(kind:table)).update(0) }
    show figure.where(kind:table): set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n]) if pasp
    set math.equation(numbering: n => [(#numbering("A", calc.max(1, counter(heading).get().first()))#n)])
    show heading.where(level: 1): hdr => context {
      counter(math.equation).update(0)
      if pasp { counter(figure.where(kind:table)).update(0) }
      block(width: 100%, sticky: true, align(center, if hdr.numbering == none { upper(hdr.body) } else { [#numbering(hdr.numbering, ..counter(heading).at(hdr.location())) #upper(hdr.body)] }))
    }
    slots.appendix
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    if draft {
      render-bib(slots.bibliography, size: 12pt, leading: 6pt, entry-spacing: 6pt)
    } else {
      columns(2, gutter: 12pt, render-bib(slots.bibliography, size: 9pt, leading: 2pt, entry-spacing: 2pt))
    }
  }
}
