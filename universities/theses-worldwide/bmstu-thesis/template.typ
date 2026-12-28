#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let research=degree in ("candidate","doctor")
  let doctor=degree=="doctor"
  let referat=research and p("output",d:"thesis")=="referat"
  let en=research and p("document_language",d:"ru")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let font=if not research and p("typeface",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let margin=(left:30mm,right:if research{10mm}else{15mm},top:20mm,bottom:if research{25mm}else{20mm})
  let gap=10.15pt
  set document(title:meta.title,author:names)
  set text(size:14pt,font:font,lang:tr("ru","en"),top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  let c(b,sz:14pt,bold:false)=block(width:100%,align(center,text(size:sz,weight:if bold{"bold"}else{"regular"},b)))
  let rus-school=[Московский государственный технический университет имени Н.Э. Баумана (национальный исследовательский университет)]
  let eng-school=[Bauman Moscow State Technical University (National Research University)]
  if not research{
    set par(leading:3.5pt,spacing:3.5pt)
    c([Министерство науки и высшего образования Российской Федерации],sz:11pt,bold:true)
    v(4pt)
    c([Федеральное государственное бюджетное образовательное учреждение высшего образования],sz:11pt,bold:true)
    c([«#rus-school»],sz:11pt,bold:true)
    c([(МГТУ им. Н.Э. Баумана)],sz:11pt,bold:true)
    v(6pt)
    line(length:100%,stroke:1.2pt)
    grid(columns:(35mm,1fr),gutter:4pt,align:left+top,
      [ФАКУЛЬТЕТ],if has(p("faculty")){p("faculty")}else{line(length:100%,stroke:.4pt)},
      [КАФЕДРА],if has(p("department")){p("department")}else{line(length:100%,stroke:.4pt)},
    )
    v(1fr)
    c([РАСЧЕТНО-ПОЯСНИТЕЛЬНАЯ ЗАПИСКА],sz:17pt,bold:true)
    v(4pt)
    c(emph([К ВЫПУСКНОЙ КВАЛИФИКАЦИОННОЙ РАБОТЕ]),sz:17pt,bold:true)
    v(4pt)
    c(emph([НА ТЕМУ:]),sz:17pt,bold:true)
    v(9mm)
    c(meta.title,sz:16pt,bold:true)
    v(.8fr)
    if named{
      let sig(label,value,group:none)=(
        label,
        if group!=none{align(center,{group;line(length:100%,stroke:.4pt);text(size:9pt)[(группа)]})}else{[]},
        align(center,{line(length:100%,stroke:.4pt);text(size:9pt)[(подпись)]}),
        align(center,{value;line(length:100%,stroke:.4pt);text(size:9pt)[(инициалы, фамилия)]}),
      )
      let rows=(
        ..sig([Студент],names.join(", "),group:p("group")),
        ..sig([Руководитель ВКР],p("supervisor")),
      )
      if has(p("consultant")){rows+=sig([Консультант],p("consultant"))}
      if has(p("consultant_2")){rows+=sig([Консультант],p("consultant_2"))}
      if has(p("norm_controller")){rows+=sig([Нормоконтролер],p("norm_controller"))}
      grid(columns:(40mm,23mm,30mm,1fr),column-gutter:2mm,row-gutter:3mm,align:left+top,..rows)
    }
    v(.65fr)
    c([#p("year") год])
  }else{
    let cover(english:false,extra:false)={
      let t(a,b)=if english{b}else{a}
      if not referat{c(t(rus-school,eng-school))}
      v(if referat{0pt}else{.6fr})
      align(right,emph(t([На правах рукописи],[As a manuscript])))
      v(.55fr)
      if named{
        c(if extra and has(p("author_ru")){p("author_ru")}else{names.join(", ")},bold:true)
      }
      v(.55fr)
      c(if extra and has(p("title_ru")){p("title_ru")}else{meta.title},bold:true,sz:16pt)
      v(7mm)
      if extra and has(p("specialty_ru")){c(p("specialty_ru"))}
      else if has(p("specialty")){c(p("specialty"))}
      v(.55fr)
      c(if referat{t([АВТОРЕФЕРАТ],[DISSERTATION ABSTRACT])}else{t([ДИССЕРТАЦИЯ],[DISSERTATION])})
      if referat{c(t([диссертации на соискание ученой степени],[for the degree of]))}
      else{c(t([на соискание ученой степени],[for the degree of]))}
      c(if english{
        [#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en",d:"Technical Sciences")]
      }else{
        [#if doctor{[доктора]}else{[кандидата]} #p("science_branch",d:"технических") наук]
      })
      v(.6fr)
      if named and not referat and (has(p("supervisor")) or has(p("supervisor_ru"))){
        align(right,block(width:65%,align(right,{
          if doctor{t([Научный консультант:],[Scientific consultant:])}else{t([Научный руководитель:],[Scientific supervisor:])}
          linebreak()
          if extra and has(p("supervisor_ru")){p("supervisor_ru")}else{p("supervisor")}
        })))
      }
      if named{align(right,line(length:35mm,stroke:.5pt))}
      v(.65fr)
      c([#t([Москва],[Moscow]) – #p("year")])
    }
    cover(english:en)
    if en and not referat and has(p("title_ru")){
      pagebreak(weak:true)
      set text(lang:"ru")
      cover(extra:true)
    }
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if research{context align(right,counter(page).display("1"))}else{none},footer:if research{none}else{context align(center,counter(page).display("1"))},footer-descent:2.5mm)
  set par(first-line-indent:12.5mm,leading:gap,spacing:gap,justify:true)
  set heading(numbering:if referat{none}else{"1.1"})
  show heading:set text(weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show heading:set block(above:if research and not referat{34.3pt}else{20pt},below:if research and not referat{34.3pt}else{gap},sticky:true)
  show heading:set align(if research{center}else{left})
  show heading.where(level:1):h=>{
    if not referat and h.numbering!=none{pagebreak(weak:true)}
    align(if h.numbering==none or research{center}else{left},h)
  }
  set figure(gap:6pt)
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]),numbering:"1")
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(if it.kind==table{left}else{center},it))
  set table(stroke:.5pt,align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  // One real table with a repeated header. The continuation label occupies the
  // upper space of the repeated first row, with its top line below the label.
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header{f}
    else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=210mm - margin.left - margin.right
      let w=if equal{available}else{measure(t,width:available).width}
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let ishead=cell.y==0
        let cont=ishead and here().page()>f.location().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let cap=block(width:w,above:0pt,below:0pt,align(left,text(size:12pt,[#tr([Продолжение таблицы],[Continuation of Table]) #num])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if ishead and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          cell
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#n)],supplement:tr([Формула],[Equation]),number-align:right)
  show footnote.entry:set text(size:10pt)
  let part(title,body,listed:true,owned-heading:false)={
    pagebreak(weak:true)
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
  if referat and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
  if named and not referat and has(s("abstract-cover-verso")) {
    block(width:100%,above:6pt,below:6pt,tr([Оборот титульного листа автореферата выводится в режиме автореферата кандидатской или докторской диссертации.],[The verso of the author abstract cover is exported in the Candidate or Doctor author abstract mode.]))
  }
  if not research{
    if has(s("assignment")){part([ЗАДАНИЕ НА ВЫПОЛНЕНИЕ ВКР],s("assignment"),listed:false)}
    if has(s("schedule")){part([КАЛЕНДАРНЫЙ ПЛАН],s("schedule"),listed:false)}
    if has(s("abstract")){part(if p("abstract_label")=="referat"{[РЕФЕРАТ]}else{[АННОТАЦИЯ]},s("abstract"),listed:false)}
  }
  if referat and has(s("abstract")){part(tr([Общая характеристика работы],[General description]),s("abstract"),listed:false)}
  if not referat{
    let omitted-section-notice={
      if research and not referat and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr(if research{[ОГЛАВЛЕНИЕ]}else{[СОДЕРЖАНИЕ]},[CONTENTS]),{outline(title:none,depth:4,indent:12pt);omitted-section-notice},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
  }
  if not research and has(s("abbreviations")){part([СПИСОК ОБОЗНАЧЕНИЙ И СОКРАЩЕНИЙ],s("abbreviations"))}
  if has(s("introduction")){part(tr([ВВЕДЕНИЕ],[INTRODUCTION]),s("introduction"),owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([ЗАКЛЮЧЕНИЕ],[CONCLUSION]),s("conclusion"))}
  if research and not referat and has(s("abbreviations")){part(tr([СПИСОК СОКРАЩЕНИЙ И УСЛОВНЫХ ОБОЗНАЧЕНИЙ],[LIST OF ABBREVIATIONS]),s("abbreviations"))}
  if research and not referat and has(s("glossary")){part(tr([СЛОВАРЬ ТЕРМИНОВ],[GLOSSARY]),s("glossary"))}
  if (not research or referat) and has(s("glossary")){block(width:100%,above:6pt,below:6pt,tr([Словарь терминов выводится в полном тексте кандидатской или докторской диссертации.],[The glossary is exported in the full Candidate or Doctor dissertation.]))}
  if has(s("bibliography")){part(tr(if research{[СПИСОК ЛИТЕРАТУРЫ]}else{[СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ]},[REFERENCES]),render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm))}
  else if has(s("bib_manual")){part(tr([СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ],[REFERENCES]),s("bib_manual"))}
  if research and not referat and has(s("illustrations")){part(tr([СПИСОК ИЛЛЮСТРАТИВНОГО МАТЕРИАЛА],[LIST OF ILLUSTRATIONS]),s("illustrations"))}
  if (not research or referat) and has(s("illustrations")){block(width:100%,above:6pt,below:6pt,tr([Список иллюстративного материала выводится в полном тексте кандидатской или докторской диссертации.],[The illustration list is exported in the full Candidate or Doctor dissertation.]))}
  if referat and has(s("publications")){part(tr([СПИСОК РАБОТ, ОПУБЛИКОВАННЫХ АВТОРОМ],[LIST OF AUTHOR'S PUBLICATIONS]),s("publications"))}
  if named and not referat and has(s("publications")){block(width:100%,above:6pt,below:6pt,tr([Список работ автора выводится в автореферате. Выберите режим автореферата.],[The list of publications is exported in the author abstract. Select that output.]))}
  if has(s("appendix")){
    if not research{part([ПРИЛОЖЕНИЯ],[],listed:false)}
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: tr([Приложение],[Appendix]))
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context c([#tr([Приложение],[Appendix]) #counter(heading).display("A")])
      c(h.body,bold:true)
    }
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    show figure.where(kind:table):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    show figure.where(kind:image):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary materials]))}
    a
  }
}
