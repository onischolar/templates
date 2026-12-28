#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let person(a) = {
    let en = a.at("name_en", default: "")
    [#a.name#if has(en) { [（#en）] }]
  }
  let identity = if named {
    if has(get("author_bio")) { get("author_bio") } else {
      authors.map(a => {
        let u = a.at("affiliation_list", default: ()).filter(x => has(x.name)).map(x => x.name)
        [#a.name#if u.len() > 0 { [，#u.join("、")] }#if has(a.at("email", default: "")) { [，#a.email] }]
      }).join([；])
    }
  } else { [] }
  let fund = if named { get("funding") } else { "" }
  let fc = counter(footnote)
  let star(_) = text("*")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 2pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 6.6pt, spacing: 6.6pt, justify: true)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 25mm, bottom: 20mm, left: 26mm, right: 26mm))
  let lead = 7.5pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-row(body, size: 10.5pt, font: zh-serif, lang: "zh", weight: "regular", gap: 7.5pt) = if has(body) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 18pt - size, spacing: 18pt - size, justify: false)
      align(center, body)
    })
  }
  center-row([#meta.title#if has(fund) { footnote(numbering: star, [基金项目：#fund]) }], size: 14pt, weight: "bold", gap: 22pt)
  if has(fund) { fc.update(0) }
  if authors.len() > 0 { center-row(authors.map(person).join([　]), gap: 22pt) }
  let field(label, body) = if has(body) {
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#h(21pt)#text(font: zh-strong, weight: "bold", label)#body]
    })
  }
  field([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  field([作者简介：], identity)
  v(18pt)
  let hnum(..n) = {
    let ns = n.pos()
    if ns.len() == 1 { numbering("一、", ns.last()) }
    else if ns.len() == 2 { numbering("1.", ns.last()) }
    else if ns.len() == 3 { numbering("（1）", ns.last()) }
    else { numbering("1)", ns.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: it => pad(left: 21pt, it)
  show heading.where(level: 1): set text(font: zh-serif, size: 12pt, weight: "bold")
  show: oni-figures.with(layout: p => {
    let captions = { p.words; p.captions }
    if p.above {
      captions
      if p.kind == table { v(3pt) }
      p.body
    } else {
      p.body
      captions
    }
    if p.note != none {
      block(above: 0.35em, align(left, text(size: 0.85em, p.note)))
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 4pt, below: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(stroke: 0.5pt, align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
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
  if has(slot("appendix")) {render-appendix(slot("appendix"), bare:{heading(numbering: none)[附录]})}
  if named and has(slot("acknowledgements")) { field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 18pt, below: lead, sticky: true, align(center, [参考文献]))
    render-bib(slot("bibliography"), size: 10.5pt, leading: lead, entry-spacing: lead, hanging-indent: 10.5pt)
  }
  if has(meta.at("title_en", default: "")) {
    center-row(meta.at("title_en", default: ""), size: 15pt, font: latin-serif, lang: "en", weight: "bold", gap: 7.5pt)
  }
  if has(slot("abstract-en")) {
    block(width: 100%, {
      set text(font: latin-serif, lang: "en")
      set par(first-line-indent: 0pt)
      [*Abstract:* #slot("abstract-en")]
    })
  }
  if meta.keywords_en_list.len() > 0 {
    block(width: 100%, {
      set text(font: latin-serif, lang: "en")
      set par(first-line-indent: 0pt)
      [*Keywords:* #meta.keywords_en_list.join("; ")]
    })
  }
}
