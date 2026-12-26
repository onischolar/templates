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
  set page(paper:"a4",margin:25mm,
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let row(c,fs:10.5pt,pitch:17pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  if named and (authors.len()>0 or ("funding","author_bio","contact").any(k=>has(g(k)))){
    row(meta.title,fs:16pt,pitch:22pt,font:zh-strong,weight:"bold",where:center)
    if authors.len()>0{row(authors.map(a=>aname(a)).join("，"),where:center)}
    if units.len()>0{row([（#unitline()）],fs:9pt,where:center)}
    if has(g("title_en")){
      row(g("title_en"),font:latin-serif,fs:14pt,pitch:19pt,weight:"bold",where:center)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,where:center)}
    if units.any(u=>has(unit-en(u))){
      row([(#unitline(en:true))],font:latin-serif,fs:9pt,where:center)
    }
    if has(g("funding")){row([基金项目：#g("funding")])}
    if has(g("author_bio")){row([作者简介：#g("author_bio")])}
    if has(g("contact")){row([联系方式：#g("contact")])}
    for a in authors{
      if has(a.at("email",default:none)){row([#a.name：#a.email])}
    }
    pagebreak()
  }
  if has(g("article_type")){row(g("article_type"),font:zh-strong)}
  v(6pt)
  row(meta.title,fs:16pt,pitch:22pt,font:zh-strong,weight:"bold",where:center)
  v(6pt)
  if has(s("abstract")){row([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-serif,fs:10pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-serif,fs:10pt)}
  if has(g("classification")){row([中图分类号：#g("classification")],fs:10pt)}
  if has(g("title_en")){
    v(10pt)
    row(g("title_en"),font:latin-serif,fs:14pt,pitch:19pt,weight:"bold",where:center)
  }
  if has(s("abstract-en")){
    v(6pt)
    row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",..nums.pos())#h(1em)],supplement:none)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:13pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:11pt,weight:"bold")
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
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献（References）],fs:12pt,font:zh-strong,where:center))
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
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      if slots.bib_entries.any(e=>e.label!=none){
        let numeric=slots.bib_entries.map(e=>{
          if has(ov.at(e.key,default:none)){
            e.insert("body",ov.at(e.key))
          }
          e
        })
        oni-bib-default(mode:"hanging",entries:numeric,leading:4pt,entry-spacing:4pt)
      }else{
        let plain(c)={
          if c.has("text"){c.text}
          else if c.has("children"){c.children.map(plain).join("")}
          else if c.has("body"){plain(c.body)}
          else{""}
        }
        let manual-order=g("reference_order").split(" ").filter(has)
        let all=slots.bib_entries.sorted(key:e=>e.order)
        let sort-key(e)=lower(ov.at(e.key,default:plain(e.body)))
        let ordered=all.sorted(key:e=>sort-key(e))
        if manual-order.len()>0{
          ordered=ordered.sorted(key:e=>{
            let i=manual-order.position(x=>x==e.key)
            if i==none{manual-order.len()+ordered.position(x=>x.key==e.key)}else{i}
          })
        }
        set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt)
        for e in ordered{
          [#par(if has(ov.at(e.key,default:none)){ov.at(e.key)}
            else{e.body})#if e.target!=none{label(e.target)}]
        }
      }
    }else{render-bib(slots.bibliography,size:9pt,leading:4pt)}
  }
}
