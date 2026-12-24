#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above {p.words;block(width:100%,sticky:true,align(center,p.caption))}
    p.body
    if not p.above {block(width:100%,align(center,p.caption))}
    if p.note!=none {block(width:100%,align(left,p.note))}
    p.footnotes
  })
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let structured=p("article_type")!="general"
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let en-unit(u)={
    let item=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if item!=none {item.name_en}else{""}
  }
  let person(a,english:false)={
    let label=if english {a.at("name_en",default:"")}else{a.name}
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#label#if units.len()>1 and ns.len()>0 {super(ns.join(","))}]
  }
  let unit-list(english:false)=units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {[(#(i+1)) ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  let body-font=latin-sans.slice(0,3)+zh-serif
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:body-font,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:body-font,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size/2,spacing:size/2,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:22pt,where:center,below:12pt)
  if authors.len()>0 {row(authors.map(a=>person(a)).join("　"),where:center,below:6pt)}
  if signed and (has(p("funding")) or has(p("correspondence")) or units.len()>0) {
    let info={
      line(length:30%,stroke:0.5pt)
      if has(p("funding")) {row([基金项目：#p("funding")],size:10.5pt)}
      if units.len()>0 {row([作者单位：#unit-list()],size:10.5pt)}
      if has(p("correspondence")) {row([通信作者：#p("correspondence")],size:10.5pt)}
    }
    context {
      if measure(info,width:160mm).height < 140pt {place(bottom,float:true,clearance:6pt,info)}else{info}
    }
  }
  if has(slot("abstract")) {
    let abs={
      if structured {show regex("目的|方法|结果|结论"):set text(weight:"bold");slot("abstract")}else{slot("abstract")}
    }
    row([#strong[摘要] #h(0.5em)#abs],above:6pt)
  }
  if meta.keywords_list.len()>0 {row([#strong[关键词] #h(0.5em)#meta.keywords_list.join("；")])}
  {
    set text(lang:"en",font:latin-sans)
    let ens=authors.filter(a=>has(a.at("name_en",default:none)))
    if has(p("title_en")) or ens.len()>0 or units.any(u=>has(en-unit(u))) {
      row([#if has(p("title_en")) {strong(p("title_en"));h(0.5em)}#if ens.len()>0 {ens.map(a=>person(a,english:true)).join(", ");h(0.5em)}#if units.any(u=>has(en-unit(u))) {emph(unit-list(english:true))}],font:latin-sans,above:12pt)
    }
    if has(slot("abstract-en")) {
      let abs={
        if structured {show regex("Objective|Methods|Results|Conclusion"):set text(weight:"bold");slot("abstract-en")}else{slot("abstract-en")}
      }
      row([#strong[ABSTRACT] #h(0.5em)#abs],font:latin-sans)
    }
    if meta.keywords_en_list.len()>0 {row([#strong[KEYWORDS] #h(0.5em)#meta.keywords_en_list.join("; ")],font:latin-sans)}
  }
  if has(slot("abstract")) or has(slot("abstract-en")) or has(p("title_en")) or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0 {v(6pt)}
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if structured {
      if ns.len()==1 {[]}else{numbering("1.1.1",..ns.slice(1))}
    }else{numbering("1.1.1",..ns)}
  },supplement:[节])
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(if structured {center}else{left})
  show heading.where(level:1):set block(sticky:true,above:12pt,below:6pt)
  show heading:set text(font:body-font,size:12pt,weight:"bold")
  show heading.where(level:2):item=>context [#if item.numbering!=none {numbering(item.numbering,..counter(heading).get());h(0.5em)}#item.body#h(1em)]
  show heading.where(level:3):item=>context [#if item.numbering!=none {numbering(item.numbering,..counter(heading).get());h(0.5em)}#item.body#h(1em)]
  show heading.where(level:4):item=>context [#if item.numbering!=none {numbering(item.numbering,..counter(heading).get());h(0.5em)}#item.body#h(1em)]
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and structured and it.element.level==1 {link(it.target,it.element.body)}else{it}
  }
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(font:body-font,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:body-font,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show footnote.entry:set text(font:body-font,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  {
    show heading.where(level:1):item=>if item.numbering!=none and item.body in ([引言],[前言],[绪论],[Introduction]) {
      counter(heading).update(0)
    }else{item}
    oni-run-in-headings(slot("body"),levels:(2,3,4))
  }
  if has(p("ethics")) {row([#strong[伦理审批：]#p("ethics")],above:12pt)}
  if signed and has(slot("acknowledgements")) {row([#strong[致谢] #slot("acknowledgements")],above:12pt)}
  if has(slot("appendix")) {row([附录],weight:"bold",where:center,above:12pt,sticky:true);oni-run-in-headings(slot("appendix"),levels:(2,3,4))}
  if signed and has(p("conflict")) {row([#strong[利益冲突：]#p("conflict")],above:12pt)}
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    row([参考文献],weight:"bold",where:center,above:12pt,below:6pt,sticky:true)
    render-bib(slot("bibliography"),size:12pt,leading:6pt,hanging-indent:2em)
  }
  if signed and has(p("received")) {row([（收稿：#p("received")）],where:right,size:10.5pt,above:6pt)}
}
