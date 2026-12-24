#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let row(c,at:left,size:11pt,font:zh-serif,bold:false,gap:8pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(4pt,20pt-size),spacing:8pt,justify:at==left)
      align(at,c)
    })
  }
  row(meta.title,at:center,size:18pt,font:zh-strong,bold:true,gap:10pt,sticky:true)
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),at:center,size:12pt,sticky:true)}
  if has(s("abstract")){row([#strong[摘 要：]#s("abstract")],gap:10pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if not meta.is_blind and has(p("funding")){row([#strong[基金项目：]#p("funding")])}
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[]}
    else if a.len()==2{[#a.last(). ]}
    else if a.len()==3{[(#a.last()) ]}
    else{numbering("1.1",..a.slice(1))}
  })
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):it=>block(width:100%,sticky:true,align(center,text(font:zh-strong,size:14pt,weight:"bold",it.body)))
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(width:100%,above:8pt,below:8pt)
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  // The journal requests no explanatory footnotes; user-provided text is never silently discarded.
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if has(s("body")){s("body")}
  if has(s("appendix")){
    heading(numbering:none)[附录]
    s("appendix")
  }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    block(sticky:true,row(strong[参考文献：]))
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if not meta.is_blind and units.len()>0{row([【作者单位：#units.join("；")】])}
  if has(p("title_en")){row(p("title_en"),at:center,size:14pt,font:latin-serif,bold:true,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if not meta.is_blind{
    let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")
    let e=if has(p("email")){p("email")}else{mails}
    if (p("author_bio"),p("address"),p("phone"),e).any(has){
      pagebreak()
      row([作者简介],at:center,size:14pt,font:zh-strong,bold:true,sticky:true)
      if authors.len()>0{row([#strong[姓名：]#authors.map(a=>a.name).join("；")])}
      if units.len()>0{row([#strong[工作单位：]#units.join("；")])}
      row(p("author_bio"))
      if has(p("address")){row([#strong[通信地址：]#p("address")])}
      if has(p("phone")){row([#strong[联系电话：]#p("phone")])}
      if has(e){row([#strong[电子邮箱：]#e])}
    }
  }
}
