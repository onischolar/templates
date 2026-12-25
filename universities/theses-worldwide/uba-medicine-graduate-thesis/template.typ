#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k,fallback:"")={
    let v=meta.at(k,default:fallback)
    if v in (none,"") {fallback}else{v}
  }
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let master=field("degree")=="master"
  let lead=8.4pt
  let pitch=20.4pt
  let next()=pagebreak(weak:true)
  let centre(c,size:12pt,weight:"regular",below:0pt)=block(width:100%,above:0pt,below:below,{
    set text(size:size,weight:weight)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,c)
  })
  let front(c,outlined:true)={
    show heading:it=>it.body
    block(width:100%,above:0pt,below:pitch,sticky:true,text(size:16pt,weight:"bold",heading(level:1,numbering:none,outlined:outlined,c)))
  }
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:12pt,lang:"es",region:"AR",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:12pt,all:false),leading:lead,spacing:lead)
  show link:set text(fill:black)
  set page(paper:"a4",margin:(x:25mm,top:29mm,bottom:25mm),numbering:none,header:none,footer:none)
  {
    centre([UNIVERSIDAD DE BUENOS AIRES],size:16pt,weight:"bold",below:8pt)
    centre([FACULTAD DE MEDICINA],size:16pt,weight:"bold")
    v(1fr)
    if has("university-logo") or has("faculty-logo") {
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:42mm,height:42mm,fit:"contain")
      align(center,grid(columns:(auto,auto),column-gutter:16mm,align:center,
        if has("university-logo"){part("university-logo")},
        if has("faculty-logo"){part("faculty-logo")}))
    }
    v(1fr)
    centre(if master{[Tesis de Maestría en Investigación en Ciencias Médicas]}else{[Tesis de Doctorado]},size:16pt,weight:"bold",below:12pt)
    centre(meta.title,size:18pt,weight:"bold",below:18pt)
    if authors.len()>0 {
      centre([Autor/a],below:5pt)
      centre(authors.join(", "),size:15pt,weight:"bold",below:12pt)
    }
    if named {
      for (label,value) in (("Director/a de Trabajo de Investigación y Plan de Tesis",field("supervisor")),("Codirector/a",field("cosupervisor")),("Consejero/a de Estudios",field("counselor"))) {
        if value!=""{centre([#label: #value],below:5pt)}
      }
    }
    if field("area")!=""{centre([Área: #field("area")],below:5pt)}
    if field("lab")!=""{centre([Lugar de trabajo: #field("lab")],below:5pt)}
    v(1fr)
    centre(field("year"),size:14pt,weight:"bold")
    v(1fr)
  }
  next()
  counter(page).update(1)
  set page(numbering:"1",header-ascent:18pt,footer-descent:15pt,
    header:context {
      set text(size:9pt,style:"italic")
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      meta.title
      if named and authors.len()>0{parbreak();[Tesis #if master{[de maestría]}else{[doctoral]}: #authors.join(", ")]}
    },
    footer:context align(center,text(size:10pt,counter(page).display("1"))))
  if named and has("acknowledgements"){
    front([Agradecimientos],outlined:false)
    part("acknowledgements")
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    front([Índice],outlined:false)
    set par(leading:4pt,spacing:4pt)
    outline(title:none,depth:4,indent:auto)
    next()
  }
  if has("abstract"){
    front([Resumen])
    part("abstract")
    if meta.keywords!=""{parbreak();[ *Palabras clave:* #meta.keywords]}
    next()
  }
  if has("abstract-en") {
    set text(lang:"en",region:"US")
    if field("title_en")!=""{centre(field("title_en"),size:14pt,weight:"bold",below:pitch)}
    front([Abstract])
    part("abstract-en")
    if field("keywords_en")!=""{parbreak();[ *Keywords:* #field("keywords_en")]}
    next()
  }
  if has("abbreviations"){
    front([Abreviaturas y glosario])
    part("abbreviations")
    next()
  }
  counter(heading).update(0)
  set heading(numbering:"1.1",supplement:[Sección])
  show heading:set par(first-line-indent:0pt,justify:false)
  let hnum(it)=context if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}
  show heading.where(level:1):it=>{
    next()
    if it.numbering!=none{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    block(width:100%,above:0pt,below:lead,sticky:true,text(size:16pt,weight:"bold")[#if it.numbering!=none{[#hnum(it). ]}#it.body])
  }
  show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,text(size:14pt,weight:"bold")[#hnum(it). #it.body])
  show heading.where(level:3):it=>block(width:100%,above:lead,below:lead,sticky:true,text(size:12pt,weight:"bold")[#hnum(it). #it.body])
  show heading.where(level:4):it=>block(width:100%,above:lead,below:lead,sticky:true,text(size:12pt,weight:"bold",style:"italic")[#hnum(it). #it.body])
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:cap=>block(width:100%,above:0pt,below:0pt,sticky:true,{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    align(left,cap)
  })
  set figure.caption(separator:[. ])
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Ecuación])
  show footnote.entry:set text(size:10pt)
  if has("introduction"){
    let intro-content=part("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not intro-titled{heading(level:1)[Introducción]};intro-content
  }
  if has("body"){part("body")}
  if has("conclusions"){
    heading(level:1)[Conclusión]
    part("conclusions")
  }
  if has("bibliography") or has("bib_manual") {
    heading(level:1,numbering:none)[Bibliografía]
    if has("bibliography"){
      render-bib(part("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:20pt)
    } else {part("bib_manual")}
  }
  if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Anexo])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    let a=part("appendix")
    let tops=a.fields().at("children",default:(a,)).filter(x=>x.func()==heading and x.depth==1)
    if tops.len()==0{heading(level:1)[Anexo]}
    a
  }
}
