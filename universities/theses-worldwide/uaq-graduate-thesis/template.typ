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
  let doctorate=m("degree",default:"master")=="doctor"
  let level=if doctorate{[Doctorado]}else{[Maestría]}
  let award=if doctorate{[Doctor]}else{[Maestro]}
  let outer=m("outer_cover",default:"no")=="yes"
  let face=if m("font_choice",default:"arial")=="times"{("Times New Roman",)+latin-serif}else{("Arial",)+latin-sans}
  let margin=(left:4cm,right:2cm,top:3cm,bottom:3cm)
  let next()=pagebreak(weak:true)
  let centered(c)=block(width:100%,align(center,c))
  let field(label,value)=if has(value){centered(label);centered(value)}
  let names=people.map(a=>a.name)
  set document(title:m("title"),author:names)
  set text(font:face,size:12pt,lang:"es",region:"MX",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:margin,numbering:none)
  set par(justify:true,first-line-indent:1.25cm,leading:8.7pt,spacing:8.7pt)
  let cover-head(internal:false)={
    centered([Universidad Autónoma de Querétaro])
    if has(m("faculty")){centered([Facultad de #m("faculty")])}
    if internal and has(m("programme")){centered([#level #m("programme")])}
  }
  let cover-main()={
    if has(m("title")){centered(m("title"))}
    centered([Tesis])
    v(8pt)
    centered([Que como parte de los requisitos para obtener el Grado de])
    if has(m("degree_name")){centered([#award en #m("degree_name")])}else{centered(award)}
    if named and names.len()>0{v(8pt);field([Presenta],names.join(", "))}
    if named and has(m("advisor")){v(8pt);field([Dirigido por:],m("advisor"))}
    if named and has(m("coadvisor")){field([Co-dirigido por:],m("coadvisor"))}
  }
  if outer {
    {
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      cover-head()
      v(1fr)
      cover-main()
      v(1fr)
      centered([Querétaro, Qro.#if has(m("approval_date")){[ a #m("approval_date")]}])
    }
    next()
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    cover-head(internal:true)
    v(1fr)
    cover-main()
    v(1fr)
    if named and has(m("committee")){
      let roles=([Presidente],[Secretario],[Vocal],[Suplente],[Suplente])
      for (i,name) in m("committee").split(";").enumerate(){
        if has(name){block(width:100%,sticky:true,[#name#linebreak()#roles.at(i,default:[Sinodal])]);v(4pt)}
      }
    }
    v(1fr)
    centered([Centro Universitario, Querétaro, Qro.])
    if has(m("approval_date")){centered(m("approval_date"))}
    centered([México])
  }
  let fore(t,visible:true)={
    show heading:h=>if visible{align(center,strong(h.body))}
    heading(level:1,numbering:none,t)
  }
  set page(numbering:"i",number-align:bottom+center)
  next()
  if named and has(s("dedication")){fore([DEDICATORIA]);s("dedication");next()}
  if named and has(s("acknowledgements")){fore([AGRADECIMIENTOS]);s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).any(h=>h.body!=[ÍNDICE]){
    fore([ÍNDICE])
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:6pt)
    outline(title:none,depth:5,indent:1em)
    next()
  }
  context if query(figure.where(kind:table)).any(f=>f.caption!=none){
    fore([ÍNDICE DE CUADROS])
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  context if query(figure.where(kind:image)).any(f=>f.caption!=none){
    fore([ÍNDICE DE FIGURAS E IMÁGENES])
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    outline(title:none,target:figure.where(kind:image))
    next()
  }
  if has(s("abbreviations")){fore([ABREVIATURAS Y SIGLAS]);s("abbreviations");next()}
  if has(s("abstract")) or m("keywords_list",default:()).len()>0{
    fore([RESUMEN])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    s("abstract")
    if m("keywords_list",default:()).len()>0 {parbreak();[*Palabras clave:* #m("keywords_list",default:()).join("; ")]}
    next()
  }
  if has(s("abstract-en")) or m("keywords_en_list",default:()).len()>0{
    fore([ABSTRACT])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if has(s("abstract-en")){text(lang:"en",s("abstract-en"))}
    if m("keywords_en_list",default:()).len()>0{parbreak();text(lang:"en",[*Keywords:* #m("keywords_en_list",default:()).join("; ")])}
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+center)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",..n.pos())}else{numbering("1.1",..n.pos())},supplement:[Sección])
  show heading:set block(width:100%,above:16pt,below:8.7pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set heading(supplement:[Capítulo])
  show heading.where(level:1):h=>{pagebreak(weak:true);h}
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:[Cuadro],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:"1")
  set figure(gap:6pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  s("body")
  if has(s("bibliography")){next();fore([BIBLIOGRAFÍA]);render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)}
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Anexo #numbering("A.1",..n.pos())],supplement:[Anexo])
    show heading.where(level:1):set heading(supplement:[Anexo])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
}
