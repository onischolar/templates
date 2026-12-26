#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, fallback: "") = meta.at(k, default: fallback)
  let part(k) = slots.at(k, default: none)
  let present(k) = part(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let face = if get("font_family") == "sans" { ("Arial",)+latin-sans } else { latin-serif }
  let size = if get("font_family") == "sans" { 11pt } else { 12pt }
  let pitch = 1.725 * size
  let lead = pitch - size
  let title-size = size + 2pt
  let two-sided = get("printing") != "single"
  let next() = pagebreak(weak: true)
  let centerline(t, n: size, bold: false) = block(width:100%, below:5pt,
    align(center,text(size:n,weight:if bold{"bold"}else{"regular"},t)))
  let titleline(t) = block(width:100%,above:lead,below:pitch,sticky:true,
    text(size:title-size,weight:"bold",t))
  let appendix-folio(n) = [A-#n]
  let folio(n) = context align(right,counter(page).display(n))
  set document(title:meta.title,author:authors)
  set text(font:face,size:size,lang:"es",region:"MX",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:lead,spacing:lead)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:if two-sided{(inside:35mm,outside:25mm,top:30mm,bottom:25mm)}else{(left:35mm,right:25mm,top:30mm,bottom:25mm)},
    binding:left,numbering:none,footer:none)
  {
    set par(justify:false,leading:4pt,spacing:4pt)
    centerline([Universidad de Guadalajara],n:16pt,bold:true)
    centerline([Centro Universitario de Ciencias Económico Administrativas],n:14pt,bold:true)
    v(.5fr)
    if present("university-logo") {
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:85pt,height:90pt,fit:"contain")
      align(center,part("university-logo"))
    }
    v(.65fr)
    centerline(meta.title,n:16pt,bold:true)
    v(1fr)
    centerline([Tesis para obtener el título de Licenciado(a) en Mercadotecnia],n:14pt,bold:true)
    if authors.len()>0 {
      centerline([que presenta])
      for a in authors { centerline(a,n:14pt,bold:true) }
    }
    v(.6fr)
    if named and get("advisor")!="" {
      centerline([Director(a):])
      centerline(get("advisor"),n:14pt)
    }
    v(1fr)
    centerline(get("city",fallback:"Zapopan, Jalisco") + if get("date")!="" {", "+get("date")} else {""})
  }
  next()
  if named and present("authorization") { part("authorization"); next() }
  if named and present("authorization-2") { part("authorization-2"); next() }
  if named and present("acknowledgements") {
    titleline([Agradecimientos])
    part("acknowledgements")
    next()
  }
  if named and present("dedication") {
    titleline([Dedicatorias])
    part("dedication")
    next()
  }
  set page(numbering:"i",footer:folio("i"))
  counter(page).update(1)
  set heading(numbering:"1.1",supplement:[Capítulo])
  context if query(heading.where(outlined:true)).len()>0 {
    titleline([Índice])
    outline(title:none,depth:4,indent:auto)
    next()
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0 {
    titleline([Índice de Tablas])
    outline(title:none,target:figure.where(kind:table,outlined:true))
    next()
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0 {
    titleline([Índice de Gráficas])
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  if present("abstract") {
    titleline([Resumen])
    part("abstract")
    if meta.keywords_list.len()>0 {
      parbreak()
      strong[Palabras clave:]
      h(.3em)
      meta.keywords_list.join(", ")
    }
    next()
  }
  set page(numbering:"1",footer:folio("1"))
  counter(page).update(1)
  counter(heading).update(0)
  show heading:set par(justify:false,first-line-indent:0pt,leading:lead)
  show heading:it=>{
    if it.level==1 { next() }
    block(width:100%,above:lead,below:lead,sticky:true,
      text(size:title-size,weight:"bold",it))
  }
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and el.numbering==none{link(it.target,el.body)}
    else{it}
  }
  set figure(numbering:"1",gap:lead)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Cuadro])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:size)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:.2em,spacing:.2em)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:size - 2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set par(first-line-indent:(amount:18pt,all:true))
  if present("introduction") {
    let intro-content=part("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
    }}else{heading(level:1,numbering:none)[Introducción];intro-content}
  }
  if present("body") {part("body")}
  if present("results") {
    heading(level:1,numbering:none)[Resultados]
    part("results")
  }
  if present("conclusions") {
    heading(level:1,numbering:none)[Conclusiones]
    part("conclusions")
  }
  if present("appendix") {
    [#metadata(none)<before-appendix>]
    next()
    set page(numbering:appendix-folio,footer:folio(appendix-folio))
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Anexo])
    let a=part("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    if not nodes.any(n=>n.func()==heading and n.depth==1) {
      heading(level:1)[Anexo]
    }
    a
    next()
  }
  if present("bibliography") or present("bib_manual") {
    if present("appendix") {
      context {counter(page).update(counter(page).at(locate(<before-appendix>)).first()+1)}
    }
    set heading(numbering:none)
    heading(level:1,numbering:none)[Referencias]
    if not present("bibliography") and present("bib_manual"){part("bib_manual")}
    else{
      render-bib(part("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
  }
}
