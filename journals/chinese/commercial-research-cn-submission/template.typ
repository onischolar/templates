#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let no(u)=str(units.position(x=>x==u)+1)
  let trans(u)=all.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(no)
    if has(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let entries=units.filter(u=>not en or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{trans(u).name_en}else{u}])
    if entries.len()>0{[(#entries.join(if en{[; ]}else{[；]}))]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let row(c,at:left,size:11pt,font:zh-serif,weight:"regular",gap:6pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,20pt - size),spacing:8pt,justify:at==left)
      align(at,c)
    })
  }
  row(meta.title,at:center,size:18pt,font:zh-strong,weight:"bold",gap:10pt,sticky:true)
  if authors.len()>0{
    row(names(),at:center,size:12pt,sticky:true)
    row(addresses(),at:center,sticky:true)
  }
  if not meta.is_blind{
    if has(p("funding")){row([#strong[基金项目：]#p("funding")])}
    if has(p("author_bio")){row([#strong[作者简介：]#p("author_bio")])}
    if has(p("address")){row([#strong[通信地址：]#p("address")])}
    if has(p("phone")){row([#strong[联系电话：]#p("phone")])}
    let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")
    let email=if has(p("email")){p("email")}else{mails}
    if has(email){row([#strong[电子邮件：]#email])}
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],gap:10pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(2em) #if has(p("document_code")){[#strong[文献标识码：]#p("document_code")]}])
  }
  let n(..ns)={
    let a=ns.pos()
    let x=a.last()
    if a.len()==1{[#numbering("一",x)、]}
    else if a.len()==2{[（#numbering("一",x)）]}
    else if a.len()==3{[#x. ]}
    else{[(#x) ]}
  }
  set heading(numbering:n)
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:13pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure:set block(width:100%,above:8pt,below:8pt)
  show figure.caption:set text(font:zh-strong,size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:"①")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    block(sticky:true,above:8pt,below:5pt,strong[参考文献：])
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if has(p("title_en")){row(p("title_en"),at:center,size:14pt,font:latin-serif,weight:"bold",gap:10pt,sticky:true)}
  if authors.len()>0{
    row(names(en:true),at:center,font:latin-serif,sticky:true)
    row(addresses(en:true),at:center,font:latin-serif,sticky:true)
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if has(s("appendix")){
    let app-label = [附录]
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
}
