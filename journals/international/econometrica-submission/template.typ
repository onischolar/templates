#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let emails = authors.filter(a => a.at("email", default: "") != "")
  let roman = latin-serif.slice(3)
  let rule-counter(anchor, x) = place(top + left, dx: x, dy: 114pt, block({
    set text(font: mono-stack, size: 8.4pt, top-edge: 1em, bottom-edge: 0pt)
    grid(columns: 14pt, rows: 18.7pt, align: anchor + top, ..range(1,33).map(str))
  }))
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "us-letter", margin: (x: 1.25in, top: 113pt, bottom: 1.25in), header-ascent: 15pt,
    background: [#rule-counter(right, 66pt)#rule-counter(left, 532pt)],
    header: context {
      let n = counter(page).get().first()
      set text(font: roman, size: 12pt)
      if n == 1 { align(center, text(size: 10pt)[Submitted to #emph[Econometrica]]) }
      else { align(if calc.even(n) { left } else { right }, str(n)) }
    },
  )
  set text(font: roman, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 12pt, all: true), justify: true, leading: 6.7pt, spacing: 6.7pt)
  let sect(..n) = {let v=n.pos().filter(i=>i>0);if v.len()<=3{numbering("1.1.1.",..v)}else{[]}}
  set heading(numbering: sect)
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set block(sticky: true, above: 15pt, below: 9pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): smallcaps
  show heading.where(level: 2): set align(center)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set align(left)
  show heading.where(level: 4): set text(weight: "bold", style: "italic")
  set enum(numbering:(..ns)=>numbering("(i)(a)",..ns))
  set math.equation(numbering: "(1)", number-align: right)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show figure.where(kind: table): set figure(numbering: "I")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption.where(kind: table): c => block(sticky: true, smallcaps(c))
  set table(inset: (x: 2.4pt, y: 2.4pt))
  set footnote.entry(indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt)
  show regex("[!-~]{64,}"): s => s.text.clusters().chunks(13).map(x => x.join("")).join(sym.zws)
  align(center, {
    set par(first-line-indent: 0pt, leading: 6.7pt)
    block(width: 100%, sticky: true, below: 13pt, upper(meta.title))
    for a in authors {
      block(above: 10pt, below: 7pt, {
        block(sticky: true, smallcaps(a.name))
        if (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).len()>0 { text(size: 10pt, style: "italic", (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).join("; ")) }
      })
    }
  })
  if "abstract" in slots {
    pad(x: 36pt, block(above: 12pt, below: 13pt, {
      set text(size: 11pt)
      set par(first-line-indent: (amount: 10pt, all: false), leading: 7.7pt,spacing: 7.7pt)
      slots.abstract
    }))
  }
  if meta.keywords_list.len() > 0 {
    pad(x: 36pt, block(below: 12pt, [#smallcaps[Keywords]: #meta.keywords_list.join(", ").]))
  }
  if named and (emails.len() > 0 or "author-notes" in slots or "funding" in slots or "acknowledgements" in slots) {
    footnote(numbering: _ => [], {
      for a in emails { [#a.name: #link("mailto:" + a.email, a.email)]; linebreak() }
      slots.at("author-notes", default: [])
      if "funding" in slots { parbreak(); slots.funding }
      if "acknowledgements" in slots { parbreak(); slots.acknowledgements }
    })
  }
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: (..n) => {
      let v = n.pos()
      if v.len() == 1 { [Appendix #numbering("A", v.first()):] }
      else { numbering("A.1.", calc.max(1, v.first()), ..v.slice(1)) }
    })
    slots.appendix
  }
  if slots.bibliography not in (none,[],[ ]) {
    heading(numbering: none, outlined: false)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 5pt, entry-spacing: 4pt)
  }
}
