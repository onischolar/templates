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
    let mark=g("corresponding_names").split(";")
    let tags=numbers+if a.name in mark{("*",)}else{()}
    [#name#if tags.len()>0{super(tags.join(","))}]
  }
  let unitline(en:false)=units.enumerate()
    .filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#if en{unit-en(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:54pt,right:54pt,top:72pt,bottom:72pt),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.5pt,spacing:6.5pt)
  let row(c,fs:10.5pt,pitch:17pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  v(6pt)
  row(meta.title,fs:22pt,pitch:29pt,font:zh-serif,weight:"bold",where:center)
  if authors.len()>0{row(authors.map(a=>aname(a)).join("，"),font:zh-fangsong,fs:14pt,pitch:25.4pt,where:left)}
  for (i,u) in units.enumerate(){row([#(i+1) #u],fs:7.5pt,pitch:12.2pt)}
  v(6pt)
  if named and (has(g("funding")) or has(g("author_bio")) or has(g("correspondence")) or has(g("contact"))){
    place(bottom,float:true,block(width:100%,{
      if has(g("funding")){row([#strong[基金项目：]#g("funding")],fs:7.5pt,pitch:11.3pt)}
      if has(g("author_bio")){row([#strong[作者简介：]#g("author_bio")],fs:7.5pt,pitch:11.3pt)}
      if has(g("correspondence")){row([#strong[通信作者简介：]#g("correspondence")],fs:7.5pt,pitch:11.3pt)}
      if has(g("contact")){row([#strong[联系方式：]#g("contact")],fs:7.5pt,pitch:11.3pt)}
    }))
  }
  if has(g("title_en")){
    v(10pt)
    row(g("title_en"),font:latin-serif,fs:12pt,pitch:18pt,weight:"bold",where:left)
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,fs:12pt,pitch:20pt,where:left)}
  for (i,u) in units.enumerate(){
    if has(unit-en(u)){row([#(i+1). #unit-en(u)],font:latin-serif,fs:7.5pt,pitch:12.2pt,style:"italic")}
  }
  if has(s("abstract-en")){
    v(6pt)
    row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:10pt,pitch:15.7pt)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:10pt,pitch:15.7pt)}
  v(8pt)
  if has(s("abstract")){
    row([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-serif,fs:9pt,pitch:14.6pt)
  }
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-serif,fs:9pt,pitch:14.6pt)}
  if has(g("classification")){row([#strong[中图分类号：]#g("classification")],fs:9pt)}
  if has(g("document_code")){row([#strong[文献标志码：]#g("document_code")],fs:9pt,pitch:14.6pt)}
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",nums.pos().first()-1,..nums.pos().slice(1))#h(1em)],supplement:none)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(font:zh-fangsong,size:9pt)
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
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:12pt,font:zh-strong,weight:"bold"))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let ov=lines("reference_override")
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:10.5pt,leading:2.3pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:2.3pt)
    }else{render-bib(slots.bibliography,size:10.5pt,leading:2.3pt)}

  }
}
