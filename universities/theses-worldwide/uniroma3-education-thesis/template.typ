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
  set page(paper:"a4",margin:(x:20mm,top:22mm,bottom:30mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular",font:latin-serif)=block(width:100%,align(center,text(size:size,weight:weight,font:font,b)))
  let logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      align(center,s("cover-logo"))
    }else if phd{v(24mm)}else{
      v(10mm)
      c([UNIVERSITÀ DEGLI STUDI ROMA TRE],size:14pt,weight:"bold",font:latin-sans)
      v(7mm)
    }
  }
  logo()
  if phd{
    c(tr([UNIVERSITÀ DEGLI STUDI ROMA TRE],[ROMA TRE UNIVERSITY]),size:14pt)
    v(.2fr)
    c(tr([Dipartimento di Scienze della Formazione],[Department of Education]),size:15pt)
    if has(p("programme")){c([#tr("Dottorato in","Doctoral programme in") #p("programme") #if has(p("cycle")){[– #p("cycle") #tr("Ciclo","Cycle")]}],size:14pt)}
    v(.6fr)
    c(tr([Tesi di Dottorato],[Doctoral Dissertation]),size:16pt)
    v(.65fr)
    c(meta.title,size:22pt)
    if has(p("subtitle")){c(p("subtitle"),size:14pt)}
    v(.8fr)
    if named and authors.len()>0{c(tr([Dottorando/a],[Doctoral Candidate]));c(author,size:14pt,weight:"bold")}
    v(.3fr)
    if named{
      if has(p("supervisor")){c(tr([Docente Tutor],[Supervisor]));c(p("supervisor"),size:14pt,weight:"bold")}
      if has(p("co_supervisor")){c(p("co_supervisor"))}
      if has(p("coordinator")){v(8pt);c(tr([Coordinatore],[Coordinator]));c(p("coordinator"),size:14pt,weight:"bold")}
    }
    v(.5fr)
    if has(p("academic_year")){c([#tr("Anno Accademico","Academic Year") #p("academic_year")])}
  }else{
    set text(font:latin-sans,size:12pt)
    v(.1fr)
    c([DIPARTIMENTO DI SCIENZE DELLA FORMAZIONE],font:latin-sans)
    v(.5fr)
    c(if degree=="laurea"{[CORSO DI LAUREA]}else if degree=="ciclo_unico"{[CORSO DI LAUREA MAGISTRALE A CICLO UNICO]}else{[CORSO DI LAUREA MAGISTRALE]},font:latin-sans)
    v(15pt)
    if has(p("programme")){c(p("programme"),font:latin-sans)}
    v(.3fr)
    c([TITOLO DELLA TESI],font:latin-sans)
    v(20pt)
    c(meta.title,size:12pt,font:latin-sans)
    if has(p("subtitle")){c(p("subtitle"),font:latin-sans)}
    v(.8fr)
    if named{
      grid(columns:(1fr,1fr),column-gutter:12mm,align:(left+top,right+top),
        {if has(p("supervisor")){[RELATORE];linebreak();p("supervisor")}
        if degree!="laurea" and has(p("co_supervisor")){v(10pt);[CORRELATORE];linebreak();p("co_supervisor")}},
        {if authors.len()>0{[CANDIDATO/A];linebreak();author}
        if has(p("student_id")){linebreak();[Matricola #p("student_id")]}})
    }
    v(1.25fr)
    if has(p("academic_year")){c([A.A. #p("academic_year")],font:latin-sans)}
  }
  pagebreak(weak:true)
  counter(page).update(1)
  let fs=if p("body_size",d:"12")=="14"{14pt}else{12pt}
  let ld=fs/2
  set page(margin:(left:40mm,right:30mm,y:30mm),numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  set text(size:fs)
  set par(justify:true,leading:ld,spacing:ld,first-line-indent:if p("indent",d:"5")=="10"{10mm}else{5mm})
  let chapter-no(..ns)={
    let nums=ns.pos()
    if nums.len()==1{[#tr("Cap.","Chapter") #numbering("I",..nums)]}else if nums.len()==2{numbering("1.",..nums.slice(1))}else{numbering("1.1",..nums.slice(1))}
  }
  set heading(numbering:chapter-no)
  show heading:set text(size:fs,weight:"bold")
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading:set par(leading:ld,spacing:ld,first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:ld+3pt,sticky:true)
  show heading.where(level:1):set block(above:0pt,below:ld+6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show quote.where(block:true):set block(inset:(left:12.7mm),above:12pt,below:12pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  let app=state("romatre-appendix",false)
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
    }
    if h.numbering!=none{
      context block(width:100%,align(center,{
        counter(heading).display(h.numbering)
        linebreak()
        h.body
      }))
    }else{h}
  }
  show figure:set block(above:18pt,below:18pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption: c=>context block(width:100%,align(left,{
    if c.numbering!=none{
      strong(c.supplement + [ ] + c.counter.display(c.numbering))
      c.separator
    }
    c.body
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
  context if query(heading.where(outlined:true)).len()>0{part(tr([INDICE],[Contents]),outline(title:none,depth:3))}
  let abstracts()={
  if has(s("abstract")){
    part(if en and has(s("abstract-en")){[Riassunto in italiano]}else{if phd and not en{[Riassunto]}else{[Abstract]}},s("abstract"))
    if meta.keywords.len()>0 and (not en or not has(s("abstract-en"))){v(18pt);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
  }
  if has(s("abstract-en")){
    part(if en or phd{[Abstract]}else{[Abstract in English]},s("abstract-en"))
    if en and meta.keywords.len()>0{v(18pt);strong([Keywords: ]);meta.keywords}
  }
  }
  if phd{abstracts()}
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"),listed:true)}
  let references()={
    if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:fs,leading:ld,hanging-indent:12.7mm),listed:true)} else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
    if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
  }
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

  references()
  if not phd and (has(s("abstract")) or has(s("abstract-en"))){
    pagebreak(weak:true)
    set page(numbering:none,footer:none)
    abstracts()
  }
}
