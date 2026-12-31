#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let val(k, fallback: "") = {
    let x = meta.at(k, default: fallback)
    if x in (none, "") { fallback } else { x }
  }
  let slot(k) = slots.at(k, default: none)
  let present(k) = slot(k) not in (none, [], [ ])
  let b = val("degree", fallback: "master") == "bachelor"
  let d = val("degree", fallback: "master") == "doctoral"
  let m = not b and not d
  let compendium = val("doctoral_type") == "compendium"
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a=>a.name) } else { () }
  let author = if authors.len()>0 { authors.join(", ") } else { "" }
  let running-author = if authors.len()>1 {authors.first()+" et al."} else {author}
  let advisor = if named { val("advisor") } else { "" }
  let coadvisor = if named { val("coadvisor") } else { "" }
  let tutor = if named { val("tutor") } else { "" }
  let program = val("program", fallback: if b { "Educación Primaria" } else if d { "Educación y Comunicación Social" } else { "Profesorado de Educación Secundaria Obligatoria y Bachillerato, Formación Profesional y Enseñanzas de Idiomas" })
  let yr = val("academic_year")
  let date = val("date")
  let eng = val("title_en")
  let specialty = val("specialty")
  let pitch = if d { 20.2pt } else { 20.7pt }
  let lead = pitch - 12pt
  let navy = rgb("#166181")
  let next() = pagebreak(weak: true)
  let ct(body,size:12pt,weight:"regular",style:"normal") = align(center,text(size:size,weight:weight,style:style,body))
  let logo(height:78pt, at:center) = {
    if present("university-logo") {
      set figure(numbering:none,outlined:false)
      show figure: f => f.body
      show image: set image(width:100%,height:height,fit:"contain")
      align(at,block(width:175pt,slot("university-logo")))
    } else {
      block(width:100%,height:height,align(at+horizon,text(size:17pt,weight:"bold",[Universidad de Málaga])))
    }
  }
  let fields(pairs) = {
    let filled=pairs.filter(p=>p.at(1)!="")
    if filled.len()>0 {
      grid(columns:(auto,1fr),align:(left+top,left+top),column-gutter:6pt,row-gutter:8pt,
        ..filled.map(p=>(strong(p.at(0)),p.at(1))).flatten())
    }
  }
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:12pt,lang:"es",region:"ES",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,leading:lead,spacing:if b {20pt} else {lead+8pt},first-line-indent:if m {0pt} else {35pt})
  show link:set text(fill:black)
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:if b {"1"}else{none},
    footer:if b{context align(center,counter(page).display("1"))}else{none},header:none)
  {
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:6pt)
    if d {
      v(18pt)
      ct(if compendium {[TESIS DOCTORAL POR COMPENDIO DE PUBLICACIONES]}else{[TESIS DOCTORAL]},size:17pt,weight:"bold")
      v(31pt)
      ct(meta.title,size:18pt,weight:"bold")
      if eng!="" { v(22pt); ct(eng,size:15pt,style:"italic") }
      v(.7fr)
      logo(height:105pt)
      v(.7fr)
      if author!="" { ct(upper(author),size:14pt,weight:"bold") }
      if advisor!="" { v(12pt); ct([Director/a: #advisor],size:13pt) }
      if coadvisor!="" { ct([Codirector/a: #coadvisor],size:13pt) }
      if tutor!="" { ct([Tutor/a: #tutor],size:13pt) }
      v(20pt)
      ct([Programa de Doctorado en #program],size:13pt,weight:"bold")
      ct([Facultad de Ciencias de la Educación],size:13pt)
      ct([Universidad de Málaga],size:13pt)
      if val("cotutelle")!="" { ct(val("cotutelle"),size:13pt) }
      if val("volume")!="" { ct([Volumen #val("volume")],size:13pt) }
      if date!="" { ct(date,size:13pt) }
      else if yr!="" { ct(yr,size:13pt) }
      v(20pt)
    } else if b {
      v(75pt)
      logo()
      v(20pt)
      ct([Facultad de Ciencias de la Educación],size:13pt,weight:"bold")
      ct([TRABAJO FIN DE GRADO],size:14pt,weight:"bold")
      v(22pt)
      ct([Grado en #program],size:13pt,weight:"bold")
      if specialty!="" { ct(specialty,size:12pt) }
      v(26pt)
      ct(meta.title,size:16pt,weight:"bold")
      if eng!="" { v(18pt);ct(eng,size:15pt,weight:"bold") }
      v(1fr)
      if author!="" { ct([Realizado por: #author],weight:"bold") }
      if advisor!="" { v(12pt);ct([Tutorizado por: #advisor],weight:"bold") }
      if coadvisor!="" { ct([Cotutorizado por: #coadvisor],weight:"bold") }
      v(1fr)
      if yr!="" { ct([CURSO #yr],weight:"bold") }
      v(20pt)
    } else {
      ct([Máster en #program],size:13pt,weight:"bold")
      if specialty!="" { ct([Especialidad: #specialty],size:12pt,weight:"bold") }
      v(1fr)
      text(size:13pt,weight:"bold",[Trabajo Fin de Máster])
      v(12pt)
      text(size:22pt,weight:"bold",meta.title)
      if eng!="" {
        v(16pt)
        align(right, {
          text(weight:"bold",[Master's Degree Final Project])
          v(10pt)
          text(size:19pt,weight:"bold",eng)
        })
      }
      v(1fr)
      fields((([Autor/a:],author),([Tutor/a:],advisor),([Cotutor/a:],coadvisor),([Curso académico:],yr)))
      v(14pt)
      logo(height:65pt,at:right)
    }
  }
  next()
  set page(paper:"a4",margin:if m{(x:20mm,y:25mm)}else{(x:30mm,y:25mm)},
    numbering:if m{none}else{"1"},header:none,
    footer:if m{none}else{context align(if b{center}else{right},text(size:12pt,counter(page).display("1")))})
  set heading(numbering:none)
  let front(t) = {
    show heading: h => block(width:100%,above:lead,below:lead+5pt,sticky:true,
      align(center,text(size:14pt,weight:"bold",h.body)))
    heading(level:1,numbering:none,outlined:false,t)
  }
  if named and not d and present("antiplagiarism") {block(width:100%,above:6pt,below:6pt,[La declaración de control antiplagio se incluye en la tesis doctoral. Seleccione Doctorado.])}
  if named and (present("declaration") or present("antiplagiarism") or (d and present("ai-declaration"))) {
    if d {
      set text(fill: navy)
      set par(first-line-indent:0pt,leading:4pt,spacing:8pt)
      let form-heading(t) = block(width:100%,stroke:1.3pt+navy,inset:5pt,
        align(center,text(size:11pt,weight:"bold",hyphenate:false,t)),sticky:true)
      align(right,text(size:11pt,[Vicerrectorado de Doctorado y Posgrado \ Escuela de Doctorado]))
      v(15pt)
      if present("declaration"){
        form-heading([DECLARACIÓN DE AUTORÍA Y ORIGINALIDAD DE LA TESIS PRESENTADA])
        v(14pt)
        if author!=""{
          [D./Dña.: #author, estudiante del Programa de Doctorado #program de la Universidad de Málaga, autor/a de la tesis titulada #emph(meta.title).]
          parbreak()
          fields((([Tutor/a:],tutor),([Director/a:],advisor),([Codirector/a:],coadvisor)))
        }
        v(10pt)
        slot("declaration")
      }
      if present("ai-declaration"){
        v(pitch)
        form-heading([DECLARACIÓN SOBRE EL USO DE HERRAMIENTAS DE INTELIGENCIA ARTIFICIAL (IA)])
        v(12pt)
        slot("ai-declaration")
      }
      if present("antiplagiarism"){
        v(pitch)
        form-heading([DECLARACIÓN SOBRE EL CONTROL ANTIPLAGIO])
        v(12pt)
        slot("antiplagiarism")
      }
      if date!="" {parbreak();date}
      next()
      align(right,text(size:11pt,[Vicerrectorado de Doctorado y Posgrado \ Escuela de Doctorado]))
      v(15pt)
      let sig(label,name)=block(width:100%,height:115pt,stroke:.5pt+navy,inset:8pt,{
        label
        v(1fr)
        name
      })
      form-heading([FIRMAS])
      grid(columns:(1fr,1fr),gutter:0pt,
        sig([Doctorando/a:],author),sig([Tutor/a:],tutor))
      sig([Director/a/es/as:],([#advisor #coadvisor]))
    } else {
      front([DECLARACIÓN JURADA DE ORIGINALIDAD])
      if present("declaration"){slot("declaration")}
      if date!="" {parbreak();date}
      if author!="" {v(20pt);[Fdo.: #author]}
    }
    next()
  }
  if named and not d and present("supervisor-report") {block(width:100%,above:6pt,below:6pt,[El informe del tutor o director se incluye en la tesis doctoral. Seleccione Doctorado.])}
  if d and named and present("supervisor-report") {
    front([INFORME DEL TUTOR/DIRECTOR DE LA TESIS])
    slot("supervisor-report")
    next()
  }
  if named and present("dedication"){align(right,slot("dedication"));next()}
  if named and present("acknowledgements"){front([Agradecimientos]);slot("acknowledgements");next()}
  if present("abstract") or present("abstract-en"){
    {
      set par(first-line-indent:0pt)
      if present("abstract"){
        if b { strong[TÍTULO:];h(.3em);meta.title;parbreak() }
        if b {strong[RESUMEN:];h(.3em)} else {front([Resumen])}
        slot("abstract")
        if meta.keywords_list.len()>0 {parbreak();strong[Palabras clave:];h(.3em);meta.keywords_list.join(", ")}
      }
      if present("abstract-en"){
        v(pitch)
        if b and eng!="" {strong[TITLE:];h(.3em);eng;parbreak()}
        if b{strong[ABSTRACT:];h(.3em)}else{front([Abstract])}
        {set text(lang:"en");slot("abstract-en")}
        if val("keywords_en")!="" {parbreak();strong[Keywords:];h(.3em);val("keywords_en")}
      }
    }
    next()
  }
  if not d and present("ai-declaration") {
    front([Declaración sobre el uso de inteligencia artificial])
    slot("ai-declaration")
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([ÍNDICE])
    outline(title:none,depth:4,indent:auto)
    next()
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0{
    front([Índice de figuras])
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  context if query(figure.where(kind:table)).len()>0{
    front([Índice de tablas])
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  set page(numbering:"1",footer:context {
    if d {
      line(length:100%,stroke:1.5pt+navy)
      grid(columns:(1fr,auto),align:(left,right),text(size:9pt,running-author),text(size:10pt,counter(page).display("1")))
    } else {align(if b{center}else{right},counter(page).display("1"))}
  },header:if b{none}else{
    set text(size:10pt,style:"italic")
    grid(columns:(1fr,1fr),align:(left,right),running-author,val("short_title"))
  })
  if m {counter(page).update(1)}
  set heading(numbering:"1.1.",supplement:[Sección])
  show heading:h=>{
    let sz=if h.level==1 and not b{14pt}else{12pt}
    block(width:100%,above:lead+6pt,below:lead+6pt,sticky:true,
      text(size:sz,weight:"bold",style:if h.level>=3{"italic"}else{"normal"},if b and h.level==1{upper(h)}else{h}))
  }
  show heading:set par(justify:false,first-line-indent:0pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  set figure(numbering:"1",gap:lead)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:c=>context {
    if c.kind==image or c.kind==table {
      block(width:100%,sticky:true,align(left,{
        strong([#c.supplement #c.counter.display(c.numbering)])
        linebreak()
        emph(c.body)
      }))
    }else{c}
  }
  show figure:set align(left)
  show figure:set block(above:lead+5pt,below:lead+5pt)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set footnote.entry(clearance:pitch)
  if present("introduction"){let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level:1,[Introducción])};slot("introduction")}
  slot("body")
  if named and not d and present("publications") {block(width:100%,above:6pt,below:6pt,[La sección de publicaciones se incluye en la tesis doctoral. Seleccione Doctorado.])}
  if d and present("publications"){heading(level:1,[Publicaciones]);slot("publications")}
  if present("conclusions"){{
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level:1,[Conclusiones]) }; section-content
  }}
  if present("bibliography") or slots.at("bib_entries",default:()).len()>0{
    next()
    heading(numbering:none,level:1,[Referencias bibliográficas])
    render-bib(slot("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
  }
  if present("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Anexo])
    show heading.where(level:1):h=>{
      next()
      block(width:100%,sticky:true,below:lead+6pt,
        text(size:14pt,weight:"bold",[Anexo #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    }
    slot("appendix")
  }
}
