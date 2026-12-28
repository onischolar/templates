#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let ba=degree=="bachelor"
  let research=degree in ("candidate","doctor")
  let doctor=degree=="doctor"
  let summary=research and p("output",d:"thesis")=="summary"
  let en=p("document_language",d:"ru")=="en"
  let tr(a,b)=if en{b}else{a}
  let names=if not meta.is_blind{meta.authors.map(a=>a.name)}else{()}
  let named=not meta.is_blind
  let size=if degree=="master"{12pt}else{14pt}
  let gap=size*.725
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:14pt,lang:tr("ru","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:10.15pt,spacing:10.15pt,first-line-indent:0pt,justify:false)
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:if research{25mm}else{35mm},right:if research{25mm}else{10mm}),numbering:none,header:none,footer:none)
  let c(b,bold:false,fs:14pt)=block(width:100%,align(center,text(size:fs,weight:if bold{"bold"}else{"regular"},b)))
  let school=[Федеральное государственное автономное образовательное учреждение высшего образования]
  let name=[«Национальный исследовательский университет «Высшая школа экономики»]
  if research{
    if en{c([National Research University Higher School of Economics])}
    else{
      c([Федеральное государственное автономное образовательное])
      c([учреждение высшего образования])
      c([«Национальный исследовательский университет])
      c([«Высшая школа экономики»])
    }
    v(.4fr)
    if not en or summary{align(right,emph(tr([На правах рукописи],[as a manuscript])))}
    v(.45fr)
    if named{c(names.join(", "))}
    v(.5fr)
    c(upper(meta.title),bold:true)
    v(.55fr)
    if en{
      c(if doctor{if summary{[Doctor of Science in Economics Dissertation Summary]}else{[Doctor of Science in Economics Dissertation]}}else{if summary{[PhD Dissertation Summary]}else{[PhD Dissertation]}})
      c([for the purpose of obtaining academic degree])
      c(if doctor{[Doctor of Science in Economics]}else{[Doctor of Philosophy in Economics]})
    }else{
      c(if summary{[РЕЗЮМЕ]}else{[ДИССЕРТАЦИЯ]})
      c(if summary{[диссертации на соискание ученой степени]}else{[на соискание ученой степени]})
      c([#if doctor{[доктора]}else{[кандидата]} экономических наук])
    }
    v(.6fr)
    if named and has(p("supervisor")){
      align(right,block(width:62%,align(right,{
        tr([Научный руководитель:],[Academic supervisor:])
        linebreak()
        p("supervisor")
      })))
    }
    if summary and has(p("jel")){align(right,[JEL: #p("jel")])}
    v(.6fr)
    c([#tr([Москва],[Moscow]) – #p("year")])
  }else if ba{
    c(school,fs:10pt)
    c([«НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ],bold:true,fs:12pt)
    c([«ВЫСШАЯ ШКОЛА ЭКОНОМИКИ»],bold:true,fs:12pt)
    c([Факультет экономических наук],bold:true,fs:12pt)
    v(1.2fr)
    c([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА],bold:true,fs:16pt)
    c(meta.title)
    v(.45fr)
    if has(p("field")){c([по направлению подготовки #p("field")])}
    if has(p("programme")){c([образовательная программа «#p("programme")»])}
    v(1.2fr)
    if named and (names.len()>0 or has(p("group")) or has(p("supervisor"))){
      align(right,block(width:46%,{
        if names.len()>0 or has(p("group")){
          [Выполнил:]
          linebreak()
          if has(p("group")){[Студент группы #p("group")];linebreak()}
          names.join(linebreak())
          line(length:100%,stroke:.5pt)
          v(8pt)
        }
        if has(p("supervisor")){
          [Руководитель:]
          linebreak()
          p("supervisor")
          line(length:100%,stroke:.5pt)
        }
      }))
    }
    v(.4fr)
    c([Москва #p("year")])
  }else{
    c(upper(school),fs:14pt)
    c([«НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ])
    c([«ВЫСШАЯ ШКОЛА ЭКОНОМИКИ»])
    c([Факультет экономических наук])
    v(.65fr)
    if named{c(names.join(", "))}
    c(upper(meta.title),bold:true)
    c([Выпускная квалификационная работа – МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ])
    if has(p("field")){c([по направлению подготовки #p("field")])}
    if has(p("programme")){c([образовательная программа «#p("programme")»])}
    v(.7fr)
    if named{
      grid(columns:(1fr,1fr),gutter:10mm,align:(left, right),{
        if has(p("reviewer")){[Рецензент:];linebreak();p("reviewer")}
      },{
        if has(p("supervisor")){[Руководитель:];linebreak();p("supervisor")}
        if has(p("consultant")){v(8pt);[Консультант:];linebreak();p("consultant")}
      })
    }
    v(.7fr)
    c([Москва #p("year")])
  }
  pagebreak(weak:true)
  set page(numbering:"1",footer:context align(center,text(size:12pt,counter(page).display("1"))))
  set text(size:size)
  set par(first-line-indent:12.5mm,leading:gap,spacing:gap,justify:true)
  set heading(numbering:if summary{none}else{(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[#tr("Глава","Chapter") #n.first().]}else{numbering("1.1.",..n)}
  }})
  show heading:set block(sticky:true,above:gap,below:gap)
  show heading:set text(size:size,weight:"bold")
  show heading:set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>{
    if not summary and h.numbering!=none{pagebreak(weak:true)}
    if research and not summary{set text(size:16pt,weight:"regular");upper(h)}else{h}
  }
  show heading.where(level:2):set align(center)
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]),numbering:"1")
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show figure.caption:c=>context block(width:100%,sticky:true,{
    let label=if c.numbering!=none{c.supplement + [ ] + c.counter.display(c.numbering)}else{[]}
    if c.kind==table and not research{
      if c.numbering!=none{align(right,label)}
      align(center,c.body)
    }else{
      align(left,label + if c.numbering!=none{c.separator}else{[]} + c.body)
    }
  })
  set table(align:left+top,stroke:.5pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:"(1)",supplement:tr([Формула],[Equation]),number-align:right)
  let part(title,body,listed:true,newpage:true,owned-heading:false)={
    if newpage{pagebreak(weak:true)}
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,title)
      body
    }
  }
  if not summary{
    let omitted-section-notice={
      if research and not summary and (has(s("abstract")) or has(s("abstract-en"))) {
        block(width:100%,above:8pt,below:8pt,tr([Резюме диссертации не включено в этот PDF. Выберите «Резюме диссертации» в настройках экспорта для отдельного файла.],[The dissertation summary is not included in this PDF. Select Dissertation summary in the export options.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([Оглавление],[Contents]),{outline(title:none,depth:3,indent:12pt);omitted-section-notice},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
  }
  if (not research or summary) and has(s("abstract")){part(tr([Аннотация],[Abstract]),s("abstract"),listed:false)}
  if (not research or summary) and has(s("abstract-en")){part([Abstract],s("abstract-en"),listed:false)}
  if named and has(s("acknowledgements")){part(tr([Благодарности],[Acknowledgments]),s("acknowledgements"),listed:false)}
  if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),newpage:not summary,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"),newpage:not summary)}
  if has(s("bibliography")){part(tr([Список литературы],[References]),render-bib(s("bibliography"),size:size,leading:gap,hanging-indent:12.5mm))}
  else if has(s("bib_manual")){part(tr([Список литературы],[References]),s("bib_manual"))}
  if has(s("data-sources")){part(tr([Источники данных],[Data sources]),s("data-sources"))}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let n=ns.filter(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1).len()
    set heading(numbering:(..ns)=>{
      let parts=ns.pos()
      let nums=if parts.len()>1 and parts.first()==0{parts.slice(1)}else{parts}
      numbering("1.1",..nums)
    })
    show heading.where(level:1):set heading(numbering:if n>1{"1.1"}else{none})
    show heading.where(level:1):h=>context {
      pagebreak(weak:true)
      align(right,[#tr([Приложение],[Appendix]) #if n>1{counter(heading).display("1")}])
      align(center,h.body)
    }
    if n==0{heading(level:1,tr([Дополнительные материалы],[Supplementary materials]))}
    a
  }
}
