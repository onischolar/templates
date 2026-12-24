#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(a=>a.name).filter(has).dedup()
  let unit-en(u)={
    let a=raw.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let aname(a,en:false)={
    let nm=if en{a.at("name_en",default:"")}else{a.name}
    let unique=a.affiliation_list.map(x=>x.name).filter(u=>u in units).dedup()
    let ns=unique.map(u=>str(units.position(x=>x==u)+1))
    [#nm#if ns.len()>0 and units.len()>1 {super(ns.join(", "))}
    #if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,
    numbering:"1",number-align:center+bottom,footer-descent:30%)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7pt,spacing:7pt)
  let row(c,fs:9pt,pitch:14pt,font:zh-serif,where:left,weight:"regular",style:"normal")=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  row(meta.title,fs:16pt,pitch:24pt,font:zh-strong,where:center)
  if authors.len()>0{
    row(authors.map(a=>aname(a)).join("，  "),fs:12pt,pitch:17.5pt,font:zh-kai,where:center)
    if units.len()>0{
      row([（#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；")）],
        fs:9pt,pitch:14pt,where:center)
    }
  }
  v(8pt)
  if has(s("abstract")){row([#text(font:zh-strong)[摘  要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if has(g("document_code")){row([#text(font:zh-strong)[文献标志码：]#g("document_code")])}
  if has(g("title_en")){
    v(10pt)
    row(g("title_en"),fs:16pt,pitch:22pt,font:latin-serif,weight:"bold",where:center)
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{
    row(ea.map(a=>aname(a,en:true)).join(",  "),fs:12pt,pitch:17.5pt,font:latin-serif,where:center)
  }
  if units.any(u=>has(unit-en(u))){
    row([(#units.enumerate().filter(((i,u))=>has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#unit-en(u)]).join("; "))],fs:9pt,
      pitch:14pt,font:latin-serif,where:center)
  }
  let contact=if has(g("corresponding")){g("corresponding")}else{
    authors.filter(a=>a.at("corresponding",default:false)).map(a=>[
      #a.name#if has(a.at("email",default:none)){[，Email: #a.email]}
    ]).join("；")
  }
  if named and (has(g("funding")) or has(contact) or has(g("author_bio"))){
    place(bottom,float:true,clearance:12pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if has(g("funding")){
        row([#text(font:zh-strong)[基金项目：]#g("funding")],fs:9pt,pitch:13pt)
      }
      if has(contact){row([#text(font:zh-strong)[通信作者：]#contact],fs:9pt,pitch:13pt)}
      if has(g("author_bio")){row([#text(font:zh-strong)[作者简介：]#g("author_bio")],fs:9pt,pitch:13pt)}
    }))
  }
  if has(s("abstract-en")){
    v(9pt)
    row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(9pt)
  set heading(numbering:(..ns)=>[#numbering("1.1.1",..ns.pos())#h(1.5em)],supplement:none)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-kai,size:14pt,weight:"regular")
  show heading.where(level:1):set block(sticky:true,above:17.5pt,below:17.5pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:2):set block(sticky:true,above:7pt,below:7pt)
  show heading.where(level:3):set block(sticky:true,above:7pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8.04pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,size:9pt,weight:"bold")[Fig. #numbering(c.numbering,..c.counter.get()) #t.body])
        parbreak()
      }
      align(center,c)
    }
    f
  }
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show figure.caption.where(position:top):c=>block(width:100%,sticky:true,align(center,{
      c
      if bilingual{
        show block.where(above:.35em):it=>if it.body.func()!=align{
          context align(center,text(font:latin-serif,size:9pt,weight:"bold")[Table #numbering(c.numbering,..c.counter.get()) #it.body])
        }
        parts.last()
      }
    }))
    f
  }
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and has(s("acknowledgements")){v(17.5pt);text(font:zh-kai,s("acknowledgements"))}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献：],fs:9pt,font:zh-strong,weight:"bold"))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let q=ln.split("=")
        if q.len()>1 and q.first()!=""{a.insert(q.first(),q.slice(1).join("="))}
      }
      a
    }
    let ov=lines("reference_override")
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      slots.at("bib_manual",default:none)
      let entries=slots.bib_entries.enumerate().map(((i,e))=>{
        if has(ov.at(e.key,default:none)){
          if e.label==none{e.insert("label",[\[#(i+1)\]])}
          e.insert("body",ov.at(e.key))
        }
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:7.5pt,leading:5.5pt)
    }else{render-bib(slots.bibliography,size:7.5pt,leading:5.5pt)}
  }
}
