#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"magistrale")
  let phd=degree=="dottorato"
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(x:20mm,top:20mm,bottom:28mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular",font:latin-serif)=block(width:100%,align(center,text(size:size,weight:weight,font:font,b)))
  let logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      align(center,s("cover-logo"))
    }else{v(28mm)}
  }
  if phd{
    logo()
    v(.6fr)
    c(meta.title,size:24pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:16pt)}
    if named and has(author){v(15pt);c(author,size:16pt)}
    v(.45fr)
    c(tr([Università di Genova],[University of Genoa]),size:16pt)
    c(tr([Dipartimento di Economia],[Department of Economics]),size:14pt)
    v(15pt)
    c(tr([Tesi presentata per il conseguimento del titolo di Dottore di ricerca],[This dissertation is submitted for the degree of Doctor of Philosophy]),size:14pt)
    if has(p("programme")){c([#tr("Dottorato di ricerca in","PhD Program in") #p("programme")],size:14pt)}
    if has(p("cycle")){c([#p("cycle") #tr("ciclo","cycle")],size:14pt)}
    v(.75fr)
    if named and has(p("supervisor")){
      c([#tr("Relatori:","Supervisors:")],size:14pt)
      c(p("supervisor"),size:14pt)
      if has(p("co_supervisor")){c(p("co_supervisor"),size:14pt)}
    }
    v(.75fr)
    if has(p("academic_year")){c(p("academic_year"),size:14pt)}
  }else{
    let ba=degree=="laurea"
    if ba{line(length:100%,stroke:.5pt);v(12mm)}
    c([UNIVERSITÀ DI GENOVA],size:16pt,weight:"bold",font:if ba{latin-sans}else{latin-serif})
    c([SCUOLA DI SCIENZE SOCIALI],size:16pt,weight:"bold",font:if ba{latin-sans}else{latin-serif})
    c([DIPARTIMENTO DI ECONOMIA],size:16pt,weight:"bold",font:if ba{latin-sans}else{latin-serif})
    if ba and has(p("programme")){v(7pt);c([Corso di laurea in #p("programme")],size:16pt,weight:"bold")}
    v(if ba{.6fr}else{.3fr})
    logo()
    v(if ba{.7fr}else{.35fr})
    c(if ba{[Elaborato scritto per la Prova finale#if has(p("subject")){[ in]}]}else{[Tesi di laurea magistrale#if has(p("programme")){[ in]}]},size:16pt)
    if ba and has(p("subject")){c(p("subject"),size:16pt)}
    if not ba and has(p("programme")){c(p("programme"),size:16pt)}
    v(if ba{.75fr}else{.95fr})
    c(meta.title,size:30pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:18pt)}
    v(.8fr)
    if named{
      if has(p("supervisor")){text(size:14pt,[#if ba{[Docente di riferimento:]}else{[Relatore:]} #p("supervisor")])}
      if has(p("co_supervisor")){linebreak();text(size:14pt,[Correlatore: #p("co_supervisor")])}
      v(12pt)
      if has(author){align(right,text(size:14pt,[Candidato: #author]))}
    }
    v(.55fr)
    if has(p("academic_year")){c([anno accademico #p("academic_year")],size:14pt,weight:"bold",font:latin-sans)}
    v(10mm)
    line(length:100%,stroke:.5pt)
  }
  pagebreak(weak:true)
  set page(margin:(x:30mm,y:30mm),numbering:"1",footer:context align(right,text(size:10pt,counter(page).display("1"))))
  set text(size:12pt)
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:10mm)
  let chapter-no(..ns)={
    let nums=ns.pos()
    if nums.len()==1{numbering("I",..nums)}else{numbering("1.1",..nums)}
  }
  set heading(numbering:chapter-no)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:4):set text(size:12pt,weight:"bold")
  show heading:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:9pt,sticky:true)
  show heading.where(level:1):set block(above:0pt,below:12pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set block(inset:(left:0pt))
  show quote.where(block:true):set block(inset:(left:12.7mm),above:12pt,below:12pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  let app=state("genova-appendix",false)
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if app.get(){numbering("A",n)}else{n}
  }
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(footnote).update(0)
    }
    h
  }
  show figure:set block(above:18pt,below:18pt)
  show figure.where(kind:image):set figure(supplement:tr([Fig.],[Figure]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure(supplement:tr([Tab.],[Table]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption: c=>context block(width:100%,align(left,{
    if c.numbering!=none{
      strong(c.supplement + [ ] + c.counter.display(c.numbering))
      c.separator
    }
    strong(c.body)
  }))
  set math.equation(numbering:n=>[(#prefix().#n)],supplement:tr([Equazione],[Equation]),number-align:right)
  set table(align:left+top)
  show table: t=> {
    if t.columns.len()>6 {
      show table.cell: set text(size:10pt)
      t
    } else {t}
  }
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let part(t,body,listed:false,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      body
    }
  }
  context if query(heading.where(outlined:true)).len()>0{part(tr([Indice],[Contents]),outline(title:none,depth:3))}
  if has(s("abstract")){
    part(if en and has(s("abstract-en")){[Riassunto in italiano]}else{if phd and not en{[Riassunto]}else{[Abstract]}},s("abstract"))
    if meta.keywords.len()>0 and (not en or not has(s("abstract-en"))){v(18pt);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
  }
  if has(s("abstract-en")){
    part(if en or phd{[Abstract]}else{[Abstract in English]},s("abstract-en"))
    if en and meta.keywords.len()>0{v(18pt);strong([Keywords: ]);meta.keywords}
  }
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
  let references()={
    if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:10mm),listed:true)} else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
    if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
  }
  references()
  if has(s("appendix")){
    pagebreak(weak:true)
    app.update(true)
    counter(heading).update(0)
    let appnum(..ns)={
      let nums=ns.pos()
      if nums.len()==1{[#tr("Appendice","Appendix") #numbering("A",..nums)]}
      else{numbering("A.1",..nums)}
    }
    set heading(numbering:appnum)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
    a
  }

}
