#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let author-units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all = authors.map(author-units).flatten()
  let units = all.map(u => u.name).dedup()
  let people = authors.map(a => {
    let ids = author-units(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
    [#a.name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join([　])
  let addresses = units.enumerate().map(((i,n)) => {
    [#if units.len() > 1 { [#(i+1). ] }#n]
  }).join([；])
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(c, size: 12pt, en: false, weight: "regular") = if has(c) {
    block(width: 100%, below: lead, sticky: true, {
      set text(font: if en { latin-serif } else { zh-serif }, size: size, weight: weight, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(label, x, en: false) = if has(x) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#x]
    })
  }
  centered(meta.title, size: 14pt, weight: "bold")
  centered(people)
  if has(addresses) { centered([（#addresses）]) }
  field([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  centered(get("title_en"), size: 14pt, en: true, weight: "bold")
  field([Abstract: ], slot("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 3): it => strong[#counter(heading).display(hnum) #it.body　]
  show heading.where(level: 4): it => strong[#counter(heading).display(hnum)#it.body　]
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (3, 4)) }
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
  if has(slot("appendix")) {render-appendix(slot("appendix"), bare:{heading(numbering: none)[附录]}, transform:x=>oni-run-in-headings(x, levels: (3, 4)))}
  if named {
    field([基金项目：], get("funding"))
    field([致谢：], slot("acknowledgements"))
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, weight: "bold")[注释及参考文献：])
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 21pt)
  }
  if named {
    field([作者简介：], get("author_bio"))
    let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
    field([联系方式：], if has(get("contact")) { get("contact") } else { emails })
  }
}
