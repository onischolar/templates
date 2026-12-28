#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let writers = if meta.is_blind { () } else { meta.authors }
  let all-units = writers.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = all-units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: writers.map(a => a.name))
  set page(paper: "a4", margin: (left: 31.75mm, right: 24mm, top: 25.4mm, bottom: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: .85em, bottom-edge: .15em)
  set par(first-line-indent: (amount: 2em, all: true), leading: 2pt, spacing: 2pt, justify: true)
  let display-name(a, english: false) = {
    let eng = a.at("name_en", default: "")
    if english and present(eng) { eng } else { a.name }
    let own-units = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in units).dedup()
    if own-units.len() > 0 and units.len() > 1 {
      super(own-units.map(n => str(units.position(x => x == n) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super([\*]) }
  }
  let display-units(english: false) = {
    let output = ()
    for (i, name) in units.enumerate() {
      let unit = all-units.find(x => x.name == name and present(x.at("name_en", default: "")))
      let content = if english { if unit != none { unit.name_en } } else { name }
      if present(content) {
        output.push(if units.len() > 1 { [#(i + 1). #content] } else { content })
      }
    }
    output.join(if english { "; " } else { "；" })
  }
  let centered(content, font: zh-serif, size: 10.5pt, weight: "regular", italicize: false, after: 6pt, keep: true) = block(width: 100%, sticky: keep, above: 0pt, below: after, {
    set text(font: font, size: size, weight: weight, style: if italicize { "italic" } else { "normal" })
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
    align(center, content)
  })
  let abstract-line(label, content, english: false) = block(width: 100%, above: 0pt, below: 5pt, {
    set text(font: if english { latin-serif } else { zh-serif }, size: 9pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 3pt, spacing: 3pt, justify: true)
    text(font: if english { latin-serif } else { zh-strong }, weight: "bold", label)
    content
  })
  let title-notes = ()
  if not meta.is_blind {
    for (key,label) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("equal_contribution","共同第一作者："),("contact_address","通讯地址：")) {
      if present(field(key)) { title-notes.push([#label#field(key)]) }
    }
  }
  set footnote(numbering: n => str(calc.max(1,n - if title-notes.len() > 0 { 1 } else { 0 })))
  set footnote.entry(separator: line(length: 35%, stroke: .5pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  centered(meta.title, font: zh-strong, size: 18pt, weight: "bold", after: 8pt)
  if title-notes.len() > 0 { footnote(numbering: _ => [], title-notes.join(linebreak())) }
  if writers.len() > 0 {
    centered(writers.map(a => display-name(a)).join(h(1em)), font: zh-kai, size: 14pt)
    if units.len() > 0 { centered([( #display-units() )], size: 9pt, keep: false) }
  }
  if present(section("abstract")) { abstract-line("摘　要：", section("abstract")) }
  if meta.keywords_list.len() > 0 { abstract-line("关键词：", meta.keywords_list.join("；")) }
  if present(field("title_en")) {
    centered(field("title_en"), font: latin-serif, size: 18pt, weight: "bold")
    if writers.len() > 0 {
      centered(writers.map(a => display-name(a, english: true)).join(h(1em)), font: latin-serif, size: 12pt)
      let english-units = display-units(english: true)
      if present(english-units) {
        centered([( #english-units )], font: latin-serif, size: 9pt, italicize: true, keep: false)
      }
    }
  }
  if present(section("abstract-en")) { abstract-line("Abstract: ", section("abstract-en"), english: true) }
  if meta.keywords_en_list.len() > 0 { abstract-line("Key words: ", meta.keywords_en_list.join("; "), english: true) }
  let body = section("body")
  let first = if present(body) { body.at("children", default: (body,)).find(x => x.func() == heading and x.at("depth", default: 1) == 1) } else { none }
  let from-zero = first != none and first.body in ([引言],[前言],[绪论])
  set heading(numbering: (..n) => {
    let seq = n.pos()
    if seq.len() > 0 { (seq.first() - if from-zero {1} else {0}, ..seq.slice(1)).map(str).join(".") }
  })
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show heading.where(level: 1): set block(above: 5pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set block(above: 5pt, below: 3pt, sticky: true)
  let run-in(it) = context {
    let n = if it.numbering != none { numbering(it.numbering, ..counter(heading).at(it.location())) } else { [] }
    [#h(-21pt)#text(font: zh-serif, size: 10.5pt, weight: "regular")[#n#h(.5em)#it.body#h(.5em)]]
  }
  show heading.where(level: 3): run-in
  show heading.where(level: 4): run-in
  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 4pt, align(center, p.captions))
      align(center, p.body)
      if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 7.5pt, p.note))) }
    } else {
      align(center, p.body)
      if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 7.5pt, p.note))) }
      block(width: 100%, above: 4pt, align(center, p.captions))
    }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  if present(body) { oni-run-in-headings(body, levels: (3,4)) }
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
  if present(section("appendix")) {render-appendix(section("appendix"), bare:{heading(numbering: none)[附录]}, transform:x=>oni-run-in-headings(x, levels: (3,4)))}
  if not meta.is_blind and present(section("acknowledgements")) { heading(numbering: none)[致谢]; section("acknowledgements") }
  if present(section("bibliography")) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(section("bibliography"), size: 7.5pt, leading: 3pt, entry-spacing: 3pt)
  }
}
