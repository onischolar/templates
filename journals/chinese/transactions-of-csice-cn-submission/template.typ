#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let au=if named {meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=rec.find(u=>u.name==n and has(u.at("name_en",default:none)))
    if u!=none{u.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#n#if units.len()>1 and idx.len()>0{super(idx.join(","))}]
  }
  let teal=rgb("#007073")
  let folio(n)=[·#(n)·]
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  let issue-label=[
    #if has(g("volume")){[第#g("volume")卷]} 
    #if has(g("year")){[(#g("year"))]} 
    #if has(g("issue")){[第#g("issue")期]}
  ]
  let issue-en=[
    #if has(g("volume")){[Vol. #g("volume")]} 
    #if has(g("year")){[(#g("year"))]} 
    #if has(g("issue")){[No. #g("issue")]}
  ]
  let center-line(c,font:zh-serif,size:10.5pt,pitch:15.6pt,weight:"regular",above:0pt,below:auto)={
    block(width:100%,sticky:true,above:above,below:if below==auto{pitch - size}else{below},{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size)
      align(center,c)
    })
  }
  let line-para(c,font:zh-serif,size:9pt,pitch:15pt)={
    set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
    c
    parbreak()
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:49.6pt,right:48.2pt,top:84pt,bottom:72pt),
    columns:2,header-ascent:12pt,
    header:context{
      let n=counter(page).get().first()
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      if n==1{
        set text(fill:teal)
        grid(columns:(1fr,1.3fr,1fr),align:(left,center,right),
          issue-label,
          [内　燃　机　学　报],
          text(font:latin-serif,issue-en),
          [],text(font:latin-serif,[Transactions of CSICE]),[])
      }else if calc.even(n){
        grid(columns:(1fr,1.6fr,1fr),align:(left,center,right),
          folio(n),text(fill:teal,[内　燃　机　学　报]),issue-label)
      }else{
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),
          [#if has(g("year")){[#g("year")年]} #if has(g("month")){[#g("month")月]}],
          text(size:9pt, [#if au.len()>0{[#au.first().name#if au.len()>1{[等]}：]}#short]),
          folio(n))
      }
      line(length:100%,stroke:.75pt+teal)
    })
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let front={
    if has(g("doi")){line-para([DOI: #g("doi")],font:latin-serif,size:9pt,pitch:15pt)}
    center-line(meta.title,font:zh-strong,size:18pt,weight:"bold",pitch:24pt,above:20pt,below:8pt)
    if au.len()>0{center-line(au.map(a=>author(a)).join("，"),font:zh-fangsong,size:12pt,pitch:16pt)}
    if units.len()>0{
      center-line([( #units.enumerate().map(((i,u))=>[
        #if units.len()>1{[#(i+1). ]}#u
      ]).join("；") )],size:9pt,pitch:12pt,below:9pt)
    }
    let marks=(
      if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
      if has(g("document_code")){[文献标志码：#g("document_code")]}else{[]},
      if has(g("article_number")){[文章编号：#g("article_number")]}else{[]}
    ).filter(has)
    if has(s("abstract")) or meta.keywords_list.len()>0 or marks.len()>0{
      block(width:100%,fill:rgb("#E6F3F1"),stroke:(top:.55pt+teal,bottom:.55pt+teal),
        inset:(x:6pt,y:3pt),above:6pt,below:14pt,{
          if has(s("abstract")){line-para([#text(font:zh-strong)[摘要：]#s("abstract")])}
          if meta.keywords_list.len()>0{line-para([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
          if marks.len()>0{line-para(marks.join(h(1.5em)))}
      })
    }
    if has(g("title_en")){center-line(g("title_en"),font:latin-serif,size:14pt,pitch:20pt,above:4pt,below:10pt)}
    let eng=au.filter(a=>has(a.at("name_en",default:none)))
    if eng.len()>0{center-line(eng.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10.5pt,pitch:15pt)}
    let us=units.enumerate().filter(((i,u))=>has(en-unit(u)))
    if us.len()>0{center-line([( #us.map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#en-unit(u)
    ]).join("; ") )],font:latin-serif,size:9pt,pitch:12pt,below:12pt)}
    if has(s("abstract-en")){line-para([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9.5pt)}
    if meta.keywords_en_list.len()>0{line-para([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9.5pt)}
  }
  place(top,scope:"parent",float:true,clearance:12pt,front)
  let notes=(
    if has(g("received")) or has(g("revised")){
      [#if has(g("received")){[收稿日期：#g("received")]}#if has(g("received")) and has(g("revised")){[；]}#if has(g("revised")){[修回日期：#g("revised")]}]
    }else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("author_bio")){[作者简介：#g("author_bio")]}else{[]},
    if named and has(g("correspondence")){[通信作者：#g("correspondence")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:8pt,{
      line(length:65%,stroke:.45pt)
      for n in notes{line-para(n,size:7.5pt,pitch:11.5pt)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"regular",fill:teal)
  show heading.where(level:2):set text(font:zh-strong,weight:"regular",fill:teal)
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show heading.where(level:1):set block(above:6.2pt,below:7.8pt)
  show heading.where(level:1):h=>context{
    let next=query(selector(heading).after(h.location())).first(default:none)
    if h.numbering!=none and h.body in ([引言],[前言],[Introduction]) and (next==none or next.level==1){
      counter(heading).update(0)
      heading(numbering:none,outlined:false,level:1)[#box(width:0pt) #h.body]
    }else{h}
  }
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure(gap:3pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):b=>if b.body.func()==align{b}else{
        context align(center,text(font:latin-serif,weight:"bold")[
          Fig.#numbering(c.numbering,..c.counter.get()) #b.body
        ])
        parbreak()
      }
      align(center,c)
    }
    f
  }
  // The new engine puts the actual English table caption above its native table.
  // Restyle that sticky caption block only, without moving or duplicating it.
  show figure.where(kind:table):f=>{
    show block.where(above:.35em,sticky:true):b=>{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      block(sticky:true,above:3.15pt,align(center,{
        set text(font:latin-serif,weight:"bold")
        grid(columns:(auto,auto),column-gutter:.5em,align:(left,left),[Tab.#n],b.body)
      }))
    }
    f
  }
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if has(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if named and has(s("acknowledgements")){line-para([#strong[致谢：]#s("acknowledgements")],size:10.5pt,pitch:15.6pt)}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:5pt,below:7.8pt,align(left,text(font:zh-strong,size:10pt,[参考文献：])))
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let fixes=g("reference_entries").split("\n").map(l=>l.split("｜")).filter(p=>p.len()==2 and has(p.last()))
      let entries=slots.bib_entries.map(e=>{
        let f=fixes.find(p=>p.first()==e.key)
        if f!=none{e.body=text(f.last())}
        e
      })
      let manual=s("bib_manual")
      if has(manual){render-bib(manual,size:9pt,leading:4pt)}
      render-bib(oni-bib-default(entries:entries),size:9pt,leading:4pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:4pt)}
  }
}
