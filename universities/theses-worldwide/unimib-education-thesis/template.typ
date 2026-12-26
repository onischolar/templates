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
  let single=degree=="ciclo_unico"
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name).filter(a=>has(a))}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(x:20mm,top:25mm,bottom:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-sans,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,b)))
  let logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      s("cover-logo")
    }
  }
  if phd{
    set text(font:latin-serif,size:14pt)
    if named and has(s("cover-logo")){align(left,logo());v(8pt)}
    c([SCUOLA DI DOTTORATO],size:15pt,weight:"bold")
    c([UNIVERSITÀ DEGLI STUDI DI MILANO-BICOCCA],size:15pt,weight:"bold")
    v(.45fr)
    if has(p("department")){c(p("department"),size:13pt)}
    if has(p("programme")){c([Dottorato di Ricerca in #p("programme")],size:15pt)}
    if has(p("cycle")){c([Ciclo: #p("cycle")],size:14pt)}
    if has(p("curriculum")){c([Curriculum in #p("curriculum")],size:13pt)}
    v(.85fr)
    c(upper(meta.title),size:17pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:14pt)}
    v(.6fr)
    if named and authors.len()>0{
      c(author,size:14pt,weight:"bold")
      if has(p("student_id")){c([Matricola: #p("student_id")],size:12pt)}
    }
    v(.55fr)
    if named{
      if has(p("supervisor")){[Tutor: #p("supervisor")]}
      if has(p("co_supervisor")){linebreak();[Co-Tutor: #p("co_supervisor")]}
      if has(p("coordinator")){v(8pt);[Coordinatore: #p("coordinator")]}
    }
    v(.75fr)
    if has(p("academic_year")){c([ANNO ACCADEMICO #p("academic_year")],size:14pt,weight:"bold")}
  }else{
    c([UNIVERSITÀ DEGLI STUDI DI MILANO-BICOCCA])
    v(1.1fr)
    c(p("department"))
    if has(p("programme")){
      let degree-label=if single{[Corso di Laurea Magistrale a Ciclo Unico in]}else if degree=="magistrale"{[Corso di Laurea Magistrale in]}else{[Corso di Laurea in]}
      c([#degree-label #p("programme")])
    }
    v(.6fr)
    if named and has(s("cover-logo")){align(center,logo())}else{v(30mm)}
    v(1.0fr)
    c(meta.title,size:13pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:13pt,weight:"bold")}
    v(.95fr)
    if named{
      if has(p("supervisor")){[Relatore/Relatrice: #p("supervisor")]}
      if has(p("co_supervisor")){v(6pt);[Correlatore/Correlatrice: #p("co_supervisor")]}
      v(16pt)
      if authors.len()>0{align(right,{[Tesi finale di:];linebreak();author;if has(p("student_id")){linebreak();[Matricola N. #p("student_id")]}})}
    }
    v(.85fr)
    if has(p("academic_year")){c([Anno Accademico #p("academic_year")])}
  }
  pagebreak(weak:true)
  let margin=if degree=="magistrale"{(x:30mm,top:25mm,bottom:20mm)}else{(x:30mm,y:30mm)}
  set page(margin:margin,numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  set text(font:latin-serif,size:12pt)
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:5mm)
  let chapter-no(..ns)={
    let nums=ns.pos()
    numbering("1.1",..nums)
  }
  set heading(numbering:chapter-no)
  show heading:set text(size:15pt,weight:"bold")
  show heading.where(level:2):set text(size:13pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"bold")
  show heading:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:if degree=="magistrale"{24pt}else{6pt},sticky:true)
  show heading.where(level:1):set block(above:0pt,below:if degree=="magistrale"{24pt}else{12pt},sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set block(inset:(left:0pt))
  show quote.where(block:true):set block(inset:(left:12.7mm),above:12pt,below:12pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  let app=state("bicocca-appendix",false)
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      pagebreak(weak:true)

    }
    h
  }
  show figure:set block(above:18pt,below:18pt)
  show figure.where(kind:image):set figure(supplement:tr([Fig.],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption: c=>context block(width:100%,align(left,{
    if c.numbering!=none{
      strong(c.supplement + [ ] + c.counter.display(c.numbering))
      [. ]
    }
    c.body
  }))
  set math.equation(numbering:"(1)",supplement:tr([Equazione],[Equation]),number-align:right)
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
    if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:6pt),listed:true)}
    else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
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
