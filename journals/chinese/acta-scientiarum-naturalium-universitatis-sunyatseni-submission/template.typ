#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let english = meta.lang_code == "en"
  show: oni-academic-defaults
  show: oni-figures.with(translated: if english { (:) } else { (image: [Fig.], table: [Table]) }, layout: p => {
    let cap = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, p.captions)
    })
    if p.above { p.words; cap; align(center, p.body) } else { align(center, p.body); cap }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 8.5pt, p.note))) }
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let raw = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let names(en: false) = people.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none)).map(u => str(units.position(v => v.name == u.name) + 1)).dedup()
    if has(name) { [#name#if units.len() > 1 and ids.len() > 0 {super(ids.join(","))}] }
  }).filter(has).join(if en or english {[, ]} else {[，]})
  let address(en: false) = units.enumerate().filter(((i, u)) => not en or en-unit(u) != none).map(((i, u)) => [
    #if units.len() > 1 { [#(i+1). ] }
    #if en {en-unit(u).name_en} else {u.name}
  ]).join(if en or english {[; ]} else {[；]})
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 57pt, y: 58pt), numbering: "1", number-align: center)
  set text(font: if english {latin-serif} else {zh-serif}, size: 10.5pt, lang: meta.lang_code, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set footnote.entry(separator: line(length: 55%, stroke: .5pt), clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8.5pt, top-edge: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let notes = ()
  if not meta.is_blind {
    for (k, label) in (("received", if english {"Received: "} else {"收稿日期："}), ("funding", if english {"Funding: "} else {"基金项目："}), ("author_bio", if english {"Author biography: "} else {"作者简介："})) {
      if has(get(k)) { notes.push([#strong(label)#get(k)]) }
    }
    let mails = people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (get("correspondence"), get("contact"), mails.join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong(if english {[Correspondence: ]} else {[通信作者：]})#contact]) }
  }
  let front-note = if notes.len() > 0 { footnote(numbering: _ => [], { for n in notes { n; parbreak() } }) }
  let row(c, fs: 10.5pt, face: zh-serif, where: left, pitch: 16.5pt, gap: 3pt, weight: "regular", inset: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: gap, below: gap, inset: (x: inset), sticky: sticky, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  let marks = ()
  for (k, l) in (("clc", "中图分类号："), ("document_code", "文献标志码：")) {
    if has(get(k)) { marks.push([#strong(l)#get(k)]) }
  }
  if english {
    row([#meta.title#front-note], fs: 18pt, face: latin-serif, pitch: 24pt, where: center, gap: 14pt, sticky: true, weight: "bold")
    if notes.len() > 0 { counter(footnote).update(0) }
    row(names(), fs: 12pt, face: latin-serif, pitch: 18pt, where: center, gap: 6pt)
    if has(address()) { row(address(), fs: 9.5pt, face: latin-serif, pitch: 15pt, where: center) }
    if has(slot("abstract")) { row([#strong[Abstract: ]#slot("abstract")], fs: 10.5pt, face: latin-serif, pitch: 16.5pt, gap: 5pt) }
    if meta.keywords_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_list.join("; ")], fs: 10pt, face: latin-serif, pitch: 15pt) }
    row(get("title_zh"), fs: 18pt, face: zh-strong, pitch: 24pt, where: center, weight: "bold", gap: 10pt, sticky: true)
    if not meta.is_blind {
      row(get("authors_zh"), fs: 12pt, face: zh-kai, pitch: 18pt, where: center)
      if has(get("affiliations_zh")) { row(get("affiliations_zh"), fs: 9.5pt, face: zh-serif, pitch: 15pt, where: center) }
    }
    if has(get("abstract_zh")) { row([#strong[摘要：]#text(lang: "zh", font: zh-serif, get("abstract_zh"))], fs: 10.5pt, face: zh-serif, pitch: 16.5pt, gap: 5pt) }
    if has(get("keywords_zh")) { row([#strong[关键词：]#get("keywords_zh")], fs: 10pt, face: zh-serif, pitch: 15pt) }
    if marks.len() > 0 { row(marks.join(h(1.5em)), fs: 10pt, face: zh-serif, pitch: 15pt) }
  } else {
    row([#meta.title#front-note], fs: 20pt, face: zh-strong, pitch: 28pt, where: center, gap: 14pt, sticky: true, weight: "bold")
    if notes.len() > 0 { counter(footnote).update(0) }
    row(names(), fs: 13pt, face: zh-kai, pitch: 19pt, where: center, gap: 6pt)
    if has(address()) { row([（#address()）], fs: 9.5pt, face: zh-serif, pitch: 15pt, where: center) }
    if has(slot("abstract")) { row([#strong[摘要：]#slot("abstract")], fs: 10.5pt, face: zh-serif, pitch: 16.5pt, gap: 5pt) }
    if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], fs: 10pt, pitch: 15pt) }
    if marks.len() > 0 { row(marks.join(h(1.5em)), fs: 10pt, pitch: 15pt) }
    row(get("title_en"), fs: 16pt, face: latin-serif, pitch: 21pt, where: center, weight: "bold", gap: 10pt, sticky: true)
    row(names(en: true), fs: 11pt, face: latin-serif, pitch: 16pt, where: center)
    if has(address(en: true)) { row([#address(en: true)], fs: 9.5pt, face: latin-serif, pitch: 15pt, where: center) }
    if has(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], fs: 10.5pt, face: latin-serif, pitch: 16.5pt, gap: 5pt) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], fs: 10pt, face: latin-serif, pitch: 15pt) }
  }
  v(8pt, weak: true)
  set heading(numbering: "1.1", supplement: if english {[Section]} else {[节]})
  show heading: set text(font: if english {latin-serif} else {zh-strong}, size: 10.5pt, weight: "bold", top-edge: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt, top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.numbering != none and h.body in ([引言], [前言], [序言], [Introduction]) {
      counter(heading).update(0)
      text(font: zh-serif, weight: "regular", size: 10.5pt, h.body)
    } else { h }
  }
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: if english {[Fig.]} else {[图]})
  show figure.where(kind: table): set figure(supplement: if english {[Table]} else {[表]})
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { slot("body") }
  if not meta.is_blind and has(slot("acknowledgements")) { row([#strong(if english {[Acknowledgements: ]} else {[致谢：]})#slot("acknowledgements")]) }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if english{"Appendix "}else{"附录 "}) + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:if english{[Section]}else{[节]})
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:if english{[Equation]}else{[式]})
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none,if english{[Appendix]}else{[附录]})}else{bare}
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

  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if has(slot("bibliography")) {
    block(width: 100%, sticky: true, above: 8pt, below: 5pt, text(font: if english {latin-serif} else {zh-strong}, size: 11pt, if english {[References]} else {[参考文献：]}))
    render-bib(slot("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 1.5em)
  }
}
