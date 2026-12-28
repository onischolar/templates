#import "/__oni__/prelude.typ": latin-serif, latin-sans, oni-academic-defaults
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode = meta.at("mode", default: "preprint")
  let review = meta.at("is_blind", default: false)
  let title = meta.at("title", default: "")
  let abstract = slots.at("abstract", default: meta.at("abstract", default: ""))
  let authors = if review { () } else { meta.at("authors", default: ()) }
  set document(title: title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 1.5in, y: 1in), numbering: "1",
    footer: context align(center, if mode == "preprint" { [Preprint · #counter(page).display()] } else { counter(page).display() }),
  )
  set text(font: latin-serif, size: 10pt, lang: meta.at("lang_code", default: "en"))
  set par(justify: true, leading: 0.55em)
  set heading(numbering: "1.1")
  show heading: set text(font: latin-sans)
  set math.equation(numbering: "(1)")

  if title != "" {
    line(length: 100%, stroke: 3pt)
    align(center, text(size: 17pt, weight: "bold", title))
    line(length: 100%, stroke: 0.75pt)
  }
  if review { align(center, [Anonymous Authors]) } else if authors.len() > 0 {
    align(center, grid(
      columns: calc.min(3, authors.len()), column-gutter: 2em, row-gutter: 0.9em, align: center + top,
      ..authors.map(a => [
        #strong(a.name)
        #if (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).len()>0 {
           linebreak();
           (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).join("; ") }
      ]),
    ))
  }
  set par.line(numbering: "1") if review
  if abstract != "" {
    align(center, strong[Abstract])
    block(inset: (x: 2em), abstract)
  }
  if meta.at("keywords", default: "") != "" { block(inset: (x: 2em))[*Keywords:* #meta.keywords] }
  slots.at("body", default: [])
  if "acknowledgements" in slots and not review {
    heading(numbering: none, [Acknowledgements])
    slots.acknowledgements
  }
  if slots.at("bibliography", default: none) != none {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 9pt)
  }
  if "appendix" in slots { pagebreak(weak: true); counter(heading).update(0); set heading(numbering:"A.1",supplement:[Appendix]); slots.appendix }
}
