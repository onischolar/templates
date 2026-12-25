#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0 {block(width:100%,align(center,[continúa]))},repeat-caption:false)
  let g(k, fallback:"") = {let v=meta.at(k,default:fallback); if v in (none,""){fallback}else{v}}
  let part(k) = slots.at(k,default:none)
  let has(k) = part(k) not in (none,[],[ ])
  let named = not meta.is_blind
  let au=if named{meta.authors.map(a=>a.name)}else{()}
  let doctoral=g("degree")=="doctoral"
  let degree=g("degree_name",fallback:if doctoral{"Doctor en Ciencias"}else{"Maestro en Ciencias"})
  let faculty=g("faculty")
  let advisor=if named{g("advisor")}else{""}
  let date=g("date")
  let people=if named{g("committee").split("\n").filter(x=>x!="")}else{()}
  let pitch=27.6pt
  let lead=15.6pt
  let single-lead=1.8pt
  let indent=5*3pt
  let width=8.5in-65mm
  let next()=pagebreak(weak:true)
  let centered(c, leading:lead, below:0pt)=block(width:100%,above:0pt,below:below,align(center,{
    set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading)
    c
  }))
  let front-title(c, top:3*pitch)={
    v(top)
    centered(upper(c),below:1.5*pitch)
  }
  set document(title:meta.title,author:au)
  set text(font:latin-serif,size:12pt,lang:"es",region:"MX",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:indent,all:true),justify:false,leading:lead,spacing:lead)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:(left:40mm,right:25mm,top:25mm,bottom:25mm),
    header:none,footer:none,numbering:none)
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    centered([UNIVERSIDAD AUTÓNOMA DE NUEVO LEÓN],below:pitch)
    if faculty!=""{centered(upper(faculty))}
    v(1fr)
    if has("university-logo") {
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:50mm,height:50mm,fit:"contain")
      centered(part("university-logo"))
    }
    v(1fr)
    centered(upper(meta.title))
    if au.len()>0 {
      v(1fr)
      centered([Por],below:1.5*pitch)
      centered(upper(au.join(", ")))
    }
    v(1fr)
    centered([Como requisito parcial para obtener el Grado de],leading:single-lead)
    centered(upper(degree),leading:single-lead)
    v(1fr)
    centered(date)
    v(1.5*pitch)
  }
  next()
  set page(numbering:"i",footer:context align(center,counter(page).display("i")))
  // Separate approval page, only when the author provides the committee's names.
  if named and (people.len()>0 or advisor!="" or g("graduate_head")!="") {
    set par(first-line-indent:0pt,justify:false,leading:single-lead,spacing:single-lead)
    v(20mm)
    centered(upper(meta.title),below:.6*pitch)
    let jury=if people.len()>0{people}else{()}
    let signed=(if advisor!=""{(advisor+" — Asesor(a) de Tesis",)}else{()})+jury+(if g("graduate_head")!=""{(g("graduate_head")+" — Jefe de la División de Estudios de Posgrado",)}else{()})
    for n in signed {
      v(1fr)
      centered(line(length:70%,stroke:.5pt),leading:single-lead)
      centered(n,leading:single-lead)
    }
    v(1fr)
    next()
  }
  if named and has("acknowledgements"){
    front-title([AGRADECIMIENTOS])
    part("acknowledgements")
    next()
  }
  if named and has("dedication"){
    front-title([DEDICATORIA])
    part("dedication")
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    front-title([TABLA DE CONTENIDO])
    show outline.entry: it=>{
      let h=it.element
      let annex=h.depth==1 and h.supplement==[Apéndice]
      let label-text=if annex{
        [APÉNDICE #if h.numbering!=none{it.prefix()} #if h.body!=[Apéndice]{upper(it.body())}]
      }else if h.depth==1{upper(it.body())}else{it.body()}
      let prefix=if annex{[]}else{it.prefix()}
      link(h.location(),it.indented(prefix,[#label-text #box(width:1fr,it.fill) #it.page()]))
    }
    outline(title:none,depth:5,indent:auto)
    next()
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0{
    front-title([LISTA DE TABLAS])
    outline(title:none,target:figure.where(kind:table,outlined:true))
    next()
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0{
    front-title([LISTA DE FIGURAS])
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  if has("symbols"){
    front-title([LISTA DE SÍMBOLOS])
    part("symbols")
    next()
  }
  if has("nomenclature"){
    front-title([NOMENCLATURA])
    part("nomenclature")
    next()
  }
  if has("abstract"){
    set par(first-line-indent:0pt,leading:single-lead,spacing:6pt)
    centered([RESUMEN],leading:single-lead,below:7pt)
    grid(columns:(1fr,auto),column-gutter:12pt,align:(left,right),
      if named{au.join(", ")}else{[]},date)
    [Universidad Autónoma de Nuevo León]
    if faculty!=""{parbreak();faculty}
    if g("city")!=""{parbreak();g("city")}
    parbreak()
    [Título del Estudio: #upper(meta.title)]
    parbreak()
    grid(columns:(1fr,1fr),column-gutter:12pt,align:(left,right),
      context [Número de páginas: #counter(page).at(locate(<uanl-last-numbered>)).first()],
      [Candidato(a) para el Grado de #degree])
    if g("area")!=""{parbreak();[Área de Estudio: #g("area")]}
    parbreak()
    strong[Propósito y Método del Estudio:]
    h(.25em)
    part("abstract")
    if has("abstract-contributions"){
      parbreak()
      strong[Contribuciones y Conclusiones:]
      h(.25em)
      part("abstract-contributions")
    }
    if named and advisor!=""{
      v(12pt)
      [FIRMA DEL ASESOR: #line(length:45%,stroke:.5pt)]
    }
    next()
  }
  let opening() = query(heading.where(level:1)).any(h=>h.location().page()==here().page()) or query(<uanl-first>).any(h=>h.location().page()==here().page())
  set page(numbering:"1",
    header-ascent:24pt,
    header:context if not opening(){align(right,counter(page).display("1"))},
    footer:context if opening(){align(center,counter(page).display("1"))})
  counter(page).update(1)
  [#metadata(none)<uanl-first>]
  set heading(numbering:"1.1",supplement:[Capítulo])
  let num(it)=context if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}
  let main-level=heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:4))
  show main-level:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):it=>{
    next()
    v(3*pitch)
    if it.numbering!=none{
      centered([CAPÍTULO #num(it)],below:1.5*pitch)
    }
    block(width:100%,above:0pt,below:1.5*pitch,sticky:true,
      centered(upper(it.body)))
  }
  show heading.where(level:2):it=>block(width:100%,above:1.5*pitch,below:1.5*pitch,sticky:true,
    centered([#num(it) #it.body]))
  show heading.where(level:3):it=>block(width:100%,above:1.5*pitch,below:1.5*pitch,sticky:true,{
    set par(leading:single-lead)
    [#num(it) #it.body]
  })
  show heading.where(level:4):it=>block(width:100%,above:1.5*pitch,below:pitch,sticky:true,{
    set par(leading:single-lead)
    pad(left:indent,[#num(it) #it.body.])
  })
  show heading.where(level:5):it=>[#num(it) #it.body. ]
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and el.numbering==none{link(it.target,el.body)}else{it}
  }
  set figure(numbering:"1",gap:pitch)
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption.where(kind:table):cap=>block(width:100%,above:0pt,below:0pt,sticky:true,{
    set par(first-line-indent:0pt,leading:single-lead,spacing:single-lead)
    centered(context [TABLA #cap.counter.display(cap.numbering)],leading:single-lead)
    v(pitch)
    centered(cap.body,leading:single-lead)
  })
  show figure.caption.where(kind:image):cap=>block(width:100%,above:0pt,below:0pt,
    centered(cap,leading:single-lead))
  set figure.caption(separator:[. ])
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,justify:false)
  // University format: repeat the header with continúa on continuation pages, never repeat the title.
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if has("introduction"){
    let intro-content=part("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
    }}else{heading(level:1,numbering:none)[Introducción];intro-content}
  }
  if has("body"){oni-run-in-headings(part("body"),levels:(5,))}
  if has("conclusions"){
    heading(level:1,numbering:none)[Conclusiones]
    part("conclusions")
  }
  if has("bibliography") or has("bib_manual"){
    heading(level:1,numbering:none)[Bibliografía]
    if has("bibliography"){
      render-bib(part("bibliography"),size:12pt,leading:single-lead,entry-spacing:lead,hanging-indent:indent)
    }else{part("bib_manual")}
  }
  if has("appendix"){
    let a=part("appendix")
    let nodes=a.fields().at("children",default:(a,))
    let tops=nodes.filter(n=>n.func()==heading and n.depth==1)
    let many=tops.len()>1
    if many{
      next()
      [#metadata(none)<uanl-first>]
      v(1fr)
      centered([APÉNDICES])
      v(1fr)
      next()
    }
    counter(heading).update(0)
    set heading(numbering:if many{"A.1"}else{none},supplement:[Apéndice])
    show heading.where(level:1):it=>{
      next()
      v(1fr)
      centered([APÉNDICE #if many{num(it)}],below:1.5*pitch)
      if it.body != [Apéndice]{centered(upper(it.body))}
      v(1fr)
      next()
    }
    if tops.len()==0{
      heading(level:1,numbering:none)[Apéndice]
    }
    oni-run-in-headings(a,levels:(5,))
  }
  [#metadata(none)<uanl-last-numbered>]
  if named and has("biography"){
    next()
    set page(numbering:none,header:none,footer:none)
    front-title([RESUMEN AUTOBIOGRÁFICO])
    centered(au.join(", "),below:pitch)
    centered([Candidato(a) para el Grado de])
    centered(degree,below:1.5*pitch)
    [Título de la Tesis: #upper(meta.title)]
    parbreak()
    if g("area")!=""{[Área de Estudio: #g("area")];parbreak()}
    part("biography")
  }
}
