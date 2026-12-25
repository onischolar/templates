#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"ceils")
  let law=degree=="giurisprudenza"
  let glm=degree=="glm"
  let language=p("document_language",d:"auto")
  let en=language=="en" or (language=="auto" and not law)
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:30mm,numbering:none,header:none,footer:none)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"bold")=block(width:100%,align(center,text(size:size,weight:weight,b)))
  let keywords()=if meta.keywords.len()>0{meta.keywords}
  let programme=if law{tr([Corso di Laurea Magistrale in Giurisprudenza],[Master’s Degree in Law])}else if glm{[Global Law Making]}else{[Comparative, European and International Legal Studies]}
  let cover(second:false)={
    v(8mm)
    c([UNIVERSITÀ DI TRENTO],size:22pt)
    c([Facoltà di Giurisprudenza],size:13pt)
    v(16mm)
    if not law{c(if glm{tr([Corso di Laurea Magistrale in],[Master’s Degree in])}else{tr([Corso di Laurea in],[Bachelor’s Degree in])},size:14pt)}
    c(programme,size:14pt)
    v(.9fr)
    c(meta.title,size:18pt)
    if has(p("subtitle")){c(p("subtitle"),size:14pt)}
    v(.9fr)
    if named{
      set text(size:13pt,weight:"bold")
      block(width:55%,{
        tr([Relatore/Relatrice],[Supervisor])
        linebreak()
        p("supervisor")
        if has(p("co_supervisor")){linebreak();p("co_supervisor")}
      })
      v(9mm)
      align(right,block(width:34%,align(left,{tr([Laureando/a:],[Graduating student]);linebreak();author})))
    }
    v(.55fr)
    if second{
      if glm and p("curriculum",d:"none")!="none"{c(p("curriculum"),size:11pt)}
      if not glm and meta.keywords.len()>0{c([#tr([Parole chiave:],[Keywords:]) #keywords()],size:11pt)}
    }else{v(11pt)}
    v(.35fr)
    if has(p("academic_year")){c([#tr([Anno Accademico],[Academic Year]) #p("academic_year")],size:13pt)}
    v(10mm)
  }
  if p("output",d:"thesis")=="abstract"{
    c(meta.title,size:18pt)
    if named{c(author,weight:"regular")}
    v(8mm)
    c(tr([Abstract],[Abstract]),size:14pt)
    set par(first-line-indent:10mm,justify:true)
    if has(s("abstract")){s("abstract")}else if has(s("abstract-en")){s("abstract-en")}
    if meta.keywords.len()>0{v(4pt);strong(tr([Parole chiave: ],[Keywords: ]));keywords()}
  }else{
    cover()
    pagebreak(weak:true)
    cover(second:true)
    pagebreak(weak:true)
    set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:10mm)
    set heading(numbering:"1.1")
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    show heading:set block(above:1.8pt,below:1.8pt,sticky:true)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):h=>{
      if h.numbering!=none{pagebreak(weak:true)}
      h
    }
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
    show figure:set block(above:1.8pt,below:1.8pt)
    show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
    show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:"1")
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt,justify:false)
    show figure.caption:set block(width:100%)
    set figure.caption(separator:text(": "))
    set table(align:left+top)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#n)],supplement:tr([Equazione],[Equation]),number-align:right)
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
      part(tr([Indice],[Contents]),outline(title:none,depth:3,indent:auto))
      if glm{
        if query(figure.where(kind:image)).len()>0{
          heading(numbering:none,outlined:false,tr([Elenco delle figure],[List of figures]))
          outline(title:none,target:figure.where(kind:image))
        }
        if query(figure.where(kind:table)).len()>0{
          heading(numbering:none,outlined:false,tr([Elenco delle tabelle],[List of tables]))
          outline(title:none,target:figure.where(kind:table))
        }
      }
    }
    if named and has(s("dedication")){pagebreak(weak:true);s("dedication")}
    if not law{
      if en and has(s("abstract-en")){
        part([Abstract],s("abstract-en"))
        if has(s("abstract")){part([Riassunto],s("abstract"))}
      }else{
        if has(s("abstract")){part(tr([Riassunto],[Abstract]),s("abstract"))}
        if has(s("abstract-en")){part([Abstract],s("abstract-en"))}
      }
    }
    if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
    if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Conclusioni],[Conclusions]),s("conclusion"),listed:true)}
    if has(s("bibliography")){part(tr([Bibliografia],[Bibliography]),render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:10mm),listed:true)}
    else if has(s("bib_manual")){part(tr([Bibliografia],[Bibliography]),s("bib_manual"),listed:true)}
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
  }
}
