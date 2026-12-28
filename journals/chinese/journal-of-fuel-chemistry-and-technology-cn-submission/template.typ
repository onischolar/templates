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
    [#nm#if ns.len()>0 {super(ns.join(","))}
    #if a.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:9pt,pitch:13.3pt,font:zh-serif,where:left,weight:"regular")=block(width:100%,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
      align(where,c)
    })
  let geo=(width:592.5pt,height:807.96pt,margin:(left:55.4pt,right:55.4pt,top:75pt,bottom:65pt))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..geo,columns:2,numbering:"1",number-align:center+bottom,footer-descent:25%)
  set columns(gutter:23.5pt)
  set text(font:zh-serif,lang:"zh",size:10.29pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:4.5pt,spacing:4.5pt)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front=block(width:100%,{
    row(meta.title,fs:14.75pt,pitch:21pt,font:zh-strong,where:center,weight:"bold")
    v(6pt)
    if authors.len()>0{
      row(authors.map(a=>aname(a)).join("，"),fs:11.84pt,pitch:16pt,font:zh-kai,where:center)
    }
    if units.len()>0{
      row(units.enumerate().map(((i,u))=>[(#(i+1). #u)]).join("；"),
        fs:7.76pt,pitch:14.75pt,where:center)
    }
    v(8pt)
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")],fs:8.83pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:8.83pt)}
    if has(g("classification")) or has(g("document_code")){
      row([#if has(g("classification")){[中图分类号：#g("classification")]}
      #if has(g("document_code")){[　　文献标志码：#g("document_code")]}],fs:8.83pt)
    }
    if has(g("title_en")){
      v(10pt)
      row(g("title_en"),fs:17pt,pitch:22pt,font:latin-sans,where:center,weight:"bold")
    }
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{
      row(ea.map(a=>aname(a,en:true)).join(", "),fs:11pt,pitch:15pt,font:latin-sans,where:center,weight:"bold")
    }
    if units.any(u=>has(unit-en(u))){
      row(units.enumerate().filter(((i,u))=>has(unit-en(u))).map(((i,u))=>[
        #super(str(i+1))#unit-en(u)
      ]).join(linebreak()),fs:8pt,pitch:11.8pt,font:latin-sans,where:center)
    }
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],fs:8.5pt,pitch:12.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:8.5pt,pitch:12.5pt,font:latin-serif)
    }
    if has(s("graphical-abstract")){
      v(5pt)
      show figure.where(kind:image):set figure(numbering:none,supplement:none)
      row([#strong[图文摘要：]#s("graphical-abstract")],fs:8.83pt)
    }
  })
  let notes=if named and (has(g("funding")) or has(g("funding_en")) or has(g("corresponding")) or authors.any(a=>a.at("corresponding",default:false))){
    block(width:100%,{
      line(length:35%,stroke:.45pt)
      if has(g("funding_en")){row([#strong[Foundation items:] #g("funding_en")],fs:7.4pt,pitch:10pt,font:latin-serif)}
      if has(g("funding")){row(g("funding"),fs:7.4pt,pitch:10pt)}
      let contact=if has(g("corresponding")){g("corresponding")}else{
        authors.filter(a=>a.at("corresponding",default:false)).map(a=>[
          #a.name#if has(a.at("email",default:none)){[，#a.email]}
        ]).join("；")
      }
      if has(contact){row([#strong[Corresponding author.] #contact],fs:7.4pt,pitch:10pt)}
    })
  }else{[]}
  context{
    // Long bilingual metadata may need ordinary full-width pages rather than an oversized float.
    if measure(front,width:481.7pt).height+measure(notes,width:481.7pt).height>605pt{
      set page(..geo,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,front)
      if has(notes){place(bottom,scope:"parent",float:true,clearance:12pt,notes)}
    }
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:10.29pt,weight:"bold")
  show heading:set block(sticky:true,above:7pt,below:4.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(size:8.83pt)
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
  show table:set text(size:8.83pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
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
    set text(size:8.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},{
            [#par(if has(ov.at(e.key,default:none)){ov.at(e.key)}else{e.body})#if e.target!=none{label(e.target)}]
            if has(tr.at(e.key,default:none)){text(font:latin-serif,[(#tr.at(e.key))])}
          })
      }
    }else{render-bib(slots.bibliography,size:8.5pt,leading:4pt,entry-spacing:4pt)}
  }
  if named and has(g("author_bio")){
    heading(numbering:none)[作者简介：]
    g("author_bio")
  }
}
