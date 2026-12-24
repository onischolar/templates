#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let translate(u)=all.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translate(u)!=none)).dedup().map(no)
    if has(name){
      let n=if not en and name.match(regex("^[一-龥]{2}$"))!=none{name.clusters().join(" ")}else{name}
      [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
    }
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translate(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{translate(u).name_en}else{u}])
    if list.len()>0{list.join(if en{[; ]}else{[；]})}
  }
  let row(c,at:left,weight:"regular",font:zh-serif,above:0pt,below:0pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(size:10.5pt,font:font,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:12.7mm,numbering:none,header:none,footer:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  row(meta.title,at:center,weight:"bold")
  if authors.len()>0{
    row(names(),at:center)
    row(addresses(),at:center)
  }
  row(p("title_en"),at:center,weight:"bold",font:latin-serif,above:10.5pt)
  if authors.len()>0{
    row(names(en:true),at:center,font:latin-serif)
    row(addresses(en:true),at:center,font:latin-serif)
  }
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[中图分类号：]#p("clc")]} #h(3em) #if has(p("document_code")){[#strong[文献标志码：]#p("document_code")]}],above:10.5pt)
  }
  if not blind{
    if has(p("funding")){row([#strong[基金项目：]#p("funding")])}
    if has(p("author_bio")){row([#strong[作者简介：]#p("author_bio")])}
    if has(p("correspondence")){row([#strong[通信作者：]#p("correspondence")])}
    let email=if has(p("email")){p("email")}else{authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")}
    if has(p("phone")) or has(email){row([#if has(p("phone")){[MP/Tel：#p("phone")]} #h(2em) #if has(email){[E-mail：#email]}])}
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],above:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,above:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(10.5pt)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[]}else{numbering("1.1",..a.slice(1))}
  })
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)):set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading.where(level:1):h=>align(center,text(weight:"bold",h.body))
  show heading.where(level:2):set text(weight:"bold")
  // Third-level labels are run-in in the clinical, basic and methods submission examples.
  show heading.where(level:3):it=>[#strong(it.body)#h(1em)]
  show heading.where(level:4):it=>[#strong(it.body)#h(1em)]
  show heading.where(level:5):it=>[#strong(it.body)#h(1em)]
  set figure(numbering:"1",gap:4pt)
  show figure:set block(width:100%,above:5.1pt,below:5.1pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show figure.caption:cap=>block(width:100%,sticky:true,align(left,cap))
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:3pt))
  show table.cell:set text(font:latin-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
  if not blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    block(sticky:true,row([参考文献：],weight:"bold",above:5.1pt))
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,hanging-indent:2em)}
  }
  if has(s("appendix")){
    heading(numbering:none)[附录]
    oni-run-in-headings(s("appendix"),levels:(3,4,5))
  }
}
