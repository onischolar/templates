#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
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
  set page(paper: "a4", margin: (x: 16.6mm, top: 36mm, bottom: 24mm), columns: 2, numbering: "1", number-align: right)
  set columns(gutter: 7mm)
  set text(font: zh-serif, lang: "ja", size: 9.2pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 5.70pt, spacing: 5.70pt, first-line-indent: (amount: 1em, all: true), justify: true)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, weight: "bold", size: 9.6pt)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  show heading: set block(sticky: true, above: 8.70pt, below: 5.70pt)
  show heading.where(level: 1): set text(size: 11.8pt)
  show heading.where(level: 1): set block(above: 14.9pt, below: 7.70pt)
  
  set math.equation(numbering: "(1)")
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [図])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8.5pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table: set text(size: 8.5pt)
  set table(inset: (x: 3pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, spacing: 3pt, leading: 3pt)
  show footnote.entry: set text(size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  set page(header: align(left,text(size:8.5pt,[情報処理学会論文誌])))
  if has(meta.title) or has(v("title_en")) or authors.len() > 0 or has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0 or has(v("keywords_en")) or has(v("correspondence")) or has(s("contact-details")) {
    place(top, scope: "parent", float: true, {
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      if has(meta.title){centered(18.4pt,meta.title,bold:true,above:2pt,below:18pt)}
      if authors.len()>0 {centered(11.3pt,localnames,below:10pt)}
      dates()
      pad(x:18mm,{
        para([概要：],8.5pt,s("abstract"))
        keys([キーワード：],8.5pt)
      })
      if has(v("title_en")){centered(14.2pt,v("title_en"),bold:true,face:latin-serif,above:22pt,below:12pt)}
      if en-authors.len()>0 {centered(10.3pt,englishnames,face:latin-serif,above:8pt,below:9pt)}
      if has(v("title_en")) or en-authors.len()>0 or has(s("abstract-en")) or has(v("keywords_en")) {dates()}
      pad(x:18mm,{
        {set text(font:latin-serif,lang:"en");para([Abstract:],8.5pt,s("abstract-en"))}
        if has(v("keywords_en")){para([Keywords:],8.5pt,v("keywords_en"))}
      })
    })
  }
  if not meta.is_blind and (orgs.len()>0 or has(v("correspondence")) or has(s("contact-details")) or authors.any(x => has(x.at("email",default:"")))){
    place(bottom, scope: "parent", float: true, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      block(width: 100%, stroke: (top: .4pt), inset: (top: 3pt), named-units(7.5pt))
    })
  }
  s("body")
  if not meta.is_blind {section("acknowledgements", [謝辞])}
  
  bib-list([参考文献], 8.5pt)
  s("appendix")
  if not meta.is_blind {section("author-biographies", [著者紹介])}
}
