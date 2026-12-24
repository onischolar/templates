#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let journal = "ChemComm"
  let authors = if meta.is_blind { () } else { meta.authors }
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units = authors.map(membership).flatten().dedup()
  let title-note = if meta.is_blind { "" } else { value("title_note") }
  let corresponding = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let gap = 18.4pt
  let wide = 527pt
  let odd(n) = calc.odd(n)
  let sn = numbering.with("a")
  let lead = 5.05pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 9pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 9pt, all: true), leading: lead, spacing: lead, justify: true)
  set page(paper: "us-letter", margin: (x: 42.5pt, top: 53pt, bottom: 49pt), columns: 2,
    footer: context {
      let pn = counter(page).get().first()
      set text(font: latin-sans, size: 7pt)
      set par(first-line-indent: 0pt)
      if odd(pn) { align(right, [#if journal != "" [#journal #h(3pt) | #h(3pt)] #pn]) }
      else { align(left, [#pn #if journal != "" [#h(3pt) | #h(3pt) #journal]]) }
    })
  set columns(gutter: gap)
  let front = block(width: wide, {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
    text(font: latin-sans, size: 23.8pt, journal)
    v(7pt)
    block(width: 100%, height: 38pt, fill: rgb("#91a2b2"), inset: (left: 15pt),
      align(left + horizon, text(font: latin-sans, size: 13pt, fill: white)[COMMUNICATION]))
    v(7pt)
    pad(left: 145.5pt, {
      block(sticky: true, below: 13pt, text(font: latin-sans, size: 14.3pt, weight: "bold", [#meta.title#if title-note != "" { super[†] }]))
      if authors.len() > 0 {
        text(font: latin-sans, size: 10pt, authors.map(a => {
          let mark = membership(a).map(u=>sn(units.position(x=>x==u)+1)).join(",")
          let star = if a.at("corresponding", default: false) { "*" } else { "" }
          [#a.name#super(star + mark)]
        }).join([, ], last: [ and ]))
      }
      v(57pt)
    })
    v(13pt)
  })
  context {
    if measure(front, width: wide).height < 460pt {
      place(top, scope: "parent", float: true, clearance: 0pt, front)
    } else {
      set page(columns: 1)
      front
    }
  }
  if units.len() > 0 or corresponding.len() > 0 or title-note != "" {
    place(bottom + left, scope: "parent", float: true, clearance: 8pt, block(width: 254pt, {
      set text(size: 7pt, style: "italic")
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
      line(length: 100%, stroke: 0.3pt)
      for (i, u) in units.enumerate() { [#super(sn(i + 1)) #u]; parbreak() }
      if title-note != "" { [#super[†] #title-note]; parbreak() }
      for a in corresponding { [#super(text("*")) #a.name; E-mail: #link("mailto:" + a.email, a.email)]; parbreak() }
    }))
  }
  if "abstract" in slots {
    block(sticky: true, below: 12pt, {
      set par(first-line-indent: 0pt)
      slots.abstract
    })
  }
  set heading(numbering: none)
  set table(stroke: (_, row) => (top:if row==0{.9pt},bottom:if row==0{.5pt},left:none,right:none))
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(0.5em))
  show figure.caption: set text(font: latin-sans, size: 8pt)
  show figure.caption: it => if it.kind == image { block(width:100%,align(left,it)) } else { block(width:100%,sticky:true,align(left,it)) }
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show table: set text(font: latin-sans, size: 8pt)
  show footnote.entry: set text(size: 7pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  let section-title(label) = block(above: 8pt, below: 5pt, sticky: true, {
    set par(first-line-indent: 0pt)
    text(font: latin-sans, size: 11pt, label)
  })
  let statement(label, v) = if v != "" { section-title(label); v }
  let paragraph-headings(body) = {
    show heading: it => block(sticky: true, above: lead, below: lead, {
      set par(first-line-indent: (amount: 9pt, all: true))
      set text(font: latin-serif, size: 9pt, weight: "regular", style: "normal")
      it.body
    })
    body
  }
  paragraph-headings(slots.body)
  if not meta.is_blind {
    statement([Author contributions], value("contributions"))
  }
  statement([Conflicts of interest], value(if meta.is_blind { "anonymous_conflicts" } else { "conflicts" }))
  statement([Data availability], value(if meta.is_blind { "anonymous_data" } else { "data" }))
  if not meta.is_blind and "acknowledgements" in slots { parbreak(); slots.acknowledgements }
  if slots.bibliography != none and slots.bibliography != [] {
    section-title[Notes and references]
    render-bib(slots.bibliography, size: 9pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 11pt)
  }
  if "appendix" in slots { parbreak(); paragraph-headings(slots.appendix) }
}
