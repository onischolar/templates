#import "/__oni__/prelude.typ": latin-serif, oni-academic-defaults
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let title = meta.at("title", default: "")
  let abstract = slots.at("abstract", default: meta.at("abstract", default: ""))
  set document(title: title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 0.7in, top: 0.8in, bottom: 0.85in), columns: 2, numbering: "1")
  set columns(gutter: 0.22in)
  set text(font: latin-serif, size: 10pt, lang: meta.at("lang_code", default: "en"))
  set par(justify: true, leading: 0.45em, first-line-indent: 1em)
  set heading(numbering: "I.A.1")
  show heading.where(level: 1): set align(center)
  show heading: set text(size: 10pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8pt)
  set math.equation(numbering: "(1)")

  if title != "" or authors.len() > 0 {
    place(top + center, scope: "parent", float: true, clearance: 1.3em, block(width: 100%)[
      #set align(center)
      #set par(first-line-indent: 0pt, justify: false)
      #if title != "" { text(size: 22pt, title); v(0.7em) }
      #if blind { [Anonymous Authors] } else if authors.len() > 0 {
        grid(
          columns: calc.min(3, authors.len()), column-gutter: 2em, row-gutter: 0.9em, align: center + top,
          ..authors.map(a => [
            #text(size: 12pt)[#a.name]
            #for u in a.affiliation_list{linebreak(); emph(if u.at("name_en",default:"")!=""{u.name_en}else{u.name})}
          ]),
        )
      }
    ])
  }
  if abstract != "" { par[*Abstract*—#abstract] }
  if meta.at("keywords", default: "") != "" { par[*Index Terms*—#meta.keywords] }
  slots.at("body", default: [])
  if "appendix" in slots { slots.appendix }
  if "acknowledgements" in slots and not blind {
    heading(numbering: none, [Acknowledgements])
    slots.acknowledgements
  }
  if slots.at("bibliography", default: none) != none {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 8pt)
  }
  if "biography" in slots and not blind {
    heading(numbering: none, [Biography])
    slots.biography
  }
}
