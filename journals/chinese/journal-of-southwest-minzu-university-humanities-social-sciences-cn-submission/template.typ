#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let byline(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => str(names.position(v => v == u.name) + 1)).dedup()
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x:25mm,y:25mm), numbering: "1", number-align: center + bottom)
  let lead = 8pt
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  line-row(meta.title, fs: 18pt, font: zh-strong, weight: "bold", edge: center, gap: 8pt)
  line-row(byline(), font: zh-serif, edge: center)
  let english-byline = {
    line-row(g("title_en"), fs: 14pt, font: latin-serif, en: true, weight: "bold", edge: center, gap: 7pt)
    line-row(byline(en: true), font: latin-serif, en: true, edge: center)
    if has(addresses(en: true)) { line-row([(#addresses(en: true))], font: latin-serif, en: true, edge: center) }
  }
  let chinese-abstract = {
    field([摘要：], s("abstract"))
    if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  }
  let english-abstract = {
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  chinese-abstract
  field([中图分类号：], g("classification"))
  field([文献标识号：], g("document_code"))
  field([文章编号：], g("article_number"))
  if named {
    field([基金项目：], g("funding"))
    if has(g("author_bio")) { field([作者简介：], g("author_bio")) }
    if has(addresses()) { field([作者单位：], addresses()) }
    if has(g("correspondence")) { field([通信作者：], g("correspondence")) }
    else if has(g("corresponding_name")) or has(g("correspondence_en")) { field([通信作者：], [#g("corresponding_name") #g("correspondence_en")]) }
    field([通信地址：], g("contact_address"))
    field([联系电话：], g("telephone"))
  }
  let body = slots.body
  let section-number(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("1.", n.last()) }
    else if n.len() == 3 { [(#n.last())] }
    else { numbering("1.1.1.1", ..n) }
  }
  set heading(numbering: section-number, supplement: [节])
  show heading: h => context {
    {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      block(sticky: true, above: lead, below: lead, {
        set text(font: zh-strong, size: if h.depth == 1 { 12pt } else { 10.5pt })
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        if n != [] { [#n　] }
        h.body
      })
    }
  }
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 4pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  let note-count=counter("swmu-journal-endnote")
  let note-label(n)=label("swmu-journal-endnote-"+str(n))
  let marker(n)=numbering("①",n)
  let note-render(f)={
    note-count.step()
    context{
      let n=note-count.get().first()
      super(link(note-label(n),marker(n)))
      [#metadata((number:n,body:f.body)) <swmu-journal-endnote-data>]
    }
  }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.has("children"){c.children.any(has-note)}
    else if c.has("body"){has-note(c.body)}
    else{false}
  }
  let endnoted(c)={
    if c.func()==footnote{note-render(c)}
    else if c.func()==[].func(){c.children.map(endnoted).join()}
    else if not has-note(c){c}
    else if c.func()==par{par(endnoted(c.body))}
    else if c.func()==strong{strong(endnoted(c.body))}
    else if c.func()==emph{emph(endnoted(c.body))}
    else if c.func()==link{link(c.dest,endnoted(c.body))}
    else if c.func()==quote{quote(block:c.block,endnoted(c.body))}
    else if c.func()==list{list(..c.children.map(endnoted),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(endnoted),tight:c.tight)}
    else if c.func()==list.item{list.item(endnoted(c.body))}
    else if c.func()==enum.item{
      if c.at("number",default:none)==none{enum.item(endnoted(c.body))}
      else{enum.item(c.number,endnoted(c.body))}
    }else{c}
  }
  {
    show footnote:note-render
    show table.cell:c=>if has-note(c.body){endnoted(c.body)}else{c}
    if has(s("body")){endnoted(s("body"))}
    if has(s("appendix")){render-appendix(endnoted(s("appendix")))}
    if not meta.is_blind and has(s("acknowledgements")){field([致谢：],endnoted(s("acknowledgements")))}
  }
  if named { field([利益冲突：], g("conflict")); field([作者贡献：], g("contributions")) }
  context {
    let notes=query(<swmu-journal-endnote-data>)
    if notes.len()>0{
      block(sticky: true, above: 6pt, below: 6pt, text(font: zh-strong, weight: "bold")[注释：])
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5.25pt,spacing:5.25pt)
      for note in notes{
        let n=note.value.number
        [#metadata(none)#note-label(n)#link(note.location(),marker(n)) #note.value.body]
        parbreak()
      }
    }
  }

  let bib = s("bibliography")
  let manual = s("bib_manual")
  if has(bib) or has(manual) {
    block(sticky: true, above: lead, below: lead, text(font: zh-strong, size: 12pt, weight: "bold")[参考文献])
    render-bib(bib, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if named {
    field([收稿日期：], g("received"))
    field([责任编辑：], g("editor"))
  }
  english-byline
  english-abstract
}
