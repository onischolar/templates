#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let units=authors.map(units-of).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let copyright = if meta.is_blind { "" } else { meta.at("copyright_holder", default: "") }
  let content-width = 481.89pt
  let m = (x: 20mm, top: 30mm, bottom: 90.79pt)
  let logos(left-side: true) = {
    if left-side {
      grid(columns: (46pt, 40pt), column-gutter: 9pt, align: horizon,
        image("assets/footer_logo_abav.svg", alt: "Belgian Acoustical Association", height: 13mm),
        image("assets/footer_logo_asa.svg", alt: "Acoustical Society of America", height: 13mm))
    } else {
      grid(columns: (49pt, 45pt), column-gutter: 5pt, align: horizon,
        image("assets/footer_logo_eaa2.svg", alt: "European Acoustics Association", height: 14mm),
        image("assets/footer_logo_sfa.svg", alt: "French Acoustics Society", height: 13mm))
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 10pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: true, leading: 1.36pt, spacing: 1.36pt)
  set page(paper: "a4", margin: m, columns: 2, footer-descent: 8pt,
    background: context {
      if here().page() > 1 { place(top + left, image("assets/header_lines.svg", alt: "Decorative conference header", width: 100%)) }
    },
    footer: context {
      if counter(page).get().first() > 1 { v(8.42pt) }
      set par(first-line-indent: 0pt, leading: 2pt)
      grid(columns: (108pt, 1fr, 104pt), align: (left + horizon, center + horizon, right + horizon),
        logos(), [
          #text(size: 11pt, weight: "bold")[Acoustics ’27]
          #linebreak()
          #text(size: 9pt)[Brussels, Belgium #sym.bullet 21–25 June 2027]
        ], logos(left-side: false))
    })
  set columns(gutter: 8mm)
  let title = block(width: content-width, {
    set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    align(center, {
      image("assets/header_logo_acoustics27.png", alt: "Acoustics 2027 conference logo", height: 42mm)
      v(17pt)
      block(sticky: true, below: 11pt, text(size: 14.4pt, weight: "bold", upper(meta.title)))
      if authors.len() > 0 {
        text(size: 12pt, authors.map(a => {
          let u=units-of(a).map(v=>str(units.position(x=>x==v)+1)).join(",")
          [#a.name#if units.len() > 1 and u != "" { super(u) }]
        }).join([, ]))
        v(8pt)
      }
      for (i, u) in units.enumerate() {
        block(below: 4pt, text(style: "italic")[#if units.len() > 1 { super(str(i + 1)) }#u])
      }
    })
    v(32pt)
  })
  context {
    if measure(title, width: content-width).height < 510pt {
      place(top, float: true, scope: "parent", clearance: 0pt,
        move(dy: -60.9pt, block(width: content-width, above: -60.9pt, title)))
    } else {
      set page(columns: 1)
      title
    }
  }
  if contacts.len() > 0 or copyright != "" {
    place(bottom, float: true, clearance: 8pt, block(width: 100%, {
      set text(size: 8pt, style: "italic")
      set par(leading: 1pt, spacing: 1pt)
      line(length: 40%, stroke: 0.4pt)
      for a in contacts {
        [*Corresponding author:* #link("mailto:" + a.email, a.email).]
        parbreak()
      }
      if copyright != "" {
        [*Copyright:* ©2027 #copyright. Creative Commons Attribution 3.0 Unported License.]
      }
    }))
  }
  set heading(numbering: "1.1.1.1.")
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set block(above: 7.36pt, below: 2.36pt)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 1.36pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set block(above: 11.22pt, below: 2.36pt)
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  set math.equation(numbering: "(1)", number-align: right, supplement: [Eq.])
  show figure.where(scope: "parent", placement: auto): f => {
    let label = if f.kind == table { [Table] } else { [Fig.] }
    let cap = if f.caption == none { [] } else { context {
      set par(justify: false, first-line-indent: 0pt)
      align(center, text(size: 9pt, [#strong[#label #numbering(f.numbering, ..f.caption.counter.at(f.location())):] #f.caption.body]))
    } }
    if f.kind == table { pagebreak(weak: true) }
    place(if f.kind == table { top } else { bottom }, scope: "parent", float: true, clearance: 8pt, {
      if f.kind == table { cap; v(5pt) }
      align(center, f.body)
      if f.kind != table { v(5pt); cap }
    })
    place.flush()
    if f.kind != table { pagebreak(weak: true) }
  }
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.41pt)
  show table: set text(size: 9pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  if "abstract" in slots {
    block(below: 3pt, align(center, text(size: 12pt, weight: "bold")[Abstract]))
    slots.abstract
  }
  if meta.keywords_list.len() > 0 {
    block(above: 6pt, text(size: 9pt)[*Keywords:* #emph(meta.keywords_list.join(", "))])
  }
  slots.body
  if not meta.is_blind and "acknowledgements" in slots { heading(numbering: none)[Acknowledgements]; slots.acknowledgements }
  if "appendix" in slots { heading(numbering: none)[Appendix]; slots.appendix }
  if slots.bibliography != none and slots.bibliography != [] {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 1.36pt, entry-spacing: 3pt, hanging-indent: 16pt)
  }
}
