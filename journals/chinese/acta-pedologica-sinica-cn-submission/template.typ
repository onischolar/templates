#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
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
    #if a.at("corresponding",default:false){super("†")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:83pt,bottom:76pt),
    numbering:"1",number-align:center+bottom,footer-descent:30%)
  set text(font:zh-serif,lang:"zh",size:10.56pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.04pt,spacing:5.04pt)
  let row(c,fs:9pt,pitch:15.6pt,font:zh-serif,where:left,weight:"regular",style:"normal")=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  row([#meta.title#if named and has(g("funding")){super("*")}],fs:18pt,pitch:30pt,font:zh-strong)
  if authors.len()>0{
    v(12pt)
    row(authors.map(a=>aname(a)).join("，"),fs:14.04pt,pitch:20pt,font:zh-strong)
    if units.len()>0{
      row([（#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；")）],
        fs:7.56pt,pitch:12pt)
    }
  }
  v(14pt)
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘 要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
  if has(g("classification")) or has(g("document_code")){
    row([#if has(g("classification")){[#text(font:zh-strong)[中图分类号：]#g("classification")]}
      #if has(g("document_code")){[　　#text(font:zh-strong)[文献标志码：]#g("document_code")]}])
  }
  if has(g("title_en")){
    v(14pt)
    row(g("title_en"),fs:12pt,pitch:15.6pt,font:latin-serif,weight:"bold")
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{
    v(10pt)
    row(ea.map(a=>aname(a,en:true)).join(", "),fs:9.96pt,pitch:15.6pt,font:latin-serif)
  }
  if units.any(u=>has(unit-en(u))){
    row([(#units.enumerate().filter(((i,u))=>has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#unit-en(u)]).join("; "))],fs:8.04pt,
      pitch:15.6pt,font:latin-serif,style:"italic")
  }
  let contact=if has(g("corresponding")){g("corresponding")}else{
    authors.filter(a=>a.at("corresponding",default:false)).map(a=>[
      #a.name#if has(a.at("email",default:none)){[，Email: #a.email]}
    ]).join("；")
  }
  if named and (has(g("funding")) or has(g("funding_en")) or has(contact) or has(g("author_bio"))){
    place(bottom,float:true,clearance:12pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if has(g("funding")) or has(g("funding_en")){
        row([\* #g("funding") #g("funding_en")],fs:8.04pt,pitch:12pt)
      }
      if has(contact){row([† 通信作者：#contact],fs:8.04pt,pitch:12pt)}
      if has(g("author_bio")){row([作者简介：#g("author_bio")],fs:8.04pt,pitch:12pt)}
    }))
  }
  if has(s("abstract-en")){
    v(16pt)
    row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(12pt)
  set heading(numbering:"1.1.1")
  show heading.where(level:1):set text(font:zh-strong,size:14.04pt,weight:"bold")
  show heading.where(level:1):set block(sticky:true,above:15.6pt,below:9pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.56pt,weight:"bold")
  show heading.where(level:2):set block(sticky:true,above:8pt,below:5.04pt)
  show heading.where(level:3):set text(font:zh-strong,size:10.56pt,weight:"regular")
  show heading.where(level:3):set block(sticky:true,above:8pt,below:5.04pt)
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
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,size:8.04pt)[Fig. #numbering(c.numbering,..c.counter.get()) #t.body])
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
          context align(center,text(font:latin-serif,size:8.04pt)[Table #numbering(c.numbering,..c.counter.get()) #it.body])
        }
        parts.last()
      }
    }))
    f
  }
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献（References）],fs:10.56pt,font:zh-strong,weight:"bold"))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let q=ln.split("=")
        if q.len()>1 and q.first()!=""{a.insert(q.first(),q.slice(1).join("="))}
      }
      a
    }
    let tr=lines("translated_refs")
    let ov=lines("reference_override")
    set text(size:7.56pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        let original=if has(ov.at(e.key,default:none)){ov.at(e.key)}else{e.body}
        grid(columns:(2em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},{
            if has(tr.at(e.key,default:none)){
              [#text(font:latin-serif)[#tr.at(e.key)] #text(font:zh-serif)[\[#original\]]
              #if e.target!=none{label(e.target)}]
            }else{[#par(original)#if e.target!=none{label(e.target)}]}
          })
      }
    }else{render-bib(slots.bibliography,size:7.56pt,leading:5.5pt)}
  }
}
