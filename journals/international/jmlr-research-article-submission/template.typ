#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let short-title = meta.at("short_title", default: "")
  let short-author = if meta.is_blind { "" } else { meta.at("short_author", default: "") }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 1.25in, top: 1.2in, bottom: 1.3in),
    header: context {
      let p = counter(page).get().first()
      if p > 1 { align(center, smallcaps(text(size: 10pt, if calc.odd(p) { short-title } else { short-author }))) }
    }, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 11pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2.6pt, spacing: 2.6pt, first-line-indent: (amount: 1.5em, all: false), justify: true)
  set heading(numbering: "1.1.")
  show heading: set block(above: 10pt, below: 5pt, sticky: true)
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 13pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  set figure.caption(position: bottom, separator: [: ])
  show figure.where(kind:table): set figure.caption(position:bottom)
  show figure.caption: set par(first-line-indent: 0pt)
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 9.5pt)
  set math.equation(numbering: "(1)")
  show regex("[!-~]{55,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  align(center, block(sticky: true, below: 14pt, text(size: 16pt, weight: "bold", meta.title)))
  for a in authors {
    let email = a.at("email", default: "")
    let unit = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
    let address = a.at("address", default: "")
    block(sticky: true, below: 6pt, {
      set par(first-line-indent: 0pt)
      grid(columns: (1fr, auto), column-gutter: 8pt,
        strong(a.name), if email == "" { [] } else { smallcaps(link("mailto:" + email, text(size: 9pt, email))) })
      if unit not in ("",none) { block(text(size: 10pt, style: "italic", unit)) }
      if address != "" { block(text(size: 10pt, style: "italic", address)) }
    })
  }
  if "abstract" in slots or meta.keywords_list.len() > 0 {
    block(inset: (x: 0.3in), above: 7pt, below: 12pt, {
      set par(first-line-indent: 0pt)
      set text(size: 10pt)
      if "abstract" in slots { align(center, strong[Abstract]); parbreak(); slots.abstract }
      if meta.keywords_list.len() > 0 { parbreak(); [#strong[Keywords:] #meta.keywords_list.join(", ")] }
    })
  }
  slots.body
  if not meta.is_blind {
    for (k, name) in (("acknowledgements", "Acknowledgments"), ("author-contributions", "Author Contributions"), ("funding", "Funding"), ("competing-interests", "Competing Interests")) {
      if k in slots { heading(numbering: none, name); slots.at(k) }
    }
  }
  if "appendix" in slots {
    set heading(numbering: "A.1.")
    heading(numbering:none)[Appendix]
    counter(heading).update(0)
    slots.appendix
  }
  if slots.bibliography not in (none,[],[ ]) {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 11pt, leading: 2.6pt, entry-spacing: 5pt)
  }
}
