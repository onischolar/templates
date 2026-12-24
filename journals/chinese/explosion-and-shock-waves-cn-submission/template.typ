#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
  set page(paper:"a4",margin:(top:30.2mm,bottom:25.8mm,x:23.5mm),
    numbering:"1",number-align:center+bottom,footer-descent:72%)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.35pt,spacing:5.35pt)
  let row(c,fs:10.5pt,pitch:15.85pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  if has(g("manuscript_number")){row([稿号：#g("manuscript_number")],fs:9pt)}
  if has(g("highlights")){row([#strong[本文亮点介绍：]#g("highlights")],fs:9pt)}
  v(6pt)
  row([#meta.title#if named and has(g("funding")){super("*")}],fs:22pt,pitch:28pt,font:zh-strong,where:center)
  if authors.len()>0{row(authors.map(a=>aname(a)).join("，"),font:zh-serif,fs:14pt,pitch:22pt,where:center)}
  if units.len()>0{row([（#unitline()）],fs:9pt,where:center)}
  v(6pt)
  if has(s("abstract")){row([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-serif,fs:9pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-serif,fs:9pt)}
  if has(g("classification")) or has(g("discipline_code")) or has(g("document_code")){
    row([#if has(g("classification")){[中图分类号：#g("classification")]}
      #if has(g("discipline_code")){[　国标学科代码：#g("discipline_code")]}
      #if has(g("document_code")){[　文献标识码：#g("document_code")]}],fs:9pt)
  }
  if has(g("title_en")){
    v(10pt)
    row(g("title_en"),font:latin-serif,fs:16pt,pitch:22pt,weight:"bold",where:center)
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,fs:12pt,where:center)}
  if units.any(u=>has(unit-en(u))){
    row([(#unitline(en:true))],font:latin-serif,fs:9pt,style:"italic",where:center)
  }
  if has(s("abstract-en")){
    v(6pt)
    row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:9pt)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:9pt)}
  if named and (has(g("funding")) or has(g("correspondence")) or has(g("author_bio"))){
    place(bottom,float:true,clearance:12pt,block(width:100%,{
      line(length:40%,stroke:.5pt)
      if has(g("funding")){row([基金项目：#g("funding")],fs:9pt,pitch:13pt)}
      if has(g("author_bio")){row([作者简介：#g("author_bio")],fs:9pt,pitch:13pt)}
      if has(g("correspondence")){row([通信作者：#g("correspondence")],fs:9pt,pitch:13pt)}
    }))
  }
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",..nums.pos())#h(1em)],supplement:none)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading:set block(sticky:true,above:5.35pt,below:5.35pt)
  show heading.where(level:1):set block(above:5.35pt + 15.85pt / 2)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif)[Fig. #numbering(c.numbering,..c.counter.get()) #t.body])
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
          context align(center,text(font:latin-serif)[Table #numbering(c.numbering,..c.counter.get()) #it.body])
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
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if named and has(g("contributions")){
    block(sticky:true,row([作者贡献声明],font:zh-strong,weight:"bold"))
    row(g("contributions"))
  }
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:14pt,font:zh-strong))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let tr=lines("translated_refs")
    let ov=lines("reference_override")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(2em,1fr),column-gutter:3pt,align:left+top,
          if e.label!=none{e.label}else{[]},{
            [#par(ov.at(e.key,default:e.body))#if e.target!=none{label(e.target)}]
            if has(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
          })
      }
    }else{render-bib(slots.bibliography,size:9pt,leading:4pt)}
  }
}
