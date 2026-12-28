#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  let has(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let all-units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=all-units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.75pt,spacing:5.75pt,justify:true)
  let title-line(body,en:false,size:16pt,after:7pt,weight:"bold")=block(width:100%,above:0pt,below:after,sticky:true,{
    set text(font:if en{latin-serif}else{if weight=="bold"{zh-strong}else{zh-serif}},size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,body)
  })
  let person(a,en:false)={
    let english=a.at("name_en",default:"")
    if en and has(english){english}else{a.name}
    let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in unit-names).dedup()
    if unit-names.len()>1 and units.len()>0{super(units.map(n=>str(unit-names.position(v=>v==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let institution-list(en:false)={
    let lines=()
    for (i,n) in unit-names.enumerate(){
      let match=all-units.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let value=if en{if match!=none{match.name_en}else{none}}else{n}
      if has(value){lines.push(if unit-names.len()>1{[#(i+1). #value]}else{value})}
    }
    lines.join(linebreak())
  }
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:5.75pt,{
    set text(font:if en{latin-serif}else{zh-serif},size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  // The submission's identity and grants appear on the first page.
  let notes=()
  if not meta.is_blind{
    for (key,label) in (("author_bio","作者简介："),("contact_address","邮寄地址及邮政编码："),("funding","基金项目："),("corresponding_info","通讯作者：")){
      if has(val(key)){notes.push([#label#val(key)])}
    }
  }
  set footnote(numbering:n=>numbering("①",calc.max(1,n - if notes.len()>0{1}else{0})))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  title-line(meta.title)
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if people.len()>0{
    title-line(people.map(a=>person(a)).join("　"),size:12pt,weight:"regular")
    if unit-names.len()>0{title-line(institution-list(),size:10pt,weight:"regular")}
  }
  if has(part("abstract")){summary("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if has(val(key)){codes.push([#label#val(key)])}
  }
  if codes.len()>0{summary("",codes.join(h(1.5em)))}
  if has(val("title_en")){
    title-line(val("title_en"),en:true,size:14pt)
    if people.len()>0{
      title-line(people.map(a=>person(a,en:true)).join(", "),en:true,size:11pt,weight:"regular")
      let orgs= institution-list(en:true)
      if has(orgs){title-line(orgs,en:true,size:10pt,weight:"regular")}
    }
  }
  if has(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  let hnumber(..args)={
    let v=args.pos()
    if v.len()==1{numbering("一、",v.last())}
    else if v.len()==2{numbering("（一）",v.last())}
    else if v.len()==3{numbering("1.",v.last())}
    else{numbering("(1)",v.last())}
  }
  set heading(numbering:hnumber)
  show heading:set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:5.75pt,spacing:5.75pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:6pt,below:5.75pt,sticky:true)
  let number-of(head)=if head.numbering!=none{numbering(head.numbering,..counter(heading).at(head.location()))}else{[]}
  let section-line(head)=block(width:100%,above:5.75pt,below:5.75pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:5.75pt)
    h(2em)
    number-of(head)
    h(.5em)
    head.body
  })
  show heading.where(level:2):section-line
  show heading.where(level:3):section-line
  show heading.where(level:4):head=>text(font:zh-serif,weight:"regular")[#number-of(head)#head.body#h(1em)]
  show heading.where(level:5):head=>text(font:zh-serif,weight:"regular")[#number-of(head)#head.body#h(1em)]
  set figure(numbering:"1")
  show figure:set block(above:5.75pt,below:5.75pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")){oni-run-in-headings(part("body"))}
  if has(part("appendix")){render-appendix(oni-run-in-headings(part("appendix")))}
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(part("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
