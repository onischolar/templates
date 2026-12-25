#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, fallback: "") = {
    let x = meta.at(k, default: fallback)
    if x in (none, "") { fallback } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let degree = get("degree", fallback: "master")
  let bachelor = degree == "bachelor"
  let doctoral = degree == "doctoral"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let advisor = if named { get("advisor") } else { "" }
  let coadvisor = if named { get("coadvisor") } else { "" }
  let title = get("degree_title", fallback: if bachelor { "Ingeniero Industrial" } else if doctoral { "Doctor en Gestión y Políticas de Innovación" } else { "Maestría en Informática" })
  let city = get("city", fallback: "Ciudad de México")
  let date = get("date")
  let size = if bachelor { 10pt } else { 12pt }
  let pitch = if bachelor { 17.25pt } else if get("line_spacing") == "one-half" { 20.7pt } else { 14.4pt }
  let lead = pitch - size
  let font = if bachelor or get("font_family") == "sans" { latin-sans } else { latin-serif }
  let next() = pagebreak(weak: true)
  let centered(body, size: size, weight: "regular", tracking: 0pt) = align(center,text(size:size,weight:weight,tracking:tracking,body))
  let art(slot,w,h) = {
    if has(slot) {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      show image: set image(width: 100%, height: h, fit: "contain")
      align(center,block(width: w,s(slot)))
    } else { block(width:w,height:h) }
  }
  let chapter-num(..nums) = {
    let n = nums.pos()
    if n.len() == 1 and bachelor {[Capítulo #numbering("I",n.first())]}
    else { numbering("1.1.",..n) }
  }
  let chapter-figure(n) = [#counter(heading).get().first().#n]
  let appendix-figure(n) = [#numbering("A", counter(heading).get().first()).#n]
  set document(title:meta.title,author:names)
  set text(font:font,size:size,lang:"es",region:"MX",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:if bachelor{pitch}else{lead},first-line-indent:if bachelor{0pt}else{.6cm})
  show link: set text(fill:black)
  set page(paper:"us-letter",margin:(x:30mm,y:25mm),numbering:none,header:none,footer:none)
  {
    set par(justify:false,leading:4pt,spacing:4pt,first-line-indent:0pt)
    if bachelor {
      set text(font:latin-sans)
      grid(columns:(75pt,1fr),column-gutter:14pt,align:center+top,
        {
          art("faculty-logo",75pt,100pt)
          v(8pt)
          align(center,stack(dir:ltr,spacing:5pt,
            line(angle:90deg,length:395pt,stroke:.8pt),
            line(angle:90deg,length:440pt,stroke:.6pt),
            line(angle:90deg,length:395pt,stroke:.8pt)))
        },
        {
          centered([INSTITUTO POLITÉCNICO NACIONAL],size:16pt,weight:"bold")
          line(length:100%,stroke:.8pt)
          line(length:100%,stroke:1.2pt)
          centered([UNIDAD PROFESIONAL INTERDISCIPLINARIA  DE INGENIERÍA Y CIENCIAS SOCIALES  Y ADMINISTRATIVAS],size:12pt,weight:"bold")
          v(1fr)
          centered(upper(meta.title),size:13pt,weight:"bold")
          v(1.2fr)
          centered([TESIS],size:15pt,weight:"bold",tracking:18pt)
          centered([QUE PARA OBTENER EL TÍTULO DE:],size:11pt)
          centered(upper(title),size:13pt,weight:"bold")
          if names.len()>0{
            v(.3fr)
            centered(if names.len()==1{[PRESENTA:]}else{[PRESENTAN:]},size:11pt,tracking:3pt)
            for a in names { centered(upper(a),size:11pt,weight:"bold") }
          }
          if advisor!=""{
            v(.2fr)
            centered([DIRECTOR(A) DE TESIS:],size:10pt)
            centered(advisor,size:10pt)
            if coadvisor!=""{centered(coadvisor,size:10pt)}
          }
          v(1fr)
          grid(columns:(1fr,1fr),align:(left,right),upper(city),upper(date))
          v(17pt)
        })
    } else {
      set text(font:latin-serif,size:12pt)
      grid(columns:(64pt,1fr,64pt),column-gutter:8pt,align:center+top,
        art("university-logo",64pt,96pt),
        {
          centered([INSTITUTO POLITÉCNICO NACIONAL],size:16pt,weight:"bold")
          v(3pt)
          centered([UNIDAD PROFESIONAL INTERDISCIPLINARIA  DE INGENIERÍA Y CIENCIAS SOCIALES  Y ADMINISTRATIVAS],size:14pt)
        },
        art("faculty-logo",64pt,96pt))
      v(.8fr)
      centered(upper(meta.title),size:16pt,weight:"bold")
      v(1fr)
      centered([TESIS],size:14pt,weight:"bold",tracking:20pt)
      centered([QUE PARA OBTENER EL GRADO DE:],size:12pt)
      centered(upper(title),size:16pt,weight:"bold")
      v(.65fr)
      if names.len()>0{
        centered([PRESENTA:],size:12pt,tracking:5pt)
        for a in names { centered(upper(a),size:14pt,weight:"bold") }
      }
      v(.6fr)
      if advisor!=""{
        centered(if coadvisor!=""{[DIRECTORES DE TESIS:]}else{[DIRECTOR(A) DE TESIS:]},size:12pt)
        centered(advisor,size:14pt)
        if coadvisor!=""{centered(coadvisor,size:14pt)}
      }
      v(1fr)
      grid(columns:(1fr,1fr),align:(left,right),upper(city),upper(date))
    }
  }
  next()
  let roman = if bachelor { "i" } else { "I" }
  set heading(numbering:none)
  let front(t,centered-title: true, outlined:false) = {
    show heading:h=>block(width:100%,above:lead,below:pitch,sticky:true,
      align(if centered-title{center}else{left},text(size:if bachelor{14pt}else{20.7pt},weight:"bold",h.body)))
    heading(level:1,numbering:none,outlined:outlined,t)
  }
  // Certified acts belong to the supplied document slots, without fabricated approvals or signatures.
  if named {
    if not bachelor and has("sip13"){s("sip13");next()}
    if not bachelor and has("sip14"){s("sip14");next()}
    if has("authorization"){s("authorization");next()}
    if has("dedication"){front([Dedicatoria]);s("dedication");next()}
    if has("acknowledgements"){front([Agradecimientos]);s("acknowledgements");next()}
  }
  set page(numbering:if bachelor{none}else{roman},footer:if bachelor{none}else{context align(center,counter(page).display(roman))})
  context if query(heading.where(outlined:true)).len()>0 {
    front(if bachelor{[Índice]}else{[Índice general]},centered-title:bachelor)
    outline(title:none,depth:4,indent:auto)
    next()
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0 {
    front([Índice de tablas],centered-title:bachelor)
    outline(title:none,target:figure.where(kind:table,outlined:true))
    next()
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0 {
    front([Índice de figuras],centered-title:bachelor)
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  if has("abbreviations"){front([Abreviaturas],centered-title:bachelor);s("abbreviations");next()}
  set page(numbering:roman,footer:context align(if bachelor{right}else{center},counter(page).display(roman)))
  if bachelor{counter(page).update(1)}
  if has("abstract"){
    front([Resumen],outlined:true)
    s("abstract")
    if meta.keywords_list.len()>0{parbreak();strong[Palabras clave:];h(.3em);meta.keywords_list.join(", ")}
    next()
  }
  if has("abstract-en"){
    front([Abstract],outlined:true)
    {set text(lang:"en");s("abstract-en")}
    if get("keywords_en")!=""{parbreak();strong[Keywords:];h(.3em);get("keywords_en")}
    next()
  }
  if has("abstract-other"){s("abstract-other");next()}
  if bachelor and has("introduction"){front([Introducción],outlined:true);s("introduction");next()}
  let chapter-on-page() = (query(heading.where(level:1)) + query(<ipn-body-start>)).any(h=>h.location().page() == here().page())
  let graduate-header() = context {
    if not chapter-on-page() {
      let past = query(heading.where(level:1)).filter(h=>h.location().page() < here().page())
      let running = if past.len()==0{[]}else{upper(past.last().body)}
      let folio = counter(page).display("1")
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      if calc.odd(here().page()){
        grid(columns:(1fr,auto),column-gutter:8pt,align:(left,right),emph(running),folio)
      }else{
        grid(columns:(auto,1fr),column-gutter:8pt,align:(left,right),folio,emph(running))
      }
    }
  }
  set page(numbering:"1",header:if bachelor{none}else{graduate-header()},
    footer:context if bachelor{align(right,counter(page).display("1"))}else if chapter-on-page(){align(center,counter(page).display("1"))})
  counter(page).update(1)
  [#metadata(none)<ipn-body-start>]
  counter(heading).update(0)
  set heading(numbering:chapter-num,supplement:if bachelor{[] }else{[Capítulo]})
  show heading:set par(justify:false,first-line-indent:0pt,leading:lead)
  show heading:h=>{
    if h.level==1 {
      next()
      if not bachelor {v(22mm)}
      if h.numbering!=none {
        if bachelor {
          block(width:100%,below:pitch,sticky:true,centered(h,size:14pt,weight:"bold"))
        } else {
          block(width:100%,below:pitch,sticky:true,
            text(size:20.7pt,weight:"bold",[Capítulo #counter(heading).at(h.location()).first()  #v(8pt) #h.body]))
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
      } else {
        block(width:100%,below:pitch,sticky:true,align(if bachelor{center}else{left},text(size:if bachelor{14pt}else{20.7pt},weight:"bold",h.body)))
      }
    } else {
      block(width:100%,above:pitch,below:lead+3pt,sticky:true,
        text(size:if bachelor{14pt}else if h.level==2{17.2pt}else{14.3pt},weight:"bold",h))
    }
  }
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt)
  show table.cell:set text(size:10pt)
  set figure(numbering:if bachelor{"1"}else{chapter-figure},gap:lead+2pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure:set block(above:pitch,below:pitch)
  set math.equation(numbering:if bachelor{"(1)"}else{n=>[(#chapter-figure(n))]},supplement:[Ecuación])
  show footnote.entry:set text(size:if bachelor{8pt}else{10pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if not bachelor and has("introduction"){
    let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not intro-titled{heading(level:1,[Introducción])};intro-content
  }
  s("body")
  if has("conclusions"){
    {
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 { { set heading(numbering:none); it } } else { it }
      }
    } else { heading(level:1,numbering:none,[Conclusiones]); section-content }
  }
  }
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    heading(level:1,numbering:none,if bachelor{[Bibliografía]}else{[Referencias]})
    render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:pitch - size,hanging-indent:if bachelor{0pt}else{1em})
  }
  if has("glossary"){heading(level:1,numbering:none,[Glosario]);s("glossary")}
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:if bachelor{[Anexo]}else{[Apéndice]})
    set figure(numbering:if bachelor{"1"}else{appendix-figure})
    set math.equation(numbering:if bachelor{"(1)"}else{n=>[(#appendix-figure(n))]},supplement:[Ecuación])
    show heading.where(level:1):h=>{
      next()
      if not bachelor{v(22mm)}
      block(width:100%,below:pitch,sticky:true,
        align(if bachelor{center}else{left},text(size:if bachelor{14pt}else{20.7pt},weight:"bold",
          [#if bachelor{[Anexo]}else{[Apéndice]} #numbering("A",counter(heading).at(h.location()).first()) #if bachelor{[. ]}else{[  #v(8pt)]} #h.body])))
      if not bachelor{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    s("appendix")
  }
}
