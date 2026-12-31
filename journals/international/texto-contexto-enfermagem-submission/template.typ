#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: part=>{
    let captions = {part.words;part.captions}
    if part.above { captions;part.body } else { part.body;captions }
    if part.note!=none { block(above:3pt,align(left,text(size:10pt,part.note))) }
    part.footnotes
  })
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let category() = {
    let value=g("article_type")
    if value=="Artigo original" { tr("Artigo original","Original article","Artículo original") }
    else if value in ("Artigo de revisão","Revisão") { tr(value,"Review article","Artículo de revisión") }
    else if value=="Carta ao editor" { tr(value,"Letter to the editor","Carta al editor") }
    else if value=="Relato de experiência" { tr(value,"Experience report","Relato de experiencia") }
    else if value=="Reflexão" { tr(value,"Reflection","Reflexión") }
    else { value }
  }
  let mode = g("document_part", d: "main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => u.name).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let body-leading = 8.7pt
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2cm, numbering: "1", number-align: bottom + center)
  set text(font: ("Arial",) + latin-sans, size: 12pt, lang: lang, region: if lang=="pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: body-leading, spacing: body-leading)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(width: 100%, above: body-leading, below: body-leading, sticky: true)
  show heading.where(level: 1): h => upper(h.body)
  show heading.where(level: 2): set text(style: "normal", weight: "bold")
  show heading.where(level: 3): set text(style: "italic", weight: "bold")
  show heading.where(level: 4).or(heading.where(level: 5)): set text(style: "italic", weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: text(" - "))
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set align(left)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set figure(supplement: tr([Quadro], [Chart], [Cuadro]))
  show figure.where(kind: "quadro"): set figure.caption(position: top)
  show figure.where(kind: "quadro"): set table(stroke: .45pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  show table.header: set text(weight: "bold")
  show table.cell: set footnote(numbering: n => ("*", "†", "‡", "§", "||", "¶", "**", "††", "‡‡").at(calc.rem(n - 1,9)))
  show figure: set block(above: 12pt, below: 12pt)
  set math.equation(numbering: "(1)")
  set footnote(numbering: n => "*" * n)
  show footnote.entry: set text(size: 11pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show quote.where(block: true): set text(size: 12pt, style: "italic")
  let title-line() = if has(meta.title) {
    block(width: 100%, above: 0pt, below: body-leading, sticky: true, align(left, text(weight: "bold", upper(meta.title))))
  }
  let field(label, value) = if has(value) {
    block(width: 100%, above: 5pt, {
      set par(first-line-indent: 0pt)
      [*#label* #value]
    })
  }
  let author-lines() = {
    for a in authors {
      block(width: 100%, {
        set par(first-line-indent: 0pt, justify: false)
        [#a.name#if units(a).len() > 0 { super(units(a).map(u => str(orgs.position(x => x == u)+1)).join(",")) }]
        if has(a.at("orcid", default: "")) {
          linebreak()
          link(if a.orcid.starts-with("https://") { a.orcid } else { "https://orcid.org/"+a.orcid }, a.orcid)
        }
      })
    }
    for (i,u) in orgs.enumerate() {
      block(width: 100%, [#super(str(i+1)) #u])
    }
  }
  let abs-pairs = (("abstract-objective", tr("Objetivo", "Objective", "Objetivo")), ("abstract-methods", tr("Método", "Method", "Método")), ("abstract-results", tr("Resultados", "Results", "Resultados")), ("abstract-conclusions", tr("Conclusão", "Conclusion", "Conclusión")))
  let abs() = {
    if has(s("abstract")) or abs-pairs.any(p => has(s(p.first()))) {
      heading(numbering: none, tr("RESUMO", "ABSTRACT", "RESUMEN"))
      set par(first-line-indent: 0pt)
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k,label) in abs-pairs {
        if has(s(k)) { [*#label:* #s(k)]; parbreak() }
      }
      if has(g("trial_registration")) { [ (#g("trial_registration"))] }
    }
    if meta.keywords_list.len()>0 {
      block(width:100%,above:body-leading,[*#upper(tr("Descritores:","Descriptors:","Descriptores:"))* #meta.keywords_list.join(". ").])
    }
  }
  let declaration(key,title) = if has(s(key)) { field(title,s(key)) }
  let appendix-title = tr([Apêndice], [Appendix], [Apéndice])
  let appendix(fresh: true) = if has(s("appendix")) {
    if fresh { pagebreak(weak:true) }
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:appendix-title)
    show heading.where(level:1): h => context [#appendix-title #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) { heading(level:1,tr([Material complementar],[Supplementary material],[Material complementario])) }
    a
  }
  let title-page() = {
    let detail(k,label) = if has(s(k)) { heading(level:2,numbering:none,label);s(k);parbreak() }
    set par(first-line-indent:0pt,justify:false)
    if has(category()) { field([],category()) }
    title-line()
    if named {
      author-lines()
      heading(numbering:none,tr([NOTAS],[NOTES],[NOTAS]))
      field(tr([ORIGEM DO ARTIGO],[ARTICLE ORIGIN],[ORIGEN DEL ARTÍCULO]),g("thesis_origin"))
      detail("author-contributions",tr([CONTRIBUIÇÃO DE AUTORIA],[AUTHOR CONTRIBUTIONS],[CONTRIBUCIÓN DE AUTORÍA]))
      detail("acknowledgements",tr([AGRADECIMENTO],[ACKNOWLEDGMENT],[AGRADECIMIENTOS]))
      detail("funding",tr([FINANCIAMENTO],[FUNDING],[FINANCIACIÓN]))
      detail("ethics",tr([APROVAÇÃO DE COMITÊ DE ÉTICA EM PESQUISA],[ETHICS APPROVAL],[APROBACIÓN ÉTICA]))
      detail("competing-interests",tr([CONFLITO DE INTERESSES],[CONFLICT OF INTEREST],[CONFLICTO DE INTERESES]))
      detail("data-availability",tr([DISPONIBILIDADE DE DADOS],[DATA AVAILABILITY],[DISPONIBILIDAD DE DATOS]))
      field(tr([AUTOR CORRESPONDENTE],[CORRESPONDING AUTHOR],[AUTOR CORRESPONSAL]),g("corresponding_author"))
    }
  }
  // Move artwork stored in its dedicated slot after the first unique true label reference.
  let chunks(c, art:false) = {
    if not has(c) { return () }
    let out = ([],)
    for el in c.at("children",default:(c,)) {
      if el.func()==parbreak { out.push([]) }
      else if art and (el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())) { out+=(el,[]) }
      else { out.at(-1)+=el }
    }
    out.filter(c=>c!=[])
  }
  let refs(c) = {
    if c.func()==ref { return (c.target,) }
    if c.has("children") { return c.children.map(refs).flatten() }
    if c.has("body") { return refs(c.body) }
    if c.has("child") { return refs(c.child) }
    ()
  }
  let record-art(f,key,index) = {
    if f.has("label") { pdf.artifact([#metadata((key:key,index:index,target:f.label))<contexto-art-position>]) }
    f
  }
  let place-art(k,i,c) = {
    show figure: f=>record-art(f,k,i)
    c
    parbreak()
  }
  let narrative() = context {
    let art = ("tables","figures").map(k=>chunks(s(k),art:true).enumerate().map(((i,c))=>(key:k,index:i,body:c))).flatten()
    let pos=query(<contexto-art-position>).map(m=>m.value)
    let visited=()
    let sections=(("introduction",tr([Introdução],[Introduction],[Introducción])),("methods",tr([Método],[Method],[Método])),("results",tr([Resultados],[Results],[Resultados])),("body",none),("discussion",tr([Discussão],[Discussion],[Discusión])),("conclusions",tr([Conclusão],[Conclusion],[Conclusión])))
    for (k,label) in sections {
      if has(s(k)) {
        let a=s(k)
        if label!=none and not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) { heading(numbering:none,label) }
        for paragraph in chunks(a) {
          {show figure:f=>record-art(f,"body",0);paragraph}
          parbreak()
          let cited=refs(paragraph)
          for item in art {
            let token=(item.key,item.index)
            if token not in visited and pos.any(m=>(m.key,m.index)==token and m.target in cited and pos.filter(v=>v.target==m.target).len()==1) {
              place-art(item.key,item.index,item.body)
              visited.push(token)
            }
          }
        }
      }
    }
    for item in art {
      if (item.key,item.index) not in visited { place-art(item.key,item.index,item.body) }
    }
  }
  let main() = {
    if has(category()) { block(category()) }
    title-line()
    if named and mode=="main" { author-lines() }
    abs()
    narrative()
    if named and mode=="main" {
      declaration("funding",tr([Financiamento:],[Funding:],[Financiación:]))
      declaration("acknowledgements",tr([Agradecimentos:],[Acknowledgments:],[Agradecimientos:]))
      declaration("author-contributions",tr([Contribuições:],[Author contributions:],[Contribuciones:]))
      declaration("competing-interests",tr([Conflitos de interesse:],[Competing interests:],[Conflictos de interés:]))
      declaration("ethics",tr([Ética:],[Ethics:],[Ética:]))
      declaration("data-availability",tr([Disponibilidade de dados:],[Data availability:],[Disponibilidad de datos:]))
    }
    if not named or not has(s("data-availability")) { declaration("anonymous-data-availability",tr([Disponibilidade de dados:],[Data availability:],[Disponibilidad de datos:])) }
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none,tr([Referências],[References],[Referencias]))
      if has(s("bibliography")) { render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:0pt) }
      else { set text(size:11pt);set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt);s("bib_manual") }
    }
    appendix()
  }
  if mode=="title-page" { title-page() }
  else if mode=="appendix" { title-line();appendix(fresh:false) }
  
  else if mode=="complete" {
    title-page()
    pagebreak(weak:true)
    main()
    
  } else { main() }
}
