#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,fallback:"")={let v=meta.at(k,default:fallback);if v in (none,""){fallback}else{v}}
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let master=g("degree")=="master"
  let named=not meta.is_blind
  let au=if named{meta.authors.map(a=>a.name)}else{()}
  let lead=if master{8.6pt}else{4.9pt}
  let pitch=12pt+lead
  let dark=rgb("4f81bd")
  let pale=rgb("dbe5f1")
  let doc-blue=rgb("b5c7e8")
  let doc-border=rgb("4273c5")
  let margin=if master{85pt}else{72pt}
  let next()=pagebreak(weak:true)
  let centre(c,size:14pt,weight:"regular",style:"normal",below:0pt) = block(width:100%,above:0pt,below:below,{
    set text(size:size,weight:weight,style:style)
    set par(justify:false,first-line-indent:0pt,spacing:4pt,leading:5pt)
    align(center,c)
  })
  let bar(c,fill:dark,size:11pt,light:true) = block(width:100%,above:0pt,below:lead,sticky:true,fill:fill,inset:(x:2pt,y:3pt),{
    set text(size:size,weight:"bold",fill:if light{white}else{black})
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  })
  let front(c,outlined:false)={
    show heading:it=>it.body
    let h=heading(level:1,numbering:none,outlined:outlined,c)
    if master{bar(upper(h))}else if c==[Agradecimientos]{block(width:100%,below:lead,sticky:true,text(size:12pt,weight:"bold",h))}else{block(width:100%,below:pitch,sticky:true,pad(left:18pt,text(size:18pt,weight:"regular",fill:rgb("596c8c"),h)))}
  }
  set document(title:meta.title,author:au)
  set text(font:latin-sans,size:12pt,lang:"es",region:"AR",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:if master{0pt}else{14.2pt},all:false),leading:lead,spacing:if master{8.6pt}else{6pt})
  show link:set text(fill:black)
  let folio-master()=context align(right,text(size:10pt,counter(page).display("1")))
  set page(paper:"a4",margin:(x:margin,top:72pt,bottom:72pt),numbering:none,header:none,
    footer-descent:10pt,footer:if master{folio-master()}else{none},
    background:if master{none}else{align(center+horizon,rect(width:510pt,height:756pt,stroke:3pt+doc-border))})
  if master {
    v(16pt)
    if has("university-logo") or has("faculty-logo") {
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:112pt,height:82pt,fit:"contain")
      align(center,grid(columns:(auto,auto),align:center,column-gutter:10pt,
        if has("university-logo"){part("university-logo")},if has("faculty-logo"){part("faculty-logo")}))
    }else{v(82pt)}
    v(20pt)
    centre(text(tracking:2pt)[UNIVERSIDAD NACIONAL DE LA PLATA],size:14pt,weight:"bold",below:6pt)
    centre([FACULTAD DE CIENCIAS MÉDICAS],below:6pt)
    centre([DEPARTAMENTO DE POSTGRADO],size:12pt,below:22pt)
    centre(upper(g("institution")),below:22pt)
    if g("hospital")!=""{centre(upper(g("hospital")),size:11pt,below:16pt)}
    v(1fr)
    align(center,line(length:100%,stroke:.6pt))
    v(12pt)
    centre([MAESTRÍA EN NUTRICIÓN HUMANA],size:16pt,weight:"bold",below:3pt)
    centre([Producción Científica: Tesina],size:16pt,below:25pt)
    centre(upper(meta.title),size:12pt,weight:"bold",style:"italic",below:20pt)
    if named and au.len()>0 {centre([Tesista: #au.join(", ")],below:7pt)}
    if named and g("director")!=""{centre([Director/a: #g("director")],below:7pt)}
    if named and g("codirector")!=""{centre([Codirector/a: #g("codirector")],below:7pt)}
    if named and g("programme_director")!=""{centre([Director/a de la Carrera: #g("programme_director")],size:12pt,below:7pt)}
    if g("year")!=""{centre(g("year"),size:12pt)}
    v(1fr)
  } else {
    v(25pt)
    block(width:100%,height:200pt,above:0pt,below:0pt,{
      if has("university-logo") {
        set figure(numbering:none,outlined:false)
        show figure:f=>f.body
        show image:set image(width:180pt,height:200pt,fit:"contain")
        align(center,part("university-logo"))
      }
    })
    v(36pt)
    centre([Universidad Nacional de La Plata],below:8pt)
    centre([Facultad de Ciencias Médicas],below:8pt)
    centre([Tesis Doctoral],below:60pt)
    centre([Título:],below:30pt)
    centre(upper(meta.title),size:16pt,weight:"bold",below:35pt)
    if named and au.len()>0{centre([Autor/a: #au.join(", ")],below:8pt)}
    if named and g("director")!=""{centre([Director/a: #g("director")],below:8pt)}
    if named and g("codirector")!=""{centre([Codirector/a: #g("codirector")],below:8pt)}
    centre(g("year"))
  }
  next()
  let curr()=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page()).last(default:none)
  set page(numbering:"1",background:none,header-ascent:29pt,footer-descent:11pt,
    header:context if not master{
      let h=curr()
      align(right,text(size:12pt,if h==none{[Resumen]}else{h.body}))
      place(top+right,dx:72pt,dy:25.5pt,rect(width:72pt,height:20.6pt,fill:doc-blue,stroke:none))
    },
    footer:if master{folio-master()}else{context align(right,move(dx:58pt,circle(radius:22pt,stroke:1pt+rgb("afc2da"),fill:none,align(center+horizon,text(size:12pt,counter(page).display("1"))))))})
  // Both original degrees count the cover; the doctoral cover folio is suppressed only visually.
  let contents()=context if query(heading.where(outlined:true)).len()>0 {
    front(if master{[TABLA DE CONTENIDO]}else{[Índice de contenido]})
    set text(size:if master{12pt}else{10pt})
    set par(leading:4pt,spacing:4pt)
    show outline.entry:it=>{
      let h=it.element
      let prefix=if h.depth==1 and h.supplement==[Anexo]{[ANEXO #it.prefix(): ]}else if master and h.depth==1 and h.numbering!=none{[CAPÍTULO #it.prefix(): ]}else{it.prefix()}
      let c=if h.depth==1{upper(it.body())}else if not master and h.depth==3{emph(it.body())}else{it.body()}
      link(h.location(),it.indented(prefix,[#if not master and h.depth==1{strong(c)}else{c} #box(width:1fr,it.fill) #it.page()]))
    }
    outline(title:none,depth:4,indent:auto)
    next()
  }
  let lists()=context {
    let tables=query(figure.where(kind:table,outlined:true))
    let figures=query(figure.where(kind:image,outlined:true))
    if master {
      if tables.len()>0 {front([ÍNDICE DE TABLAS]);outline(title:none,target:figure.where(kind:table,outlined:true));next()}
      if figures.len()>0 {front([ÍNDICE DE FIGURAS]);outline(title:none,target:figure.where(kind:image,outlined:true));next()}
    }else if tables.len()>0 or figures.len()>0{
      front([Índice de figuras])
      set text(size:10pt)
      if tables.len()>0 {strong[Tablas];outline(title:none,target:figure.where(kind:table,outlined:true))}
      if figures.len()>0 {strong[Ilustraciones];outline(title:none,target:figure.where(kind:image,outlined:true))}
      next()
    }
  }
  if master and named and has("acknowledgements"){
    front([AGRADECIMIENTOS],outlined:true)
    part("acknowledgements")
    next()
  }
  contents()
  lists()
  if has("abbreviations"){
    front([Abreviaturas])
    part("abbreviations")
    next()
  }
  if not master and named and has("acknowledgements"){
    front([Agradecimientos])
    part("acknowledgements")
    next()
  }
  if named and has("dedication"){
    align(right,part("dedication"))
    next()
  }
  counter(heading).update(0)
  set heading(numbering:if master{"1.1"}else{none},supplement:[Capítulo])
  show heading:set par(justify:false,first-line-indent:0pt)
  let num(it)=context if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}
  show heading.where(level:1):it=>{
    next()
    if master {
      bar([#if it.numbering!=none{[CAPÍTULO #num(it): ]}#upper(it.body)])
    } else {
      block(width:100%,above:0pt,below:lead+15pt,sticky:true,pad(left:18pt,stack(dir:ttb,spacing:15pt,
        line(length:100%,stroke:.6pt),text(font:latin-serif,size:18pt,weight:"bold",it.body))))
    }
  }
  show heading.where(level:2):it=>if master{bar([#num(it) #upper(it.body)],fill:pale,light:false)}else{block(width:100%,above:lead,below:lead,sticky:true,pad(left:18pt,text(size:14pt,weight:"bold",style:"italic",it.body)))}
  show heading.where(level:3):it=>if master{bar([#num(it) #upper(it.body)],fill:rgb("edf2f7"),size:10pt,light:false)}else{block(width:100%,above:lead,below:lead,sticky:true,pad(left:18pt,text(size:12pt,weight:"bold",it.body)))}
  show heading.where(level:4):it=>block(width:100%,above:lead,below:lead,sticky:true,text(size:12pt,weight:"bold",style:"italic")[#num(it) #it.body])
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and el.numbering==none{link(it.target,el.body)}else{it}
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:if master{[Figura]}else{[Ilustración]})
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:if master{bottom}else{top})
  show figure.caption:cap=>block(width:100%,above:0pt,below:0pt,sticky:true,{
    set text(size:if master{if cap.kind==table{11pt}else{10pt}}else{12pt})
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    align(if master{left}else{center},cap)
  })
  set figure.caption(separator:[: ])
  show figure:set block(above:lead,below:lead)
  set table(align:left+top,stroke:if master{.4pt}else{.4pt+rgb("dbe5f1")},fill:(_,y)=>if y==0{if master{rgb("eeeeee")}else{pale}}else{none})
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:9pt)
  if has("abstract"){
    heading(level:1)[Resumen]
    part("abstract")
    if meta.keywords!=""{parbreak();[*Palabras clave:* #meta.keywords]}
  }
  if has("introduction"){
    let intro-content=part("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not intro-titled{heading(level:1)[Introducción]};intro-content
  }
  if has("body"){part("body")}
  if has("conclusions"){
    let section-content=part("conclusions")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not section-titled{heading(level:1,if master{[Conclusión]}else{[Conclusiones]})};section-content
  }
  if has("bibliography") or has("bib_manual"){
    heading(level:1)[Bibliografía]
    if has("bibliography") {render-bib(part("bibliography"),size:if master{12pt}else{10pt},leading:lead,entry-spacing:lead,hanging-indent:18pt)}else{part("bib_manual")}
  }
  if has("appendix"){
    heading(level:1,numbering:none)[Anexos]
    counter(heading).update((0,0))
    set heading(numbering:"A.1",supplement:[Anexo])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:pitch,below:lead,sticky:true,text(size:12pt,weight:"bold")[Anexo #num(it): #it.body])
    }
    let a=part("appendix")
    let heads=a.fields().at("children",default:(a,)).filter(x=>x.func()==heading and x.depth==1)
    if heads.len()==0 {heading(level:1)[Material complementario]}
    a
  }
}
