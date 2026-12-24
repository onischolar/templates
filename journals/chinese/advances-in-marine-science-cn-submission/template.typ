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
    [#name#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let units(en:false)=names.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u)))
    .map(((i,u))=>[
      #[#(i+1). ]#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:32mm,bottom:30mm),numbering:"1 / 1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.7pt,spacing:5.7pt,justify:true)
  let row(c,size:11pt,pitch:17pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,pitch:23pt,font:zh-strong,weight:"bold",where:center)
  if named{
    if authors.len()>0{row(authors.map(a=>author(a)).join("，"),size:12pt,font:zh-kai,where:center)}
    if names.len()>0{row([（#units()）],where:center,size:9pt,pitch:16.2pt)}
  }
  v(7pt)
  if has(s("abstract")){row([#text(font:zh-strong)[摘　要：]#s("abstract")],size:9pt,pitch:16.2pt,font:zh-fangsong)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:16.2pt,font:zh-fangsong)}
  if has(g("classification")){row([#strong[中图分类号：]#g("classification")],size:9pt,pitch:16.2pt)}
  if named{
    let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
    if has(g("funding")) or has(g("author_bio")) or has(g("correspondence")) or emails.len()>0{
      place(bottom,float:true,block(width:100%,{
        line(length:28%,stroke:.5pt)
        if has(g("funding")){row([资助项目：#g("funding")],size:9pt,pitch:14pt)}
        if has(g("author_bio")){row([作者简介：#g("author_bio")],size:9pt,pitch:14pt)}
        if has(g("correspondence")){row([\*通信作者：#g("correspondence")],size:9pt,pitch:14pt)}
        if emails.len()>0{row([E-mail：#emails.join("；")],size:9pt,pitch:14pt)}
      }))
    }
  }
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",..nums.pos())#h(1em)],supplement:none)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-fangsong,size:10.5pt,weight:"regular")
  show heading:set block(sticky:true,above:6pt,below:6pt)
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
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){
    heading(numbering:none)[附录 A]
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[A#numbering("1.1.1",..ns.pos())])
    set par(first-line-indent:0pt,justify:false,leading:13.8pt,spacing:8.1pt)
    s("appendix")
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献 (References)：],size:12pt,font:zh-strong,weight:"bold"))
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
    let order=g("reference_order").split(" ").filter(has)
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:7.2pt,spacing:7.2pt)
    if slots.bib_entries.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:7.2pt)
      let all=slots.bib_entries.sorted(key:e=>e.order)
      let grouped=all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh")
      if order.len()>0{
        grouped=grouped.sorted(key:e=>{let i=order.position(x=>x==e.key);(if e.lang=="zh"{0}else{1000000})+(if i==none{order.len()+e.order}else{i})})
      }
      let entries=grouped.map(e=>{
        let c=ov.at(e.key,default:e.body)
        if tr.keys().contains(e.key) and has(tr.at(e.key)){c=[#c#linebreak()#text(font:latin-serif,tr.at(e.key))]}
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:7.2pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:7.2pt)}
  }
  {
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if has(g("title_en")) or ea.len()>0 or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
      v(12pt)
      block(sticky:true,{
        if has(g("title_en")){
          row(g("title_en"),size:14pt,pitch:20pt,font:latin-serif,weight:"bold",where:center)
        }
        if ea.len()>0{row(ea.map(a=>author(a,en:true)).join(", "),font:latin-serif,where:center)}
        if names.any(u=>has(en-unit(u))){
          row(emph([(#units(en:true))]),font:latin-serif,size:9pt,where:center)
        }
      })
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9pt,pitch:16.2pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:16.2pt)}
    }
  }
}
