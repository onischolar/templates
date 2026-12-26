#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"magistrale")
  let ba=degree=="laurea"
  let med=degree=="ciclo_unico"
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  let fs=if ba{11pt}else{12pt}
  let lead=fs*.5
  let bodyfont=if not med and p("body_font",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,b)))
  let programme=if has(p("programme")){p("programme")}else if ba{"Infermieristica"}else if med{"Medicina e Chirurgia"}else{"Scienze Infermieristiche e Ostetriche"}
  let cover()={
    v(6mm)
    c([UNIVERSITÀ DEGLI STUDI DI VERONA],size:14pt,weight:"bold")
    v(10pt)
    c(if ba{[LAUREA IN #upper(programme)]}else if med{[Corso di Laurea Magistrale a ciclo unico in #programme]}else{[Corso di Laurea Magistrale in #linebreak() #programme]},size:13pt,weight:"bold")
    if ba and has(p("campus")){c([Sede di #p("campus")])}
    v(1fr)
    c(meta.title,size:16pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:13pt)}
    v(1.6fr)
    if named {
      if has(p("supervisor")){
        strong(if ba{[Relatore:]}else if med{[Relatore]}else{[Relatore/Relatrice]})
        linebreak()
        emph(p("supervisor"))
      }
      if has(p("co_supervisor")){
        v(12pt)
        strong([Correlatore:]);linebreak();emph(p("co_supervisor"))
      }
      v(10pt)
      if ba{
        if has(author){strong([Laureando]);linebreak();author}
      }else if has(author) or has(p("student_id")){
        align(right,block(width:48%,align(left,{
          if has(author){strong([Laureando/a]);linebreak();emph(author)}
          if has(p("student_id")){if has(author){linebreak()};emph([Matricola #p("student_id")])}
        })))
      }
    }
    v(.65fr)
    if has(p("academic_year")){c([Anno Accademico #p("academic_year")],weight:"bold")}
    v(8mm)
  }
  cover()
  if not med{pagebreak(weak:true);cover()}
  pagebreak(weak:true)
  set page(margin:(left:40mm,right:if med{30mm}else{25mm},y:30mm),numbering:none)
  set text(font:bodyfont,size:fs)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  let chapter-no(..ns)={
    let n=ns.pos()
    if n.len()==1{
      if ba{[#n.first().0]}else{[#tr("Capitolo","Chapter") #n.first().]}
    }else{numbering("1.1.",..n)}
  }
  set heading(numbering:chapter-no)
  show heading:set text(size:fs,weight:"bold")
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+fs,below:lead,sticky:true)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    if med{upper(h)}else{h}
  }
  show heading.where(level:3):set text(style:"italic")
  show quote.where(block:true):set block(inset:(left:10mm),above:fs,below:fs)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:0pt,spacing:3pt,first-line-indent:0pt,justify:true)
  show figure:set block(above:fs,below:fs)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:fs)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  set figure.caption(separator:text(". "))
  show figure.caption:c=>context block(width:100%,align(left,{
    if c.numbering!=none{
      strong(c.supplement + [ ] + c.counter.display(c.numbering))
      c.separator
    }
    c.body
  }))
  set math.equation(numbering:n=>[(#n)],supplement:tr([Equazione],[Equation]),number-align:right)
  set table(align:left+top)
  show table.cell:set par(leading:0pt,spacing:3pt,first-line-indent:0pt)
  show table:t=>{
    if t.columns.len()>6{show table.cell:set text(size:10pt);t}else{t}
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
  let abstracts()={
    if en and not med and has(s("abstract-en")){
      part([Abstract],s("abstract-en"))
      if meta.keywords.len()>0{v(fs);strong([Keywords: ]);meta.keywords}
      if has(s("abstract")){part([Riassunto],s("abstract"))}
    }else{
      if has(s("abstract")){
        part(if med{[Riassunto]}else{tr([Riassunto],[Abstract])},s("abstract"))
        if meta.keywords.len()>0{v(fs);strong(if med{[Parole chiave: ]}else{tr([Parole chiave: ],[Keywords: ])});meta.keywords}
      }
      if has(s("abstract-en")){part(if med{[Summary]}else{[Abstract in English]},s("abstract-en"))}
    }
  }
  if med{
    counter(page).update(1)
    set page(numbering:"1",footer:context align(right,text(size:10pt,counter(page).display("1"))))
    abstracts()
  }
  if not med and named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    part(tr([Indice],[Contents]),{
      if med{show outline.entry.where(level:1): e=>upper(e);outline(title:none,depth:3)}
      else{outline(title:none,depth:3)}
    })
    pagebreak(weak:true)
  }
  if not med{counter(page).update(1)}
  set page(numbering:"1",footer:context align(if med{right}else{center},text(size:10pt,counter(page).display("1"))))
  if not med{abstracts()}
  let prose(c) = {
    set par(first-line-indent: (amount: 1em, all: true))
    c
  }
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),prose(s("introduction")),listed:true,owned-heading:true)}
  prose(s("body"))
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),prose(s("conclusion")),listed:true)}
  let appendix()={
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[#tr("Allegato","Appendix") #n.first().]}else{numbering("1.1.",..n)}
      })
      let a=s("appendix")
      let ns=if a.has("children"){a.children}else{(a,)}
      if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
      prose(a)
    }
  }
  let references()={
    if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:fs,leading:lead,hanging-indent:10mm),listed:true)}
    else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
  }
  if ba{references();appendix()}else{appendix();references()}
  if med and named and has(s("acknowledgements")){
    pagebreak(weak:true)
    set page(numbering:none,footer:none)
    part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))
  }
}
