#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    if p.above {
      p.words
      p.captions
      v(3pt)
      p.body
    } else {
      p.body
      p.captions
    }
    if p.note != none {
      block(above: 0.35em, align(left, text(size: 0.85em, p.note)))
    }
    p.footnotes
  })
  let s(k) = slots.at(k, default: [])
  let v(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(x) = x.at("affiliation_list", default: ()).filter(u => has(u.name))
  let orgs = authors.map(units).flatten().dedup(key: u => u.name)
  let indexes(x) = units(x).map(u => str(orgs.position(t => t.name == u.name) + 1)).join(",")
  let english(x) = x.at("name_en", default: "")
  let en-authors = authors.filter(x => has(english(x)))
  let localnames = authors.map(x => [#x.name#if has(indexes(x)){super(indexes(x))}]).join([　])
  let englishnames = en-authors.map(x => [#english(x)#if has(indexes(x)){super(indexes(x))}]).join(", ")
  let centered(z, content, bold: false, above: 0pt, below: 0pt, face: zh-serif) = block(width: 100%, above: above, below: below, align(center, text(font: face, size: z, weight: if bold {"bold"}else{"regular"}, content)))
  let named-units(size) = {
    if authors.len() > 0 {
      for (i,u) in orgs.enumerate() {
        block(width: 100%, text(size: size, [#super(str(i + 1)) #u.name#if has(u.at("name_en", default: "")) {linebreak();u.name_en}]))
      }
      for x in authors {
        if has(x.at("email", default: "")) {block(width: 100%, text(size: size, [#x.name: #x.email]))}
      }
    }
    if not meta.is_blind {
      if has(v("correspondence")) {block(width: 100%, text(size: size, v("correspondence")))}
      if has(s("contact-details")) {block(width: 100%, text(size: size, s("contact-details")))}
    }
  }
  let dates() = {
    let values = (("Received", v("received")), ("Revised", v("revised")), ("Accepted", v("accepted"))).filter(x => has(x.at(1)))
    if values.len() > 0 {centered(8pt, values.map(x => x.at(0) + ": " + x.at(1)).join("; "), face: latin-serif, above: 4pt, below: 4pt)}
  }
  let para(label, z, content) = {
    if has(content) {block(width: 100%, above: 5pt, below: 5pt, text(size: z, [#strong(label) #content]))}
  }
  let keys(label, z, english-only: false) = {
    let words = if english-only {v("keywords_en")} else {meta.keywords_list.join(", ")}
    if has(words) {para(label, z, words)}
  }
  let section(k, label) = {
    if has(s(k)) {
      heading(level: 1, numbering: none, outlined: false, label)
      s(k)
    }
  }
  let bib-list(label, z) = {
    if has(s("bibliography")) {
      heading(level: 1, numbering: none, outlined: false, label)
      render-bib(s("bibliography"), size: z, leading: 3pt, entry-spacing: 3pt, hanging-indent: 10pt)
    }
  }
  set document(title: meta.title, author: authors.map(x => x.name))
  set page(paper: "jis-b5", margin: (x: 20mm, top: 20mm, bottom: 17mm), columns: 2, numbering: "1", number-align: right)
  set columns(gutter: 6mm)
  set text(font: zh-serif, lang: "ko", size: 8.7pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3.80pt, spacing: 3.80pt, first-line-indent: (amount: 1em, all: true), justify: true)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, weight: "bold", size: 9pt)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  show heading: set block(sticky: true, above: 6.80pt, below: 3.80pt)
  show heading.where(level: 1): set text(size: 10pt)
  show heading.where(level: 1): set block(above: 12.5pt, below: 5.80pt)
  
  set math.equation(numbering: "(1)")
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [그림])
  show figure.where(kind: table): set figure(supplement: [표])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table: set text(size: 8pt)
  set table(inset: (x: 3pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, spacing: 3pt, leading: 3pt)
  show footnote.entry: set text(size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  if has(meta.title) or has(v("title_en")) or authors.len()>0 or has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0 or has(v("keywords_en")){
    set page(columns:1)
    if has(meta.title){centered(15.5pt,meta.title,bold:true,above:12pt,below:4pt)}
    if has(v("title_en")){centered(12.6pt,v("title_en"),face:latin-serif,below:10pt)}
    if authors.len()>0 {centered(9.7pt,localnames,below:8pt)}
    if en-authors.len()>0 {centered(8.3pt,englishnames,face:latin-serif,above:5pt,below:10pt)}
    pad(x:13mm,{
      para([요약], 8.5pt, s("abstract"))
      keys([키워드], 8.5pt)
      {set text(font: latin-serif, lang: "en");para([Abstract:], 8.5pt, s("abstract-en"));keys([Keywords:], 8.5pt, english-only: true)}
    })
    if not meta.is_blind {named-units(7pt)}
    pagebreak(weak:true)
  }
  set page(columns:2)
  s("body")
  if not meta.is_blind {section("acknowledgements", [감사의 글])}
  
  bib-list([References], 8.5pt)
  s("appendix")
  if not meta.is_blind {section("author-biographies", [저자소개])}
}
