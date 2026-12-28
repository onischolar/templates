#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: part=>{
    if part.kind==table or part.kind=="quadro" {
      context if oni-exceeds-page(part.captions + part.body) {
        block(text(size:10pt,style:"italic",if meta.lang_code=="en" {"RLAE requires each table to fit on one page."} else if meta.lang_code=="es" {"RLAE exige que cada tabla quepa en una página."} else {"A RLAE exige que cada tabela caiba em uma página."}))
      }
    }
    oni-figure-layout(part)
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
  let body-leading = 15.6pt
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.5cm, numbering: none, number-align: bottom + center)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: lang, region: if lang=="pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1.25cm, all: true), justify: true, leading: body-leading, spacing: body-leading)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(width: 100%, above: body-leading, below: body-leading, sticky: true)
  show heading.where(level: 1): h => h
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
  show figure.where(kind: "quadro"): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind:image).or(figure.where(kind:"quadro")): set figure(numbering:n=>str(counter(figure.where(kind:image).or(figure.where(kind:"quadro"))).get().first()))
  show figure.where(kind: "quadro"): set figure.caption(position: bottom)
  show figure.where(kind: "quadro"): set table(stroke: .45pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  show table.header: set text(weight: "bold")
  show table.cell: set footnote(numbering: "a")
  show figure: set block(above: 12pt, below: 12pt)
  set math.equation(numbering: "(1)")
  set footnote(numbering: page-footnotes(n => "*" * n))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show quote.where(block: true): set text(size: 10pt, style: "italic")
  let title-line() = if has(meta.title) {
    block(width: 100%, above: 0pt, below: body-leading, sticky: true, align(left, text(weight: "bold", meta.title)))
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
      heading(numbering: none, tr("Resumo", "Abstract", "Resumen"))
      set par(first-line-indent: 0pt)
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k,label) in abs-pairs {
        if has(s(k)) { [*#label:* #s(k)]; [ ] }
      }
      if has(g("trial_registration")) { [ (#g("trial_registration"))] }
    }
    for (code,label) in (("pt",[Descritores:]),("en",[Descriptors:]),("es",[Descriptores:])) {
      let words = if lang==code { meta.keywords_list.join("; ") } else { let list=g("keywords_"+code+"_list",d:()); if list.len()>0 {list.join("; ")} else {g("keywords_"+code).replace(", ", "; ")} }
      if has(words) { block(width:100%,above:body-leading,[*#label* #text(lang:code,words)]) }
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
    set page(margin:1.5cm,numbering:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center, [*Revista Latino-Americana de Enfermagem*])
    align(center, [Escola de Enfermagem de Ribeirão Preto — Universidade de São Paulo])
    align(center, text(size:9pt)[Avenida dos Bandeirantes, 3900, Ribeirão Preto, SP, Brasil])
    heading(numbering:none,tr([Página de título],[Title Page],[Página de título]))
    heading(numbering:none,tr([Dados do manuscrito],[Manuscript data],[Datos del manuscrito]))
    field(tr([1. Título:],[1. Manuscript title:],[1. Título:]),meta.title)
    field(tr([2. Categoria:],[2. Manuscript category:],[2. Categoría:]),category())
    if named {
      field(tr([3. Origem:],[3. Thesis or dissertation origin:],[3. Origen:]),g("thesis_origin"))
      declaration("funding",tr([4. Financiamento:],[4. Funding:],[4. Financiación:]))
      declaration("acknowledgements",tr([5. Agradecimentos:],[5. Acknowledgments:],[5. Agradecimientos:]))
      heading(numbering:none,tr([Informações dos autores],[Author information],[Información de autores]))
      if authors.len()>0 {
        let short-names = g("author_abbreviations").split("; ")
        table(columns:(auto,1fr,1fr,1fr),stroke:.45pt,
          table.header([Nº],tr([Nome completo],[Full name],[Nombre completo]),tr([Nome abreviado],[Abbreviated name],[Nombre abreviado]),[ORCID]),
          ..authors.enumerate().map(((i,a))=>(str(i+1),a.name,short-names.at(i,default:""),a.at("orcid",default:""))).flatten())
      }
      heading(numbering:none,tr([Afiliação dos autores],[Authors' affiliation],[Afiliación de autores]))
      for (i,label) in (tr([Afiliação principal],[Primary affiliation],[Afiliación principal]),tr([Afiliação secundária],[Secondary affiliation],[Afiliación secundaria]),tr([Afiliação terciária],[Tertiary affiliation],[Afiliación terciaria])).enumerate() {
        let rows = authors.enumerate().filter(((j,a))=>units(a).len()>i)
        if rows.len()>0 {
          field([],label)
          table(columns:(auto,1fr),stroke:.45pt,table.header([Nº],tr([Instituição],[Institution],[Institución])),
            ..rows.map(((j,a))=>(str(j+1),units(a).at(i))).flatten())
        }
      }
      for a in authors { if units(a).len()>3 { field(a.name,units(a).slice(3).join("; ")) } }
      field(tr([Correspondência:],[Correspondence:],[Correspondencia:]),g("corresponding_author"))
      field(tr([Bolsas dos autores:],[Author scholarships:],[Becas de autores:]),g("author_scholarships"))
      declaration("author-contributions",tr([Contribuições:],[Author contributions:],[Contribuciones:]))
      declaration("ethics",tr([Ética:],[Ethics:],[Ética:]))
      declaration("competing-interests",tr([Conflitos de interesse:],[Competing interests:],[Conflictos de interés:]))
      declaration("data-availability",tr([Disponibilidade de dados:],[Data availability:],[Disponibilidad de datos:]))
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
    if f.has("label") { pdf.artifact([#metadata((key:key,index:index,target:f.label))<rlae-art-position>]) }
    f
  }
  let place-art(k,i,c) = {
    show figure: f=>record-art(f,k,i)
    c
    parbreak()
  }
  let narrative() = context {
    let art = ("tables","figures").map(k=>chunks(s(k),art:true).enumerate().map(((i,c))=>(key:k,index:i,body:c))).flatten()
    let pos=query(<rlae-art-position>).map(m=>m.value)
    let visited=()
    let ethics-done = false
    let methods-active = false
    let ethics-note() = {
      if named and has(s("ethics")) { declaration("ethics",tr([Ética:],[Ethics:],[Ética:])) }
      else { declaration("anonymous-ethics",tr([Ética:],[Ethics:],[Ética:])) }
    }
    let sections=(("introduction",tr([Introdução],[Introduction],[Introducción])),("methods",tr([Método],[Method],[Método])),("results",tr([Resultados],[Results],[Resultados])),("body",none),("discussion",tr([Discussão],[Discussion],[Discusión])),("conclusions",tr([Conclusão],[Conclusion],[Conclusión])))
    for (k,label) in sections {
      if has(s(k)) {
        let a=s(k)
        if label!=none and not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) { heading(numbering:none,label) }
        for paragraph in chunks(a) {
          if k=="body" {
            let hd=paragraph.at("children",default:(paragraph,)).find(x=>x.func()==heading and x.depth==1)
            if hd!=none {
              let t=lower(repr(hd.body))
              if methods-active and not ethics-done { ethics-note(); ethics-done=true; methods-active=false }
              if t.contains("método") or t.contains("method") { methods-active=true }
            }
          }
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
      if k=="methods" and has(s(k)) { ethics-note(); ethics-done=true }
    }
    if not ethics-done { ethics-note() }
    for item in art {
      if (item.key,item.index) not in visited { place-art(item.key,item.index,item.body) }
    }
  }
  let main() = {
    title-line()
    if named and mode=="main" { author-lines() }
    abs()
    if has(s("highlights")) and mode=="main" { block(text(size:10pt,style:"italic",tr([Destaques: exporte o arquivo "highlights" separadamente.],[Highlights: export the separate highlights file.],[Aspectos destacados: exporte el archivo "highlights" por separado.]))) }
    narrative()
    if named and mode=="main" {
      declaration("funding",tr([Financiamento:],[Funding:],[Financiación:]))
      declaration("acknowledgements",tr([Agradecimentos:],[Acknowledgments:],[Agradecimientos:]))
      declaration("author-contributions",tr([Contribuições:],[Author contributions:],[Contribuciones:]))
      declaration("competing-interests",tr([Conflitos de interesse:],[Competing interests:],[Conflictos de interés:]))
      declaration("data-availability",tr([Disponibilidade de dados:],[Data availability:],[Disponibilidad de datos:]))
    }
    if not named or not has(s("data-availability")) { declaration("anonymous-data-availability",tr([Disponibilidade de dados:],[Data availability:],[Disponibilidad de datos:])) }
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none,tr([Referências],[References],[Referencias]))
      if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt) }
      else { set text(size:12pt);set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt);s("bib_manual") }
    }
    appendix()
  }
  if mode=="title-page" { title-page() }
  else if mode=="appendix" { title-line();appendix(fresh:false) }
  else if mode=="highlights" { title-line();heading(numbering:none,[Highlights]);s("highlights") }
  else if mode=="complete" {
    title-page()
    pagebreak(weak:true)
    main()
    if has(s("highlights")) { pagebreak(weak:true); heading(numbering:none,[Highlights]);s("highlights") }
  } else { main() }
}
