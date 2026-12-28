#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let filled(v) = v not in (none, "", [], [ ])
  let people = if meta.is_blind { () } else { meta.authors }
  let affs = people.map(a => a.affiliation_list).flatten()
  let units = affs.map(u => u.name).filter(filled).dedup()
  let author-names(en: false) = people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ns = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup()
    let ids = ns.map(n => str(units.position(x => x == n) + 1))
    let name = if en and filled(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super("**") }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let tr = affs.find(v => v.name == u and filled(v.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and tr != none { tr.name_en } else { u }]
  }).join(if en { "; " } else { "；" })
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm))
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 20.7pt, spacing: 20.7pt, justify: true)
  let front(c, size: 10.5pt, font: zh-serif, bold: false, pitch: 19.3pt, pos: left, above: 0pt, below: 0pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: if bold { "bold" } else { "regular" }, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: calc.max(1pt, pitch - size), spacing: calc.max(1pt, pitch - size), justify: pos == left)
    align(pos, c)
  })
  front(meta.title, size: 22pt, font: zh-strong, bold: true, pitch: 32pt, pos: center, below: 8pt, sticky: true)
  if people.len() > 0 { front(author-names(), size: 12pt, bold: true, pos: center, below: 6pt, sticky: true) }
  if units.len() > 0 { front(addresses(), size: 9pt, pos: center, below: 10pt) }
  let notes = ()
  if not meta.is_blind {
    for (k, label) in (("funding", "*基金项目"), ("author_bio", "作者简介（第一作者）"), ("corresponding_bio", "**通信作者 Corresponding author")) {
      if filled(m(k)) { notes.push([#text(weight: "bold", label)：#m(k)]) }
    }
    let contacts = people.filter(a => a.at("corresponding", default: false) and filled(a.at("email", default: "")))
    if not filled(m("corresponding_bio")) and contacts.len() > 0 { notes.push([*通信作者：*#contacts.map(a => [#a.name，#a.email]).join("；")]) }
  }
  if notes.len() > 0 {
    footnote(numbering: n => [], {
      set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      notes.join(linebreak())
    })
    counter(footnote).update(0)
  }
  if filled(s("abstract")) { front([*摘 要：*#s("abstract")], below: 8pt) }
  if meta.keywords_list.len() > 0 { front([*关键词：*#meta.keywords_list.join("；")], below: 9pt) }
  let codes = ()
  for (k,label) in (("classification", "中图分类号"), ("document_type", "文献标识码"), ("article_id", "文章编号")) {
    if filled(m(k)) { codes.push([*#label：*#m(k)]) }
  }
  if codes.len() > 0 { front(codes.join(h(2em)), below: 10pt) }
  if filled(m("title_en")) or filled(s("abstract-en")) or meta.keywords_en_list.len() > 0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if filled(m("title_en")) { front(m("title_en"), size: 22pt, font: latin-serif, bold: true, pitch: 32pt, pos: center, below: 8pt, sticky: true) }
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { front(author-names(en: true), size: 12pt, font: latin-serif, bold: true, pos: center, below: 6pt, sticky: true) }
    if units.len() > 0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { front(addresses(en: true), size: 9pt, font: latin-serif, pos: center, below: 6pt) }
    if filled(s("abstract-en")) { front([*Abstract:*#linebreak()#s("abstract-en")], font: latin-serif, below: 8pt) }
    if meta.keywords_en_list.len() > 0 { front([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif, below: 12pt) }
  }
  let body = s("body")
  let first = if body == none { none } else { body.at("children", default: (body,)).find(v => v.func() == heading and v.depth == 1) }
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro and n.len() == 1 and n.first() == 1 { [] }
    else { numbering("1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n })) }
  }, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 3): set text(weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 12pt, sticky: true)
  show heading.where(level: 1): it => if intro and it.body == first.body { [] } else { it }
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 8pt, below: 8pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if filled(s("appendix")) { {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    } }
  if not meta.is_blind and filled(s("acknowledgements")) { front([致谢：#s("acknowledgements")]) }
  if filled(s("bibliography")) {
    front([[参考文献]], size: 14pt, bold: true, font: zh-strong, pos: center, above: 12pt, below: 9pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 6.6pt, entry-spacing: 6.6pt)
  }
}
