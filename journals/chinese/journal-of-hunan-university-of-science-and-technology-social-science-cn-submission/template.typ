#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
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
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  // Each page has a new circled series, for both citations and explanatory notes.
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:9pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left,gap:6pt,sticky:false)=block(width:100%,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:where==left)
    align(where,c)
  })
  let byline(en:false)=authors.map(a=>{
    let tr=a.at("name_en",default:"")
    if en and has(tr){tr}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup()
    if units.len()>1 and ids.len()>0{super(ids.map(u=>str(units.position(x=>x==u)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let unitline(en:false)={
    let res=()
    for (i,u) in units.enumerate(){
      let tr=all-units.find(a=>a.name==u and has(a.at("name_en",default:"")))
      let v=if en{if tr!=none{tr.name_en}}else{u}
      if has(v){res.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    res.join(if en{"; "}else{"；"})
  }
  row(meta.title,fs:20pt,face:zh-serif,weight:"bold",where:center,gap:11pt,sticky:true)
  if has(val("subtitle")){row([——#val("subtitle")],fs:15pt,where:center,sticky:true)}
  if authors.len()>0{
    row(byline(),fs:12pt,face:zh-serif,where:center,sticky:true)
    if units.len()>0{row([（#unitline()）],fs:10.5pt,where:center,sticky:has(part("abstract")))}
  }
  if has(part("abstract")){row([#strong[摘要：]#part("abstract")],fs:10.5pt,sticky:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt)}
  if has(val("clc")) or has(val("document_code")){
    row({
      if has(val("clc")){[中图分类号：#val("clc")]}
      if has(val("document_code")){h(2em);[文献标识码：#val("document_code")]}
    },fs:10.5pt)
  }
  if not meta.is_blind{
    for (k,l) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")){
      if has(val(k)){row([#strong[#l]#val(k)],fs:9pt)}
    }
  }
  if has(val("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(val("title_en")){row(val("title_en"),fs:14pt,face:latin-serif,weight:"bold",where:center,sticky:true)}
    if authors.len()>0{
      row(byline(en:true),fs:11pt,face:latin-serif,where:center,sticky:true)
      let tr=unitline(en:true)
      if has(tr){row([(#tr)],fs:10.5pt,face:latin-serif,where:center,sticky:has(part("abstract-en")))}
    }
    if has(part("abstract-en")){row([#strong[Abstract: ]#part("abstract-en")],fs:10.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif)}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1、",n.last())}
    else{[（#numbering("1",n.last())）]}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(font:zh-serif)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set align(left)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  // Official block quotes are in Kai style, asymmetrically inset by four/two Han characters.
  show quote.where(block:true):it=>block(width:100%,inset:(left:4em,right:2em),above:6pt,below:6pt,{
    set text(font:zh-kai)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    it.body
    if it.attribution!=none{align(right,[— #it.attribution])}
  })
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")){part("body")}
  if has(part("appendix")){render-appendix(part("appendix"))}
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  // Citations are the page notes, not a duplicate generated bibliography.
  if has(part("bib_manual")){heading(numbering:none)[补充文献];part("bib_manual")}
}
