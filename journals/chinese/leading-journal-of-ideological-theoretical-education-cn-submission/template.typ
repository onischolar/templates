#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-strong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above { p.words; caps; align(center, p.body); note }
    else { align(center, p.body); caps; note }
    p.footnotes
  })
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let raw = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let corresponding(a) = a.at("corresponding", default: false)
  let names(en: false) = people.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none))
      .map(u => str(units.position(x => x.name == u.name)+1)).dedup()
    if has(name) {
      [#name#if units.len()>1 and ids.len() > 0 {super(ids.join(","))}]
    }
  }).filter(has).join(if en {[, ]} else {[，]})
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u) != none)
    .map(((i,u)) => [#(i+1). #if en {en-unit(u).name_en} else {u.name}])
    .join(if en {[; ]} else {[；]})
  let hdr = context {
    if counter(page).get().first() == 1 {
      set text(font: zh-kai, size: 8pt)
      set par(first-line-indent: 0pt)
      align(center, [思想理论教育导刊])
      line(length: 100%, stroke: .6pt)
      v(1pt)
      line(length: 100%, stroke: .4pt)
    } else { line(length: 100%, stroke: .5pt) }
  }
  let frame = (paper: "a4", margin: (x: 60pt, y: 66pt), header: hdr, header-ascent: 22pt, numbering: "1", number-align: center)
  set document(title: meta.title, author: people.map(a => a.name))
  set page(..frame, columns: if has(s("body")) {2} else {1})
  set columns(gutter: 21.25pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 4.65pt, spacing: 4.65pt, justify: true)
  let row(c, fs: 10.5pt, font: zh-serif, pitch: 15.15pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(1pt, pitch - fs), spacing: calc.max(1pt, pitch - fs), justify: where == left)
      align(where, c)
    })
  }
  let first(note: none) = {
    row([#meta.title#note], fs: 20pt, font: zh-serif, pitch: 30pt, where: center, above: 12pt, below: 8pt, weight: "bold", sticky: true)
    row(names(), fs: 12pt, font: zh-serif, pitch: 18pt, where: center, below: 8pt, weight:"bold")
    if has(s("abstract")) { row([#h(21pt)#text(font: zh-strong)[［摘　要］]#s("abstract")], font: zh-serif) }
    if meta.keywords_list.len() > 0 { row([#h(21pt)#text(font: zh-strong)[［关键词］]#text(font: zh-kai, meta.keywords_list.join("；"))]) }
    if has(f("clc")) or has(f("document_code")) {
      row([#if has(f("clc")) {[#text(font: zh-strong)[［中图分类号］]#f("clc")　]}#if has(f("document_code")) {[#strong[［文献标识码］]#f("document_code")　]}])
    }
    if not meta.is_blind {
      let identity=()
      if has(f("author_bio")) {identity.push(f("author_bio"))}
      if has(addresses()) {identity.push(addresses())}
      if identity.len()>0 {row([#h(21pt)#strong[［作者简介］]#identity.join([；])],fs:10.5pt,pitch:16pt)}
    }
  }
  let notes = ()
  if not meta.is_blind {
    if has(f("funding")) { notes.push([#strong[［基金项目］]#f("funding")]) }
    let contact = (f("contact"), f("correspondence"), people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup().join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong[通信联系：]#contact]) }
  }
  let first-note = if notes.len() > 0 {
    footnote(numbering: _ => [], {
      set text(font: zh-kai, size: 8pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      for n in notes { n; parbreak() }
    })
  }
  context {
    if not has(s("body")) {
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else if measure(first(), width: 475pt).height > 620pt {
      set page(..frame, columns: 1)
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, first())
      if notes.len() > 0 { first-note; counter(footnote).update(0) }
    }
  }
  set footnote(numbering:"①")
  set footnote.entry(separator: line(length: 32%, stroke: .4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  let hnum(..args) = {
    let n=args.pos()
    if n.len()==1 { numbering("一、",n.last()) }
    else if n.len()==2 { numbering("（一）",n.last()) }
    else if n.len()==3 { numbering("1.",n.last()) }
    else if n.len()==4 { numbering("（1）",n.last()) }
    else { numbering("1.1",..n) }
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,align(if it.level==1 {center}else{left},[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body]))
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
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
  if not meta.is_blind and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")]) }
  if has(s("bibliography")) {
    row([参考文献：],font:zh-strong,weight:"bold",above:6pt,below:4pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }
  if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    let endmatter={
      row(f("title_en"),fs:14pt,font:latin-serif,pitch:20pt,where:center,weight:"bold",above:6pt,sticky:true)
      row(names(en:true),fs:11pt,font:latin-serif,pitch:16pt,where:center,sticky:true)
      if has(addresses(en:true)){row([(#addresses(en:true))],fs:9pt,font:latin-serif,pitch:14pt,where:center,sticky:true)}
      if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],fs:10.5pt,font:latin-serif,pitch:16pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,font:latin-serif,pitch:16pt)}
    }
    if has(s("body")) {set page(..frame,columns:1);endmatter}
    else {endmatter}
  }
}
