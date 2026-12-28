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
  let degree-caption=if degree=="laurea"{[TRIENNALE]}else if degree=="ciclo_unico"{[MAGISTRALE A CICLO UNICO]}else{[MAGISTRALE]}
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(top:if phd{14mm}else{25mm},bottom:if phd{29mm}else{22mm},left:30mm,right:20mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  let c(body,size:12pt,weight:"regular",fill:black)=block(width:100%,align(center,text(size:size,weight:weight,fill:fill,body)))
  let logo={
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      s("cover-logo")
    }
  }
  let school=[UNIVERSITÀ DEGLI STUDI DI PALERMO]
  if phd{
    grid(columns:(1.05fr,1fr),gutter:12pt,align:left+top,
      {logo; text(size:13pt,school)},
      align(right,text(size:9pt,fill:rgb("#156596"),[AREA RICERCA E INNOVAZIONE #linebreak() SETTORE DOTTORATI E CONTRATTI PER LA RICERCA #linebreak() U. O. DOTTORATI DI RICERCA])))
    v(30pt)
    c([Dottorato di Ricerca in #p("programme")])
    c(p("department"))
    if has(p("ssd")){c([Settore Scientifico Disciplinare: #p("ssd")])}
  }else{
    v(0.9fr)
    align(center,logo)
    c(school,size:16pt)
    if degree=="ciclo_unico"{{if has(p("school")){c(p("school"))};c([Corso di Laurea Magistrale a Ciclo Unico in #p("programme")])}}
    else if degree=="magistrale"{c([Corso di Laurea Magistrale in #p("programme")])}else{c([Corso di Laurea in #p("programme")])}
    c(p("department"))
  }
  v(if phd{1.2fr}else{1fr})
  c(meta.title,size:16.5pt)
  if has(p("subtitle")){v(18pt);c(p("subtitle"),size:11pt)}
  v(if phd{1.1fr}else{3fr})
  let field(label,val)={
    if has(val){text(size:11pt,label);linebreak();text(size:11pt,weight:"bold",val)}
  }
  if named{
    if phd{
      grid(columns:(1fr,1fr),gutter:20pt,row-gutter:46pt,align:center+top,
        field([IL DOTTORE],author),field([IL COORDINATORE],p("coordinator")),
        field([IL TUTOR],p("supervisor")),field([EVENTUALE CO TUTOR],p("co_supervisor")))
    }else{
      grid(columns:(1fr,1fr),gutter:15pt,align:left+top,
        {
          field([TESI DI LAUREA DI],author)
          if has(p("student_id")){linebreak();text(size:11pt,[Matricola #p("student_id")])}
        },
        align(right,{
          field([RELATORE],p("supervisor"))
          if has(p("co_supervisor")){v(6pt);field([CORRELATORE],p("co_supervisor"))}
        }))
    }
  }
  v(if phd{2.2fr}else{.7fr})
  if phd{
    if has(p("cycle")){c([CICLO #p("cycle")],size:11pt)}else{hide(c([CICLO],size:11pt))}
    if has(p("exam_year")){c([ANNO CONSEGUIMENTO TITOLO #p("exam_year")],size:11pt)}else{hide(c([ANNO CONSEGUIMENTO TITOLO],size:11pt))}
    if has(p("funding")){c(p("funding"),size:10pt)}
  }else{
    if has(p("session")){c(p("session"),size:11pt)}
    if has(p("academic_year")){c([ANNO ACCADEMICO #p("academic_year")],size:11pt)}else{hide(c([ANNO ACCADEMICO],size:11pt))}
    line(length:100%,stroke:.4pt+gray)
    c(degree-caption,size:8pt,weight:"bold",fill:rgb("#156596"))
  }
  pagebreak(weak:true)
  set page(margin:(left:35mm,right:20mm,top:20mm,bottom:20mm),numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  set text(size:12pt)
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:5mm)
  set heading(numbering:"1.1")
  show heading:set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"bold",style:"italic")
  show heading:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:6pt,sticky:true)
  show heading.where(level:1):set block(above:0pt,below:12pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    h
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
  show figure:set block(above:18pt,below:18pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  set math.equation(numbering:"(1)",supplement:tr([Equazione],[Equation]),number-align:right)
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
  if has(s("abstract")){
    part(if en and has(s("abstract-en")){[Riassunto in italiano]}else{[Abstract]},s("abstract"))
    if meta.keywords.len()>0 and (not en or not has(s("abstract-en"))){v(18pt);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
  }
  if has(s("abstract-en")){
    part(if en{[Abstract]}else{[Abstract in English]},s("abstract-en"))
    if en and meta.keywords.len()>0{v(18pt);strong([Keywords: ]);meta.keywords}
  }
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  context if query(heading.where(outlined:true)).len()>0{part(tr([Indice],[Contents]),outline(title:none,depth:3))}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
  if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:6pt),listed:true)}
  if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: tr([Appendice],[Appendix]))
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Appendice],[Appendix]))}
    a
  }
}
