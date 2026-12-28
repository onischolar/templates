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
  let names=people.map(a=>a.name)
  let degree=m("degree",default:"master")
  let kind=if degree=="doctor"{[Doctorado]}else if degree=="undergrad"{[Título profesional]}else{[Magíster]}
  let cover-margin=(left:4cm,top:4cm,right:2.5cm,bottom:2.5cm)
  let body-margin=(left:4cm,top:2.5cm,right:2.5cm,bottom:2.5cm)
  let next()=pagebreak(weak:true)
  let centered(c,size:10pt,weight:"regular")=block(width:100%,{
    set text(size:size,weight:weight)
    set par(leading:size*.725,spacing:size*.725,first-line-indent:0pt,justify:false)
    align(center,c)
  })
  let fore(t,visible:true)={
    show heading:h=>if visible{block(width:100%,above:0pt,below:7.25pt,sticky:true,align(center,text(size:10pt,weight:"bold",h.body)))}
    heading(level:1,numbering:none,t)
  }
  set document(title:m("title"),author:names)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"es",region:"CL",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:cover-margin,numbering:none)
  set par(justify:true,first-line-indent:1.25cm,leading:7.25pt,spacing:7.25pt)
  {
    set par(first-line-indent:0pt,justify:false)
    set text(hyphenate:false)
    centered([UNIVERSIDAD DE SANTIAGO DE CHILE],size:14pt,weight:"bold")
    if has(m("faculty")){centered(upper(m("faculty")),size:12pt,weight:"bold")}
    if has(m("academic_unit")){centered(m("academic_unit"),size:12pt,weight:"bold")}
    v(1fr)
    centered(m("title"),size:12pt,weight:"bold")
    if has(m("subtitle")){centered([: #m("subtitle")])}
    if named and names.len()>0{v(8pt);centered(names.join(", "),weight:"bold")}
    v(1fr)
    align(right,block(width:55%,{
      set align(left)
      if named and has(m("advisor")){[Profesor guía: #m("advisor")];parbreak()}
      if has(m("protocol")){m("protocol")}else if has(m("degree_name")){[Tesis para optar al grado de #m("degree_name")]}else{kind}
    }))
    v(1fr)
    centered([#m("city",default:"Santiago"), Chile])
    if has(m("year")){centered(m("year"))}
  }
  set page(margin:body-margin,numbering:"i",number-align:bottom+right)
  next()
  if named and (names.len()>0 or has(m("year")) or m("license",default:"unspecified")!="unspecified"){
    fore([DERECHO DE AUTOR],visible:false)
    v(1fr)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if names.len()>0 or has(m("year")){[© #(names.join(", "),m("year")).filter(has).join(", ")];parbreak()}
    let licence=m("license",default:"unspecified")
    if licence=="reserved"{[Todos los derechos reservados. Queda prohibida la reproducción total o parcial sin autorización previa y por escrito.]}
    else if licence!="unspecified"{
      let choices=(by:"Atribución",by-nc:"Atribución-NoComercial",by-sa:"Atribución-Compartir Igual",by-nd:"Atribución-SinDerivadas",by-nc-sa:"Atribución-NoComercial-Compartir Igual",by-nc-nd:"Atribución-NoComercial-SinDerivadas")
      let url="https://creativecommons.org/licenses/"+licence+"/3.0/cl/"
      [Algunos derechos reservados. Esta obra está bajo una Licencia Creative Commons #choices.at(licence,default:"") Chile 3.0. Sus condiciones de uso pueden ser revisadas en: #link(url).]
    }
    next()
  }
  if named and has(s("approval")){fore([HOJA DE CALIFICACIÓN]);s("approval");next()}
  if has(s("abstract")) or m("keywords_list",default:()).len()>0{
    fore([RESUMEN])
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    s("abstract")
    if m("keywords_list",default:()).len()>0{parbreak();[*Palabras clave:* #m("keywords_list",default:()).join("; ")]}
    next()
  }
  if has(s("abstract-en")) or m("keywords_en_list",default:()).len()>0{
    fore([ABSTRACT])
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if has(s("abstract-en")){text(lang:"en",s("abstract-en"))}
    if m("keywords_en_list",default:()).len()>0{parbreak();text(lang:"en",[*Keywords:* #m("keywords_en_list",default:()).join("; ")])}
    next()
  }
  if named and has(s("dedication")){fore([DEDICATORIA]);s("dedication");next()}
  if named and has(s("acknowledgements")){fore([AGRADECIMIENTOS]);s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).any(h=>h.body!=[TABLA DE CONTENIDO]){
    fore([TABLA DE CONTENIDO])
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:3pt)
    outline(title:none,depth:5,indent:1em)
    next()
  }
  context if query(figure.where(kind:table)).any(f=>f.caption!=none){
    fore([ÍNDICE DE TABLAS])
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:3pt)
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  context if query(figure.where(kind:image)).any(f=>f.caption!=none){
    fore([ÍNDICE DE ILUSTRACIONES])
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:3pt)
    outline(title:none,target:figure.where(kind:image))
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+right)
  set heading(numbering:"1.1",supplement:[Sección])
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:15pt,below:7.25pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):set heading(supplement:[Capítulo])
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    h
  }
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure(supplement:[Tabla],numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  set figure(gap:5pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  s("body")
  if has(s("glossary")){next();fore([GLOSARIO]);s("glossary")}
  if has(s("bibliography")){
    next()
    fore([BIBLIOGRAFÍA])
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:7.25pt,hanging-indent:0.5in)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Anexo #numbering("A.1",..n.pos())],supplement:[Anexo])
    show heading.where(level:1):set heading(supplement:[Anexo])
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    let content=s("appendix")
    let items=content.at("children",default:(content,))
    let starts=items.enumerate().filter(x=>x.at(1).func()==heading and x.at(1).depth==1).map(x=>x.at(0))
    if starts.len()==0{
      next()
      set page(numbering:(..ns)=>[A-#ns.pos().first()],number-align:bottom+right)
      counter(page).update(1)
      heading(level:1)[Material complementario]
      content
    }else{
      for (i,start) in starts.enumerate(){
        next()
        let letter=numbering("A",i+1)
        set page(numbering:(..ns)=>[#(letter)-#ns.pos().first()],number-align:bottom+right)
        counter(page).update(1)
        let stop=starts.at(i+1,default:items.len())
        items.slice(if i==0{0}else{start},stop).join()
      }
    }
  }
  if has(s("supplementary")){
    next()
    if has(s("appendix")) {
      set page(numbering:(..ns)=>[S-#ns.pos().first()],number-align:bottom+right)
      counter(page).update(1)
      fore([MATERIAL COMPLEMENTARIO])
      s("supplementary")
    }else{
      fore([MATERIAL COMPLEMENTARIO])
      s("supplementary")
    }
  }
}
