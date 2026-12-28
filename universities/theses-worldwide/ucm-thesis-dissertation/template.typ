#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, fallback: "") = {
    let v = meta.at(k, default: fallback)
    if v in ("", none) { fallback } else { v }
  }
  let src(k) = slots.at(k, default: [])
  let has(c) = c not in (none, "", [], [ ])
  let named = not meta.is_blind
  let degree = get("degree_type", fallback: "doctoral")
  let phd = degree == "doctoral"
  let maap = degree == "master"
  let people = if named { meta.authors.map(a => a.name) } else { () }
  let signer = people.join(", ")
  let advisors = if named { get("advisors").split("\n").filter(has) } else { () }
  let director = advisors.join(", ")
  let faculty = if phd { get("faculty") } else { "Derecho" }
  let program = if maap {
    "Máster Universitario en Acceso al Ejercicio de la Abogacía y de la Procura (MAAP)"
  } else { get("program") }
  let label = if phd { "Tesis doctoral" } else if maap { "Trabajo Fin de Máster" } else { "Trabajo de Fin de Grado" }
  let leading = if maap { 3.87pt } else { 8.7pt }
  let single = 1.8pt
  let next() = pagebreak(weak: true)
  let has-bib = has(src("bibliography")) or slots.at("bib_entries",default:()).len()>0
  set document(title: meta.title, author: people)
  set text(font: latin-serif, size: 12pt, lang: "es", region: "ES", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: leading, spacing: leading, justify: true, first-line-indent: 0pt)
  set page(paper: "a4", margin: 25mm, numbering: none)
  show link: set text(fill: black)
  let line(c, size: 12pt, weight: "regular", where: center, gap: 0pt) = block(width: 100%, above: 0pt, below: gap, {
    set text(size: size, weight: weight)
    set par(leading: single, spacing: single, justify: false)
    align(where, c)
  })
  let brand(k,w,where:center) = {
    if has(src(k)) {
      set figure(numbering:none,outlined:false)
      show figure: it => it.body
      align(where, block(width:w,src(k)))
    }
  }
  let crest(w) = brand("cover-logo",w)
  let cover(inner: false) = {
    set par(leading: single, spacing: single, justify: false)
    line(smallcaps([Universidad Complutense de Madrid]), size: 19pt, weight: "bold", gap: 4pt)
    if has(faculty) { line(smallcaps([Facultad de #faculty]), size: 15pt, gap: 5pt) }
    if inner {
      if has(program) { line([Programa de Doctorado en #program], gap: 4pt) }
      if has(get("institute")) { line(get("institute"), gap: 4pt) }
    }
    crest(44mm)
    v(1fr)
    line(smallcaps([Tesis doctoral]), size: 19pt, weight: "bold", gap: 18pt)
    line(meta.title, size: 14pt, gap: 5pt)
    if has(get("title_en")) { line(get("title_en"), size: 12pt, gap: 5pt) }
    if has(get("volume")) { line(get("volume")) }
    v(1fr)
    line(smallcaps([Memoria para optar al grado de Doctor/Doctora]), gap: 6pt)
    line(smallcaps([Presentada por]), gap: 17pt)
    if has(signer) { line(signer, size: 14pt) }
    v(1fr)
    line(smallcaps([Dirigida por]), gap: 17pt)
    for a in advisors { line(a, size: 13pt, gap: 3pt) }
    v(1fr)
  }
  if phd {
    cover()
    next()
    cover(inner: true)
    next()
    if named {
      set text(font: latin-sans, size: 11pt)
      if has(src("declaration-logo")) {
        brand("declaration-logo",50mm,where:left)
      } else { [#smallcaps[Universidad Complutense de Madrid]] }
      v(12pt)
      line([DECLARACIÓN DE AUTORÍA Y ORIGINALIDAD DE LA TESIS PRESENTADA PARA OBTENER EL TÍTULO DE DOCTOR / DOCTORA], weight: "bold", size: 12pt, gap: 13pt)
      set par(leading: 5pt, spacing: 5pt, justify: true)
      [D./Dª. #signer, estudiante del Programa de Doctorado #program de la Facultad de #faculty de la Universidad Complutense de Madrid, como autor/a de la tesis presentada para la obtención del título de Doctor/Doctora, titulada:]
      v(12pt)
      meta.title
      if has(get("title_en")) { linebreak(); get("title_en") }
      v(12pt)
      [Y dirigida por: #director]
      v(14pt)
      strong([DECLARO QUE:])
      parbreak()
      [La tesis es una obra original que no infringe los derechos de propiedad intelectual ni los derechos de propiedad industrial u otros, de acuerdo con el ordenamiento jurídico vigente, en particular, la Ley de Propiedad Intelectual (R.D. legislativo 1/1996, de 12 de abril, por el que se aprueba el texto refundido de la Ley de Propiedad Intelectual, modificado por la Ley 2/2019, de 1 de marzo, regularizando, aclarando y armonizando las disposiciones legales vigentes sobre la materia), en particular, las disposiciones referidas al derecho de cita.]
      parbreak()
      [Del mismo modo, asumo frente a la Universidad cualquier responsabilidad que pudiera derivarse de la autoría o falta de originalidad del contenido de la tesis presentada de conformidad con el ordenamiento jurídico vigente.]
      v(12pt)
      line([En Madrid, a #get("date")])
      v(25pt)
      [Fdo.:]
      next()
    }
  } else {
    {
      set text(font: latin-sans)
      set par(leading: single, spacing: single, justify: false)
      if maap {
        crest(105mm)
      }
      v(12pt)
      line([UNIVERSIDAD COMPLUTENSE DE MADRID], weight: "bold", size: 14pt, gap: 12pt)
      line([FACULTAD DE DERECHO], weight: "bold", size: 14pt, gap: 12pt)
      if has(program) { line(upper(program), size: 13pt, weight: "bold") }
      v(1fr)
      line(upper(label), size: 14pt, weight: "bold")
      v(1fr)
      line(meta.title, size: 23pt, weight: "bold")
      v(1fr)
      if named {
        line([ESTUDIANTE: #signer], weight: "bold", where: right, gap: 12pt)
        line([TUTOR: #director], weight: "bold", where: right)
      }
      if not maap and has(get("department")) { line(get("department"), gap: 4pt) }
      v(1fr)
      line([MADRID], weight: "bold")
      if has(get("academic_year")) { line([CURSO ACADÉMICO: #get("academic_year")], weight: "bold", gap: 4pt) }
      if has(get("session")) { line([CONVOCATORIA: #get("session")], weight: "bold") }
    }
    next()
    if maap and named and has(src("agreement")) { src("agreement"); next() }
    if named {
      {
        set text(font: latin-sans,size: 11pt)
        set par(leading: 4pt, spacing: 5pt, justify: true)
        if has(src("declaration-logo")) {
          brand("declaration-logo",27mm)
        } else { line([Universidad Complutense de Madrid]) }
        line([Declaración Responsable sobre Autoría y Uso Ético de Herramientas de Inteligencia Artificial (IA)], weight: "bold", size: 12pt, gap: 12pt)
        [Yo, #signer]
        parbreak()
        [Con DNI/NIE/PASAPORTE: #get("identity")]
        parbreak()
        [declaro de manera responsable que el/la presente:]
        line(label, where: left, gap: 5pt)
        [Con el título]
        parbreak()
        meta.title
        parbreak()
        [es el resultado de mi trabajo intelectual personal y creativo, y ha sido elaborado de acuerdo con los principios éticos y las normas de integridad vigentes en la comunidad académica y, más específicamente, en la Universidad Complutense de Madrid.]
        parbreak()
        [Soy, pues, autor del material aquí incluido y, cuando no ha sido así y he tomado el material de otra fuente, lo he citado o bien he declarado su procedencia de forma clara -incluidas, en su caso, herramientas de inteligencia artificial-. Las ideas y aportaciones principales incluidas en este trabajo, y que acreditan la adquisición de competencias, son mías y no proceden de otras fuentes o han sido reescritas usando material de otras fuentes.]
        parbreak()
        [Asimismo, aseguro que los datos y recursos utilizados son legítimos, verificables y han sido obtenidos de fuentes confiables y autorizadas. Además, he tomado medidas para garantizar la confidencialidad y privacidad de los datos utilizados, evitando cualquier tipo de sesgo o discriminación injusta en el tratamiento de la información.]
        v(20pt)
        [En Madrid, a #get("date")]
        v(28pt)
        [FIRMA]
      }
      next()
    }
  }
  if not maap and named and has(src("agreement")){block(width:100%,above:6pt,below:6pt,[Este acuerdo se incorpora al formato de Trabajo Fin de Máster. Seleccione Máster si corresponde.])}
  set page(numbering: "1", number-align: center + bottom, footer-descent: 28%)
  counter(page).update(1)
  set text(font: latin-serif, size: 12pt)
  set par(leading: leading, spacing: if maap { 9pt } else { leading }, justify: true, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 1.5pt, spacing: 1.5pt)
  set heading(numbering: none)
  show heading: it => {
    let size = if it.level == 1 { 14pt } else if it.level == 2 { 12pt } else { 12pt }
    block(width: 100%, sticky: true, above: leading + 2pt, below: leading + 2pt, {
      set text(size: size, weight: "bold")
      set par(leading: leading, spacing: leading, justify: false)
      it
    })
  }
  let section(k,t) = {
    if has(src(k)) {
      heading(numbering: none, t)
      src(k)
      next()
    }
  }
  if named {
    section("dedication",[Dedicatoria])
    section("acknowledgements",[Agradecimientos])
  }
  context if query(heading.where(outlined:true)).len()>0 {
    heading(outlined:false,numbering:none,[Índice])
    outline(title:none,indent:auto,depth:4)
    next()
  }
  for (selector, title) in ((figure.where(kind:image),[Índice de figuras]),(figure.where(kind:table),[Índice de tablas])) {
    context if query(selector).len()>0 {
      heading(numbering:none,title)
      outline(title:none,target:selector)
      next()
    }
  }
  section("symbols",[Abreviaturas])
  section("abstract",[Resumen])
  section("abstract-en",[Abstract])
  set heading(numbering:"1.1")
  show figure.where(kind:image): set figure(supplement:[Figura],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[Tabla],numbering:"1")
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 2pt, first-line-indent: 0pt, justify: false)
  show figure.caption.where(position:top): set block(sticky:true)
  set table(align:left+top)
  set math.equation(numbering:"(1)", supplement:[Ecuación])
  {
    set par(spacing: if maap { 9pt } else if phd { leading + (leading + 12pt) / 2 } else { leading }, first-line-indent: (amount: if not phd and not maap { 1cm } else { 0pt }, all: true))
    show table.cell: set par(first-line-indent: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    src("body")
  }
  if has-bib {
    next()
    heading(numbering:none,[Bibliografía])
    render-bib(src("bibliography"),size:12pt,leading:single,entry-spacing:leading,hanging-indent:18pt)
  }
  if has(src("appendix")) {
    next()
    heading(numbering:none,[Anexos])
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Anexo])
    src("appendix")
  }
}
