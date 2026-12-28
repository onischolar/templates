#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:("(continua)","(continuação)","(conclusão)"),repeat-caption:true)
  let val(k,default:"")={
    let x=meta.at(k,default:default)
    if x in (none,""){default}else{x}
  }
  let slot(k)=slots.at(k,default:none)
  let has(k)=slot(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let degree=val("degree",default:"Mestre")
  let doctoral=degree in ("Doutor","Doutora")
  let kind=if doctoral{"Tese de Doutorado"}else{"Dissertação de Mestrado"}
  let stage=val("stage",default:"defense")
  let lead=8.7pt
  let gap=29.4pt
  let next()=pagebreak(weak:true)
  let center-text(c)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false)
    align(center,c)
  })
  let title-head(c)=block(width:100%,above:0pt,below:gap,sticky:true,center-text(strong(c)))
  let title()=[#strong(upper(meta.title))#if val("subtitle")!=""{[: #val("subtitle")]}]
  let logo(k,w,h,alt)=block(width:w,height:h,{
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    show image:set image(width:w,height:h,fit:"contain",alt:alt)
    if has(k){align(center,slot(k))}
  })
  let desc()=[
    #kind apresentada ao Programa de Pós-Graduação em Educação da Universidade Federal da Paraíba como requisito #if stage=="qualification"{[para qualificação de #if doctoral{[doutorado]}else{[mestrado]}]}else{[para obtenção do título de #degree em Educação]}.
  ]
  let title-info()=align(right,block(width:50%,{
    set align(left)
    set text(size:11pt)
    set par(first-line-indent:0pt,justify:true,leading:1.65pt,spacing:1.65pt)
    desc()
    if val("research_line")!=""{parbreak();[Linha de pesquisa: #val("research_line")]}
    if named and val("supervisor")!=""{v(10pt);[Orientador/a: #val("supervisor")]}
    if named and val("cosupervisor")!=""{parbreak();[Coorientador/a: #val("cosupervisor")]}
  }))
  let label-language=(
    en:("ABSTRACT","Keywords"),
    es:("RESUMEN","Palabras clave"),
    fr:("RÉSUMÉ","Mots-clés"),
    it:("RIASSUNTO","Parole chiave"),
    de:("ZUSAMMENFASSUNG","Schlüsselwörter"),
  )
  let foreign(k,lc,words)={
    let l=label-language.at(lc,default:label-language.en)
    title-head(l.at(0))
    set text(lang:lc)
    set par(first-line-indent:0pt,justify:true,leading:1.8pt,spacing:1.8pt)
    slot(k)
    if words!=""{v(12pt);[#strong([#l.at(1):]) #words.]}
  }
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:12pt,lang:"pt",region:"BR",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1.25cm,all:true),justify:true)
  show link:set text(fill:black)
  set page(paper:"a4",margin:(left:3cm,right:2cm,top:3cm,bottom:2cm),numbering:none,header:none,footer:none)
  {
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    grid(columns:(69.6pt,1fr,41.4pt),column-gutter:5pt,align:center+horizon,
      logo("programme-logo",69.6pt,69.6pt,"Programa de Pós-Graduação em Educação"),
      center-text(strong([UNIVERSIDADE FEDERAL DA PARAÍBA\
      CENTRO DE EDUCAÇÃO\
      PROGRAMA DE PÓS-GRADUAÇÃO EM EDUCAÇÃO])),
      logo("cover-logo",41.4pt,53.9pt,"Universidade Federal da Paraíba"),
    )
    v(1.4fr)
    for a in authors{center-text(upper(a))}
    v(1.25fr)
    center-text(title())
    v(3.1fr)
    center-text([JOÃO PESSOA])
    center-text(val("year"))
  }
  next()
  counter(page).update(1)
  {
    for a in authors{center-text(upper(a))}
    v(1.15fr)
    center-text(title())
    v(.7fr)
    title-info()
    v(3.1fr)
    center-text([JOÃO PESSOA])
    center-text(val("year"))
  }
  next()
  if named and has("catalogue-card"){
    v(1fr)
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    center-text(slot("catalogue-card"))
    next()
    counter(page).update(2)
  }
  if named and has("approval-document"){
    slot("approval-document")
    next()
  }else if named and authors.len()>0{
    for a in authors{center-text(upper(a))}
    v(12pt)
    center-text(title())
    v(12pt)
    title-info()
    v(14pt)
    if val("result")!=""{center-text([Resultado: #val("result")])}
    if val("defense_date")!=""{center-text([João Pessoa, #val("defense_date").])}
    v(16pt)
    center-text([BANCA EXAMINADORA])
    if val("committee")!=""{
      for (i,m) in val("committee").split(";").enumerate(){
        let parts=m.split("|")
        block(width:100%,above:12pt,below:6pt,{
          set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
          align(center,line(length:66%,stroke:.4pt))
          center-text(strong(parts.at(0,default:"")))
          center-text([#if i==0{[Orientador/a (Presidente da Banca)]}else{[Membro da Banca]}#if parts.at(1,default:"")!=""{[ – #parts.at(1)]}])
        })
      }
    }
    next()
  }
  if named and has("dedication"){
    v(1fr)
    align(right,block(width:55%,{set align(left);set par(first-line-indent:0pt,justify:false);slot("dedication")}))
    next()
  }
  if named and has("acknowledgements"){title-head([AGRADECIMENTOS]);slot("acknowledgements");next()}
  if has("epigraph"){
    v(1fr)
    align(right,block(width:55%,{set align(left);set par(first-line-indent:0pt,justify:true);slot("epigraph")}))
    next()
  }
  if has("abstract"){
    title-head([RESUMO])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
    slot("abstract")
    if meta.keywords!=""{v(12pt);[#strong([Palavras-chave:]) #meta.keywords_list.join(". ").]}
    next()
  }
  if has("abstract-foreign") or has("abstract-en"){
    let k=if has("abstract-foreign"){"abstract-foreign"}else{"abstract-en"}
    foreign(k,val("foreign_language",default:"en"),if val("foreign_keywords")!=""{val("foreign_keywords")}else{meta.keywords_en_list.join(". ")})
    next()
  }
  if not doctoral and has("abstract-other") {block(width:100%,above:6pt,below:6pt,[O segundo resumo em língua estrangeira é incluído na tese de doutorado. Selecione o grau de Doutor ou Doutora.])}
  if doctoral and has("abstract-other"){
    foreign("abstract-other",val("second_language",default:"es"),val("second_keywords"))
    next()
  }
  if has("abbreviations") or has("symbols"){
    title-head([LISTA DE SIGLAS])
    set par(first-line-indent:0pt,justify:false)
    set table(align:left+top)
    if has("abbreviations"){slot("abbreviations")}
    if has("abbreviations") and has("symbols"){parbreak()}
    if has("symbols"){slot("symbols")}
    next()
  }
  context {
    let fig=figure.where(kind:image,outlined:true)
    let tab=figure.where(kind:table,outlined:true)
    let qua=figure.where(kind:"quadro",outlined:true)
    let total=query(fig).len()+query(tab).len()+query(qua).len()
    if total>0{
      set par(first-line-indent:0pt,justify:false)
      show outline.entry:e=>link(e.element.location(),e.indented([#e.prefix() –],[#e.body() #box(width:1fr,e.fill) #e.page()]))
      if val("lists",default:"combined")=="combined"{
        title-head([LISTA DE ILUSTRAÇÕES])
        if query(fig).len()>0{outline(title:none,target:fig)}
        if query(tab).len()>0{outline(title:none,target:tab)}
        if query(qua).len()>0{outline(title:none,target:qua)}
        next()
      }else{
        for (target,lab) in ((fig,[LISTA DE FIGURAS]),(tab,[LISTA DE TABELAS]),(qua,[LISTA DE QUADROS])){
          if query(target).len()>0{title-head(lab);outline(title:none,target:target);next()}
        }
      }
    }
  }
  let fmt(h,c)=if h.depth==1{strong(upper(c))}else if h.depth==2{strong(c)}else if h.depth==3{emph(c)}else{c}
  context if query(heading.where(outlined:true)).len()>0{
    title-head([SUMÁRIO])
    set par(first-line-indent:0pt,justify:false)
    show outline.entry:e=>{
      let h=e.element
      let prefix=if h.depth==1 and h.supplement in ([APÊNDICE],[ANEXO]){[#h.supplement #e.prefix() –]}else{e.prefix()}
      link(h.location(),pad(left:(h.depth - 1)*12pt,grid(columns:(auto,1fr,auto),column-gutter:5pt,align:left+top,prefix,[#fmt(h,e.body()) #box(width:1fr,e.fill)],e.page())))
    }
    outline(title:none,depth:5)
    next()
  }
  set page(numbering:"1",header:context align(right,text(size:11pt,counter(page).display("1"))),header-ascent:35pt)
  counter(heading).update(0)
  set heading(numbering:"1.1",supplement:[Seção])
  show heading:set text(size:12pt,weight:"regular")
  let number(h)=context if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))}
  let words(c)=if c.func()==text{c.text}else{c.fields().at("children",default:()).map(words).join("")}
  show heading.where(level:1):h=>{
    next()
    block(width:100%,above:0pt,below:gap,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      if h.numbering==none{center-text(strong(upper(h.body)))}else{grid(columns:(auto,1fr),column-gutter:4pt,align:left+top,strong(number(h)),strong(upper(h.body)))}
    })
    if named and lower(words(h.body)).contains("introdução") and val("funding")!=""{
      [Este trabalho recebeu apoio de #val("funding").#footnote[#if val("funding_note")!=""{val("funding_note")}else{val("funding")}.]]
      parbreak()
    }
  }
  let sub(h)=block(width:100%,above:gap,below:gap,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(auto,1fr),column-gutter:4pt,align:left+top,fmt(h,number(h)),fmt(h,h.body))
  })
  show heading.where(level:2):sub
  show heading.where(level:3):sub
  show heading.where(level:4):sub
  show heading.where(level:5):sub
  show quote.where(block:true):set block(inset:(left:4cm))
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabela])
  show figure.where(kind:"quadro"):set figure(supplement:[Quadro])
  show figure.where(kind:"quadro"):set table(stroke:.4pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(sticky:true)
  set figure.caption(separator:[ – ])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"quadro"):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[Equação])
  if has("introduction"){let slot-nodes=if slot("introduction").has("children"){slot("introduction").children}else{(slot("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level:1)[Introdução]};slot("introduction")}
  if has("body"){slot("body")}
  if has("conclusions"){{
    let section-content = slot("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level:1)[Considerações finais] }; section-content
  }}
  if has("bibliography") or has("bib_manual"){
    heading(level:1,numbering:none)[REFERÊNCIAS]
    if has("bibliography"){
      set par(justify: false)
      render-bib(slot("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:0pt)
    }
    else{set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:13.8pt);slot("bib_manual")}
  }
  let supplementary(k,term)={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:term)
    show heading.where(level:1):h=>{
      next()
      block(width:100%,above:0pt,below:gap,sticky:true,center-text(strong([#term #number(h) – #upper(h.body)])))
    }
    let s=slot(k)
    if s.fields().at("children",default:(s,)).filter(h=>h.func()==heading and h.depth==1).len()==0{heading(level:1)[Material complementar]}
    s
  }
  if has("appendix"){supplementary("appendix",[APÊNDICE])}
  if has("annex"){supplementary("annex",[ANEXO])}
}
