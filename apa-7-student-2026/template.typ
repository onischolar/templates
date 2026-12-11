#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let author = meta.at("author", default: "")
  let affiliation = meta.at("affiliation", default: "")
  let course = meta.at("course", default: "")
  let instructor = meta.at("instructor", default: "")
  let date = meta.at("date", default: "")
  let abstract = slots.at("abstract", default: meta.at("abstract", default: ""))
  let keywords = meta.at("keywords", default: "")

  set document(title: title, author: if author == "" { () } else { (author,) })
  set page(
    paper: "us-letter",
    margin: 1in,
    header-ascent: 0.5in,
    header: context { align(right, counter(page).display()) }
  )
  set text(font: latin-serif, size: 12pt, lang: "en")
  set par(justify: false, leading: 12pt, spacing: 12pt, first-line-indent: 0.5in)
  set heading(numbering: none)
  set math.equation(numbering: "(1)")
  show ref: it => {
    if it.element != none and it.element.func() == heading and it.element.numbering == none {
      link(it.target, it.element.body)
    } else { it }
  }

  show heading.where(level: 1): it => block(above: 12pt, below: 12pt, align(center, strong(it.body)))
  show heading.where(level: 2): it => block(above: 12pt, below: 12pt, strong(it.body))
  show heading.where(level: 3): it => block(above: 12pt, below: 12pt, emph(strong(it.body)))

  v(2in)
  align(center)[
    #text(weight: "bold")[#title]
    #v(12pt)
    #for line in (author, affiliation, course, instructor, date).filter(it => it != "") [
      #line#parbreak()
    ]
  ]
  pagebreak()

  if abstract != "" {
    align(center, text(weight: "bold")[Abstract])
    abstract
    if keywords != "" [#parbreak()#emph[Keywords:] #keywords]
    pagebreak()
  }
  if title != "" { align(center, text(weight: "bold")[#title]) }
  slots.at("body", default: [])
  if slots.at("bibliography", default: none) != none {
    pagebreak()
    heading(numbering: none, [References])
    render-bib(slots.bibliography, leading: 12pt, entry-spacing: 12pt, hanging-indent: 0.5in)
  }
}
