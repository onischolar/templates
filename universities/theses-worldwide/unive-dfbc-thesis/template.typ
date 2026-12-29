#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(x:10mm))
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"magistrale")
  let ba=degree=="laurea"
  let phd=degree=="dottorato"
  let joint=p("joint_degree",d:"none")
  let pnrr=phd and p("pnrr",d:"none")!="none"
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:15mm,numbering:none,header:none,footer:none)
  set text(font:latin-sans,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,b)))
  let schoolmark()={
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      align(left,s("cover-logo"))
    }else{
      text(size:14pt,weight:"bold",tr([Università #linebreak() Ca’ Foscari #linebreak() Venezia],[Ca’ Foscari University #linebreak() of Venice]))
    }
  }
  let label(t,x)=if has(x){
    strong(t);linebreak();x;v(8pt)
  }
  schoolmark()
  if pnrr{
    c([ANNO ACCADEMICO / ACADEMIC YEAR],size:12pt)
    if has(p("academic_year")){c(p("academic_year"))}
  }
  v(.7fr)
  let programme=if has(p("programme")){p("programme")}else{[]}
  if phd{
    c(tr([Corso di Dottorato di ricerca],[PhD Programme]),size:16pt)
    if has(programme){c([#tr("in","in") #programme],size:16pt)}
    if has(p("cycle")){c([#tr("ciclo","cycle") #p("cycle")])}
  }else{
    c(if ba{tr([Corso di Laurea],[Bachelor’s Degree Programme])}else{tr([Corso di Laurea magistrale],[Master’s Degree Programme])},size:16pt)
    if has(programme){c([in #programme],size:16pt)}
    if joint!="none" and has(p("partner")){
      v(6pt)
      c(if joint=="double"{tr([Doppio Diploma con],[Double Degree Programme with])}else{tr([Joint Degree con],[Joint Degree Programme with])})
      c(p("partner"))
    }
  }
  v(.5fr)
  if not pnrr{
    c(if phd{tr([Tesi di Ricerca],[Research Thesis])}else if ba{tr([Elaborato finale],[Final Paper])}else{tr([Tesi di Laurea],[Thesis])},size:16pt)
    if phd and has(p("cotutelle")){c([#tr("in cotutela con","under joint supervision with") #p("cotutelle")])}
    v(12pt)
  }
  c(meta.title,size:20pt,weight:"bold")
  if has(p("subtitle")){c(p("subtitle"),size:14pt)}
  if phd and has(p("ssd")){c([SSD: #p("ssd")])}
  v(1.65fr)
  if named{
    if phd{label(tr([Coordinatore del Dottorato],[PhD Coordinator]),p("coordinator"))}
    label(if phd{tr([Supervisore],[Supervisor])}else{tr([Relatrice/Relatore],[Supervisor])},p("supervisor"))
    label(if phd{tr([Supervisore cotutela],[Co-supervisor])}else{tr([Correlatrice/Correlatore],[Co-supervisor])},p("co_supervisor"))
    if not phd and joint!="none"{
      label(tr([Supervisore Tesi],[Partner university supervisor]),p("foreign_supervisor"))
      label(tr([Supervisore dell’attività svolta all’estero],[Mobility supervisor]),p("mobility_supervisor"))
    }
    v(8pt)
    if has(author) or has(p("student_id")){
      strong(if phd{tr([Dottorando/Dottoranda],[Doctoral Candidate])}else{tr([Laureanda/Laureando],[Degree Candidate])});linebreak()
      if has(author){author;linebreak()}
      if has(p("student_id")){[#tr("Matricola","Student ID number") #p("student_id")]}
      v(10pt)
    }
  }
  if not phd{label(tr([Anno Accademico],[Academic Year]),p("academic_year"))}
  if pnrr and named and has(s("pnrr-brand")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center,s("pnrr-brand"))
  }
  pagebreak(weak:true)
  set page(margin:(x:30mm,y:35mm),numbering:none)
  set text(font:latin-serif,size:12pt)
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:5mm)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show heading:set block(above:42pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:0pt,below:96pt,sticky:true)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set block(above:24pt,below:6pt,sticky:true)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set block(above:24pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    h
  }
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set block(above:18pt,below:18pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:0pt,spacing:3pt,first-line-indent:0pt,justify:true)
  show figure:set block(above:18pt,below:18pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:0pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  set figure.caption(separator:text(". "))
  show figure.caption:c=>context block(width:100%,align(left,{
    if c.numbering!=none{
      c.supplement + [ ] + c.counter.display(c.numbering)
      c.separator
    }
    c.body
  }))
  set table(align:left+top)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show table:t=>{
    if t.children.any(c=>c.func()==table.header){
      show table.cell.where(y:0): c=>{
        set text(size:10pt,style:"italic",weight:"regular")
        show strong: it=>it.body
        c
      }
      if t.columns.len()>6{show table.cell:set text(size:10pt);t}else{t}
    }else if t.columns.len()>6{
      show table.cell:set text(size:10pt)
      t
    }else{t}
  }
  set math.equation(numbering:n=>[(#n)],supplement:tr([Equazione],[Equation]),number-align:right)
  let part(t,body,listed:false,numbered:false,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    pagebreak(weak:true)
    if numbered{if owned-root==none{heading(level:1,t)}else{slot-nodes.at(owned-root)}}
    else{
      show heading.where(level:1):set block(above:0pt,below:6pt,sticky:true)
      if owned-root==none{heading(numbering:none,outlined:listed,t)}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    }
    remaining-slot
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(right,text(size:10pt,counter(page).display("1"))))
  context if query(heading.where(outlined:true)).len()>0{part(tr([Indice],[Contents]),outline(title:none,depth:3))}
  if en and has(s("abstract-en")){
    part([Abstract],s("abstract-en"))
    if meta.keywords.len()>0{v(6pt);strong([Keywords: ]);meta.keywords}
    if has(s("abstract")){part([Riassunto],s("abstract"))}
  }else{
    if has(s("abstract")){
      part(tr([Riassunto],[Abstract]),s("abstract"))
      if meta.keywords.len()>0{v(6pt);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
    }
    if has(s("abstract-en")){part([Abstract in English],s("abstract-en"))}
  }
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),numbered:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),numbered:true)}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr("Appendice","Appendix") #numbering("A",..n)]}
      else{numbering("A.1",..n)}
    })
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
    a
  }
  if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:6pt,hanging-indent:5mm),listed:true)}
  else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
  if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
  if pnrr{
    pagebreak(weak:true)
    set page(margin:15mm,numbering:none,footer:none)
    set text(font:latin-sans,size:11pt)
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
    schoolmark()
    v(1fr)
    c([Borsa di dottorato cofinanziata con risorse dell’Unione europea – NextGeneration EU],size:11pt)
    c([Piano Nazionale di Ripresa e Resilienza – Missione 4 – Componente 1 – Riforma 4.1 – Riforma dei Dottorati],size:11pt)
    v(4pt)
    c(if p("pnrr")=="3.4"{[M4C1 – Investimento 3.4 – Didattica e competenze universitarie avanzate: Dottorati dedicati alle transizioni digitali e ambientali]}
    else if p("pnrr")=="4.1"{[M4C1 – Investimento 4.1 – Estensione del numero di dottorati di ricerca e dottorati innovativi per la Pubblica Amministrazione e il patrimonio culturale]}
    else{[M4C2 – Investimento 3.3 – Introduzione di dottorati innovativi che rispondono ai fabbisogni di innovazione delle imprese e promuovono l’assunzione dei ricercatori dalle imprese]},size:10pt)
    if named and has(p("cup")){c([CUP #p("cup")],size:11pt)}
    if named and has(s("pnrr-brand")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      align(center,s("pnrr-brand"))
    }
  }
  if named and not pnrr and has(s("pnrr-brand")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([Il marchio PNRR non è incluso in questo formato. Selezionare Dottorato e il finanziamento PNRR pertinente, se applicabile.],[PNRR branding is not included in this format. Select Dottorato and the applicable PNRR funding option.])))}
}
