#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.join(", ")
  let degree = meta.at("degree", default: "")
  let department = if named { meta.at("department", default: "") } else { "" }
  let year = meta.at("convocation_year", default: "")
  let institution = "University of Toronto"
  let sans = latin-sans.slice(0, 3) + zh-serif
  let front(h, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed)[#h]
    body
  }
  let folio(style) = context align(center, move(dx: -18pt, text(size: 10pt, numbering(style, counter(page).get().first()))))
  let index(title, target) = context {
    if query(target).any(f => f.outlined) {
      pagebreak(weak: true)
      outline(title: [#title], target: target)
    }
  }
  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: (left: 1.25in, right: .75in, top: 1in, bottom: 61.5pt),
    numbering: none, footer-descent: 15pt)
  set text(font: latin-serif + zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8.7pt, spacing: 20.7pt, first-line-indent: 0pt)
  show quote.where(block: true): set par(leading: 0pt)
  show footnote.entry: set par(leading: 0pt)
  show footnote.entry: set text(size: 10pt)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 2pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show heading: set text(font: sans)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(size: 16pt, weight: "regular")
  show heading.where(level: 2): set text(size: 18pt, weight: "bold")
  show heading.where(level: 3): set text(size: 16pt, weight: "regular")
  show heading.where(level: 4): set text(size: 14pt, weight: "regular")
  align(center, {
    set text(font: sans)
    v(1fr)
    block(text(size: 18pt, meta.title))
    if names.len() > 0 {
      v(1.4fr)
      block[by]
      v(1.4fr)
      block(text(size: if names.len() > 8 { 11pt } else { 12pt }, author))
    }
    v(1.8fr)
    block({
      [A thesis submitted in conformity with the requirements]
      if degree != "" [\ for the degree of #degree]
      if department != "" [\ #department]
      [\ #institution]
    })
    if names.len() > 0 {
      v(1.5fr)
      let notice = [© Copyright by #author#if year != "" [ #year]]
      let normal = context {
        let width = measure(text(size: 12pt, notice)).width
        if width <= 6.5in { box(text(size: 12pt, notice)) }
        else {
          // A registered long single name remains one line; multiple contributors are shown above.
          let label = if names.len() == 1 { notice } else { [© Copyright#if year != "" [ #year]] }
          let extent = measure(text(size: 12pt, label)).width
          box(text(size: 12pt * calc.min(1, 6.5in / extent), label))
        }
      }
      normal
    }
    v(.6fr)
  })
  pagebreak(weak: true)
  set page(numbering: "i", footer: folio("i"))
  counter(page).update(2)
  {
    align(center, {
      set par(leading: 0pt, spacing: 10pt)
      block(below: 14pt, text(font: sans, size: 16pt, meta.title))
      if names.len() > 0 { block(text(size: if names.len() > 8 { 11pt } else { 12pt }, author)) }
      if degree != "" { block[#degree] }
      if department != "" { block[#department] }
      block[#institution]
      if year != "" { block[#year] }
    })
    block(above: 14pt, below: 14pt, text(font: sans, size: 16pt, [Abstract]))
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
    show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
    show figure.where(kind: image): _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.]); show figure.where(kind: table): _ => block(width:100%, above:4pt, below:4pt, [Table omitted from the abstract in this format. Move it to the main text.])
    show image: _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.])
    let omitted-raw-table=label("oni-abstract-raw-table-0")
    show table: _ => [#metadata(none)#omitted-raw-table]
    show emph: x => x.body
    set par(leading: 15.6pt, spacing: 27.6pt)
    slots.at("abstract", default: [])
    context if query(omitted-raw-table).len()>0 {
      block(width:100%, above:4pt, below:4pt, [Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
  }
  if named and "acknowledgements" in slots { front("Acknowledgments", slots.acknowledgements) }
  context if query(heading.where(outlined:true)).len()>0 {pagebreak(weak:true);outline(title:[Table of Contents])}
  index("List of Tables", figure.where(kind: table))
  index("List of Plates", figure.where(kind: "plate"))
  index("List of Figures", figure.where(kind: image))
  index("List of Appendices", heading.where(supplement: [Appendix]))
  pagebreak(weak: true)
  set page(numbering: "1", footer: folio("1"))
  counter(page).update(1)
  {
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [Chapter #ns.pos().first()] } else { numbering("1.1", ..ns) })
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      context block(sticky: true, below: 12pt, align(center, {
        set text(font: sans, size: 16pt)
        set par(leading: 3pt)
        [Chapter #counter(heading).at(h.location()).first() \ #h.body]
      }))
    }
    slots.body
  }
  if slots.bibliography not in (none,[],[ ]) { front("References", render-bib(slots.bibliography, leading: 6pt, entry-spacing: 6pt)) }
  if "appendix" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[Appendices]
    counter(heading).update(0)
    {
      set heading(supplement: [Appendix], numbering: (..ns) => numbering("A.1", ..ns.pos().filter(v => v > 0)))
      slots.appendix
    }
  }
  if named and "copyright-acknowledgements" in slots { front("Copyright Acknowledgements", slots.at("copyright-acknowledgements")) }
}
