#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let en=meta.lang_code=="en"
  let tr(a,b)=if en{b}else{a}
  let output=p("output",d:"manuscript")
  let school="Universidad Autónoma de Zacatecas"
  let unit="Unidad Académica de Ciencias Biológicas"
  let navy=rgb("#001B48")
  let gold=rgb("#D4B66B")
  let lead=8.7pt
  let next()=pagebreak(weak:true)
  let c(body)=block(width:100%,align(center,body))
  show: oni-academic-defaults
  show: oni-figures.with(layout:q=>{
    if q.kind==table{
      q.captions
      q.words
      q.body
    }else{
      q.body
      q.captions
      q.words
    }
    if q.note!=none{
      block(width:100%,above:4pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
        align(left,q.note)
      })
    }
    q.footnotes
  })
  set document(title:meta.title,author:if named{(name,)}else{()})
  set text(font:("Arial",)+latin-sans,lang:tr("es","en"),region:tr("MX","US"),size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:0pt,all:true))
  set page(paper:"us-letter",margin:(left:40mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  let emblem(k,alt)=if has(s(k)){
    {
      show image:set image(width:23mm,alt:alt)
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>{
        let q=oni-parts(it)
        if q==none{it.body}else{q.body}
      }
      align(center,s(k))
    }
  }
  let cover(col)={
    set text(font:latin-serif,lang:"es",fill:col,size:12pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    grid(columns:(25mm,1fr,25mm),gutter:2mm,align:(center+top,center+top,center+top),
      emblem("logo-university",school),
      {
        c(strong(upper(school)))
        c(strong[“Francisco García Salinas”])
        line(length:100%,stroke:(paint:col,thickness:2pt))
        c(strong[ÁREA DE CIENCIAS BÁSICAS])
        c(strong(upper(unit)))
      },
      emblem("logo-unit",unit)
    )
    let cover-main={
      v(1.2fr)
      c(text(size:14pt,weight:"bold",upper(meta.title)))
      v(.85fr)
      c(strong[T E S I S])
      v(.8fr)
      c[PARA OBTENER EL NIVEL DE:]
      v(.55fr)
      c(strong[LICENCIADO(A) EN BIOLOGÍA])
      v(.65fr)
      c[P R E S E N T A]
      v(.65fr)
      if named{c(strong(upper(name)))}
      v(1.3fr)
      if named{
        set text(size:10pt)
        set par(leading:2pt,spacing:2pt)
        if has(p("director")){[DIRECTOR(A) DE TESIS: #upper(p("director"))];parbreak()}
        if has(p("codirector")){[CODIRECTOR(A) DE TESIS: #upper(p("codirector"))]}
      }
      v(1.4fr)
      if has(p("date")){align(right,text(size:10pt,upper(p("date"))))}
    }
    grid(columns:(3mm,1fr),gutter:12mm,align:top,
      line(angle:90deg,length:178mm,stroke:(paint:col,thickness:2pt)),
      block(height:178mm,width:100%,cover-main))
  }
  if output=="cover"{
    set page(fill:navy)
    cover(gold)
  }else if output=="spine"{
    let width=float(str(p("spine_width",d:"25")))*1mm
    set page(width:width,height:279.4mm,margin:2mm,fill:navy,numbering:none)
    set text(font:latin-serif,fill:gold,size:10pt,weight:"bold")
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    c[UAZ]
    line(length:100%,stroke:gold)
    c[UACB]
    c(text(size:9pt)[LIC. en BIOL.])
    line(length:100%,stroke:gold)
    v(1fr)
    c(rotate(-90deg,reflow:true,block(width:110mm,align(center,meta.title))))
    v(1fr)
    line(length:100%,stroke:gold)
    v(1fr)
    if named{c(rotate(-90deg,reflow:true,block(width:65mm,align(center,name))))}
    v(1fr)
    line(length:100%,stroke:gold)
    if has(p("year")){c([#p("year")])}
  }else{
    // The required physical blank leaf precedes the unnumbered inner title.
    pagebreak()
    cover(black)
    next()
    if named and has(s("degree-letter")){
      s("degree-letter")
      next()
    }
    if named and has(s("defense-approval")){
      s("defense-approval")
      next()
    }
    counter(page).update(1)
    set page(numbering:"I",header:none,footer:context align(right,counter(page).display("I")))
    show heading:set text(size:12pt,weight:"bold")
    show heading:set align(left)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(sticky:true,above:lead,below:lead)
    let prelim(title,body,listed:false)={
      next()
      {
        show heading:set align(center)
        heading(numbering:none,outlined:listed,title)
      }
      body
      next()
    }
    if named and has(s("acknowledgements")){prelim([AGRADECIMIENTOS],s("acknowledgements"))}
    if named and has(s("dedication")){prelim([DEDICATORIAS],s("dedication"))}
    show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]),numbering:"1")
    show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
    show figure.where(kind:"quadro"):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set figure.caption(separator:". ")
    show figure.caption:cap=>block(width:100%,sticky:true,above:4pt,below:4pt,{
      set text(size:10pt)
      set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:false)
      align(left,[#if cap.numbering!=none{strong([#cap.supplement #cap.counter.display(cap.numbering).]);[ ]}#cap.body])
    })
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:0pt,justify:false)
    show table.cell:set align(left+top)
    show table:set text(size:10pt)
    show table:set table(stroke:(x,y)=>.35pt+gray)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:0pt)
    set math.equation(numbering:"(1)",supplement:tr([Ecuación],[Equation]))
    set heading(numbering:"1.1.")
    let list-of(title,target)=context if query(target).len()>0{
      prelim(title,{
        set par(first-line-indent:0pt,justify:false)
        outline(title:none,target:target)
      },listed:true)
    }
    context if query(heading.where(outlined:true)).len()>0{
      prelim([ÍNDICE GENERAL],{
        set par(first-line-indent:0pt,justify:false)
        show outline.entry:e=>{
          let h=e.element
          let body=if h.level==1{upper(e.body())}else{e.body()}
          block(width:100%,link(h.location(),[#e.prefix() #body #box(width:1fr,e.fill) #e.page()]))
        }
        outline(title:none,depth:4)
      })
    }
    list-of([ÍNDICE DE FIGURAS],figure.where(kind:image).or(figure.where(kind:"quadro")))
    list-of([ÍNDICE DE TABLAS],figure.where(kind:table))
    if has(s("abbreviations")){prelim([LISTADO DE ABREVIATURAS Y SÍMBOLOS],s("abbreviations"),listed:true)}
    let kw=meta.keywords_list.join(", ")
    if has(s("abstract")){
      prelim(tr([RESUMEN],[ABSTRACT]),{
        s("abstract")
        if has(kw){parbreak();[#strong(if en{[Keywords:]}else{[Palabras clave:]}) #kw]}
      },listed:true)
    }
    if has(s("abstract-en")){
      prelim([ABSTRACT],{
        set text(lang:"en")
        s("abstract-en")
        if has(p("other_keywords")){parbreak();[#strong[Keywords:] #p("other_keywords")]}
      },listed:true)
    }
    next()
    counter(page).update(1)
    set page(numbering:"1",header:none,footer:context align(right,counter(page).display("1")))
    counter(heading).update(0)
    {
      show heading.where(level:1):h=>upper(h)
      show heading:set block(above:lead+9pt,below:lead,sticky:true)
      set par(first-line-indent:(amount:18pt,all:true))
      s("body")
    }
    let section(title,body)={
      next()
      heading(level:1,title)
      body
    }
    if has(s("glossary")){section([GLOSARIO],s("glossary"))}
    if has(s("bibliography")) or has(s("bib_manual")){
      section(if p("bibliography_heading",d:"literatura")=="bibliografia"{[BIBLIOGRAFÍA]}else{[LITERATURA CITADA]},{
        set align(left)
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        render-bib(s("bibliography"),leading:lead,entry-spacing:lead,hanging-indent:12.7mm)
      })
    }
    if has(s("appendix")) or has(s("annex")){
      next()
      heading(level:1,[ANEXOS])
      counter(heading).update(0)
      {
        let num(..ns)=if ns.pos().len()==1{[Anexo #ns.pos().first().]}else{numbering("1.1.",..ns.pos())}
        set heading(numbering:num,supplement:[Anexo])
        show heading.where(level:1):h=>{
          context if counter(heading).get().first()>1{next()}
          h
        }
        if has(s("appendix")){s("appendix")}
        if has(s("annex")){s("annex")}
      }
    }
  }
}
