#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not m("is_blind",default:false)
  let people=if named{m("authors",default:())}else{()}
  let degree=m("degree",default:"magister")
  let times=m("font_choice",default:"arial")=="times"
  let sz=if times{14pt}else{12pt}
  let face=if times{("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans}
  let single=sz*.15
  let lead=sz*1.3
  let triple=sz*2.45
  let margins=(left:4cm,top:4cm,right:2.5cm,bottom:2.5cm)
  let next()=pagebreak(weak:true)
  let centerline(x,weight:"regular")=block(width:100%,align(center,text(weight:weight,x)))
  let names=people.map(a=>a.name)
  set document(title:m("title"),author:names)
  set text(font:face,size:sz,lang:"es",region:"CL",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:margins,numbering:none)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:1.25cm)
  {
    set par(justify:false,leading:lead,spacing:lead,first-line-indent:0pt)
    set text(hyphenate:false)
    centerline([UNIVERSIDAD DE CONCEPCIÓN],weight:"bold")
    if has(m("faculty")){centerline(upper(m("faculty")),weight:"bold")}
    if has(m("programme")){centerline(m("programme"),weight:"bold")}
    v(1fr)
    centerline(upper(m("title")),weight:"bold")
    if has(m("degree_name")){centerline([Tesis para optar al #if degree=="pregrado"{[título profesional]}else{[grado académico]} de #m("degree_name")],weight:"bold")}
    v(1.5fr)
    if named {
      align(right,{
        if names.len()>0 {[POR: #upper(names.join(", "))];parbreak()}
        if has(m("advisor")){[Profesor Guía: #m("advisor")];parbreak()}
        if has(m("coadvisor")){[Profesor Coguía: #m("coadvisor")];parbreak()}
      })
    }
    v(1fr)
    if has(m("month")) or has(m("year")){centerline((m("month"),m("year")).filter(has).join(" "))}
    centerline([#m("city",default:"Concepción"), Chile])
  }
  if named {
    next()
    v(1fr)
    set par(first-line-indent:0pt)
    if has(m("year")) or names.len()>0 {[© #(m("year"),names.join(", ")).filter(has).join(", ").];parbreak()}
    [Se autoriza la reproducción total o parcial, con fines académicos, por cualquier medio o procedimiento, incluyendo siempre la cita bibliográfica del presente documento y su autor.]
    parbreak()
    for a in people {
      if has(a.at("orcid",default:"")) {[#a.name — ORCID: #a.orcid];parbreak()}
    }
    if has(m("advisor_orcid")) {[Profesor Guía: #m("advisor") — ORCID: #m("advisor_orcid")];parbreak()}
    if has(m("coadvisor_orcid")) {[Profesor Coguía: #m("coadvisor") — ORCID: #m("coadvisor_orcid")];parbreak()}
  }
  let fore(title,visible:true)={
    show heading:h=>if visible{align(center,strong(h.body))}
    heading(level:1,numbering:none,title)
  }
  set page(numbering:"i",number-align:bottom+center)
  next()
  if named and has(s("dedication")) {
    fore([DEDICATORIA],visible:false)
    v(1fr)
    align(right,s("dedication"))
    next()
  }
  if named and has(s("acknowledgements")) {
    fore([AGRADECIMIENTOS])
    s("acknowledgements")
    next()
  }
  context if query(heading.where(outlined:true)).any(h=>h.body!=[TABLA DE CONTENIDO]) {
    fore([TABLA DE CONTENIDO])
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    outline(title:none,depth:5,indent:1em)
    next()
  }
  context if query(figure.where(kind:table)).any(f=>f.caption!=none) {
    fore([ÍNDICE DE TABLAS])
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  context if query(figure.where(kind:image)).any(f=>f.caption!=none) {
    fore([ÍNDICE DE ILUSTRACIONES])
    set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
    outline(title:none,target:figure.where(kind:image))
    next()
  }
  if has(s("abstract")) or m("keywords_list",default:()).len()>0 {
    fore([RESUMEN])
    s("abstract")
    if m("keywords_list",default:()).len()>0 {parbreak();[*Palabras clave:* #m("keywords_list",default:()).join("; ")]}
    next()
  }
  if has(s("abstract-en")) or m("keywords_en_list",default:()).len()>0 {
    fore([ABSTRACT])
    if has(s("abstract-en")){text(lang:"en",s("abstract-en"))}
    if m("keywords_en_list",default:()).len()>0 {parbreak();text(lang:"en",[*Keywords:* #m("keywords_en_list",default:()).join("; ")])}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+center)
  set heading(numbering:"1.1",supplement:[Sección])
  show heading.where(level:1):set heading(supplement:[Capítulo])
  show heading:set block(width:100%,above:triple,below:triple,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:sz,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    it
  }
  show figure.where(kind:table):set figure(supplement:[Tabla],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  set figure(gap:lead)
  show figure:set block(above:triple,below:triple)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
  show footnote.entry:set text(size:sz - 2pt)
  show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
  s("body")
  if has(s("glossary")){next();fore([GLOSARIO]);s("glossary")}
  if has(s("bibliography")){
    next()
    fore([BIBLIOGRAFÍA])
    render-bib(s("bibliography"),size:sz,leading:single,entry-spacing:lead,hanging-indent:0.5in)
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Anexo #numbering("A.1",..n.pos())],supplement:[Anexo])
    show heading.where(level:1):set heading(supplement:[Anexo])
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
}
