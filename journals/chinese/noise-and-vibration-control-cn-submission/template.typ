#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let aname(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}]
  }
  let unitline(en:false)=units.enumerate()
    .filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#if en{unit-en(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let geo=(paper:"a4",margin:(x:54pt,y:72pt))
  set page(..geo,columns:2,numbering:"1",number-align:center+bottom,footer-descent:25%)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
  let row(c,fs:10.5pt,pitch:17pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,fs:18pt,pitch:24pt,font:zh-strong,weight:"bold",where:center)
    if authors.len()>0{row(authors.map(a=>aname(a)).join("，"),font:zh-kai,fs:12pt,pitch:15.6pt,where:center)}
    if units.len()>0{row([（#unitline()）],fs:9pt,pitch:15.6pt,where:center)}
    v(3pt)
    if has(s("abstract")){
      row([#text(font:zh-strong)[摘 要：]#s("abstract")],font:zh-fangsong,fs:9pt,pitch:15.6pt)
    }
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-fangsong,fs:9pt,pitch:15.6pt)}
    if has(g("classification")) or has(g("document_code")){row([#if has(g("classification")){[#strong[中图分类号：]#g("classification")]}#if has(g("document_code")){h(1.5em);[#strong[文献标识码：]#g("document_code")]}],fs:9pt,pitch:15.6pt)}
    if has(g("title_en")){
      v(10pt)
      row(g("title_en"),font:latin-serif,fs:14pt,pitch:20pt,weight:"bold",where:center)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,fs:10.5pt,pitch:15.6pt,style:"italic",where:center)}
    if units.any(u=>has(unit-en(u))){
      row([(#unitline(en:true))],font:latin-serif,fs:9pt,pitch:15.6pt,where:center)
    }
    if has(s("abstract-en")){
      v(6pt)
      row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:9pt,pitch:15.6pt)
    }
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:9pt,pitch:15.6pt)}
  }
  context{
    if measure(front,width:487pt).height>645pt{set page(..geo,columns:1);front;pagebreak(weak:true)}
    else{place(top,scope:"parent",float:true,clearance:7pt,front)}
  }
  let body=s("body")
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..nums)=>{
    let d=nums.pos()
    let n=d.first()-if intro{1}else{0}
    if n==0{none}
    else{[#numbering("1.1.1",n,..d.slice(1))#h(.8em)]}
  },supplement:none)
  show heading:h=>if intro and h.depth==1 and h.body==first.body{[]}else{h}
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set block(sticky:true,above:6pt,below:5.1pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  body
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:14pt,font:zh-strong,weight:"regular"))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let ov=lines("reference_override")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:4pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:4pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:4pt)}

  }
  if named and ("funding","author_bio","correspondence","contact").any(k=>has(g(k))){
    row([作者简介],fs:14pt,pitch:20pt,font:zh-strong)
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("correspondence","通信作者："),("contact","联系方式：")){
      if has(g(key)){row([#strong(label)#g(key)],fs:10.5pt,pitch:15.6pt)}
    }
  }

}
