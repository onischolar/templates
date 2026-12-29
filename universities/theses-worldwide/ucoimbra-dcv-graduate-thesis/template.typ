#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)={
    let primary=slots.at(k,default:none)
    if k!="abstract" or meta.lang_code not in ("pt","en"){return primary}
    let explicit=slots.at("abstract-"+meta.lang_code,default:none)
    if primary in (none,[],[ ],""){explicit}
    else if explicit not in (none,[],[ ],"") and explicit!=primary{primary;parbreak();explicit}
    else{primary}
  }
  let has(k)=s(k) not in (none,[])
  let en=meta.lang_code=="en"
  let es=meta.lang_code=="es"
  let tr(a,b,c)=if en {b}else if es {c}else{a}
  let doctor=g("degree",default:"master")=="doctor"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a not in (none,""))
  let author=if named and names.len()>0 {names.first()}else{""}
  let advisor=if named {g("advisor")}else{""}
  let cosupervisor=if named {g("cosupervisor")}else{""}
  let programme=g("programme")
  let date=g("date")
  let subtitle=g("subtitle")
  let volume=g("volume")
  let short=g("running_title")
  let cent(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let desc()={
    if en {
      [#if doctor {[Thesis]}else{[Dissertation]}#if programme!="" {[ in the #programme]}#if g("speciality")!="" {[, specialty in #g("speciality")]}#if advisor!="" {[, supervised by #advisor]}#if cosupervisor!="" {[, co-supervised by #cosupervisor]}, submitted to the Department of Life Sciences, Faculty of Sciences and Technology, University of Coimbra.]
    }else if es {
      [#if doctor {[Tesis]}else{[Disertación]}#if programme!="" {[ en #programme]}#if g("speciality")!="" {[, especialidad en #g("speciality")]}#if advisor!="" {[, dirigida por #advisor]}#if cosupervisor!="" {[, codirigida por #cosupervisor]}, presentada al Departamento de Ciencias de la Vida de la Facultad de Ciencias y Tecnología de la Universidad de Coímbra.]
    }else{
      [#if doctor {[Tese]}else{[Dissertação]}#if programme!="" {[ no âmbito do #programme]}#if g("speciality")!="" {[, na especialidade de #g("speciality")]}#if advisor!="" {[, com orientação de #advisor]}#if cosupervisor!="" {[, e coorientação de #cosupervisor]}, apresentada ao Departamento de Ciências da Vida da Faculdade de Ciências e Tecnologia da Universidade de Coimbra.]
    }
  }
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set text(font:latin-serif,size:12pt,lang:tr("pt","en","es"),region:tr("PT","GB","ES"),top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:0pt)
  let cover-fill=if doctor {cmyk(17%,26%,67%,4%)}else{cmyk(17%,27%,45%,4%)}
  let cover-ink=cmyk(44%,50%,68%,45%)
  set page(paper:"a4",margin:25mm,fill:cover-fill,header:none,footer:none,numbering:none)
  {
    set text(fill:cover-ink,font:latin-serif)
    set par(leading:4pt,spacing:4pt,justify:false)
    v(32mm)
    if has("cover-logo") {
      cent({
        show image:set image(height:50mm,alt:"Universidade de Coimbra")
        s("cover-logo")
      })
    }else{
      cent(block(height:50mm,align(horizon,text(size:19pt,weight:"bold",[UNIVERSIDADE DE#linebreak()COIMBRA]))))
    }
    v(18mm)
    if author!="" {cent(text(size:18pt,author))}
    v(1fr)
    cent(text(size:22pt,weight:"bold",smallcaps(meta.title)))
    if subtitle!="" {v(5pt);cent(text(size:20pt,smallcaps(subtitle)))}
    v(1fr)
    if volume!="" {cent(text(size:12pt,weight:"bold",upper([#tr("Volume","Volume","Volumen") #volume])));v(8pt)}
    cent(text(size:12pt,weight:"bold",desc()))
    v(1fr)
    if date!="" {cent(text(size:16pt,date))}
    v(18mm)
  }
  next()
  set page(fill:white,margin:(inside:32mm,outside:26mm,top:45mm,bottom:25mm),binding:left)
  {
    set text(font:latin-serif,size:14pt)
    set par(leading:5pt,spacing:5pt,justify:false)
    cent(tr([Faculdade de Ciências e Tecnologia da Universidade de Coimbra#linebreak()Departamento de Ciências da Vida],[Faculty of Sciences and Technology, University of Coimbra#linebreak()Department of Life Sciences],[Facultad de Ciencias y Tecnología, Universidad de Coímbra#linebreak()Departamento de Ciencias de la Vida]))
    v(30mm)
    cent(text(font:latin-sans,size:25pt,meta.title))
    if subtitle!="" {v(8pt);cent(text(font:latin-sans,size:20pt,subtitle))}
    v(1fr)
    if author!="" {cent(author)}
    v(1fr)
    if volume!="" {cent([#tr("VOLUME","VOLUME","VOLUMEN") #volume]);v(18pt)}
    set text(size:12pt)
    set par(justify:true)
    desc()
    v(20pt)
    if date!="" {cent(date)}
    v(1fr)
    if has("title-logo") {
      cent({
        show image:set image(height:30mm,alt:"Universidade de Coimbra")
        s("title-logo")
      })
    }else{cent(text(weight:"bold",[UNIVERSIDADE DE COIMBRA]))}
    v(6mm)
  }
  next()
  counter(page).update(1)
  let folio(style)=context {
    grid(columns:(1fr,auto),column-gutter:12pt,align:(left,right),
      text(size:10pt,if short!="" {short}else{""}),
      text(size:11pt,counter(page).display(style)))
  }
  set page(numbering:"i",footer:folio("i"))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:latin-sans,size:12pt,weight:"regular")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:14pt,weight:"regular")
  show heading.where(level:1):it=>block(width:100%,sticky:true,above:6pt,below:6pt,[
    #it
    #v(3pt)
    #line(length:100%,stroke:0.5pt)
  ])
  let part(t,b,listed:true)={
    heading(level:1,numbering:none,outlined:listed,t)
    b
    next()
  }
  if named and has("funding") {part(tr([Financiamento],[Funding],[Financiación]),s("funding"))}
  if named and has("dedication") {
    v(1fr)
    align(right,block(width:70%,text(style:"italic",s("dedication"))))
    v(1fr)
    next()
  }
  if named and has("acknowledgements") {part(tr([Agradecimentos],[Acknowledgements],[Agradecimientos]),s("acknowledgements"))}
  if named and has("contributions") {part(tr([Declaração de contribuições],[Declaration of contributions],[Declaración de contribuciones]),s("contributions"))}
  let summary(k,lang,kws)=if has(k) {
    part(if lang=="pt" {[Resumo]}else if lang=="en" {[Abstract]}else{[Resumen]},{
      text(lang:lang,region:if lang=="pt" {"PT"}else if lang=="en" {"GB"}else{"ES"},s(k))
      if kws not in (none,"",[]) {
        v(12pt)
        [#strong(if lang=="pt" {[Palavras-chave:]}else if lang=="en" {[Keywords:]}else{[Palabras clave:]}) #kws]
      }
    })
  }
  if en {
    summary("abstract-pt","pt",g("keywords_pt"))
    summary("abstract","en",meta.keywords)
  }else if es {
    summary("abstract-pt","pt",g("keywords_pt"))
    summary("abstract-en","en",g("keywords_en"))
    summary("abstract","es",meta.keywords)
  }else{
    summary(if has("abstract"){"abstract"}else{"abstract-pt"},"pt",meta.keywords)
    summary("abstract-en","en",g("keywords_en"))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    part(tr([Índice],[Contents],[Índice]),{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      outline(title:none,depth:3,indent:1em)
    },listed:false)
  }
  context if query(figure.where(kind:image)).len()>0 {
    part(tr([Lista de figuras],[List of Figures],[Lista de figuras]),outline(title:none,target:figure.where(kind:image)))
  }
  context if query(figure.where(kind:table)).len()>0 {
    part(tr([Lista de tabelas],[List of Tables],[Lista de tablas]),outline(title:none,target:figure.where(kind:table)))
  }
  context if query(figure.where(kind:"quadro")).len()>0 {
    part(tr([Lista de quadros],[List of Charts],[Lista de cuadros]),outline(title:none,target:figure.where(kind:"quadro")))
  }
  if has("abbreviations") {part(tr([Lista de abreviaturas],[List of Abbreviations],[Lista de abreviaturas]),s("abbreviations"))}
  if has("symbols") {part(tr([Lista de símbolos],[List of Symbols],[Lista de símbolos]),s("symbols"))}
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering:"1",footer:folio("1"))
  set heading(numbering:"1.1",supplement:tr([Secção],[Section],[Sección]))
  show heading.where(level:1):it=>{
    if it.numbering!=none {next()}
    it
  }
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart],[Cuadro]),numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"quadro"):set figure.caption(position:top)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:6pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:6pt)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation],[Ecuación]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:6pt)
  let prose(c) = {
    set par(spacing: 16pt)
    c
  }
  prose(s("body"))
  if has("bibliography") or has("bib_manual") {
    next()
    heading(level:1,numbering:none,tr([Referências Bibliográficas],[References],[Referencias bibliográficas]))
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    render-bib(s("bibliography"),size:11pt,leading:4pt,hanging-indent:12pt)
  }
  let appendix(k,tag)=if has(k) {
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 { [#tag #numbering("A",ns.first())] } else{numbering("A.1",..ns)}
    },supplement:tag)
    prose(s(k))
  }
  appendix("appendix",tr([Apêndice],[Appendix],[Apéndice]))
  appendix("annex",tr([Anexo],[Annex],[Anexo]))
}
