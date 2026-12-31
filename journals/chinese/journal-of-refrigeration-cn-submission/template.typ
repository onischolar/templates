#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }
  show:oni-academic-defaults
  let g(k)=meta.at(if meta.is_blind and k=="ai_statement" {"ai_statement_blind"} else {k},default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let a=raw.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let byline(a,en:false)={
    let n=if en{a.at("name_en",default:"")}else{a.name}
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(v=>v==u)+1))
    [#n#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let geom=(paper:"a4",margin:(x:18mm,top:23mm,bottom:26mm))
  set page(..geom,columns:2,numbering:"1",number-align:center+bottom,footer-descent:25%)
  set columns(gutter:20.8pt)
  set text(font:zh-serif,size:10.29pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.8pt,spacing:6.8pt)
  let row(c,fs:8.82pt,pitch:14.34pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let entries=if g("article_type")=="review"{
    (("significance","Significance"),("progress","Progress"),("prospect","Conclusion and Prospect"))
  }else{
    (("objective","Objective"),("methods","Methods"),("results","Results and Discussions"),("conclusions","Conclusions"))
  }
  let title-block=block(width:100%,{
    row(meta.title,fs:17.64pt,pitch:25pt,font:zh-strong,where:center)
    if authors.len()>0{row(authors.map(a=>byline(a)).join("　"),fs:11.76pt,pitch:18pt,font:zh-strong,where:center)}
    if units.len()>0{row([（#units.enumerate().map(((i,u))=>[
      #if units.len()>1{[#(i+1) ]}#u
    ]).join("；")）],font:zh-strong,where:center)}
    if has(s("abstract")){row([#text(font:zh-strong)[摘　要]　#s("abstract")])}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词]　#meta.keywords_list.join("；")])}
    if has(g("classification")) or has(g("document_code")){
      row([#if has(g("classification")){[#text(font:zh-strong)[中图分类号：]#g("classification")]}
        #if has(g("document_code")){[　　#text(font:zh-strong)[文献标识码：]#g("document_code")]}])
    }
    if has(g("title_en")){
      v(8pt)
      row(g("title_en"),fs:13.72pt,pitch:19.3pt,font:latin-serif,weight:"bold",where:center)
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>byline(a,en:true)).join("   "),fs:11.76pt,pitch:17pt,font:latin-serif,where:center)}
    let eu=units.enumerate().filter(((i,u))=>has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1) ]}#unit-en(u)])
    if eu.len()>0{row([(#eu.join("; "))],fs:10.29pt,pitch:15pt,font:latin-serif,where:center)}
  })
  let fields=entries.filter(((k,t))=>has(s("abstract-en-"+k))).map(((k,t))=>
    row([#strong(t) #s("abstract-en-"+k)],font:latin-serif))
  let summary-end=block(width:100%,{
    let other=if g("article_type")=="review"{("objective","methods","results","conclusions")}else{("significance","progress","prospect")}
    if other.any(k=>has(s("abstract-en-"+k))){
      row([另填的英文结构摘要栏目不属于当前论文类型，原稿内容仍保留；请在稿件设置中选择对应论文类型，或合并至当前类型的摘要栏目。])
    }
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords] #meta.keywords_en_list.join("; ")],font:latin-serif)
    }
    if has(s("graphical-abstract")){
      show figure.where(kind:image):set figure(numbering:none,supplement:none)
      row([#strong[图文摘要] #s("graphical-abstract")])
    }
  })
  let front=block(width:100%,{
    title-block
    if fields.len()>0{
      row(strong[Abstract],font:latin-serif)
      fields.join()
    }else if has(s("abstract-en")){row([#strong[Abstract] #s("abstract-en")],font:latin-serif)}
    summary-end
  })
  let funding=if named and (has(g("national_funding")) or has(g("national_funding_en"))){
    block(width:100%,{
      line(length:35%,stroke:.5pt)
      if has(g("national_funding")){row([#strong[基金项目：]#g("national_funding")])}
      if has(g("national_funding_en")){row(g("national_funding_en"),font:latin-serif)}
    })
  }else{[]}
  context{
    let avail=675pt
    let width=493.2pt
    let fund-height=measure(funding,width:width).height
    if measure(front,width:width).height+fund-height <= avail{
      place(top,scope:"parent",float:true,clearance:9pt,front)
      if has(funding){place(bottom,scope:"parent",float:true,clearance:12pt,funding)}
    }else{
      // Keep whole structured sections together where feasible. Continue the last
      // section in the full-width top of the body page; an exceptionally long
      // unsplittable section instead uses normal full-width page flow.
      let first=block(width:100%,{
        title-block
        if fields.len()>0{
          row(strong[Abstract],font:latin-serif)
          fields.slice(0,-1).join()
        }
      })
      let tail=block(width:100%,{
        if fields.len()>0{fields.last()}
        summary-end
      })
      if (fields.len()>1 and measure(first,width:width).height+fund-height <= avail
        and measure(tail,width:width).height < avail){
        {
          set page(..geom,columns:1)
          if has(funding){place(bottom,float:true,clearance:12pt,funding)}
          first
        }
        place(top,scope:"parent",float:true,clearance:9pt,tail)
      }else{
        set page(..geom,columns:1)
        if has(funding){place(bottom,float:true,clearance:12pt,funding)}
        front
      }
    }
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:10.29pt,weight:"bold")
  show heading.where(level:1):set text(size:13.72pt)
  show heading:set block(sticky:true,above:8pt,below:6.8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8.82pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  set figure(gap:5pt)
  show figure.caption:set text(font:zh-strong,size:8.82pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,weight:"bold")[Fig.#numbering(c.numbering,..c.counter.get()) #t.body])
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
  show table:set text(size:8.82pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  s("body")
  if has(s("appendix")){context{
    let heading-before=counter(heading).get()
    let image-before=counter(figure.where(kind:image)).get()
    let table-before=counter(figure.where(kind:table)).get()
    let equation-before=counter(math.equation).get()
    {
      let app=s("appendix")
      let items=app.fields().at("children",default:(app,))
      let starts=items.enumerate().filter(pair=>pair.last().func()==heading and pair.last().depth==1).map(pair=>pair.first())
      let bounds=(0,)+starts.slice(calc.min(1,starts.len()))+(items.len(),)
      counter(heading).update(0)
      set heading(numbering:(..nums)=>{
        let ns=nums.pos()
        if ns.len()==1 {"附录 "+numbering("A",ns.first())}
        else {numbering("A.1",..ns)}
      },supplement:[附录])
      if starts.len()==0{
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
      }
      for index in range(bounds.len()-1){
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let appendix-item-number(n)=numbering("A1",index+1,n)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        show math.equation.where(block:true):set math.equation(numbering:n=>[(#appendix-item-number(n))])
        items.slice(bounds.at(index),bounds.at(index+1)).join()
      }
    }
    counter(heading).update(heading-before)
    counter(figure.where(kind:image)).update(image-before)
    counter(figure.where(kind:table)).update(table-before)
    counter(math.equation).update(equation-before)
  }}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if named and has(g("local_funding")){row(g("local_funding"))}
  if named and has(g("local_funding_en")){row(g("local_funding_en"),font:latin-serif)}
  if has(g("ai_statement")){heading(numbering:none)[AI使用声明];g("ai_statement")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],font:zh-strong,weight:"bold",where:center))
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
    set text(size:8.82pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(2em,1fr),column-gutter:3pt,align:left+top,
          if e.label!=none{e.label}else{[]},{
            [#par(ov.at(e.key,default:e.body))#if e.target!=none{label(e.target)}]
            if has(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
          })
      }
    }else{render-bib(slots.bibliography,size:8.82pt,leading:4.5pt)}
  }
  let bios=(("corresponding_bio",[通信作者简介],zh-strong,zh-serif,"regular"),("corresponding_bio_en",[About the corresponding author],latin-serif,latin-serif,"bold"))
  for (key,title,head-font,body-font,weight) in bios {
    if named and has(g(key)){
      block(sticky:true,row(title,font:head-font,weight:weight))
      row(g(key),font:body-font)
    }
  }
}
