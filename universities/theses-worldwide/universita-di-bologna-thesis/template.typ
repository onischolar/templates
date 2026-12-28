#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let degree = g("degree")
  let doctoral = degree == "dottorato"
  let programme-label = if degree == "laurea" { "CORSO DI LAUREA IN" } else {
    "CORSO DI LAUREA MAGISTRALE IN"
  }
  let size = if g("body_size") == "13" { 13pt } else { 12pt }
  let font = if g("body_font") == "sans" { latin-sans } else { latin-serif }
  let margin = if g("body_margin") == "30" { 30mm } else { 25mm }
  let pitch = size * 1.65
  let lead = pitch - size
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: font, size: size, lang: "it", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: 0pt)
  {
    set page(paper: "a4", margin: (x: 20mm, y: 20mm), numbering: none)
    set text(font: if doctoral { latin-serif } else { latin-sans }, size: 14pt)
    set par(justify: false, leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    let centre(c, sz: 14pt, weight: "regular") = block(width: 100%, align(center, text(size: sz, weight: weight, c)))
    let identity = centre([Alma Mater Studiorum – Università di Bologna], sz: 17pt, weight: "bold")
    let undergraduate-cover() = {
      v(40pt)
      identity
      v(1.4fr)
      if has(g("department")) { centre([DIPARTIMENTO DI #upper(g("department"))], sz: 12pt, weight: "bold") }
      v(18pt)
      centre([#programme-label#linebreak()#upper(g("programme"))], weight: "bold")
      v(.65fr)
      centre(meta.title, sz: 24pt, weight: "bold")
      if has(g("discipline")) {
        v(12pt)
        centre([Tesi di #if degree == "laurea" { [laurea] } else { [laurea magistrale] } in #g("discipline")], sz: 12pt, weight: "bold")
      }
      v(.75fr)
      if named {
        grid(columns: (1fr, 0.75fr), gutter: 22pt, align: left+top,
          {
            if has(g("supervisor")) { strong[Relatore]; linebreak(); g("supervisor") }
            if has(g("co_supervisor")) { v(12pt); strong[Correlatore]; linebreak(); g("co_supervisor") }
          },
          { strong[Presentata da]; linebreak(); names }
        )
      }
      v(.8fr)
      line(length: 100%, stroke: .6pt)
      if has(g("session")) { centre([Sessione #g("session")], sz: 12pt, weight: "bold") }
      if has(g("academic_year")) { centre([Anno Accademico #g("academic_year")], sz: 12pt, weight: "bold") }
      v(30pt)
    }
    if doctoral {
      v(40pt)
      identity
      v(.5fr)
      if has(g("cotutela")) { [in cotutela con #g("cotutela")] }
      v(8pt)
      centre([DOTTORATO DI RICERCA IN], sz: 16pt)
      centre(g("programme"), sz: 18pt)
      v(1fr)
      if has(g("cycle")) { centre([Ciclo #g("cycle")]) }
      v(10pt)
      if has(g("sector")) { text(size: 11pt, weight: "bold")[Settore Concorsuale: #g("sector")] }
      if has(g("ssd")) { v(12pt); text(size: 11pt, weight: "bold")[Settore Scientifico Disciplinare: #g("ssd")] }
      v(.7fr)
      centre(meta.title)
      if named {
        v(.7fr)
        [*Presentata da:* #names]
        v(.5fr)
        grid(columns: (1fr, 0.8fr), gutter: 35pt, align: left+top,
          {
            if has(g("coordinator")) {
              strong[Coordinatore Dottorato]
              v(12pt)
              g("coordinator")
            }
          },
          {
            if has(g("supervisor")) { strong[Supervisore]; v(12pt); g("supervisor") }
            if has(g("co_supervisor")) { v(12pt); strong[Cosupervisore]; v(12pt); g("co_supervisor") }
          }
        )
      }
      v(.8fr)
      if has(g("exam_year")) { centre([Esame finale anno #g("exam_year")], sz: 11pt) }
      v(20pt)
    } else {
      if g("outer_cover") == true { undergraduate-cover(); pagebreak() }
      undergraduate-cover()
    }
  }
  pagebreak(weak:true)
  set page(paper: "a4", margin: (x: margin, top: margin, bottom: margin),
    numbering: "1", number-align: center+bottom, footer-descent: 1em)
  counter(page).update(1)
  let appendix = state("bologna-appendix", false)
  let number-prefix() = if appendix.get() {
    numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))
  } else { calc.max(1, counter(heading).get().at(0, default: 1)) }
  set heading(numbering: "1.1")
  show heading: set text(font: font, size: size, weight: "bold")
  show heading.where(level:1): set text(size: size + 3pt)
  show heading.where(level:2): set text(size: size + 1pt)
  show heading: set par(justify: false, first-line-indent: 0pt, leading: lead, spacing: lead)
  show heading: set block(above: pitch, below: lead, sticky: true)
  show heading.where(level:1): it => {
    if it.numbering != none {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    it
  }
  show figure: set block(above: lead, below: lead)
  show figure.where(kind:image): set figure(supplement:[Figura], numbering: n => [#number-prefix().#n])
  show figure.where(kind:table): set figure(supplement:[Tabella], numbering: n => [#number-prefix().#n])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:font, size:10pt)
  show figure.caption: set par(leading:4pt, spacing:4pt, first-line-indent:0pt)
  show figure.caption: set align(center)
  set math.equation(numbering:n=>[(#number-prefix().#n)], supplement:[Equazione],number-align:right)
  set table(align:left+top)
  show table.cell: set text(size:10pt)
  show table.cell: set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show quote.where(block:true): set text(size:11pt)
  let section(t,c,listed:false) = {
    pagebreak(weak:true)
    heading(numbering:none,outlined:listed,t)
    c
  }
  if named and has(s("dedication")) { section([Dedica], s("dedication")) }
  if has(s("abstract")) { section([Riassunto],s("abstract")) }
  if has(s("abstract-en")) { section([Abstract],s("abstract-en")) }
  if named and has(s("acknowledgements")) { section([Ringraziamenti],s("acknowledgements")) }
  context if query(heading.where(outlined:true)).len() > 0 { section([Indice], outline(title:none)) }
  pagebreak(weak:true)
  let prose(c) = {
    set par(first-line-indent: (amount: 10mm, all: true))
    c
  }
  prose(s("body"))
  if has(s("appendix")) {
    pagebreak(weak:true)
    appendix.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendice])
    let a = s("appendix")
    let children = if a.has("children") { a.children } else { (a,) }
    if not children.any(x => x.func() == heading and x.fields().at("depth",default:x.fields().at("level",default:1)) == 1) {
      heading(level:1)[Appendice]
    }
    prose(a)
  }
  if has(s("bibliography")) {
    section([Bibliografia], render-bib(s("bibliography"), size: size, leading: lead), listed:true)
  }
  if doctoral and named and g("review_copy") == true and has(s("publications")) {
    section([Relazione sulle attività svolte e sulle eventuali pubblicazioni], s("publications"))
  }
  if named and has(s("publications")) and not (doctoral and g("review_copy")==true){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[La relazione sulle attività e pubblicazioni non è inclusa in questo formato. Selezionare Dottorato e la copia per la valutazione per esportarla.]))}
}
