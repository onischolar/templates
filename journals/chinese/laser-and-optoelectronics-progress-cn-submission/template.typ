#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let names=affs.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let author(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in names).dedup()
      .map(u=>str(names.position(x=>x==u)+1))
    [#name#if names.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let units(en:false)=names.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u)))
    .map(((i,u))=>[
      #if names.len()>1{[#(i+1). ]}#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt),
    numbering:if has(g("article_number")){(..ns)=>[#g("article_number")⁃#ns.pos().first()]}else{none},number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:10.56pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.84pt,spacing:12.84pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,pitch:31.2pt,font:zh-serif,weight:"bold",where:center)
  if named{
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:10.56pt,pitch:17.9pt,font:zh-serif,where:center)}
    for (i,u) in names.enumerate(){row([#if names.len()>1{super(str(i+1));h(.3em)}#u],where:center,size:10.56pt,pitch:17.9pt)}
  }
  v(7pt)
  block(width:100%,{
    if has(s("abstract")){
      row([#text(font:zh-strong)[摘　要：]#s("abstract")],size:10.56pt,pitch:15.6pt,font:zh-serif)
    }
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:10.56pt,pitch:15.6pt,font:zh-serif)
    }
    if ("classification","document_code","doi").any(k=>has(g(k))){
      row([
        #if has(g("classification")){[中图分类号：#g("classification")　]}
        #if has(g("document_code")){[文献标识码：#g("document_code")　]}
        #if has(g("doi")){[doi: #g("doi")]}
      ],size:10.56pt,pitch:15.6pt)
    }
  })
  let english-heading()={
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if has(g("title_en")){row(g("title_en"),size:14pt,pitch:31.2pt,font:latin-serif,weight:"bold",where:center)}
    if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10.56pt,pitch:17.9pt,where:center)}
    for (i,u) in names.enumerate().filter(((i,u))=>has(en-unit(u))){
      row([#if names.len()>1{super(str(i+1));h(.3em)}#emph(en-unit(u))],font:latin-serif,size:10.56pt,pitch:17.9pt,where:center)
    }
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    v(10pt)
    english-heading()
    if has(s("abstract-en")){row([#strong[Abstract] #s("abstract-en")],font:latin-serif,size:10.56pt,pitch:15.6pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.56pt,pitch:15.6pt)}
  }
  if named{
    let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
    if has(g("funding")) or has(g("correspondence")) or has(g("received")) or has(g("accepted")) or emails.len()>0{
      place(bottom,float:true,block(width:100%,{
        line(length:28%,stroke:.5pt)
        if has(g("funding")){row([基金项目：#g("funding")],size:9pt,pitch:13pt)}
        if has(g("correspondence")){row([通讯作者：#g("correspondence")],size:9pt,pitch:13pt)}
        if emails.len()>0{row([E-mail：#emails.join("；")],size:9pt,pitch:13pt)}
        if has(g("received")) or has(g("accepted")){
          row([#if has(g("received")){[收稿日期：#g("received")；]}
          #if has(g("accepted")){[录用日期：#g("accepted")]}],size:9pt,pitch:13pt)
        }
      }))
    }
  }
  if has(s("body")) and (has(s("abstract")) or has(s("abstract-en"))){place.flush();pagebreak(weak:true)}
  set heading(numbering:"1.1.1",supplement:none)
  show heading.where(level:1):set text(font:zh-serif,size:15.96pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.56pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:9.71pt)
  show heading:set block(sticky:true,above:12.84pt,below:12.84pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote(numbering:n=>{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{
      all.slice(0,n).filter(f=>f.location().page()==current.location().page()).len()
    }
    if i<=20{str.from-unicode(0x245f+i)}else{str(i)}
  })
  set footnote.entry(clearance:12pt,gap:3pt,indent:0pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],size:12pt,font:zh-strong,weight:"bold"))
    let mapping(k)={
      let result=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{result.insert(parts.first(),parts.slice(1).join("="))}
      }
      result
    }
    let ov=mapping("reference_override")
    let tr=mapping("translated_refs")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
    if slots.bib_entries.len()>0 and (ov.len()>0 or tr.len()>0){
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:6.6pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        if tr.keys().contains(e.key) and has(tr.at(e.key)){c=[#c#linebreak()#text(font:latin-serif,tr.at(e.key))]}
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:6.6pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:6.6pt)}
  }
  if has(s("long-abstract-en")){
    pagebreak(weak:true)
    english-heading()
    row([Abstract],font:latin-serif,size:10.56pt,pitch:15.6pt,weight:"bold")
    set text(font:latin-serif,size:9pt,lang:"en")
    set par(first-line-indent:1em,leading:6.6pt,spacing:6.6pt)
    s("long-abstract-en")
    if meta.keywords_en_list.len()>0{row([#strong[Key words] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.56pt,pitch:15.6pt)}
  }
}
