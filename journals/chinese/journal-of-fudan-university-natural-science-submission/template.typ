#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_declaration: meta.at("ai_declaration_blind", default: "")) } else { meta }
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("conflict_interest","anonymous_conflict_interest"),
      ("ethics","anonymous_ethics"),
      ("consent","anonymous_consent"),
      ("data_access","anonymous_data_access"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  let english = meta.lang_code == "en"
  show: oni-academic-defaults
  show: oni-figures.with(translated: if english { (image:[图], table:[表]) } else { (image: [Fig.], table: [Table]) }, layout: p => {
    let cap = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, weight: "regular", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 8.5pt, p.note))) }
    if p.above { p.words; cap; align(center, p.body); note } else { align(center, p.body); cap; note }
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
  let frame = (paper: "a4", margin: (x: 60pt, y: 70pt), numbering: "1", number-align: center)
  set page(..frame)
  set text(font: if english {latin-serif.slice(0,3)+zh-serif} else {zh-serif}, size: 10.5pt, lang: meta.lang_code, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: if english {1.5em} else {2em}, all: true), leading: (10.5pt * .25), spacing: (10.5pt * .25), justify: true)
  set footnote.entry(separator: line(length: 55%, stroke: .5pt), clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: if english {latin-serif.slice(0,3)+zh-serif} else {zh-serif}, size: 8.5pt, top-edge: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let notes = ()
  if not meta.is_blind {
    for (k, label) in (("received", if english {"Received: "} else {"收稿日期："}), ("funding", if english {"Funding: "} else {"基金项目："}), ("author_bio", if english {"Author biographies: "} else {"作者简介："})) {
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
  for (k, l) in (("clc", if english {"CLC number: "} else {"中图分类号："}), ("document_code", if english {"Document code: "} else {"文献标志码："})) {
    if has(get(k)) { marks.push([#strong(l)#get(k)]) }
  }
  let front(note: none) = {
    let face=if english{latin-serif}else{zh-strong}
    row([#meta.title#note],fs:18pt,face:face,pitch:24pt,where:center,gap:12pt,sticky:true,weight:"bold")
    row(names(),fs:12pt,face:if english{latin-serif}else{zh-kai},pitch:17pt,where:center,gap:5pt,sticky:true)
    if has(address()){row([(#address())],fs:9.5pt,face:if english{latin-serif}else{zh-serif},pitch:(10.5pt * 1.25),where:center)}
    if has(slot("abstract")){row([#strong(if english{[Abstract: ]}else{[摘要：]})#slot("abstract")],fs:10.5pt,face:if english{latin-serif}else{zh-serif},pitch:(10.5pt * 1.25),gap:5pt)}
    if meta.keywords_list.len()>0 {row([#strong(if english{[Keywords: ]}else{[关键词：]})#meta.keywords_list.join(if english{"; "}else{"；"})],fs:10pt,face:if english{latin-serif}else{zh-serif},pitch:(10.5pt * 1.25))}
    if marks.len()>0{row(marks.join(h(1.5em)),fs:9.5pt,pitch:(10.5pt * 1.25))}
  }
  front(note:front-note)
  if notes.len()>0{counter(footnote).update(0)}
  set heading(numbering: "1.1", supplement: if english {[Section]} else {[节]})
  show heading: set text(font: if english {latin-serif} else {zh-strong}, size: 10.5pt, weight: "bold", top-edge: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt, top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: (10.5pt * .25), justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.numbering != none and h.body in ([引言], [前言], [序言], [Introduction]) {
      counter(heading).update(0)
      block(width:100%,sticky:true,h.body)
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
  if has(slot("appendix")) {
    let appendix-content = slot("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { (if english {"Appendix "} else {"附录 "})+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:if english {[Appendix]} else {[附录]})
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[#if english {[Appendix A]} else {[附录 A]}]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  let declarations=(
    ("author_contribution",if english{[Author contributions: ]}else{[作者贡献声明：]}),
    ("conflict_interest",if english{[Conflicts of interest: ]}else{[利益冲突声明：]}),
    ("ai_declaration",if english{[AI use declaration: ]}else{[AI使用声明：]}),
    ("ethics",if english{[Ethical approval: ]}else{[伦理批准：]}),
    ("consent",if english{[Informed consent: ]}else{[知情同意：]}),
    ("data_access",if english{[Data availability: ]}else{[数据可获得性：]}),
    ("other_declaration",if english{[Other declarations: ]}else{[其他声明：]}),
  ).filter(x=>has(get(x.first())) and (not meta.is_blind or x.first()!="author_contribution"))
  if declarations.len()>0 {
    row(if english{[Declarations]}else{[重要声明]},weight:"bold",face:if english{latin-serif}else{zh-strong},pitch:15pt,sticky:true)
    for (k,l) in declarations{
      row([#strong(l)#get(k)],face:if english{latin-serif.slice(0,3)+zh-serif}else{zh-serif},pitch:(10.5pt * 1.25))
    }
  }
  if has(slot("bibliography")) {
    block(width: 100%, sticky: true, above: 8pt, below: 5pt, text(font: if english {latin-serif} else {zh-strong}, size: 10.5pt, if english {[References]} else {[参考文献：]}))
    render-bib(slot("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 1.5em)
  }
  if english{
    row(get("title_zh"),fs:16pt,face:zh-strong,pitch:21pt,where:center,weight:"bold",gap:9pt,sticky:true)
    if not meta.is_blind{
      row(get("authors_zh"),fs:12pt,face:zh-kai,pitch:17pt,where:center,sticky:true)
      row(get("affiliations_zh"),fs:9.5pt,face:zh-serif,pitch:(10.5pt * 1.25),where:center,sticky:true)
    }
    if has(get("abstract_zh")){row([#strong[摘要：]#get("abstract_zh")],face:zh-serif,pitch:(10.5pt * 1.25))}
    if has(get("keywords_zh")){row([#strong[关键词：]#get("keywords_zh")],face:zh-serif,pitch:(10.5pt * 1.25))}
  }else{
    row(get("title_en"),fs:16pt,face:latin-serif,pitch:21pt,where:center,weight:"bold",gap:9pt,sticky:true)
    row(names(en:true),fs:11pt,face:latin-serif,pitch:15pt,where:center,sticky:true)
    if has(address(en:true)){row([(#address(en:true))],fs:9.5pt,face:latin-serif,pitch:(10.5pt * 1.25),where:center,sticky:true)}
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif,pitch:(10.5pt * 1.25),gap:5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,pitch:(10.5pt * 1.25))}
  }
}
