#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let author = meta.at("author", default: "")
  let surname = meta.at("last_name", default: "")
  let instructor = meta.at("instructor", default: "")
  let course = meta.at("course", default: "")
  let date = meta.at("date", default: "")

  set document(title: title, author: if author == "" { () } else { (author,) })
  set page(
    paper: "us-letter",
    margin: 1in,
    header-ascent: 0.5in,
    header: context {
      align(right)[
        #if surname != "" { surname + " " }
        #counter(page).display()
      ]
    }
  )
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0.5in)
  set heading(numbering: none)
  set math.equation(numbering: "(1)")
  show ref: it => {
    if it.element != none and it.element.func() == heading and it.element.numbering == none {
      link(it.target, it.element.body)
    } else { it }
  }
  show heading: it => block(above: 15.6pt, below: 15.6pt)[
    #set align(center)
    #it.body
  ]

  set par(first-line-indent: 0pt)
  for line in (author, instructor, course, date).filter(it => it != "") [
    #line#parbreak()
  ]
  if title != "" { align(center)[#title] }
  set par(first-line-indent: 0.5in)
  slots.at("body", default: [])
  if slots.at("bibliography", default: none) != none {
    pagebreak()
    heading(numbering: none, [Works Cited])
    render-bib(slots.bibliography, leading: 15.6pt, entry-spacing: 15.6pt, hanging-indent: 0.5in)
  }
}
