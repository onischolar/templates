#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset: (left: 4cm), continued: ("(continua)", "(continuação)", "(conclusão)"), repeat-caption: true)
  let val(k, default: "") = {
    let v = meta.at(k, default: default)
    if v in (none, "") { default } else { v }
  }
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let degree = val("degree", default: "Mestre")
  let doctoral = degree in ("Doutor", "Doutora")
  let kind = if doctoral { "Tese" } else { "Dissertação" }
  let city = val("city", default: "Belém-PA")
  let programme = val("programme")
  let field = val("degree_name")
  let printed = val("medium", default: "digital")=="print"
  let lead = 8.7pt
  let gap = 29.4pt
  let next() = pagebreak(weak: true)
  let recto() = {
    if printed {
      [#metadata("before recto") <ufpa-before-recto>]
      pagebreak(weak:true,to:"odd")
    } else { next() }
  }
  let centered(c) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, c)
  })
  let title-head(c) = block(width: 100%, sticky: true, above: 0pt, below: gap, centered(strong(c)))
  let full-title() = [#strong(upper(meta.title))#if val("subtitle") != "" { [: #val("subtitle")] }]
  let identifying() = [
    #kind apresentada #if programme!="" { [ao Programa de Pós-Graduação em #programme] } da Universidade Federal do Pará, como requisito parcial para obtenção do título de #degree#if field!="" { [ em #field] }.#if val("area")!="" { [ Área de concentração: #val("area").] }
  ]
  let info() = align(right, block(width: 100% - 8cm, {
    set text(size: 10pt)
    set align(left)
    set par(leading: 1.5pt, spacing: 1.5pt, first-line-indent: 0pt, justify: true)
    identifying()
    if named and val("supervisor")!="" { v(8pt); [Orientador(a): #val("supervisor")] }
    if named and val("cosupervisor")!="" { parbreak(); [Coorientador(a): #val("cosupervisor")] }
  }))
  let bottom-note(s) = {
    v(1fr)
    align(right, block(width: 100% - 8cm, {
      set par(first-line-indent: 0pt, leading: 1.8pt, justify: true)
      s
    }))
  }
  set document(title: meta.title, author: authors)
  set text(font: if val("family", default:"serif")=="sans" { ("Arial",)+latin-sans } else { latin-serif }, size: 12pt, lang: "pt", region: "BR", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 1.25cm, all: true), justify: true)
  show link: set text(fill: black)
  set page(paper: "a4", margin: (left: 3cm, top: 3cm, right: 2cm, bottom: 2cm), header: none, footer: none, numbering: none)
  {
    set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 1.8pt)
    if has("cover-logo") {
      align(center, {
        show figure: set figure(numbering: none, outlined: false)
        show figure: f => f.body
        show image: set image(width: 1.8cm, height: 2.4cm, fit: "contain", alt: "Universidade Federal do Pará")
        block(width: 1.8cm, height: 2.4cm, slot("cover-logo"))
      })
    }
    centered([UNIVERSIDADE FEDERAL DO PARÁ])
    if val("unit")!="" { centered(upper(val("unit"))) }
    if programme!="" { centered([PROGRAMA DE PÓS-GRADUAÇÃO EM #upper(programme)]) }
    if field!="" { centered([#if doctoral { [DOUTORADO] } else { [MESTRADO] } EM #upper(field)]) }
    v(1.8fr)
    for a in authors { centered(upper(a)) }
    v(1.2fr)
    centered(full-title())
    v(3.1fr)
    centered(upper(city))
    centered(val("year"))
  }
  recto()
  counter(page).update(1)
  {
    for a in authors { centered(upper(a)) }
    v(1.4fr)
    centered(full-title())
    v(.7fr)
    info()
    v(1.9fr)
    centered(upper(city))
    centered(val("year"))
  }
  next()
  if named and has("catalogue-card") {
    v(1fr)
    set text(size: 10pt)
    set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
    centered(slot("catalogue-card"))
    recto()
    counter(page).update(2)
  }
  if has("errata") {
    title-head([ERRATA])
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    slot("errata")
    next()
    counter(page).update(n => n - 1)
  }
  if named and has("approval-document") {
    slot("approval-document")
    recto()
  } else if named and authors.len()>0 {
    for a in authors { centered(upper(a)) }
    v(24pt)
    centered(full-title())
    v(20pt)
    info()
    v(24pt)
    {
      set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 1.8pt)
      if val("defense_date")!="" { [Data de aprovação: #val("defense_date")] }
      if val("approval_grade")!="" { parbreak(); [Conceito: #val("approval_grade")] }
    }
    v(24pt)
    centered(strong([Banca Examinadora:]))
    if val("committee")!="" {
      for member in val("committee").split(";") {
        let parts=member.split("|")
        block(width: 100%, above: 16pt, below: 10pt, {
          set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
          align(center, line(length: 55%, stroke: .4pt))
          centered(parts.at(0,default:""))
          if parts.at(1,default:"")!="" { centered(parts.at(1)) }
        })
      }
    }
    recto()
  }
  if named and has("dedication") { bottom-note(slot("dedication")); recto() }
  if named and has("acknowledgements") { title-head([AGRADECIMENTOS]); slot("acknowledgements"); recto() }
  if has("epigraph") { bottom-note(slot("epigraph")); recto() }
  if has("abstract") {
    title-head([RESUMO])
    set par(first-line-indent: 0pt, justify: true)
    slot("abstract")
    if meta.keywords!="" { v(12pt); [#strong([Palavras-chave:]) #meta.keywords_list.join("; ").] }
    recto()
  }
  if has("abstract-en") {
    title-head([ABSTRACT])
    set text(lang: "en")
    set par(first-line-indent: 0pt, justify: true)
    slot("abstract-en")
    if val("keywords_en")!="" { v(12pt); [#strong([Keywords:]) #meta.keywords_en_list.join("; ").] }
    recto()
  }
  context {
    let targets=(("image",[LISTA DE FIGURAS]),("quadro",[LISTA DE QUADROS]),("table",[LISTA DE TABELAS]))
    for (kind,label) in targets {
      let target = if kind=="table" { figure.where(kind: table, outlined:true) } else if kind=="image" { figure.where(kind: image, outlined:true) } else { figure.where(kind:"quadro", outlined:true) }
      if query(target).len()>0 {
        title-head(label)
        set par(first-line-indent: 0pt, justify:false)
        show outline.entry: e => link(e.element.location(), e.indented([#e.prefix() –], [#e.body() #box(width:1fr,e.fill) #e.page()]))
        outline(title:none,target:target)
        recto()
      }
    }
  }
  if has("abbreviations") {
    title-head([LISTA DE ABREVIATURAS])
    set par(first-line-indent:0pt,justify:false)
    set table(align:left+top)
    slot("abbreviations")
    recto()
  }
  if has("acronyms") {
    title-head([LISTA DE SIGLAS])
    set par(first-line-indent:0pt,justify:false)
    set table(align:left+top)
    slot("acronyms")
    recto()
  }
  if has("symbols") {
    title-head([LISTA DE SÍMBOLOS])
    set par(first-line-indent:0pt,justify:false)
    set table(align:left+top)
    slot("symbols")
    recto()
  }
  let format-heading(h,c) = if h.depth==1 { strong(upper(c)) } else if h.depth==2 { strong(c) } else { c }
  context if query(heading.where(outlined:true)).len()>0 {
    title-head([SUMÁRIO])
    set par(first-line-indent:0pt,justify:false)
    show outline.entry: e => {
      let h=e.element
      let special=h.depth==1 and h.supplement in ([APÊNDICE],[ANEXO])
      let prefix=if special { [] } else { e.prefix() }
      let title=if special { strong([#h.supplement #e.prefix() – #upper(e.body())]) } else { format-heading(h,e.body()) }
      link(h.location(), grid(columns:(55pt,1fr,auto),column-gutter:3pt,align:left+top,prefix,[#title #box(width:1fr,e.fill)],e.page()))
    }
    outline(title:none,depth:5,indent:0pt)
    recto()
  }
  set page(numbering:"1",header:context if not (printed and calc.even(here().page()) and query(<ufpa-before-recto>).any(x=>x.location().page()+1==here().page())){align(right,text(size:10pt,counter(page).display("1")))},header-ascent:22pt)
  counter(heading).update(0)
  set heading(numbering:"1.1",supplement:[Seção])
  show heading: set text(size:12pt,weight:"regular")
  let number(h)=context if h.numbering!=none { numbering(h.numbering,..counter(heading).at(h.location())) }
  show heading.where(level:1):h=>{
    recto()
    block(width:100%,above:0pt,below:gap,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      if h.numbering==none { centered(strong(upper(h.body))) } else {
        grid(columns:(auto,1fr),column-gutter:5pt,align:left+top,strong(number(h)),strong(upper(h.body)))
      }
    })
  }
  let lower-head(h)=block(width:100%,above:gap,below:gap,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(auto,1fr),column-gutter:5pt,align:left+top,format-heading(h,number(h)),format-heading(h,h.body))
  })
  show heading.where(level:2):lower-head
  show heading.where(level:3):lower-head
  show heading.where(level:4):lower-head
  show heading.where(level:5):lower-head
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabela])
  show figure.where(kind:"quadro"):set figure(supplement:[Quadro])
  show figure.where(kind:"quadro"):set table(stroke:.4pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(sticky:true)
  set figure.caption(separator:[ — ])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"quadro"):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[Equação])
  if has("introduction"){ let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level:1)[Introdução]};slot("introduction") }
  if has("body"){ slot("body") }
  if has("conclusions"){ {
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level:1)[Conclusão] }; section-content
  } }
  if has("bibliography") or has("bib_manual"){
    heading(level:1,numbering:none)[REFERÊNCIAS]
    if has("bibliography"){
      set par(justify: false)
      render-bib(slot("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:0pt)
    }
    else { set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:13.8pt); slot("bib_manual") }
  }
  if has("glossary"){ heading(level:1,numbering:none)[GLOSSÁRIO]; slot("glossary") }
  let supplementary(k,term)={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:term)
    show heading.where(level:1):h=>{
      recto()
      block(width:100%,above:0pt,below:gap,sticky:true,centered(strong([#term #number(h) – #upper(h.body)])))
    }
    let s=slot(k)
    if s.fields().at("children",default:(s,)).filter(h=>h.func()==heading and h.depth==1).len()==0 { heading(level:1)[Material complementar] }
    s
  }
  if has("appendix"){ supplementary("appendix",[APÊNDICE]) }
  if has("annex"){ supplementary("annex",[ANEXO]) }
  if has("index"){ heading(level:1,numbering:none)[ÍNDICE]; slot("index") }
}
