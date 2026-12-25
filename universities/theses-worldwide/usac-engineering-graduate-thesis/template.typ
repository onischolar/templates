#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let grade=p("degree",default:"arts")
  let doctor=grade=="doctoral"
  let arts=grade=="arts"
  let degree-name=if doctor{[Doctorado]}else if arts{[Maestría en Artes o Profesional]}else{[Maestría en Ciencias o Académica]}
  let work-name=if arts{[TRABAJO DE GRADUACIÓN]}else{[TRABAJO DE TESIS]}
  let public=not meta.is_blind
  let author=if public and meta.authors.len()>0{meta.authors.first().name}else{""}
  let candidate=if has(p("professional_prefix")) and has(author){[#p("professional_prefix") #author]}else{author}
  let next()=pagebreak(to:"odd",weak:true)
  let lead=8.7pt
  let c(body)=block(width:100%,align(center,body))
  let title-size=if p("title_size",default:"12")=="10"{10pt}else if p("title_size")=="11"{11pt}else{12pt}
  let title()={
    set par(first-line-indent:0pt,justify:false)
    c(text(size:title-size,weight:"bold",hyphenate:false,upper(meta.title)))
  }
  let date()=[Guatemala#if has(p("month_year")){[, #p("month_year")]}]
  let logo(w)=if has(s("logo")){
    {
      set figure(numbering:none,outlined:false)
      show figure:it=>{
        let parts=oni-parts(it)
        if parts==none{it}else{parts.body}
      }
      show image:set image(width:w)
      s("logo")
    }
  }
  let table-name=[Tabla]
  let figure-name=[Figura]
  show: oni-academic-defaults.with(table-align:left,continued:(i,last)=>if i==0{none}else{
    context align(left,[Continuación de la tabla #counter(figure.where(kind:table)).display("1").])
  })
  show: oni-figures.with(layout:q=>{
    q.captions
    q.words
    q.body
    if q.note!=none{
      block(width:100%,above:6pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
        q.note
      })
    }
    q.footnotes
  })
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"es",region:"GT",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:1.27cm,all:true),leading:lead,spacing:29.4pt,justify:true)
  set page(paper:"us-letter",binding:left,margin:(inside:4cm,outside:2.5cm,top:4cm,bottom:2.5cm),numbering:none,header:none,footer:none)
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    grid(columns:(22mm,1fr),column-gutter:4mm,align:(left+top,left+top),
      logo(20mm),[
        Universidad de San Carlos de Guatemala \
        Facultad de Ingeniería \
        Escuela de Estudios de Postgrado \
        #if has(p("program")){p("program")}else{degree-name}
      ])
    v(1fr)
    title()
    if doctor and has(p("research_line")){v(18pt);c(p("research_line"))}
    v(1fr)
    if has(candidate){c(strong(candidate))}
    if public and has(p("advisor")){c([Asesorado por #p("advisor")])}
    v(.35fr)
    c(date())
    v(.15fr)
  }
  next()
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c([UNIVERSIDAD DE SAN CARLOS DE GUATEMALA])
    if has(s("logo")){v(5pt);c(logo(36mm));v(5pt)}
    c([FACULTAD DE INGENIERÍA])
    v(.7fr)
    title()
    v(16pt)
    c(work-name)
    v(12pt)
    c([PRESENTADO A LA JUNTA DIRECTIVA DE LA \
      FACULTAD DE INGENIERÍA \
      POR])
    v(.65fr)
    if has(candidate){c(strong(upper(candidate)))}
    if public and has(p("advisor")){c(upper([Asesorado por #p("advisor")]))}
    v(12pt)
    c([AL CONFERÍRSELE EL TÍTULO DE])
    v(12pt)
    if has(p("credential")){c(strong(upper(p("credential"))))}
    v(.5fr)
    c(upper(date()))
  }
  next()
  let roles(labels,values)={
    let list=values.split(regex("\s*;\s*"))
    let cells=labels.enumerate().map(x=>(
      x.last(),list.at(x.first(),default:"")
    )).flatten()
    grid(columns:(auto,1fr),column-gutter:10mm,row-gutter:6pt,align:(left+top,left+top),..cells)
  }
  if public and (has(p("board")) or has(p("exam_panel")) or has(s("committee"))){
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      c([UNIVERSIDAD DE SAN CARLOS DE GUATEMALA])
      c([FACULTAD DE INGENIERÍA])
      if has(s("logo")){v(12pt);c(logo(36mm))}
      v(26pt)
      c(strong[NÓMINA DE JUNTA DIRECTIVA])
      v(12pt)
      if has(s("committee")){s("committee")}else{
        if has(p("board")){roles(("DECANO","VOCAL I","VOCAL II","VOCAL III","VOCAL IV","VOCAL V","SECRETARIA"),p("board"))}
        v(26pt)
        c(strong(if arts{[TRIBUNAL QUE PRACTICÓ EL EXAMEN DE DEFENSA DE TRABAJO DE GRADUACIÓN]}else{[TRIBUNAL QUE PRACTICÓ EL EXAMEN DE DEFENSA DE TESIS]}))
        v(12pt)
        if has(p("exam_panel")){roles(("DECANO","EXAMINADOR","EXAMINADOR","EXAMINADOR","SECRETARIO"),p("exam_panel"))}
      }
    }
    next()
  }
  if public and has(author){
    {
      c(text(size:14pt,weight:"bold",[HONORABLE TRIBUNAL EXAMINADOR]))
      v(.55fr)
      set par(first-line-indent:0pt)
      [En cumplimiento con los preceptos que establece la ley de la Universidad de San Carlos de Guatemala, presento a su consideración mi trabajo de graduación titulado:]
      v(.4fr)
      title()
      v(.4fr)
      if has(s("declaration")){s("declaration")}else{
        [Tema que me fuera #if arts{[asignado]}else{[aprobado]} por la Dirección de la Escuela de Estudios de Postgrado#if has(p("approval_date")){[, con fecha #p("approval_date")]}.]
      }
      v(.4fr)
      align(right,strong(candidate))
      v(.1fr)
    }
    next()
  }
  let preliminary(title,body)={
    c(text(size:14pt,weight:"bold",title))
    v(68pt)
    {
      set par(first-line-indent:0pt)
      body
    }
    next()
  }
  if public and has(s("dedication")){preliminary([ACTO QUE DEDICO A:],s("dedication"))}
  if public and has(s("acknowledgements")){preliminary([AGRADECIMIENTOS A:],s("acknowledgements"))}

  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(sticky:true,above:0pt,below:72.5pt)
  show heading.where(level:2):set block(sticky:true,above:29.4pt,below:29.4pt)
  show heading.where(level:3):set block(sticky:true,above:29.4pt,below:29.4pt)
  show heading.where(level:4):set block(sticky:true,above:29.4pt,below:29.4pt)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:4):set align(left)
  show heading.where(level:1,numbering:"1."):it=>{
    next()
    context block(width:100%,sticky:true,above:0pt,below:72.5pt,align(center,[
      #counter(heading).display(it.numbering)#h(20pt)#upper(it.body)
    ]))
  }
  let subheading(it,indent,number-width)=context block(
    width:100%,sticky:true,above:29.4pt,below:29.4pt,inset:(left:indent),
    grid(columns:(number-width,1fr),align:(left+top,left+top),counter(heading).display(it.numbering),it.body)
  )
  show heading.where(level:2,numbering:"1."):it=>subheading(it,0pt,49.7pt)
  show heading.where(level:3,numbering:"1."):it=>subheading(it,49.7pt,56.7pt)
  show heading.where(level:4,numbering:"1."):it=>subheading(it,106.4pt,70.9pt)
  show figure.where(kind:image):set figure(supplement:figure-name,numbering:"1")
  show figure.where(kind:table):set figure(supplement:table-name,numbering:"1")
  set figure.caption(position:top)
  show figure.caption:cap=>block(width:100%,sticky:true,below:4pt,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    set text(size:12pt)
    align(left,[
      #strong([#cap.supplement#if cap.numbering!=none{[ ];cap.counter.display(cap.numbering)}.]) \
      #emph(cap.body)
    ])
  })
  show figure:set block(above:12pt,below:12pt)
  show table:set text(size:12pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show table.cell:set align(left+top)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show math.equation:set block(above:lead,below:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show quote.where(block:true):set block(inset:(left:1.27cm))
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==none{link(it.target,e.body)}else{it}
  }
  let section(title,body,listed:true,owned-heading:false)={
    next()
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(level:1,numbering:none,outlined:listed,title)
      body
    }
  }
  let has-index=has(s("abstract")) or has(s("introduction"))
  context if has-index or query(heading.where(outlined:true)).len()>0{
    counter(page).update(1)
    set page(numbering:"I",number-align:bottom+center,footer:context align(center,counter(page).display("I")),footer-descent:16pt)
    heading(level:1,numbering:none,outlined:false,[ÍNDICE GENERAL])
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry:e=>{
        let el=e.element
        let title=if el.func()==heading and el.level==1{upper(e.body())}else{e.body()}
        link(el.location(),e.indented(e.prefix(),[#title #box(width:1fr,e.fill) #e.page()]))
      }
      outline(title:none,depth:4,indent:depth=>(0pt,35.4pt,85.1pt,141.8pt).at(depth,default:141.8pt))
    }
    context if query(figure.where(kind:image,numbering:"1",outlined:true)).len()>0 or query(figure.where(kind:table,numbering:"1",outlined:true)).len()>0{
      section([ÍNDICE DE ILUSTRACIONES],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        show outline.entry:e=>link(e.element.location(),e.indented(strong([#e.prefix().]),[#e.body() #box(width:1fr,e.fill) #e.page()]))
        if query(figure.where(kind:image,numbering:"1",outlined:true)).len()>0{
          c(strong[FIGURAS])
          v(18pt)
          outline(title:none,target:figure.where(kind:image,numbering:"1",outlined:true))
        }
        if query(figure.where(kind:table,numbering:"1",outlined:true)).len()>0{
          v(24pt)
          c(strong[TABLAS])
          v(18pt)
          outline(title:none,target:figure.where(kind:table,numbering:"1",outlined:true))
        }
      })
    }
    if has(s("symbols")){section([LISTA DE SÍMBOLOS],s("symbols"))}
    if has(s("glossary")){section([GLOSARIO],s("glossary"))}
    if has(s("abstract")){section([RESUMEN],s("abstract"))}
    if has(s("problem")){section([PLANTEAMIENTO DEL PROBLEMA],s("problem"))}
    if has(s("objectives")){section([OBJETIVOS E HIPÓTESIS],s("objectives"))}
    if not doctor and has(s("methodology-summary")){section([RESUMEN DEL MARCO METODOLÓGICO],s("methodology-summary"))}
    if has(s("introduction")){section([INTRODUCCIÓN],s("introduction"),owned-heading:true)}
    next()
  }
  set page(numbering:"1",number-align:bottom+center,footer:context align(center,counter(page).display("1")),footer-descent:16pt)
  counter(page).update(1)
  counter(heading).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(math.equation).update(0)
  {
    set heading(numbering:"1.",supplement:[Capítulo])
    s("body")
  }
  if has(s("conclusion")){section([CONCLUSIONES],s("conclusion"),owned-heading:true)}
  if has(s("recommendations")){section([RECOMENDACIONES],s("recommendations"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    section([REFERENCIAS],{
      set par(first-line-indent:0pt,leading:lead,spacing:29.4pt,justify:true)
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:29.4pt,hanging-indent:1.27cm)
    })
  }
  let extras(title,key,supp,prefix)=if has(s(key)){
    section(title,{
      {
        set heading(numbering:"1",supplement:supp,outlined:false)
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        show figure.where(kind:image):set figure(numbering:n=>[#prefix.#n])
        show figure.where(kind:table):set figure(numbering:n=>[#prefix.#n])
        set math.equation(numbering:n=>[(#prefix.#n)])
        show heading.where(level:1,numbering:"1"):h=>block(width:100%,sticky:true,above:18pt,below:18pt,{
          set text(size:12pt)
          set par(first-line-indent:0pt,justify:false,leading:lead)
          align(left,[#strong([#supp #counter(heading).display("1").]) \ #emph(h.body)])
        })
        s(key)
      }
    })
  }
  extras([APÉNDICES],"appendix",[Apéndice],"A")
  extras([ANEXOS],"annex",[Anexo],"N")
}
