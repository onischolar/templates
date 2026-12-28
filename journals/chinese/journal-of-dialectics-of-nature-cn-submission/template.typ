#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=rec.find(x=>x.name==n and has(x.at("name_en",default:none)))
    if u!=none{u.name_en}
  }
  let author(a)={
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#text(font:zh-kai,size:14pt,a.name)#if has(a.at("name_en",default:none)){
      text(font:latin-serif,size:10.5pt)[/#a.name_en]
    }#if units.len()>1 and idx.len()>0{super(idx.join(","))}]
  }
  let center-row(c,font:zh-serif,size:10.5pt,pitch:16pt,weight:"regular",above:0pt,below:auto)={
    block(width:100%,sticky:true,above:above,below:if below==auto{pitch - size}else{below},{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size)
      align(center,c)
    })
  }
  let body-row(c,font:zh-serif,size:10.5pt,pitch:16.5pt,indent:true)={
    set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:if indent{(amount:2em,all:true)}else{0pt},leading:pitch - size,spacing:pitch - size,justify:true)
    c
    parbreak()
  }
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  let year=if has(g("year")){[#g("year")年]}else{[]}
  let issue=[
    #if has(g("volume")){[第#g("volume")卷]}
    #if has(g("issue")){[第#g("issue")期]}
    #if has(g("serial")){[（总#g("serial")期）]}
  ]
  let issue-en=[
    #if has(g("volume")){[Vol.#g("volume")]}
    #if has(g("issue")){[, No.#g("issue")]}
    #if has(g("serial")){[ (Serial No.#g("serial"))]}
  ]
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:56.7pt,right:56.7pt,top:84pt,bottom:56.7pt),
    columns:2,header-ascent:7pt,
    header:context{
      let n=counter(page).get().first()
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      if n==1{
        set text(size:10.5pt)
        grid(columns:(1fr,1.3fr,1fr),align:(left,center,right),
          issue,[自 然 辩 证 法 通 讯], text(font:latin-serif,issue-en),
          [#year #if has(g("month")){[#g("month")月]}],
          text(font:latin-serif,[Journal of Dialectics of Nature]),
          text(font:latin-serif,[#g("month_en") #g("year")]))
      }else if calc.even(n){
        grid(columns:(25pt,1fr),align:(left,left),str(n),
          [《自然辩证法通讯》#issue #if has(year){[(#year #if has(g("month")){[#g("month")月]})]}])
      }else{
        grid(columns:(1fr,23pt),align:(right,right),short,str(n))
      }
      line(length:100%,stroke:.35pt)
    })
  set columns(gutter:22.7pt)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  let front={
    if has(g("column")){
      block(above:36pt,below:16pt,text(font:zh-strong,size:14pt)[· #g("column") ·])
    }else{v(37pt)}
    center-row(meta.title,font:zh-serif,size:18pt,pitch:23pt,below:3pt)
    if has(g("title_en")){center-row(g("title_en"),font:latin-serif,size:10.5pt,weight:"bold",pitch:15pt,below:15pt)}
    if au.len()>0{center-row(au.map(author).join(h(1.3em)),font:zh-kai,size:14pt,pitch:28pt,below:9pt)}
    if units.len()>0{center-row([( #units.enumerate().map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#u
    ]).join("；") )],size:9pt,pitch:12pt)}
    let us=units.enumerate().filter(((i,u))=>has(en-unit(u)))
    if us.len()>0{center-row([( #us.map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join("; ") )],
      font:latin-serif,size:9pt,pitch:12pt,below:9pt)}
    if has(s("abstract")){
      body-row([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-fangsong)
    }
    if meta.keywords_list.len()>0{
      body-row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("　")],font:zh-fangsong)
    }
    if has(s("abstract-en")){body-row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,pitch:15pt)}
    if meta.keywords_en_list.len()>0{body-row([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,pitch:15pt)}
    let marks=(
      if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
      if has(g("doi")){[DOI: #g("doi")]}else{[]},
      if has(g("cstr")){[CSTR: #g("cstr")]}else{[]}
    ).filter(has)
    if marks.len()>0{body-row(marks.join(h(2em)),pitch:15pt)}
  }
  let notes=if (named and (has(g("funding")) or has(g("author_bio")))) or has(g("received")) or has(g("revised")){
    block(width:100%,{
      line(length:100%,stroke:.35pt)
      if named and has(g("funding")){body-row([#text(font:zh-strong)[基金项目：]#g("funding")],size:9pt,pitch:12pt,indent:false)}
      if has(g("received")) or has(g("revised")){body-row([
        #if has(g("received")){[#text(font:zh-strong)[收稿日期：]#g("received")]}
        #if has(g("received")) and has(g("revised")){[；]}
        #if has(g("revised")){[#text(font:zh-strong)[返修日期：]#g("revised")]}
      ],size:9pt,pitch:12pt,indent:false)}
      if named and has(g("author_bio")){body-row([#text(font:zh-strong)[作者简介：]#g("author_bio")],size:9pt,pitch:12pt,indent:false)}
    })
  }else{[]}
  context{
    if query(footnote).len()>0 or oni-exceeds-page([#front #notes #v(12pt)]){
      set page(columns:1)
      front
      if notes!=[]{notes}
    }else{
      place(top,scope:"parent",float:true,clearance:13pt,front)
      if notes!=[]{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
    }
  }
  set heading(numbering:(..n)=>{
    let nums=n.pos()
    if nums.len()==1{numbering("一、",nums.last())}
    else if nums.len()==2{numbering("1.",nums.last())}
    else if nums.len()==3{numbering("（1）",nums.last())}
    else{numbering("a.",nums.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set text(font:zh-strong,size:11pt,weight:"regular")
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(font:zh-serif,size:11pt)
  show heading:set block(sticky:true,above:8pt,below:5pt)
  show heading.where(level:1):set block(above:12pt,below:10pt)
  set footnote.entry(separator:line(length:100%,stroke:.35pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:f=>{show super:s=>s.body;f}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5pt,below:5pt)
  set figure(gap:3pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular",top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if has(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if named and has(s("acknowledgements")){body-row([#text(font:zh-strong)[致谢：]#s("acknowledgements")],size:11pt,pitch:15pt)}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:6pt,below:4pt,
      align(center,text(font:zh-strong,size:10.5pt,[[参 考 文 献]])))
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let fixes=g("reference_entries").split("\n").map(l=>l.split("｜")).filter(p=>p.len()==2 and has(p.last()))
      let entries=slots.bib_entries.map(e=>{
        let f=fixes.find(p=>p.first()==e.key)
        if f!=none{e.body=text(f.last())}
        e
      })
      let manual=s("bib_manual")
      if has(manual){render-bib(manual,size:9pt,leading:3pt)}
      render-bib(oni-bib-default(entries:entries),size:9pt,leading:3pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:3pt)}
  }
  if named and has(g("editor")){align(right,text(size:9pt,[［责任编辑　#g("editor")］]))}
}
