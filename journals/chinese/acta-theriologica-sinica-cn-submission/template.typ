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
  let cofirst=g("cofirst_names").split("，").filter(has)
  let byline(a,en:false)={
    let n=if en{a.at("name_en",default:"")}else{a.name}
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(v=>v==u)+1))
    [#n#if units.len()>1 and ns.len()>0{super(ns.join(","))}
      #if a.name in cofirst{super("#")}
      #if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,top:23mm,bottom:26mm),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7pt,spacing:7pt)
  let row(c,fs:10.5pt,pitch:17.5pt,font:zh-serif,weight:"regular",where:left,style:"normal")=block(width:100%,{
    set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight,style:style)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  row(meta.title,fs:19.6pt,pitch:26.5pt,font:zh-strong,where:center)
  if authors.len()>0{row(authors.map(a=>byline(a)).join("　"),fs:14.7pt,pitch:21pt,where:center)}
  if units.len()>0{row(units.enumerate().map(((i,u))=>[（#if units.len()>1{[#(i+1) ]}#u）]).join(""),
    fs:9pt,pitch:14.5pt,where:center)}
  if has(s("abstract")){row([#text(font:zh-strong)[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if has(g("classification")) or has(g("document_code")){
    row([#if has(g("classification")){[#text(font:zh-strong)[中图分类号：]#g("classification")]}
      #if has(g("document_code")){[　　#text(font:zh-strong)[文献标识码：]#g("document_code")]}],fs:9pt,pitch:14.5pt)
  }
  if has(g("title_en")){
    v(8pt)
    row(g("title_en"),fs:13.72pt,pitch:19.6pt,font:latin-serif,weight:"bold",where:left)
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{row(ea.map(a=>byline(a,en:true)).join(", "),fs:11.76pt,pitch:17pt,font:latin-serif)}
  let eu=units.enumerate().filter(((i,u))=>has(unit-en(u))).map(((i,u))=>[
    (#if units.len()>1{[#(i+1) ]}#unit-en(u))])
  if eu.len()>0{row(eu.join(linebreak()),fs:9pt,pitch:14.5pt,font:latin-serif,style:"italic")}
  let contact=if has(g("corresponding")){g("corresponding")}else{
    authors.filter(a=>a.at("corresponding",default:false)).map(a=>[
      #a.name#if has(a.at("email",default:none)){[，E-mail: #a.email]}
    ]).join("；")
  }
  if named and (has(g("funding")) or has(g("author_bio")) or has(contact) or cofirst.len()>0){
    place(bottom,float:true,clearance:12pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if has(g("funding")){row([基金项目：#g("funding")],fs:9pt,pitch:13pt)}
      if has(g("author_bio")){row([作者简介：#g("author_bio")],fs:9pt,pitch:13pt)}
      if cofirst.len()>0{row([\# 共同第一作者],fs:9pt,pitch:13pt)}
      if has(contact){row([\* 通信作者，Corresponding authors：#contact],fs:9pt,pitch:13pt)}
    }))
  }
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(10pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:7pt,below:7pt)
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(clearance:12pt,gap:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  set figure(gap:5pt)
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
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
  {
    // Native continuous manuscript line numbers, only in the main text.
    set par.line(numbering:n=>text(size:9pt,str(n)),number-clearance:12pt)
    show figure:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    show raw:set par.line(numbering:none)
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
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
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
    let plain(c)={
      if c.has("text"){c.text}
      else if c.has("children"){c.children.map(plain).join("")}
      else if c.has("body"){plain(c.body)}
      else{""}
    }
    let manual-order=g("reference_order").split(" ").filter(has)
    set text(size:9pt)
    set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      if slots.bib_entries.any(e=>e.label!=none){
        let numeric=slots.bib_entries.map(e=>{
          let c=ov.at(e.key,default:e.body)
          if e.lang=="zh" and has(tr.at(e.key,default:none)){
            c=[#c#linebreak()#text(font:latin-serif,tr.at(e.key))]
          }
          e.insert("body",c)
          e
        })
        oni-bib-default(mode:"hanging",entries:numeric,leading:5pt,entry-spacing:5pt)
      }else{
        let all=slots.bib_entries.sorted(key:e=>e.order)
        let is-chinese(e)=e.lang=="zh"
        let zh=all.filter(is-chinese)
        let en=all.filter(e=>not is-chinese(e)).map(e=>(
          key:lower(ov.at(e.key,default:plain(e.body))),
          content:[#par(ov.at(e.key,default:e.body))#if e.target!=none{label(e.target)}]
        ))
        for e in zh{
          if has(tr.at(e.key,default:none)){
            en.push((key:lower(tr.at(e.key)),content:par(text(font:latin-serif,tr.at(e.key)))))
          }
        }
        for e in en.sorted(key:e=>e.key){e.content}
        let sorted=if manual-order.len()>0{
          zh.sorted(key:e=>{
            let i=manual-order.position(x=>x==e.key)
            if i==none{manual-order.len()+e.order}else{i}
          })
        }else{zh}
        for e in sorted{[#par(ov.at(e.key,default:e.body))#if e.target!=none{label(e.target)}]}
      }
    }else{render-bib(slots.bibliography,size:9pt,leading:5pt)}
  }
}
