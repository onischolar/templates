#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let master=p("degree",d:"bachelor")=="master"
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,b)))
  v(5mm)
  c(tr([UNIVERSITÀ DEGLI STUDI DI PERUGIA],[UNIVERSITY OF PERUGIA]),size:17pt)
  v(8mm)
  if named and has(s("cover-logo")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center,s("cover-logo"))
  }else{v(30mm)}
  v(7mm)
  c(tr([DIPARTIMENTO DI FILOSOFIA, SCIENZE SOCIALI, UMANE E DELLA FORMAZIONE],[DEPARTMENT OF PHILOSOPHY, SOCIAL, HUMAN AND EDUCATIONAL SCIENCES]),size:12pt)
  v(7mm)
  let programme=if has(p("programme")){p("programme")}else if master{tr("Filosofia ed etica delle relazioni","Philosophy and Ethics of Relations")}else{tr("Filosofia e scienze e tecniche psicologiche","Philosophy and Psychological Sciences and Techniques")}
  c([#if master{tr("Corso di Laurea Magistrale in","Master’s Degree in")}else{tr("Corso di Laurea Triennale in","Bachelor’s Degree in")} #programme],size:16pt)
  v(4mm)
  c(if master{tr([Tesi di laurea],[Master’s thesis])}else{tr([Prova finale],[Final paper])},size:14pt)
  v(8mm)
  c(meta.title,size:18pt,weight:"bold")
  if has(p("subtitle")){c(p("subtitle"),size:14pt)}
  v(1fr)
  if named{
    grid(columns:(1fr,1fr),column-gutter:12mm,align:(left+top,right+top),
      {if has(author){tr([Candidato:],[Candidate:]);linebreak();strong(author)}},
      {if has(p("supervisor")){tr([Relatore:],[Supervisor:]);linebreak();strong(p("supervisor"))}
       if master and has(p("co_supervisor")){v(6pt);tr([Correlatore:],[Co-supervisor:]);linebreak();strong(p("co_supervisor"))}}
    )
  }
  v(.75fr)
  line(length:100%,stroke:.7pt)
  if has(p("academic_year")){c([#tr("ANNO ACCADEMICO","ACADEMIC YEAR") #p("academic_year")],size:12pt)}
  v(16mm)
  pagebreak(weak:true)
  set text(size:12pt)
  let lead=8.7pt
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:10mm)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[#tr("Capitolo","Chapter") #n.first()]}else{numbering("1.1",..n)}
  })
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    h
  }
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set block(inset:(x:10mm),above:20.7pt,below:20.7pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show figure.caption:set block(width:100%)
  set figure.caption(separator:text(": "))
  show figure.caption:c=>context block(width:100%,sticky:true,align(center,{
    if c.numbering!=none{
      c.supplement + [ ] + c.counter.display(c.numbering)
      c.separator
    }
    c.body
  }))
  set table(align:left+top)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show table:t=>{
    if t.columns.len()>6{show table.cell:set text(size:10pt);t}else{t}
  }
  set math.equation(numbering:n=>[(#n)],supplement:tr([Equazione],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:20.7pt,below:20.7pt)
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
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  context if query(heading.where(outlined:true)).len()>0{
    part(tr([Indice],[Contents]),{
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):set outline.entry(fill:none)
      show outline.entry:set block(above:0pt,below:0pt)
      outline(title:none,depth:3,indent:10mm)
    })
  }
  if en and has(s("abstract-en")){
    part([Abstract],s("abstract-en"))
    if meta.keywords.len()>0{v(lead);strong([Keywords: ]);meta.keywords}
    if has(s("abstract")){part([Riassunto],s("abstract"))}
  }else{
    if has(s("abstract")){
      part(tr([Riassunto],[Abstract]),s("abstract"))
      if meta.keywords.len()>0{v(lead);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
    }
    if has(s("abstract-en")){part([Abstract in English],s("abstract-en"))}
  }
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusions]),s("conclusion"),listed:true)}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr("Appendice","Appendix") #numbering("A",..n)]}else{numbering("A.1",..n)}
    })
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
    a
  }
  if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:lead,hanging-indent:10mm),listed:true)}
  else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
}
