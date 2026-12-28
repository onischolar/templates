#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let caption = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-serif, size: 10.5pt, weight: "bold", top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 4pt, below: 4pt, {
        set text(font: zh-fangsong, size: 10pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above { p.words; caption; align(center, p.body); note } else { align(center, p.body); caption; note }
    p.footnotes
  })
  let has(v) = v not in (none, "", [], [ ], ())
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let units = authors.map(a => a.affiliation_list).flatten()
  let cn-units = units.map(u => u.name).filter(has).dedup()
  let en-units = units.map(u => u.at("name_en", default: "")).filter(has).dedup()
  let cn-names = authors.map(a => a.name).filter(has).join("　")
  let en-names = authors.map(a => a.at("name_en", default: "")).filter(has).join(", ")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 90pt, right: 90pt, top: 76pt, bottom: 76pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 36%, stroke: .5pt), clearance: 9pt, gap: 4pt, indent: 0pt)
  show footnote.entry: set text(font: zh-fangsong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: true)
  show footnote.entry: it => { show super: sub => sub.body; it }
  let blockrow(c, face: zh-serif, fs: 12pt, pitch: 20pt, where: left, top: 0pt, bottom: 0pt, inside: 0pt, wt: "regular", sticky: false) = if has(c) {
    block(width: 100%, above: top, below: bottom, inset: (x: inside), sticky: sticky, {
      set text(font: face, size: fs, weight: wt, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  let info = ()
  if not meta.is_blind {
    if has(f("funding")) { info.push([#text(font: zh-strong)[〔基金项目〕]#f("funding")]) }
    if has(f("author_bio")) { info.push([#text(font: zh-strong)[〔作者简介〕]#f("author_bio")]) }
    if cn-units.len() > 0 { info.push([#text(font: zh-strong)[〔作者单位〕]#cn-units.join("；")]) }
    let contact = (f("correspondence"), f("contact"), authors.map(a => a.at("email", default: "")).filter(has).dedup().join("；")).filter(has).join("；")
    if has(contact) { info.push([#text(font: zh-strong)[〔联系信息〕]#contact]) }
  }
  let metadata-note = if info.len() > 0 {
    footnote(numbering: _ => [], {
      set text(font: zh-fangsong, size: 10.5pt)
      for n in info { n; parbreak() }
    })
  }
  blockrow([#meta.title#metadata-note], face: zh-sans, fs: 19pt, pitch: 32pt, where: center, top: 21pt, bottom: 18pt, sticky: true)
  if info.len() > 0 { counter(footnote).update(0) }
  blockrow(cn-names, face: zh-fangsong, fs: 12pt, pitch: 20pt, where: center, bottom: 18pt)
  if has(s("abstract")) {
    blockrow([#h(21pt)#text(font: zh-strong)[〔摘要〕]#s("abstract")], face: zh-kai, fs: 10.5pt, pitch: 16pt, inside: 24pt)
  }
  if meta.keywords_list.len() > 0 {
    blockrow([#h(21pt)#text(font: zh-strong)[〔关键词〕]#meta.keywords_list.join("；")], face: zh-sans, fs: 10.5pt, pitch: 16pt, inside: 24pt, top: 4pt)
  }
  if has(f("clc")) or has(f("document_code")) {
    blockrow([#if has(f("clc")) {[#text(font: zh-strong)[〔中图分类号〕]#f("clc")　]}#if has(f("document_code")) {[#text(font: zh-strong)[〔文献标识码〕]#f("document_code")]}], fs: 10.5pt, pitch: 16pt, inside: 24pt)
  }
  // The submission instructions require the English title. English abstract and
  // author translations remain optional and are rendered intact if supplied.
  if has(f("title_en")) {
    blockrow(f("title_en"), face: latin-serif, fs: 14pt, pitch: 20pt, where: center, top: 12pt, bottom: 6pt, wt: "bold", sticky: true)
  }
  if has(en-names) { blockrow(en-names, face: latin-serif, fs: 11pt, pitch: 16pt, where: center) }
  if en-units.len() > 0 { blockrow(en-units.join("; "), face: latin-serif, fs: 10pt, pitch: 16pt, where: center) }
  v(16pt, weak: true)
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1、", n.last()) }
    else if n.len() == 4 { numbering("（1）", n.last()) }
    else { numbering("1)", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: 12pt, weight: "regular", top-edge: 12pt, bottom-edge: 0pt)
  show heading: set par(first-line-indent: 0pt, leading: 8pt, justify: false)
  show heading: set block(sticky: true, above: 8pt, below: 8pt)
  show heading: it => pad(left: 24pt, it)
  show heading.where(level: 1): set text(font: zh-strong, weight: "bold")
  show heading.where(level: 1): set block(above: 23pt, below: 23pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 9pt, below: 9pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align:end)

  if has(s("body")) { s("body") }
  if has(s("appendix")) { {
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
  if not meta.is_blind and has(s("acknowledgements")) {
    blockrow([#text(font: zh-strong)[〔致谢〕]#s("acknowledgements")], top: 8pt)
  }
  let manual = s("bib_manual")
  if has(manual) or has(s("bibliography")) {
    blockrow([〔参考文献〕], face: zh-strong, fs: 11pt, pitch: 16pt, where: center, top: 24pt, bottom: 12pt, wt: "bold", sticky: true)
    set text(font: zh-fangsong, size: 10pt, top-edge: 10pt, bottom-edge: 0pt)
    render-bib(s("bibliography"), size: 10pt, leading: 6pt, hanging-indent: 0pt)
  }
  if has(s("abstract-en")) { blockrow([#strong[Abstract: ]#s("abstract-en")], face: latin-serif, fs: 11pt, pitch: 17pt, top: 15pt) }
  if meta.keywords_en_list.len() > 0 { blockrow([#strong[Key words: ]#meta.keywords_en_list.join("; ")], face: latin-serif, fs: 11pt, pitch: 17pt) }
}
