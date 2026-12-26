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
  let format=p("body_format",d:"disfor")
  let psych=format=="psychology"
  let varrasi=format=="psychology2026"
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:if phd{(top:22mm,bottom:22mm,x:20mm)}else{(top:25mm,bottom:22mm,x:25mm)},numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular",style:"normal")=block(width:100%,align(center,text(size:size,weight:weight,style:style,b)))
  let rule(double:false,width:100%)={
    align(center,block(width:width,{
      line(length:100%,stroke:.55pt)
      if double{v(1pt);line(length:100%,stroke:.55pt)}
    }))
  }
  if named and has(s("cover-logo")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center,s("cover-logo"))
    v(5pt)
  }
  if phd{
    c(tr([Università degli Studi di Catania],[University of Catania]),size:18pt,weight:"bold")
    v(18pt)
    c(if en and p("department",d:"")=="Dipartimento di Scienze della Formazione"{[Department of Education Sciences]}else{p("department")},size:15pt)
    c([#tr("Dottorato di Ricerca in","Ph.D. School in") #p("programme")],size:14pt)
    if has(p("cycle")){c([#tr("Ciclo","Cycle") #p("cycle")],size:14pt)}
    v(14pt)
    rule()
    v(.65fr)
    if named{c(author,size:16pt,style:"italic")}
    v(.8fr)
    rule(width:22%)
    c(meta.title,size:19pt)
    if has(p("subtitle")){c(p("subtitle"),size:14pt)}
    rule(width:22%)
    v(1.45fr)
    if named{
      align(right,block(width:47%,align(left,{
        if has(p("supervisor")){[Tutor: ];p("supervisor")}
        if has(p("co_supervisor")){linebreak();[Co-Tutor: ];p("co_supervisor")}
        if has(p("coordinator")){v(14pt);tr([Coordinatore: ],[Coordinator: ]);p("coordinator")}
      })))
    }
    v(.55fr)
    rule()
    if has(p("academic_year")){c([#tr("Anno Accademico","Academic Year") #p("academic_year")],size:14pt)}else{hide(c([Academic Year],size:14pt))}
  }else{
    c(smallcaps([Università degli Studi di Catania]),size:23pt,weight:"bold")
    c(smallcaps(p("department")),size:18pt)
    if has(p("programme")){c(smallcaps([Corso di Laurea in #p("programme")]),size:15pt,style:"italic")}
    rule(double:true)
    v(.45fr)
    if named{c(author,size:18pt)}
    v(1.32fr)
    c(meta.title,size:23pt)
    if has(p("subtitle")){c(p("subtitle"),size:16pt)}
    v(1.13fr)
    rule(double:true,width:28%)
    c(smallcaps([Tesi di Laurea]),size:15pt)
    rule(double:true,width:28%)
    v(.6fr)
    if named{
      align(right,block(width:51%,align(left,{
        if has(p("supervisor")){strong([Relatore]);linebreak();emph(p("supervisor"))}
        if has(p("co_supervisor")){v(6pt);strong([Correlatore]);linebreak();emph(p("co_supervisor"))}
      })))
    }
    v(.68fr)
    rule(double:true)
    if has(p("academic_year")){c([Anno Accademico #p("academic_year")],size:17pt)}else{hide(c([Anno Accademico],size:17pt))}
  }
  pagebreak(weak:true)
  let margin=if varrasi{(left:35mm,right:30mm,top:35mm,bottom:40mm)}else if psych{(left:30mm,right:25mm,top:25mm,bottom:25mm)}else{(x:25mm,y:30mm)}
  set page(margin:margin,numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  set text(size:12pt)
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:if psych{12.5mm}else{10mm})
  let chapter-no(..ns)={
    let nums=ns.pos()
    if psych and nums.len()==1{numbering("I",..nums)}else{numbering("1.1",..nums)}
  }
  set heading(numbering:chapter-no)
  show heading:set text(size:if psych{16pt}else{15pt},weight:"bold")
  show heading.where(level:2):set text(size:if psych{14pt}else{12pt},weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:if psych{"italic"}else{"normal"})
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"bold")
  show heading:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show heading:set block(above:if psych{36pt}else{18pt},below:if psych{24pt}else{6pt},sticky:true)
  show heading.where(level:1):set block(above:0pt,below:if psych{54pt}else{12pt},sticky:true)
  show heading.where(level:1):set align(if psych{center}else{left})
  show heading.where(level:3):set block(inset:(left:if psych{10mm}else{0pt}))
  show quote.where(block:true):set block(inset:(left:12.7mm),above:12pt,below:12pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  let app=state("catania-appendix",false)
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
    h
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
    if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
  }
  if psych or varrasi{references()}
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
  if not psych and not varrasi{references()}
}
