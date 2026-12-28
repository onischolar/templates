#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]), layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:zh-strong,size:9pt,weight:"bold",top-edge:9pt)
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    if p.above{p.words;caps;align(center,p.body)}
    else{align(center,p.body);caps}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(font:zh-serif,size:8pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[　]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(width:210mm,height:297mm,margin:(x:23mm,y:24mm),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:if has(slot("body")){2}else{1})
  set columns(gutter:23pt)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,gap:2.5pt,pitch:14.5pt,inset:0pt,weight:"regular")=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let front={
    row(meta.title,fs:21pt,face:zh-sans,where:center,gap:8pt,pitch:28pt)
    if has(names()){row(names(),fs:11pt,face:zh-strong,where:center,pitch:16pt)}
    if has(address()){row([（#address()）],fs:10pt,where:center,pitch:15pt)}
    if has(slot("abstract")){row([#strong[内容摘要：]#slot("abstract")],fs:9.5pt,pitch:14pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:9.5pt)}
    if has(get("clc")) or has(get("document_code")){
      row([#if has(get("clc")){[#strong[中图分类号：]#get("clc")　]}#if has(get("document_code")){[#strong[文献标识码：]#get("document_code")]}],fs:9.5pt)
    }
  }
  let funding=if not meta.is_blind and has(get("funding")){[基金课题：#get("funding")]}
  let funding-row=if has(funding){block(width:100%,above:5pt,below:0pt,{
    line(length:100%,stroke:.5pt)
    row(funding,fs:9pt,pitch:13pt,gap:2pt,inset:6pt)
  })}
  context{
    if not has(slot("body")){
      front
      if has(funding-row){funding-row}
    }else if measure(front,width:164mm).height>580pt or measure(funding-row,width:164mm).height>120pt{
      set page(..frame,columns:1)
      front
      if has(funding-row){funding-row}
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,front)
      if has(funding-row){place(bottom,scope:"parent",float:true,clearance:5pt,funding-row)}
    }
  }
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let heading-number(..numbers)={
    let ns=numbers.pos()
    if ns.len()==1{[]}
    else if ns.len()==2{numbering("（一）",ns.last())}
    else if ns.len()==3{numbering("1.",ns.last())}
    else{numbering("（1）",ns.last())}
  }
  set heading(numbering:heading-number)
  show heading:set text(font:zh-serif,size:11pt,top-edge:11pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,top-edge:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:7pt,below:5.25pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,stroke:.4pt,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(slot("body")){slot("body")}
  if not meta.is_blind and has(slot("acknowledgements")){row([（致谢：#slot("acknowledgements")）],fs:10.5pt,pitch:15pt)}
  if has(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:6pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献：])
    let manual=slot("bib_manual")
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }
  let en-tail={
    if has(get("title_en")){row(get("title_en"),fs:12pt,face:latin-serif,where:center,pitch:17pt,weight:"bold")}
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],fs:10pt,face:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10pt,face:latin-serif)}
  }
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    en-tail
  }
  if not meta.is_blind{
    if has(get("author_bio")) or has(slot("biography")){
      block(width:100%,above:7pt,below:5pt,{
        line(length:100%,stroke:.5pt)
        row([#strong[作者简介：]#if has(get("author_bio")){get("author_bio")}#if has(get("author_bio")) and has(slot("biography")){linebreak()}#slot("biography")],fs:9pt,pitch:14pt)
        line(length:100%,stroke:.5pt)
      })
    }
    if has(get("contact")){row([#strong[通信地址：]#get("contact")],fs:9pt)}
    if has(get("phone")){row([#strong[联系电话：]#get("phone")],fs:9pt)}
    let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
    if emails.len()>0{row([#strong[电子邮箱：]#emails.join("；")],fs:9pt)}
  }
}
