#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = {
    let v = meta.at(k, default: d)
    if v == none or v == "" { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let name = names.join(", ")
  let degree = g("degree", d: "doctoral")
  let bachelor = degree == "bachelor"
  let master = degree == "master"
  let doctoral = degree == "doctoral"
  let program = if master { "Ciencias Actuariales y Financieras" } else { g("program") }
  let faculty = if doctoral { g("faculty") } else { "Facultad de Economía y Empresa" }
  let advisor = if named { g("advisors") } else { "" }
  let tutor = if named { g("tutor") } else { "" }
  let level = if bachelor { "Trabajo Final de Grado" } else if master { "Trabajo Final de Máster" } else { "Tesis doctoral" }
  let font = if bachelor and g("font_choice",d:"serif") == "sans" { latin-sans } else { latin-serif }
  let size = if bachelor and g("font_choice",d:"serif") == "sans" { 11pt } else { 12pt }
  let pitch = size * (if bachelor { 1.4375 } else if master { 1.15 } else { 1.725 })
  let lead = pitch - size
  let next() = pagebreak(weak:true)
  let chapter = state("ub-chapter", "")
  let num(n) = {
    let c = chapter.get()
    if c == "" { [#n] } else { [#c.#n] }
  }
  set document(title:meta.title, author:names)
  set page(paper:"a4", margin:(x:if bachelor {25mm}else{30mm},y:25mm),numbering:none,header:none)
  set text(font:font,size:size,lang:"es",region:"ES",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:if doctoral{lead}else{lead+pitch},justify:true,first-line-indent:0pt)
  show link: set text(fill:black)
  let center-line(c,sz:12pt,weight:"regular") = {
    set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
    align(center,text(size:sz,weight:weight,c))
  }
  let brand() = {
    if has("cover-logo") {
      set figure(numbering:none,outlined:false)
      show figure: it => it.body
      align(right,block(width:65mm,s("cover-logo")))
    } else {
      align(right,text(font:latin-serif,size:14pt,weight:"bold",[UNIVERSITAT DE BARCELONA]))
    }
  }
  let cover-rows(rows) = {
    let flat = rows.filter(x => x.at(1) != "").flatten()
    if flat.len()>0 {
      grid(columns:(auto,1fr),column-gutter:4mm,row-gutter:10pt,align:left+top,..flat)
    }
  }
  if bachelor {
    brand()
    v(12pt)
    align(right,faculty)
    v(1fr)
    center-line(emph(level),sz:16pt)
    v(10mm)
    center-line(meta.title,sz:24pt,weight:"bold")
    v(1fr)
    if name != "" { center-line([Autoría: #name],sz:14pt) }
    if advisor != "" { center-line([Tutoría: #advisor],sz:14pt) }
    if program != "" { center-line([Grado en #program],sz:14pt) }
    if g("department") != "" { center-line(g("department")) }
    if g("date") != "" { v(9mm); center-line([Barcelona | #g("date")]) }
    next()
    // The faculty's current TFG instructions require a blank leaf.
    counter(page).update(1)
    box(height:1pt)
    next()
  } else if master {
    // Native re-typesetting of the two source title leaves; no source document is embedded.
    set text(font:latin-sans)
    set par(leading:3pt,spacing:3pt,justify:false)
    place(top+left,dx:-30mm,dy:-25mm,rect(width:25mm,height:297mm,fill:rgb("#b74e4e"),stroke:none))
    place(top+left,dx:-27mm,dy:4mm,rotate(-90deg,reflow:true,text(size:27pt,weight:"bold",fill:white,[Máster en Ciencias Actuariales y Financieras])))
    align(right,block(width:145mm,{
      text(size:24pt,weight:"bold",[TRABAJO FINAL DE MÁSTER])
      line(length:100%,stroke:2pt)
      v(14mm)
      cover-rows((
        ([*Título:*],meta.title),
        ([*Autoría:*],name),
        ([*Tutoría:*],advisor),
        ([*Curso académico:*],g("year")),
      ))
    }))
    v(1fr)
    brand()
    next()
    center-line(faculty,sz:16pt)
    center-line("Universidad de Barcelona",sz:16pt)
    v(12mm)
    center-line(level,sz:15pt)
    center-line([Máster en #program],sz:15pt)
    v(1fr)
    center-line(meta.title,sz:23pt,weight:"bold")
    v(12mm)
    if named {
      center-line("Autoría:",sz:15pt)
      center-line(name,sz:15pt)
      v(22mm)
      center-line("Tutoría:",sz:15pt)
      center-line(advisor,sz:15pt)
    }
    v(1fr)
    next()
  } else {
    // The university requires the institutional identity and the program on the title leaf.
    brand()
    v(10mm)
    if faculty != "" { align(right,faculty) }
    if program != "" { center-line([Doctorado en #program],sz:18pt) }
    v(1fr)
    center-line(meta.title,sz:26pt,weight:"bold")
    v(1fr)
    center-line(level,sz:17pt)
    if name != "" { center-line(name,sz:17pt) }
    if g("date") != "" { center-line(g("date")) }
    v(1fr)
    next()
    if program != "" {
      align(left,text(size:18pt,font:latin-sans,[Doctorado en #program]))
      line(length:100%,stroke:.6pt)
    }
    v(10mm)
    text(size:12pt,weight:"bold",[Título de la tesis:])
    block(width:100%,text(size:22pt,meta.title))
    v(10mm)
    cover-rows((
      ([*Doctorando/a:*],name),
      ([*Dirección:*],advisor),
      ([*Tutoría:*],tutor),
      ([*Fecha:*],g("date")),
    ))
    v(1fr)
    brand()
    next()
  }
  set text(font:font,size:size)
  set par(leading:lead,spacing:if doctoral{lead}else{lead+pitch},justify:true,first-line-indent:0pt)
  set page(numbering:if bachelor{none}else{"i"},number-align:center+bottom,footer-descent:50%)
  if not bachelor { counter(page).update(1) }
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  let unnum(t,outlined:false) = heading(numbering:none,outlined:outlined,t)
  let part(k,t,outlined:false,break-after:true) = {
    if has(k) {
      unnum(t,outlined:outlined)
      s(k)
      if break-after { next() }
    }
  }
  if master and named {
    [El contenido de este documento es de exclusiva responsabilidad del autor, quien declara que no ha incurrido en plagio y que la totalidad de referencias a otros autores han sido expresadas en el texto.]
    next()
  }
  if doctoral and named {
    part("dedication",[Dedicatoria])
    part("acknowledgements",[Agradecimientos],outlined:true)
  }
  let abs(k,t,ti,keywords,kl,boxed:false,outlined:false) = {
    if has(k) {
      unnum(t,outlined:outlined)
      if ti != "" { strong(ti); parbreak() }
      s(k)
      if keywords != "" {
        parbreak()
        if boxed {
          block(width:100%,stroke:.5pt,inset:5pt,[*#kl:* #keywords])
        } else { [*#kl:* #keywords] }
      }
    }
  }
  let abs-any = has("abstract") or has("abstract-ca") or has("abstract-en")
  if abs-any {
    if doctoral {
      abs("abstract-ca",[Resum],g("title_ca"),g("keywords_ca"),"Paraules clau",outlined:true)
      if has("abstract-ca") { next() }
      abs("abstract",[Resumen],"",meta.keywords_list.join("; "),"Palabras clave",outlined:true)
      if has("abstract") { next() }
      abs("abstract-en",[Abstract],g("title_en"),meta.keywords_en_list.join("; "),"Keywords",outlined:true)
      if has("abstract-en") { next() }
    } else {
      abs("abstract",[Resumen],if bachelor{meta.title}else{""},meta.keywords_list.join("; "),"Palabras clave",boxed:bachelor)
      if has("abstract") and has("abstract-ca") { v(pitch) }
      abs("abstract-ca",[Resum],g("title_ca"),g("keywords_ca"),"Paraules clau",boxed:bachelor)
      if has("abstract-en") and (has("abstract") or has("abstract-ca")) { v(pitch) }
      abs("abstract-en",[Abstract],g("title_en"),meta.keywords_en_list.join("; "),"Keywords",boxed:bachelor)
      next()
    }
  }
  if master and named { part("acknowledgements",[Agradecimientos]) }
  // TFG abstract leaves count; page numbers become visible only after them.
  set page(numbering:if bachelor{"1"}else{"i"},number-align:center+bottom,footer-descent:50%)
  context if query(heading.where(outlined:true)).len()>0 {
    unnum([Índice])
    outline(title:none,depth:4,indent:auto)
    next()
  }
  if doctoral {
    for (target,title) in ((figure.where(kind:image),[Índice de figuras]),(figure.where(kind:table),[Índice de tablas])) {
      context if query(target).any(x=>x.outlined) {
        unnum(title)
        outline(title:none,target:target)
        next()
      }
    }
  }
  part("symbols",[Abreviaturas],outlined:true)
  if not bachelor { next() }
  set page(numbering:"1",number-align:center+bottom,footer-descent:50%)
  if not bachelor { counter(page).update(1) }
  set heading(numbering:if bachelor{"I.1.1."}else{"1.1."})
  show heading.where(level:2):set text(size:if bachelor{12pt}else{13pt})
  show heading.where(level:3):set text(size:12pt,weight:if bachelor{"regular"}else{"bold"},style:if bachelor{"italic"}else{"normal"})
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"regular",style:"italic")
  show footnote.entry:set text(size:if bachelor{size - 3pt}else if master{8pt}else{10pt})
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote.entry(clearance:pitch)
  show quote.where(block:true):set text(size:size - 2pt)
  show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
  set figure(numbering:if bachelor{"1"}else{num},gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  set math.equation(numbering:if bachelor{"(1)"}else{n=>[(#num(n))]},supplement:[Ecuación])
  let chapter-start(h) = {
    if bachelor or doctoral { next() }
    if h.numbering!=none and not bachelor {
      chapter.update(str(counter(heading).at(h.location()).first()))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    if bachelor { upper(h) } else { h }
  }
  {
    set par(spacing: if doctoral { lead + pitch / 2 } else { lead + pitch })
    show heading.where(level:1):chapter-start
    show heading: set block(above: lead + pitch / 2, below: lead, sticky: true)
    s("body")
  }
  if not master and has("sustainability"){block(width:100%,above:6pt,below:6pt,[El apartado de sostenibilidad se incluye en el formato de trabajo de máster. Si corresponde a otro grado, incorpore el contenido en el texto o el apéndice.])}
  if master and has("sustainability") {
    unnum([Objetivos de Desarrollo Sostenible y sostenibilidad],outlined:true)
    s("sustainability")
  }
  let bib-section() = {
    if has("bibliography") or slots.at("bib_entries",default:()).len()>0 {
      next()
      unnum([Bibliografía],outlined:true)
      render-bib(s("bibliography"),size:size,leading:1.8pt,entry-spacing:lead,hanging-indent:1.5em)
    }
  }
  if not master { bib-section() }
  if has("appendix") {
    next()
    unnum([Anexos],outlined:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Anexo])
    if not bachelor {
      show heading.where(level:1): h => {
        chapter.update(numbering("A",counter(heading).at(h.location()).first()))
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    } else { s("appendix") }
  }
  if master and named {
    next()
    unnum([Declaración responsable sobre el uso de herramientas de Inteligencia Artificial],outlined:true)
    center-line([Máster en Ciencias Actuariales y Financieras],sz:13pt)
    center-line([Universidad de Barcelona],sz:13pt)
    v(pitch)
    let used = g("ai_use",d:"pending")
    [#if used=="none"{[☒]}else{[☐]} No he utilizado herramientas de inteligencia artificial generativa durante la elaboración de este TFM.]
    parbreak()
    [#if used=="yes"{[☒]}else{[☐]} He utilizado herramientas de inteligencia artificial generativa como apoyo durante la elaboración de este TFM y declaro expresamente dicho uso de acuerdo con la información que se detalla a continuación.]
    v(12pt)
    strong([Relación de herramientas utilizadas])
    let rows = g("ai_tools").split("\n").filter(x=>x!="").map(x=>x.split("|").map(str.trim)).map(x=>(x.at(0,default:""),x.at(1,default:""),x.at(2,default:"")))
    table(columns:(1fr,1.3fr,1.2fr),align:left+top,stroke:.5pt,inset:6pt,
      table.header([*Herramienta utilizada*],[*Finalidad del uso*],[*Apartados del TFM afectados*]),
      ..if rows.len()>0 { rows.flatten() } else { range(7).map(i=>([ ],[ ],[ ])).flatten() },
    )
  }
  if master { bib-section() }
}
