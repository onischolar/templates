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
  set page(paper:"a4",margin:(x:25mm,y:30mm),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:4.6pt,spacing:4.6pt)
  let row(c,fs:10.5pt,pitch:15.1pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let fund=named and has(g("funding"))
  let provided-contact=g("correspondence")
  let contact=if has(provided-contact){provided-contact}else{
    authors.filter(a=>a.at("corresponding",default:false)==true and
      has(a.at("email",default:none))).map(a=>[#a.name　#a.email]).join("；")
  }
  let corr=named and has(contact)
  let title=[#meta.title#if fund{super("*")}]
  row(title,fs:16pt,pitch:22pt,font:zh-strong,where:center)
  let name(a,en:false)={
    let base=aname(a,en:en)
    let mark=named and (a.at("corresponding",default:false)==true or
      has(provided-contact) and ((a.name!="" and provided-contact.contains(a.name)) or
        (a.at("email",default:"") not in ("",none) and
          provided-contact.contains(a.email))))
    [#base#if mark{super("**")}]
  }
  if authors.len()>0{
    row(authors.map(a=>name(a)).join("　"),font:zh-fangsong,where:center)
  }
  if units.len()>0{row([（#unitline()）],fs:7.5pt,pitch:12pt,where:center)}
  v(6pt)
  if has(s("abstract")){
    row([#text(font:zh-strong)[摘　要　]#s("abstract")],font:zh-fangsong)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong)[关键词　]#meta.keywords_list.join("　")],font:zh-fangsong)
  }
  if fund or corr{
    place(bottom,float:true,clearance:10pt,block(width:100%,{
      line(length:40%,stroke:.4pt)
      if fund{row([#text("*")　#g("funding")],fs:9pt,pitch:13pt)}
      if corr{row([#text("**")　通信联系人：#contact],fs:9pt,pitch:13pt)}
    }))
  }
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",..nums.pos())#h(1em)],supplement:none)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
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
  show figure.caption:set text(font:zh-strong,size:7.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,weight:"bold")[Fig. #numbering(c.numbering,..c.counter.get()) #t.body])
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
          context align(center,text(font:latin-serif,weight:"bold")[Table #numbering(c.numbering,..c.counter.get()) #it.body])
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
    block(sticky:true,row([参　考　文　献],fs:9pt,font:zh-strong,where:center))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let ov=lines("reference_override")
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(2em,1fr),column-gutter:3pt,align:left+top,
          if e.label!=none{e.label}else{[]},{
            [#par(ov.at(e.key,default:e.body))#if e.target!=none{label(e.target)}]
          })
      }
    }else{render-bib(slots.bibliography,size:7.5pt,leading:4pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    v(12pt)
    if has(g("title_en")){
      row(g("title_en"),font:latin-serif,fs:12pt,pitch:17pt,weight:"bold",where:center)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{
      row(ea.map(a=>name(a,en:true)).join("　"),font:latin-serif,where:center)
    }
    if units.any(u=>has(unit-en(u))){
      row([(#unitline(en:true))],font:latin-serif,fs:7.5pt,pitch:12pt,where:center)
    }
    if has(s("abstract-en")){
      row([#strong[Abstract]　#s("abstract-en")],font:latin-serif)
    }
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords]　#meta.keywords_en_list.join("; ")],font:latin-serif)
    }
  }
}
