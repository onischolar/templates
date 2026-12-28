#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let english=meta.lang_code=="en"
  show: oni-figures.with(layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: if english {latin-serif}else{zh-serif}, size: 9pt, weight: "regular", top-edge: 9pt, bottom-edge: 0pt)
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
      [#name#if ids.len() > 0 or corresponding(a) {super(ids.join(",") + if corresponding(a) {"*"} else {""})}]
    }
  }).filter(has).join(if en {[, ]} else {[，]})
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u) != none)
    .map(((i,u)) => [#(i+1). #if en {en-unit(u).name_en} else {u.name}])
    .join(if en {[; ]} else {[；]})
  let frame = (paper: "a4", margin: (x: 56.7pt, y: 56.7pt), numbering: "1", number-align: center)
  set document(title: meta.title, author: people.map(a => a.name))
  set page(..frame, columns: if has(s("body")) {2} else {1})
  set columns(gutter: 21.25pt)
  set text(font: if english{latin-serif}else{zh-serif}, size: 12pt, lang: meta.lang_code, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let row(c, fs: 10.5pt, font: zh-serif, pitch: 15.15pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(1pt, pitch - fs), spacing: calc.max(1pt, pitch - fs), justify: where == left)
      align(where, c)
    })
  }
  let first(note:none) = {
    if not english {
      row([#meta.title#note],fs:22pt,font:zh-sans,pitch:28pt,where:center,above:7.8pt,below:7.8pt,sticky:true)
      row(names(),fs:12pt,font:zh-fangsong,pitch:17pt,where:center,below:3pt)
      if has(addresses()){row([（#addresses()）],fs:7.5pt,where:center,pitch:12pt,below:7.8pt)}
      if has(s("abstract")){pad(x:18pt,row([#h(18pt)#text(font:zh-sans)[摘要：]#s("abstract")],fs:9pt,pitch:14pt))}
      if meta.keywords_list.len()>0{pad(x:18pt,row([#h(18pt)#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:14pt))}
      if has(f("clc")){pad(x:18pt,row([#h(18pt)#text(font:zh-sans)[中图分类号：]#f("clc")],fs:9pt,pitch:14pt))}
      row(f("title_en"),fs:14pt,font:latin-serif,weight:"bold",where:center,pitch:21pt,above:7.8pt,below:7.8pt,sticky:true)
      row(names(en:true),fs:12pt,font:latin-serif,where:center,pitch:17pt)
      if has(addresses(en:true)){row([(#addresses(en:true))],fs:7.5pt,font:latin-serif,where:center,below:7.8pt)}
      if has(s("abstract-en")){pad(x:18pt,row([#strong[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif,pitch:14pt))}
      if meta.keywords_en_list.len()>0{pad(x:18pt,row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,pitch:14pt,below:7.8pt))}
    } else {
      row([#meta.title#note],fs:22pt,font:latin-serif,weight:"bold",where:center,pitch:28pt,above:7.8pt,below:7.8pt,sticky:true)
      row(if has(names(en:true)){names(en:true)}else{names()},fs:12pt,font:latin-serif,where:center,pitch:17pt)
      if has(addresses(en:true)) {row([(#addresses(en:true))],fs:7.5pt,font:latin-serif,where:center,below:7.8pt)}
      else if has(addresses()){row([(#addresses())],fs:7.5pt,font:latin-serif,where:center,below:7.8pt)}
      if has(s("abstract")){pad(x:18pt,row([#strong[Abstract: ]#s("abstract")],fs:9pt,font:latin-serif,pitch:14pt))}
      if meta.keywords_list.len()>0{pad(x:18pt,row([#strong[Key words: ]#meta.keywords_list.join("; ")],fs:9pt,font:latin-serif,pitch:14pt))}
      if has(f("clc")){row([#strong[CLC number: ]#f("clc")],fs:9pt,font:latin-serif)}
      if has(f("title_zh")){row(f("title_zh"),fs:14pt,font:zh-sans,where:center,above:7.8pt,below:7.8pt)}
      if has(f("title_zh")) and has(names()) and has(names(en:true)){row(names(),fs:12pt,font:zh-fangsong,where:center);if has(addresses()){row([（#addresses()）],fs:7.5pt,where:center)}}
      if has(f("abstract_zh")){pad(x:18pt,row([#strong[摘要：]#f("abstract_zh")],fs:9pt,pitch:14pt))}
      if has(f("keywords_zh")){pad(x:18pt,row([#strong[关键词：]#f("keywords_zh")],fs:9pt,pitch:14pt))}
      if has(s("abstract-en")){pad(x:18pt,row([#strong[Abstract: ]#s("abstract-en")],fs:9pt,font:latin-serif,pitch:14pt))}
      if meta.keywords_en_list.len()>0{pad(x:18pt,row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,pitch:14pt))}
    }
  }
  let notes = ()
  if not meta.is_blind {
    if has(f("received")) {notes.push([#strong[#if english{[Received: ]}else{[收稿日期：]}]#f("received")])}
    if has(f("funding")) { notes.push([#strong[#if english{[Funding: ]}else{[基金项目：]}]#f("funding")]) }
    if has(f("author_bio")) {notes.push([#strong[作者简介：]#f("author_bio")])}
    if has(f("author_bio_en")) {notes.push([#strong[Author biography: ]#f("author_bio_en")])}
  }
  let first-note = if notes.len() > 0 {
    footnote(numbering: _ => [], {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      for n in notes { n; parbreak() }
    })
  }
  context {
    if not has(s("body")) {
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else if measure(first(), width: 172mm).height > 620pt {
      set page(..frame, columns: 1)
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
      set page(..frame,columns:2)
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, first())
      if notes.len() > 0 { first-note; counter(footnote).update(0) }
    }
  }
  set footnote.entry(separator: line(length: 32%, stroke: .4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(font: if english {latin-serif}else{zh-sans}, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  show heading.where(level: 1): set text(font: if english {latin-serif}else{zh-fangsong}, size: 12pt, top-edge: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 4.65pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level:1): h => {
    if h.numbering != none and h.body in ([引言],[前言],[Introduction]) {
      block(sticky:true,width:100%,[0 #h.body])
      counter(heading).update(0)
    } else {h}
  }

  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: if english{[Fig.]}else{[图]})
  show figure.where(kind: table): set figure(supplement: if english{[Table]}else{[表]})
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(s("body")) { s("body") }
  if has(s("appendix")) {
    let app-label = if english { [Appendix] } else { [附录] }
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not meta.is_blind and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")]) }
  if has(s("bibliography")) {
    row(if english{[References]}else{[参考文献：]}, font: if english{latin-serif}else{zh-sans}, weight: "bold", above: 6pt, below: 5pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 2em)
  }
  if not meta.is_blind {
    let detail = (
      (if english{"Corresponding author"}else{"通信作者"},f("correspondence")),
      (if english{"Contact"}else{"联系方式"},f("contact")),
      (if english{"Email"}else{"电子邮箱"},people.map(a=>a.at("email",default:"")).filter(has).dedup().join("；"))
    ).filter(x=>has(x.last()))
    for (i,x) in detail.enumerate() {row([#strong[#x.first()：]#x.last()],fs:9pt,above:if i==0{7pt}else{4pt},below:2pt)}
  }
}
