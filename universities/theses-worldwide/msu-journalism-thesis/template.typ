#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let phd=degree in ("candidate","doctor")
  let ba=degree=="bachelor"
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:14pt,lang:"ru",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:if phd{25mm}else{30mm},right:if phd{10mm}else{15mm}),numbering:none,header:none,footer:none)
  let c(b,bold:false,size:14pt)=block(width:100%,align(center,text(size:size,weight:if bold{"bold"}else{"regular"},b)))
  let university()={
    c([МОСКОВСКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ],bold:not phd)
    c([имени М. В. ЛОМОНОСОВА],bold:not phd)
  }
  let signature()={
    [К ЗАЩИТЕ]
    linebreak()
    [#box(line(length:20mm,stroke:.45pt)) / #box(line(length:47mm,stroke:.45pt)) /]
    linebreak()
    text(size:10pt,[(подпись)       (расшифровка)])
    linebreak()
    [«#text("___")» #box(line(length:48mm,stroke:.45pt)) #text("20___ г.")]
  }
  if phd{
    university()
    v(6pt)
    c(upper(p("faculty",d:"Факультет журналистики")))
    v(16mm)
    align(right,emph([На правах рукописи]))
    v(.7fr)
    if named and has(author){c(upper(author),bold:true);v(12mm)}
    c(upper(meta.title),bold:true,size:16pt)
    v(10mm)
    if has(p("specialty")){c([Специальность #p("specialty")])}
    v(10mm)
    c([ДИССЕРТАЦИЯ])
    c([на соискание ученой степени])
    c([#if degree=="doctor"{[доктора]}else{[кандидата]} #p("science_branch",d:"филологических") наук])
    v(.7fr)
    if named and has(p("supervisor")){
      align(right,block(width:60%,align(right,{
        if degree=="doctor"{[Научный консультант:]}else{[Научный руководитель:]}
        linebreak()
        p("supervisor")
      })))
    }
    v(.8fr)
    if has(p("year")){c([Москва – #p("year")])}
  }else{
    university()
    v(5mm)
    c([ФАКУЛЬТЕТ ЖУРНАЛИСТИКИ],bold:true)
    v(13mm)
    c([Направление подготовки #strong(p("programme",d:"Журналистика"))])
    if has(p("department")){v(5mm);c([Кафедра #p("department")]); c([(которая осуществляет научное руководство ВКР)],size:12pt)}
    v(.8fr)
    c(upper(meta.title),bold:true)
    v(.8fr)
    align(right,block(width:72%,align(right,{
      set par(leading:10.15pt,spacing:10.15pt)
      [Выпускная квалификационная работа]
      if named{
        linebreak()
        [студента(ки) #if has(p("course")){[#p("course") курса]}]
        linebreak()
        [#p("study_mode",d:"очного") отделения #if ba{[бакалавриата]}else{[магистратуры]}]
        if has(author){linebreak();author}
        if has(p("supervisor")){linebreak();[Научный руководитель:];linebreak();p("supervisor")}
        if p("signatures",d:true){linebreak();signature()}
      }
    })))
    v(.6fr)
    if has(p("year")){c([Москва #p("year")])}
  }
  pagebreak(weak:true)
  set par(first-line-indent:12.5mm,leading:10.15pt,spacing:10.15pt,justify:true)
  if not phd and (has(s("abstract")) or has(s("abstract-en"))){
    if has(s("abstract")){
      [АННОТАЦИЯ]
      parbreak()
      s("abstract")
    }
    if has(s("abstract-en")){
      parbreak()
      [ABSTRACT]
      parbreak()
      s("abstract-en")
    }
    if named and p("signatures",d:true){
      v(15pt)
      emph([Работа написана мною самостоятельно и не содержит неправомерных заимствований.])
      v(15pt)
      [«#text("___")» #box(line(length:48mm,stroke:.45pt)) #text("20___ г.") #box(line(length:42mm,stroke:.45pt))]
    }
    pagebreak(weak:true)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[Глава #n.first().]}else{numbering("1.1.",..n)}
  })
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(leading:10.15pt,spacing:10.15pt,justify:false,first-line-indent:0pt)
  show heading:set block(above:if phd{34.3pt}else{18.2pt},below:if phd{34.3pt}else{10.15pt},sticky:true)
  show heading:set align(if phd{center}else{left})
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:if phd{34.3pt}else{18.2pt},below:if phd{34.3pt}else{18.2pt},sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    upper(h)
  }
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:10.15pt,below:10.15pt)
  show figure.where(kind:image):set figure(supplement:[Рисунок],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Таблица],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
  set figure.caption(separator:if phd{[ — ]}else{[. ]})
  show figure.caption:c=>context block(width:100%,sticky:true,align(if c.kind==table{left}else{center},{
    if c.numbering!=none{
      c.supplement + [ ] + c.counter.display(c.numbering)
      c.separator
    }
    c.body
  }))
  set table(align:left+top,stroke:.5pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  set math.equation(numbering:n=>[(#n)],supplement:[Формула],number-align:right)
  let part(t,body,listed:true,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      body
    }
  }
  if not phd{counter(page).update(2)}
  set page(numbering:if phd{"1"}else{none},header:if phd{context align(center,counter(page).display("1"))}else{none},footer:none)
  context if query(heading.where(outlined:true)).len()>0{
    block(width:100%,align(if phd{center}else{left},strong(if phd{[ОГЛАВЛЕНИЕ]}else{[Оглавление]})))
    v(10.15pt)
    outline(title:none,depth:3,indent:auto)
    pagebreak(weak:true)
  }
  set page(numbering:"1",header:if phd{context align(center,counter(page).display("1"))}else{none},footer:if phd{none}else{context align(center,counter(page).display("1"))})
  if phd and p("research_abstract",d:false) and (has(s("abstract")) or has(s("abstract-en"))){
    if has(s("abstract")){part([Аннотация],s("abstract"),listed:false)}
    if has(s("abstract-en")){part([Abstract],s("abstract-en"),listed:false)}
  }
  if named and has(s("acknowledgements")){part([Благодарности],s("acknowledgements"),listed:false)}
  if has(s("introduction")){part([Введение],s("introduction"),owned-heading:true)}
  s("body")
  if has(s("conclusion")){part([Заключение],s("conclusion"))}
  if not phd and (has(s("abbreviations")) or has(s("glossary"))){block(width:100%,above:6pt,below:6pt,[Отдельные списки сокращений и терминов выводятся в кандидатской или докторской диссертации. Для других работ поместите сведения в текст или приложение.])}
  if phd and has(s("abbreviations")){part([Список сокращений и условных обозначений],s("abbreviations"))}
  if phd and has(s("glossary")){part([Словарь терминов],s("glossary"))}
  let bib-title=if phd{[Список литературы]}else{[Библиографический список]}
  if has(s("bibliography")){part(bib-title,render-bib(s("bibliography"),size:14pt,leading:10.15pt,hanging-indent:12.5mm))}
  else if has(s("bib_manual")){part(bib-title,s("bib_manual"))}
  if phd{
    context{
      let im=if has(s("appendix")){figure.where(kind:image).before(<msu-appendix-start>)}else{figure.where(kind:image)}
      let tb=if has(s("appendix")){figure.where(kind:table).before(<msu-appendix-start>)}else{figure.where(kind:table)}
      if query(im).len()>0 or query(tb).len()>0{
        part([Список иллюстративного материала],{
          if query(im).len()>0{outline(title:none,target:im)}
          if query(tb).len()>0{outline(title:none,target:tb)}
        })
      }
    }
  }
  if has(s("appendix")){
    [#metadata(none) <msu-appendix-start>]
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#emph([Приложение #n.first().])]}else{numbering("1.1.",..n)}
    })
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,[Дополнительные материалы])}
    a
  }
}
