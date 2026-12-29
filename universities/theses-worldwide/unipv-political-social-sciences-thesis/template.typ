#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:20mm,right:0pt))
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  let chapter-number=p("figure_numbering",d:"continuous")=="chapter"
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:15mm,bottom:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:13pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:6.5pt,spacing:6.5pt,first-line-indent:0pt,justify:false)
  let centerline(b,size:13pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,b)))
  if named and has(s("cover-logo")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center,s("cover-logo"))
  }else{
    v(22mm)
    centerline(text(font:latin-sans,tr([UNIVERSITÀ #linebreak() DI PAVIA],[UNIVERSITY #linebreak() OF PAVIA])),size:20pt)
  }
  v(12mm)
  centerline(tr([DIPARTIMENTO DI SCIENZE POLITICHE E SOCIALI],[DEPARTMENT OF POLITICAL AND SOCIAL SCIENCES]))
  centerline(if en{if p("degree")=="bachelor"{[BACHELOR’S DEGREE IN]}else{[MASTER’S DEGREE IN]}}else{[CORSO DI LAUREA IN]})
  if has(p("programme")){centerline(p("programme"))}
  v(1fr)
  centerline(meta.title,size:14pt,weight:"bold")
  if has(p("subtitle")){centerline(p("subtitle"))}
  v(.6fr)
  if named{
    if has(p("supervisor")){
      tr([Relatore:],[Supervisor:]);linebreak()
      p("supervisor");v(12pt)
    }
    if has(p("co_supervisor")){
      tr([Correlatore:],[Co-supervisor:]);linebreak()
      p("co_supervisor")
    }
    v(16pt)
    if has(author){
      align(right,block(width:60%,align(right,{tr([Tesi di laurea di],[Thesis by]);linebreak();author})))
    }
    if has(p("student_id")){
      align(right,[#tr("Matricola n.","Student ID") #p("student_id")])
    }
  }
  v(1.1fr)
  if has(p("academic_year")){
    centerline([#tr("ANNO ACCADEMICO","ACADEMIC YEAR") #p("academic_year")])
  }
  v(12mm)
  pagebreak(weak:true)
  set page(margin:(left:45mm,right:30mm,top:30mm,bottom:30mm),footer-descent:50%,numbering:none)
  set par(justify:true,leading:6.5pt,spacing:6.5pt,first-line-indent:15mm)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[#tr("Capitolo","Chapter") #n.first()]}else{numbering("1.1",..n)}
  })
  show heading:set text(size:13pt,weight:"bold")
  show heading:set par(leading:6.5pt,spacing:6.5pt,first-line-indent:0pt,justify:true)
  show heading:set block(above:6.5pt,below:6.5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    h
  }
  show quote.where(block:true):set block(above:6.5pt,below:6.5pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:true)
  let appendix-state=state("unipv-appendix",false)
  let number(n)=if chapter-number{
    let chapter=counter(heading).get().first()
    if appendix-state.get(){[#numbering("A",chapter).#n]}else{[#chapter.#n]}
  }else{str(n)}
  show figure:set block(above:6.5pt,below:6.5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:number)
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:number)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt,weight:"bold")
  show figure.caption:set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt,justify:false)
  show figure.caption:set block(width:100%,sticky:true)
  set figure.caption(separator:text(" "))
  show figure.caption:c=>context block(width:100%,sticky:true,align(center,{
    if c.numbering!=none{
      c.supplement + [ ] + c.counter.display(c.numbering)
      c.separator
    }
    c.body
  }))
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#number(n))],supplement:tr([Equazione],[Equation]),number-align:right)
  // Reset separate figure/equation counters only for chapter-based numbering.
  show heading.where(level:1): h=>{
    if chapter-number and h.numbering!=none{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    h
  }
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
  set page(numbering:"1",footer:context align(if p("folio",d:"right")=="center"{center}else{right},counter(page).display("1")))
  context if query(heading.where(outlined:true)).len()>0{part(tr([INDICE],[CONTENTS]),outline(title:none,depth:3,indent:auto))}
  if en and has(s("abstract-en")){
    part([Abstract],s("abstract-en"))
    if meta.keywords.len()>0{v(6.5pt);strong([Keywords: ]);meta.keywords}
    if has(s("abstract")){part([Riassunto],s("abstract"))}
  }else{
    if has(s("abstract")){
      part(tr([Riassunto],[Abstract]),s("abstract"))
      if meta.keywords.len()>0{v(6.5pt);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
    }
    if has(s("abstract-en")){part([Abstract in English],s("abstract-en"))}
  }
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusione],[Conclusion]),s("conclusion"),listed:true)}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr("Appendice","Appendix") #numbering("A",..n)]}else{numbering("A.1",..n)}
    })
    appendix-state.update(true)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
    a
  }
  if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:13pt,leading:6.5pt,hanging-indent:15mm),listed:true)}
  else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
  if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
}
