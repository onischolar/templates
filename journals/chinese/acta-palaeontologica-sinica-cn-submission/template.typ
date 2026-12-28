#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(v) = v not in (none, "", [], [ ])
  let param(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let revised = param("stage") == "revision"
  let body-pitch = if revised { 28.9pt } else { 22.9pt }
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let unit-keys = units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // The Word sample uses a 210 × 280 mm sheet. Publication headers and
  // issue/volume numbers are intentionally absent from a submission.
  set page(width: 210mm, height: 280mm, margin: (top: 32mm, bottom: 18mm, x: 20mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: body-pitch - 10.5pt, spacing: body-pitch - 10.5pt, justify: true)
  set par.line(numbering: if revised { n => text(font: latin-serif, size: 8pt, str(n)) } else { none }, number-margin: left, number-align: right, number-clearance: 10pt, numbering-scope: "document")
  let panel(content, font: zh-serif, size: 10.5pt, weight: "regular", where: left, pitch: 18pt, after: 6pt, indent: 0pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(leading: pitch - size, spacing: pitch - size, first-line-indent: (amount: indent, all: true), justify: where == left)
    align(where, content)
  })
  let author(a, en: false) = {
    let translated = a.at("name_en", default: "")
    let nm = if en and present(translated) { translated } else { a.name }
    let local-units = a.at("affiliation_list", default: ()).map(u => u.name).filter(k => k in unit-keys).dedup()
    let numbers = local-units.map(k => str(unit-keys.position(x => x == k) + 1))
    nm
    if numbers.len() > 0 { super(numbers.join(",")) }
    if not en and a.at("corresponding", default: false) { super("**") }
  }
  let institution-lines(en: false) = {
    for (i, key) in unit-keys.enumerate() {
      let translated = units.find(u => u.name == key and present(u.at("name_en", default: "")))
      let label = if en { if translated != none { translated.name_en } else { none } } else { key }
      if present(label) { panel([#(i + 1) #label], font: if en { latin-serif } else { zh-serif }, size: 8pt, where: center, pitch: 13pt, after: 3pt) }
    }
  }
  let notes = ()
  if not meta.is_blind {
    if present(param("funding")) { notes.push([#text("*") #param("funding")]) }
    if present(param("funding_en")) { notes.push([#param("funding_en")]) }
    if present(param("corresponding_info")) { notes.push([#text("**") 通讯作者：#param("corresponding_info")]) }
    if present(param("contact_address")) { notes.push([通信地址：#param("contact_address")]) }
    if present(param("author_bio")) { notes.push([作者简介：#param("author_bio")]) }
  }
  let has-note = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 9pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show footnote.entry: set par.line(numbering: none)
  panel([#meta.title#if not meta.is_blind and present(param("funding")) { super("*") }], font: zh-strong, size: 19.5pt, where: center, pitch: 42.6pt, after: 12pt, sticky: true)
  if has-note { footnote(numbering: _ => [], notes.join(linebreak())) }
  if authors.len() > 0 {
    panel(authors.map(a => author(a)).join(h(.8em)), font: zh-fangsong, size: 14pt, where: center, pitch: 24pt, after: 6pt)
    institution-lines()
  }
  if present(part("abstract")) { panel([#text(font: zh-strong)[提要]　#part("abstract")], size: 9pt, pitch: 17pt, after: 9pt, indent: 18pt) }
  if meta.keywords_list.len() > 0 { panel([#text(font: zh-strong)[关键词]　#meta.keywords_list.join("　")], size: 9pt, pitch: 17pt, after: 15pt, indent: 18pt) }
  if present(param("title_en")) {
    panel(param("title_en"), font: latin-serif, size: 13.5pt, weight: "bold", where: center, pitch: 24pt, after: 13pt, sticky: true)
    if authors.len() > 0 {
      panel(authors.map(a => author(a, en: true)).join(", "), font: latin-serif, size: 10.5pt, where: center, pitch: 18pt, after: 5pt)
      institution-lines(en: true)
    }
  }
  if present(part("abstract-en")) { panel([#strong[Abstract]　#part("abstract-en")], font: latin-serif, size: 9pt, pitch: 17pt, after: 6pt, indent: 18pt) }
  if meta.keywords_en_list.len() > 0 { panel([#strong[Key words]　#meta.keywords_en_list.join(", ")], font: latin-serif, size: 9pt, pitch: 17pt, after: 12pt, indent: 18pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 13.5pt)
  show heading: set par(first-line-indent: 0pt, leading: body-pitch - 10.5pt, spacing: body-pitch - 10.5pt, justify: false)
  show heading.where(level: 1): set par(leading: body-pitch - 13.5pt)
  show heading: set block(above: 12pt, below: 12pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 10pt, below: 10pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 7.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption: set par.line(numbering: none)
    show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show table.cell: set par.line(numbering: none)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    set block(spacing: 5pt)
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, above: 0pt, below: 5pt, {
        show figure.caption: set text(size: 9pt)
        align(center, p.captions)
      })
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none {
      block(width: 100%, above: 4pt, {
        set text(font: zh-serif, size: 7.5pt)
        set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
        align(left, p.note)
      })
    }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  part("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if present(part("appendix")) {render-appendix(part("appendix"), bare:{heading(numbering: none)[附录]})}
  if not meta.is_blind and present(part("acknowledgements")) {
    block(above: 10pt)[#text(font: zh-strong)[致谢]　#part("acknowledgements")]
  }
  let manual = part("bib_manual")
  let entries = part("bib_entries")
  if present(manual) or (entries != none and entries.len() > 0) {
    heading(numbering: none)[参考文献 (References)]
    set par(justify: false)
    if present(manual) { render-bib(manual, size: 8pt, leading: 3pt, entry-spacing: 3pt) }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode: "hanging",entries:slots.bib_entries), size: 8pt, leading: 3pt, entry-spacing: 3pt)
    }else{
      if entries != none and entries.len() > 0 {
        // Preserve the engine's complete bilingual items; use its native language
        // and collation fields, with Chinese originals first as prescribed.
        let ordered = entries.sorted(key: e => (if e.at("lang", default: "en") == "zh" { 0 } else { 1 }, e.at("order", default: e.index)))
        render-bib(oni-bib-default(mode: "hanging", entries: ordered), size: 8pt, leading: 3pt, entry-spacing: 3pt)
      }
    }
  }
}
