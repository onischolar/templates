#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let figure-layout(p)={
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{5pt}else{0pt},{
      set text(font:zh-sans,size:9pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(center,p.note)
    })}
    if p.above{p.words;caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  }
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>0{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:51.05pt,right:45.35pt,top:70.9pt,bottom:56.7pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(18pt-size,4pt),spacing:calc.max(18pt-size,4pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    if has(f("received")) or has(f("revised")){info.push([#if has(f("received")){[收稿日期：#f("received")]}#if has(f("revised")){h(2em);[修回日期：#f("revised")]}])}
    if has(f("funding")){info.push([#strong[基金项目：] #f("funding")])}
    if has(f("author_bio")) or has(f("author_orcid")){info.push([作者简介：#f("author_bio")#if has(f("author_orcid")){[（ORCID：#f("author_orcid")）]}])}
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact) or has(f("corresponding_orcid")){info.push([\*通信作者：#contact#if has(f("corresponding_orcid")){[（ORCID：#f("corresponding_orcid")）]}])}
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set footnote(numbering:"1")
  let first-note=if info.len()>0{footnote(numbering:_=>[],{for x in info{x;parbreak()}})}
  row([#meta.title#first-note],size:22pt,font:zh-sans,bold:true,a:center,sticky:true,space:8pt)
  if info.len()>0{counter(footnote).update(0)}
  if has(f("subtitle")){row([——#f("subtitle")],size:12pt,a:center,sticky:true)}
  row(authorline(),size:14pt,font:zh-kai,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row([（#u.join("；")）],size:9pt,a:center,sticky:true);v(7pt)}
  if has(s("abstract")){row([#text(font:zh-sans,weight:"bold")[摘　要：] #s("abstract")],size:9pt,font:zh-kai)}
  if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关 键 词：] #meta.keywords_list.join("；")],size:9pt,font:zh-serif)}
  if has(f("highlights")){row([#strong[创新点：]#f("highlights")],size:9pt,font:zh-kai)}
  if has(f("clc")) or has(f("document_code")) or has(f("doi")) {
    row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){h(2em);[#strong[文献标识码：]#f("document_code")]}#if has(f("doi")){h(2em);[#strong[DOI：]#f("doi")]}],size:9pt)
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{v(9pt)}

  row(f("title_en"),font:latin-serif,size:14pt,bold:false,a:left,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:left,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:10.5pt,bold:false,a:left,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    row(emph([(#eu.join("; "))]),font:latin-serif,size:10.5pt,a:left,sticky:true)
  }
  if has(s("abstract-en")){
    context {
      let short = measure(s("abstract-en"),width:146mm).height < 90pt
      row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt,sticky:short and meta.keywords_en_list.len() > 0)
    }
  }
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],font:latin-serif,size:10.5pt)}
  if has(f("highlights_en")){row([#strong[Highlights: ]#f("highlights_en")],font:latin-serif,size:10.5pt)}

  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show heading.where(level:1):set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:2):set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show heading.where(level:2):set block(above:7.5pt,below:7.5pt,sticky:true)
  show heading.where(level:3):it=>[#h(-21pt)#text(font:zh-kai,size:10.5pt)[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body　]]
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:4):set block(above:7.5pt,below:7.5pt,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and it.body in ([引言],[前言],[绪论]){
      counter(heading).update(0)
    }else{it}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:latin-serif.slice(0,3)+zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){oni-figures(oni-run-in-headings(s("body"),levels:(3,)),translated:(image:[Fig.],table:[Table]),layout:figure-layout)}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:9pt,font:zh-kai)}
  if has(s("bibliography")){
    v(8pt)
    row([参考文献],font:zh-sans,bold:true,size:10.5pt,a:center,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:7pt,hanging-indent:2em)
  }
  if has(s("appendix")){
    set heading(numbering:none)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[附图])
    show figure.where(kind:table):set figure(supplement:[附表])
    oni-figures(oni-run-in-headings(s("appendix"),levels:(3,)),translated:(image:[Supplemental Fig.],table:[Supplemental Table]),layout:figure-layout)
  }
}
