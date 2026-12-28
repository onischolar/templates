#import "/__oni__/prelude.typ": *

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
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind { () } else {meta.authors}
  let affiliates=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs=affiliates.map(a=>a.name).filter(has).dedup()
  let body=part("body")
  set document(title:meta.title,author:people.map(a=>a.name))
  // The official guide requires page-local circled notes and the recent journal uses two columns.
  let page-spec=(paper:"a4",margin:(x:19.5mm,y:20mm),numbering:"1",number-align:bottom+center)
  set page(..page-spec,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let row(c,fs:10.5pt,face:zh-serif,w:"regular",al:left,after:5pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.35,spacing:fs*.35,justify:al == left)
    align(al,c)
  })
  let name(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) {tr}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(n=>n in orgs).dedup()
    if orgs.len()>1 and ids.len()>0 {super(ids.map(n=>str(orgs.position(x=>x == n)+1)).join(","))}
  }
  let unit-list(en:false)={
    let out=()
    for (i,n) in orgs.enumerate(){
      let tr=affiliates.find(u=>u.name == n and has(u.at("name_en",default:"")))
      let value=if en {if tr!=none {tr.name_en}} else {n}
      if has(value){out.push(if orgs.len()>1 { [#(i+1). #value] } else {value})}
    }
    out.join(if en {"; "}else{"；"})
  }
  let front()={
    row(meta.title,fs:20pt,face:zh-strong,w:"bold",al:center,after:12pt,sticky:true)
    if has(val("subtitle")) {row([——#val("subtitle")],fs:12pt,face:zh-kai,al:center,after:9pt,sticky:true)}
    if people.len()>0 {
      row(people.map(a=>name(a)).join("，"),fs:12pt,face:zh-kai,al:center,after:7pt,sticky:true)
      if orgs.len()>0 {row([（#unit-list()）],fs:8.5pt,face:zh-fangsong,al:center,after:10pt)}
    }
    if has(part("abstract")) {
      block(inset:(x:5mm),row([#strong[摘　要：]#part("abstract")],face:zh-kai,fs:10.5pt,after:4pt))
    }
    if meta.keywords_list.len()>0 {block(inset:(x:5mm),row([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai,after:4pt))}
    if has(val("clc")) or has(val("document_code")) {
      block(inset:(x:5mm),row({
        if has(val("clc")) { [#strong[中图分类号：]#val("clc")] }
        if has(val("document_code")) { h(2em);[#strong[文献标识码：]#val("document_code")] }
      },fs:9pt))
    }
    if not meta.is_blind {
      for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
        if has(val(k)) {row([#strong[#label]#val(k)],fs:9pt,after:3pt)}
      }
    }
  }
  let ending()={
    if has(val("title_en")) {row(val("title_en"),fs:13pt,face:latin-serif,w:"bold",al:center,after:8pt,sticky:true)}
    if people.len()>0 {
      row(people.map(a=>name(a,en:true)).join(", "),face:latin-serif,fs:11pt,al:center,sticky:true)
      let tr=unit-list(en:true)
      if has(tr) {row([(#tr)],face:latin-serif,al:center)}
    }
    if has(part("abstract-en")) {row([#strong[Abstract: ]#part("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
  let has-end=has(val("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0
  set footnote.entry(separator:line(length:90%,stroke:.5pt),clearance:5pt,indent:0pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let num(..args)={
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:num)
  show heading.where(level:1):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:2):set text(font:zh-kai,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show heading.where(level:1):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show heading.where(level:2):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:3):set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show heading.where(level:3):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:4):it=>context {
    let n=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    [#text(font:zh-serif,size:10.5pt,weight:"regular")[#n#it.body]#h(1em)]
  }
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[导言]):set heading(numbering:none)
  show heading.where(body:[序言]):set heading(numbering:none)
  show heading.where(body:[结语]):set heading(numbering:none)
  show heading.where(body:[余论]):set heading(numbering:none)
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {
      link(it.target,it.element.body)
    } else {it}
  }
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  context {
    if not has(body){
      set page(..page-spec,columns:1)
      front()
      if has-end {ending()}
      if has(part("bib_manual")) {heading(numbering:none)[参考文献];part("bib_manual")}
    } else {
      let height=measure(block(width:100%,front()),width:171mm).height
      if height + 50pt > 257mm {
        set page(..page-spec,columns:1)
        front()
        set page(..page-spec,columns:2)
      } else {
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,front()))
      }
      oni-run-in-headings(body,levels:(4,))
      if has(part("appendix")) {render-appendix(oni-run-in-headings(part("appendix"),levels:(4,)))}
      if not meta.is_blind and has(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
      if has(part("bib_manual")) {heading(numbering:none)[参考文献];part("bib_manual")}
      if has-end {
        // The current journal collects English abstracts on separate end pages.
        set page(..page-spec,columns:1)
        ending()
      }
    }
  }
}
