#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all-units.dedup(key:u=>u.name)
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let en-unit(u)=all-units.find(a=>a.name==u.name and has(a.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>[
    #if en{a.name_en}else{a.name}#if ids(a).len()>0{super(ids(a).join(","))}
  ]).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #(i+1). #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let notes=()
  if authors.len()>0{
    let dates=(("received","收稿日期"),("revised","修回日期"),("accepted","接受日期")).filter(((k,_))=>has(get(k))).map(((k,label))=>[#label：#get(k)])
    if dates.len()>0{notes.push(dates.join([，]))}
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
    if has(get("corresponding")){notes.push([通讯作者：#get("corresponding")])}
    for a in authors{
      if has(a.at("email",default:"")){notes.push([#a.name　E-mail：#a.email])}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:8pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let row(c,fs:10.5pt,face:zh-serif,where:left,weight:"regular",gap:3pt)=block(width:100%,above:gap,below:gap,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:fs/2,spacing:fs/2,justify:where==left)
    align(where,c)
  })
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>"",notes.join(linebreak()))}],fs:16pt,face:zh-strong,where:center,weight:"bold",gap:7pt)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(),where:center)}
  if units.len()>0{row([（#addresses()）],where:center)}
  if has(slot("abstract")){row([#strong[摘要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("classification")) or has(get("document_code")){
    row([
      #if has(get("classification")){[#strong[中图分类号：]#get("classification")]}
      #if has(get("document_code")){[　#strong[文献标志码：]#get("document_code")]}
    ])
  }
  if has(get("title_en")){row(get("title_en"),fs:16pt,face:latin-serif,where:center,weight:"bold",gap:7pt)}
  if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),face:latin-serif,where:center)}
  if units.any(u=>en-unit(u)!=none){row([(#addresses(en:true))],face:latin-serif,where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
  let number-heading(..nums)={
    let a=nums.pos()
    if a.len() < 4{a.map(str).join(".")}else{[（#a.last()）]}
  }
  set heading(numbering:number-heading)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>if h.level==4{align(left,block(inset:(left:2em),h))}else{align(left,h)}
  show heading.where(level:1):h=>context{
    let first=query(heading.where(level:1)).first(default:none)
    if h.body==[引言] and first!=none and h.location()==first.location(){counter(heading).update(0)}else{h}
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if has(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10.5pt)}
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(sticky:true,above:6pt,below:5pt,text(size:10.5pt,weight:"bold")[参考文献：])
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      set text(size:10.5pt,top-edge:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5.25pt,spacing:5.25pt,justify:false)
      slot("bib_manual")
    }
    else{render-bib(slot("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)}
  }
}
