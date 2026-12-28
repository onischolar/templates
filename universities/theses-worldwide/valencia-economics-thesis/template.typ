#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k, d: "") = {
    let v = meta.at(k, default: d)
    if v in (none, "") { d } else { v }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let degree = value("degree", d: "doctoral")
  let bachelor = degree == "bachelor"
  let doctoral = degree == "doctoral"
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = if named and names.len() > 0 { names.join(", ") } else { "" }
  let advisor = if named { value("advisor") } else { "" }
  let tutor = if named { value("tutor") } else { "" }
  let date = value("date")
  let department = if named { value("department") } else { "" }
  let program = if bachelor { "Administración y Dirección de Empresas" } else if doctoral { value("program") } else { "Marketing e Investigación de Mercados" }
  let font = if doctoral { latin-serif } else if bachelor or value("body_font", d: "sans") == "sans" { ("Arial",)+latin-sans } else { latin-serif }
  let size = if bachelor { 11pt } else { 12pt }
  let pitch = if doctoral { 27.6pt } else { size * 1.725 }
  let lead = pitch - size
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: if bachelor or doctoral { 30mm } else { 25mm }, y: 25mm), numbering: none, header: none)
  set text(font: font, size: size, lang: "es", region: "ES", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, justify: true)
  show link: set text(fill: black)
  let centerline(c, sz: 14pt, bold: false) = {
    set par(leading: 4pt, spacing: 4pt, justify: false)
    align(center, text(size: sz, weight: if bold { "bold" } else { "regular" }, c))
  }
  let authorized-logo(k, w) = {
    if has(k) {
      set figure(numbering: none, outlined: false)
      show figure: f => f.body
      block(width: w, s(k))
    }
  }
  if bachelor {
    // Native color fields and typography reproduce the ADE cover; no official image is embedded.
    let lilac = rgb("#8985b9")
    place(top+left, dx: -48pt, dy: -35pt, rect(width: 524pt, height: 667pt, fill: lilac, stroke: none))
    place(top+left, dx: -48pt, dy: 646pt, rect(width: 524pt, height: 88pt, fill: black, stroke: none))
    set par(leading: 5pt, spacing: 5pt, justify: false)
    v(10pt)
    text(size: 36pt, font: latin-sans, weight: "bold", [TRABAJO FIN#linebreak() DE GRADO])
    v(19pt)
    text(size: 35pt, font: latin-sans, weight: "bold", fill: white, [GRADO EN#linebreak() ADMINISTRACIÓN#linebreak() Y DIRECCIÓN#linebreak() DE EMPRESAS])
    v(55pt)
    block(width: 100%, text(size: 20pt, font: latin-serif, fill: white, meta.title))
    v(1fr)
    block(width: 100%, fill: white, inset: (x: 10pt, y: 8pt), {
      let rows = (
        ([ALUMNO/A:], author),
        ([TUTOR/A:], advisor),
        ([DEPARTAMENTO DEL TUTOR:], department),
        ([CURSO ACADÉMICO:], value("year")),
        ([FECHA DE DEPÓSITO:], date)
      ).filter(row => row.at(1) != "")
      if rows.len() > 0 {
        grid(columns: (149pt, 1fr), column-gutter: 10pt, row-gutter: 3pt, align: left+top,
          ..rows.map(row => (text(size: 10pt, fill: rgb("#5d5777"), row.first()), text(size: 13pt, row.last()))).flatten())
      }
    })
    v(74pt)
    if has("cover-logo") {
      align(center, authorized-logo("cover-logo", 125mm))
    } else {
      centerline(text(fill: white, [UNIVERSITAT DE VALÈNCIA · Facultat d’Economia]), sz: 17pt, bold: true)
    }
    next()
  } else if doctoral {
    centerline([UNIVERSITAT DE VALÈNCIA], sz: 16pt, bold: true)
    if department != "" { centerline(department, sz: 12pt) }
    v(15mm)
    if program != "" { centerline([PROGRAMA DE DOCTORADO EN #upper(program)], sz: 14pt, bold: true) }
    if has("cover-logo") {
      v(8mm)
      align(center, authorized-logo("cover-logo", 32mm))
    }
    v(1fr)
    centerline(meta.title, sz: 16pt)
    v(18mm)
    centerline([TESIS DOCTORAL], sz: 14pt)
    v(1fr)
    if author != "" { centerline([PRESENTADA POR:], sz: 11.5pt); centerline(author, sz: 16pt) }
    if advisor != "" { centerline([DIRIGIDA POR:], sz: 11.5pt); centerline(advisor) }
    if tutor != "" { centerline([TUTORÍA:], sz: 11.5pt); centerline(tutor) }
    if date != "" { v(12mm); centerline([València, #date]) }
    next()
  } else {
    centerline([UNIVERSITAT DE VALÈNCIA], sz: 18pt, bold: true)
    centerline([Facultat d’Economia])
    centerline([Máster Universitario en #program])
    if has("cover-logo") { align(center, authorized-logo("cover-logo", 35mm)) }
    v(1fr)
    centerline([Trabajo Fin de Máster], sz: 16pt)
    v(10mm)
    centerline(meta.title, sz: 20pt, bold: true)
    v(1fr)
    if author != "" { centerline([Autoría: #author]) }
    if advisor != "" { centerline([Tutoría: #advisor]) }
    if date != "" { centerline([València, #date]) }
    if value("year") != "" { centerline([Curso académico: #value("year")]) }
    v(1fr)
    next()
  }
  set text(font: font, size: size)
  set par(leading: lead, spacing: if doctoral { lead+8pt } else { lead }, justify: true, first-line-indent: 0pt)
  set page(numbering: if doctoral { "i" } else { "1" }, number-align: right+bottom, footer-descent: if doctoral {10%} else {50%})
  counter(page).update(1)
  set heading(numbering: none)
  show heading: set text(size: if bachelor { 14pt } else { 16pt }, weight: "bold")
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(leading: lead, spacing: lead, first-line-indent: 0pt, justify: false)
  let unnum(c, outlined: false) = heading(numbering: none, outlined: outlined, c)
  let part(k, c, outlined: false) = {
    if has(k) {
      unnum(c, outlined: outlined)
      s(k)
      next()
    }
  }
  let abstract() = {
    if has("abstract") {
      unnum(if bachelor or doctoral { [Resumen] } else { [Resumen ejecutivo] }, outlined: doctoral)
      s("abstract")
      if meta.keywords_list.len() > 0 {
        parbreak()
        [*Palabras clave:* #meta.keywords_list.join("; ")]
      }
      next()
    }
  }
  if bachelor { abstract() }
  if named and (bachelor or (not doctoral and has("authorship"))) {
    // Form is independently laid out. Signature is supplied by the author, never simulated.
    if bachelor {
      set text(font: latin-sans, size: 11pt)
      set par(leading: 4.5pt, spacing: 4.5pt, justify: false)
      centerline([UNIVERSITAT DE VALÈNCIA · Facultat d’Economia], sz: 12pt)
      v(10pt)
      block(width: 100%, fill: rgb("#f49745"), stroke: .6pt, inset: 9pt, {
        centerline([DECLARACIÓN DE RESPONSABILIDAD Y AUTORÍA DEL TFG], sz: 12pt, bold: true)
        centerline(emph([DECLARACIÓ DE RESPONSABILITAT I AUTORIA DEL TFG]), sz: 12pt, bold: true)
      })
      v(12pt)
      for (lbl, content) in (([APELLIDOS Y NOMBRE / COGNOMS I NOM],author),([CORREO ELECTRÓNICO / CORREU ELECTRÒNIC],value("email")),([TITULACIÓN / TITULACIÓ],program)) {
        block(width:100%,stroke:.5pt,inset:4pt,{
          text(size:8pt,weight:"bold",lbl)
          parbreak()
          content
        })
      }
      v(10pt)
      strong([DECLARA QUE:])
      centerline([El Trabajo Fin de Grado con el título / El Treball Final de Grau amb el títol],sz:11pt)
      block(width:100%,stroke:.5pt,inset:7pt,meta.title)
      v(8pt)
      if has("authorship") {
        s("authorship")
      } else {
        set par(justify:true,leading:4.5pt,spacing:4.5pt)
        grid(columns:(1fr,1fr),column-gutter:10pt,align:left+top,
          [Ha sido desarrollado sin falsedades ni plagio, respetando la propiedad intelectual, citando las fuentes bibliográficas y/o documentales utilizadas en la redacción de dicho trabajo, así como cualquier otro derecho, por ejemplo el de imagen, que pudiese estar sujeto a protección del copyright. Asimismo, en el caso de haberla utilizado, se ha hecho un uso ético y como es debido de la IA y se ha informado de ello y en tiempo al tutor/a.
          
          En virtud de esta declaración afirmo que este trabajo es inédito, original y de mi autoría, por lo que me responsabilizo del contenido, veracidad y alcance del Trabajo Fin de Grado y asumo las consecuencias administrativas y jurídicas que se deriven en caso de incumplimiento de esta declaración.
          
          Y para que así conste, firmo la presente declaración.],
          emph([Ha estat desenvolupat sense falsedats ni plagi, respectant la propietat intel·lectual, citant les fonts bibliogràfiques i/o documentals utilitzades en la redacció d'aquest treball, així com qualsevol altre dret, per exemple el d'imatge, que pogués estar subjecte a protecció del copyright. Així mateix, en el cas d'haver-la utilitzat, s'ha fet un ús ètic i com cal de la IA i se n'ha informat d'això i en temps al tutor/a.
          
          En virtut d'aquesta declaració afirme que aquest treball és inèdit, original i de la meva autoria, per la qual cosa em responsabilitze del contingut, veracitat i abast del Treball Final de Grau i assumisc les conseqüències administratives i jurídiques que es deriven en cas d'incompliment d'aquesta declaració.
          
          I per deixar-ne constància, signe la present declaració.])
        )
      }
      v(1fr)
      [València, #date]
      v(10mm)
      [Fdo./Sign.: #line(length:72%,stroke:.5pt)]
    } else {
      unnum([Declaración de responsabilidad y autoría])
      s("authorship")
    }
    next()
  }
  if not bachelor {
    if named {
      part("dedication", [Dedicatoria])
      part("acknowledgements", [Agradecimientos], outlined: doctoral)
    }
    abstract()
  }
  if doctoral or not bachelor {
    if has("abstract-en") {
      unnum([Abstract], outlined: doctoral)
      s("abstract-en")
      if meta.keywords_en_list.len()>0 {
        parbreak()
        [*Keywords:* #meta.keywords_en_list.join("; ")]
      }
      next()
    }
    part("abstract-va", [Resum], outlined: doctoral)
  }
  context if query(heading.where(outlined:true)).len()>0 {
    unnum([Índice])
    outline(title:none,depth:4,indent:auto)
    next()
  }
  for (target, lbl) in ((figure.where(kind:table),[Índice de tablas]), (figure.where(kind:image),[Índice de figuras])) {
    context if query(target).any(f=>f.outlined) {
      unnum(lbl)
      outline(title:none,target:target)
      next()
    }
  }
  part("symbols",[Abreviaturas])
  set page(numbering:"1",number-align:right+bottom,footer-descent:if doctoral {10%} else {50%})
  if doctoral { counter(page).update(1) }
  set heading(numbering:"1.1")
  show heading.where(level:2):set text(size:if bachelor {11pt} else if doctoral {12pt} else {14pt})
  show heading.where(level:3):set text(size:size,weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:size,weight:"regular",style:"italic")
  show footnote.entry:set text(size:if bachelor {9pt} else {10pt})
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  set footnote.entry(clearance:pitch)
  set table(align:left+top)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if bachelor{10pt}else{11pt})
  show figure.caption:set par(leading:1.5pt,spacing:1.5pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:lead,below:lead)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  s("body")
  if bachelor and has("ai-declaration") {
    next()
    unnum([DECLARACIÓN DE USO DE INTELIGENCIA ARTIFICIAL],outlined:true)
    s("ai-declaration")
  }
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0 {
    next()
    unnum([Bibliografía],outlined:true)
    render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
  }
  if has("appendix") {
    next()
    unnum([Anexos],outlined:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Anexo])
    s("appendix")
  }
  if bachelor and named {
    part("reflection",[Valoración personal del grado])
    if has("cv") { unnum([Curriculum Vitae]);s("cv") }
  }

  if (doctoral) and not meta.is_blind and ("authorship",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "es" { "El formulario de autoría no se incluye en esta modalidad doctoral. Seleccione Grado o Máster para consultarlo." } else { "The authorship form is not part of this doctoral format. Choose Bachelor or Master to review the applicable form." }))
  }

  if (not bachelor) and ("ai-declaration",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "es" { "La declaración de uso de IA corresponde al TFG. Seleccione Grado para consultarla." } else { "The AI declaration is a Bachelor attachment in this template. Choose Bachelor to review it." }))
  }

  if (not bachelor) and not meta.is_blind and ("reflection", "cv",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "es" { "La valoración personal del grado y el CV corresponden al TFG. Seleccione Grado para consultarlos." } else { "The personal reflection and CV belong to the Bachelor TFG format. Choose Bachelor to review them." }))
  }
}
