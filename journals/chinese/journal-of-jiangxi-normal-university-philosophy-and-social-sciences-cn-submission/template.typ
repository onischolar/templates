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
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0 {none}else{block(width:100%,inset:(bottom:5pt),align(left,[续表 #counter(figure.where(kind:table)).display()]))})
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let people=if meta.is_blind {()}else{meta.authors}
  let affiliations=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  let row(c,fs:11pt,face:zh-serif,w:"regular",al:left,after:5pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.4,spacing:fs*.4,justify:al==left)
    align(al,c)
  })
  let author(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) {
      let parts=tr.split(" ").filter(has)
      if a.name.contains(regex("\\p{Han}")) and parts.len()>1 {[#upper(parts.first()) #parts.slice(1).join("")]}else{tr}
    }else{a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0 {super(ids.map(n=>str(units.position(x=>x==n)+1)).join(","))}
  }
  let unit-list(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let tr=affiliations.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let u=if en {if tr!=none {tr.name_en}}else{n}
      if has(u) {out.push(if units.len()>1 {[#(i+1). #u]}else{u})}
    }
    out.join(if en {"; "}else{"；"})
  }
  let identity-items=if meta.is_blind {()}else{(
    ("funding","基金项目："),
    ("author_bio","作者简介："),
    ("corresponding_info","通信作者："),
    ("contact_address","联系方式："),
  ).filter(x=>has(val(x.first())))}
  let identity-block()=block(width:100%,{
    line(length:30%,stroke:.45pt)
    v(3pt)
    for (k,label) in identity-items {row([#strong[#label]#val(k)],fs:9pt,after:3pt)}
  })
  context {
    // The current sample places funding and biography in first lower margin, with ordinary source annotations on each page.
    if identity-items.len()>0 and measure(identity-block(),width:164mm).height < 42mm {
      place(bottom,float:true,clearance:6pt,identity-block())
    }
  }

  row(meta.title,fs:22pt,face:zh-strong,w:"bold",al:center,after:12pt,sticky:true)
  if has(val("subtitle")) {row([——#val("subtitle")],fs:13pt,face:zh-kai,al:center,after:9pt,sticky:true)}
  if people.len()>0 {
    row(people.map(a=>author(a)).join("，"),fs:14pt,face:zh-kai,al:center,after:6pt,sticky:true)
    if units.len()>0 {row([（#unit-list()）],fs:9pt,al:center,after:8pt,sticky:has(s("abstract")))}
  }
  if has(s("abstract")) {
    block(inset:(x:8mm),row([#strong[摘　要：]#s("abstract")],fs:10.5pt,face:zh-kai,after:5pt,sticky:meta.keywords_list.len()>0))
  }
  if meta.keywords_list.len()>0 {
    block(inset:(x:8mm),row([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,face:zh-kai,after:4pt))
  }
  if has(val("clc")) or has(val("document_code")) {
    block(inset:(x:8mm),row({
      if has(val("clc")) {[#strong[中图分类号：]#val("clc")]}
      if has(val("document_code")){h(2em);[#strong[文献标识码：]#val("document_code")]}
    },fs:9pt,after:8pt))
  }
  context {
    if identity-items.len()>0 and measure(identity-block(),width:164mm).height >= 42mm {
      identity-block()
    }
  }

  set footnote.entry(separator:line(length:33%,stroke:.45pt),clearance:7pt,indent:0pt,gap:3pt)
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
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:13pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:it=>context{
    let ind=if it.level==1{0pt}else{2em}
    block(width:100%,inset:(left:ind),above:7pt,below:6pt,sticky:true,{
      if it.numbering!=none {[#numbering(it.numbering,..counter(heading).at(it.location()))#it.body]}else{it.body}
    })
  }
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)}else{it}
  }
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-kai,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      if p.note!=none {block(width:100%,above:3pt,align(center,text(size:.85em,p.note)))}
      align(center,p.captions)
    }
    if p.kind==table and p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(s("body")) {s("body")}
  if has(s("appendix")) {render-appendix(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  // Scholarly sources and explanatory notes are combined at page feet, not a duplicate automatic list.
  if has(s("bib_manual")) {heading(numbering:none)[参考文献];s("bib_manual")}
  if has(val("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(val("title_en")) {row(val("title_en"),fs:14pt,face:latin-serif,w:"bold",al:center,after:9pt,sticky:true)}
    if people.len()>0 {
      row(people.map(a=>author(a,en:true)).join(", "),fs:11pt,face:latin-serif,al:center,sticky:true)
      let org=unit-list(en:true)
      if has(org) {row([(#org)],fs:10.5pt,face:latin-serif,al:center,sticky:has(s("abstract-en")))}
    }
    if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],fs:10.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif)}
  }
}
