#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let no(u)=str(units.position(v=>v==u)+1)
  let trans(u)=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or trans(u)!=none)).dedup().map(no)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let lines=units.filter(u=>not en or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{trans(u).name_en}else{u}])
    if lines.len()>0{[#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.7mm,y:25.4mm))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  let row(c,at:left,font:zh-serif,size:10.5pt,bold:false,sticky:false)=if has(c){
    block(width:100%,above:7.5pt,below:7.5pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:18pt-size,spacing:7.5pt,justify:at==left)
      align(at,c)
    })
  }
  row(meta.title,at:center,size:14pt,bold:true,sticky:true)
  if authors.len()>0{
    row(names(),at:center,sticky:true)
    row(addresses(),at:center,sticky:true)
  }
  if not meta.is_blind{
    if has(p("doi")){row([DOI: #p("doi")])}
    if has(p("funding")){row([#strong[基金项目：]#p("funding")])}
    if has(p("correspondence")){row([#strong[通信作者：]#p("correspondence")])}
    if has(p("co_first")){row([#p("co_first")为共同第一作者])}
    let e=if has(p("first_email")){p("first_email")}else if has(p("email")){p("email")}else if authors.len()>0{authors.first().at("email",default:"")}else{""}
    if has(e){row([#strong[第一作者Email：]#e])}
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(p("clc")) or has(p("document_code")) or has(p("article_number")){
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #if has(p("document_code")){[#strong[文献标识码：]#p("document_code")]} #if has(p("article_number")){[#strong[文章编号：]#p("article_number")]}])
  }
  if has(p("title_en")) or has(names(en:true)) or has(addresses(en:true)){
    row([#strong(p("title_en")) #names(en:true) #emph(addresses(en:true))],font:latin-serif,sticky:true)
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  let hnum(..ns)={
    let a=ns.pos()
    if a.len()==1{[]}
    else if a.len()<=4{numbering("1.1",..a.slice(1))}
    else{[(#a.last())]}
  }
  set heading(numbering:hnum)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)):set block(above:7.5pt,below:7.5pt,sticky:true)
  show heading.where(level:1):h=>align(center,strong(h.body))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):item=>[
    #strong([#counter(heading).display(hnum)#h(.5em)#item.body])#h(1em)
  ]
  set figure(numbering:"1",gap:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(width:100%,above:7.5pt,below:7.5pt)
  show figure.caption:set text(size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:1.5pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
  if not meta.is_blind{
    if has(p("conflict")){row([#strong[利益冲突：]#p("conflict")])}
    if has(p("aigc")){row([#strong[AIGC使用声明：]#p("aigc")])}
    if has(s("acknowledgements")){row([#strong[志谢：]#s("acknowledgements")],font:zh-kai)}
  }
  if has(s("bib_manual")) or has(s("bibliography")){
    block(sticky:true,row(strong[参考文献：]))
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,hanging-indent:2em)}
  }
  if has(s("appendix")){
    heading(numbering:none)[附录]
    oni-run-in-headings(s("appendix"),levels:(3,4,5))
  }
}
