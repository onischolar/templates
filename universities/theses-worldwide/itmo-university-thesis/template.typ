#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let research=degree in ("candidate","doctor")
  let en=p("document_language",d:"ru")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let margin=(left:if research{25mm}else{30mm},right:if research{10mm}else{15mm},top:20mm,bottom:20mm)
  let gap=10.15pt
  set document(title:meta.title,author:names)
  set text(size:14pt,font:latin-serif,lang:tr("ru","en"),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  let centerline(b)=block(width:100%,align(center,b))
  let org={
    centerline([Министерство науки и высшего образования Российской Федерации])
    centerline([ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ])
    centerline([НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО])
    centerline([ITMO University])
  }
  let ru-title=if en{p("title_ru")}else{meta.title}
  let en-title=if en{meta.title}else{p("title_en")}
  let deg=if degree=="bachelor"{[Бакалавр]}else if degree=="master-patent"{[Магистр. Инженер-патентовед]}else{[Магистр]}
  if p("output",d:"preview")=="preview"{
    if research{
      v(1fr)
      if named{
        if has(p("author_ru")){centerline(strong(p("author_ru")))}
        else if not en{centerline(strong(names.join(", ")))}
        if has(p("author_en")){centerline(strong(p("author_en")))}
        else if en{centerline(strong(names.join(", ")))}
      }
      v(8mm)
      if has(ru-title){centerline(upper(ru-title))}
      if has(en-title){centerline(upper(en-title))}
      v(1fr)
    }else{
      set text(size:12pt)
      set par(leading:3pt,spacing:3pt)
      org
      v(12mm)
      centerline([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА])
      centerline([GRADUATION THESIS])
      v(12mm)
      centerline(text(14pt,if has(ru-title) and has(en-title){[#ru-title / #en-title]}else if has(ru-title){ru-title}else{meta.title}))
      v(9mm)
      let row(k,v)=if has(v){[#k #v];parbreak()}
      if named{row([Обучающийся / Student],names.join(", "))}
      row([Факультет/институт/кластер / Faculty/Institute/Cluster],p("faculty"))
      row([Группа / Group],p("group"))
      row([Направление подготовки / Subject area],p("subject"))
      row([Образовательная программа / Educational program],p("programme"))
      row([Язык реализации ОП / Language of the educational program],tr([Русский],[English]))
      row([Статус ОП / Status of educational program],p("status"))
      row([Квалификация / Degree level],deg)
      if named{
        row([Руководитель ВКР / Thesis supervisor],p("supervisor"))
        row([Консультант / Consultant],p("consultant"))
      }
      v(1fr)
      centerline(text(size:10pt,tr([Предварительный экземпляр без электронной подписи],[Unsigned preview])))
      if has(s("assignment")){
        pagebreak(weak:true)
        org
        v(12mm)
        centerline([ЗАДАНИЕ НА ВЫПУСКНУЮ КВАЛИФИКАЦИОННУЮ РАБОТУ / OBJECTIVES FOR A GRADUATION THESIS])
        v(8mm)
        s("assignment")
      }
      if has(s("abstract")){
        pagebreak(weak:true)
        org
        v(12mm)
        centerline([АННОТАЦИЯ / ABSTRACT])
        v(8mm)
        s("abstract")
      }
    }
    pagebreak(weak:true)
  }
  counter(page).update(if research{5}else{4})
  set page(numbering:"1",header:if research{context align(center,counter(page).display("1"))}else{none},footer:if research{none}else{context align(center,counter(page).display("1"))})
  set par(first-line-indent:12.5mm,leading:gap,spacing:gap,justify:true)
  let mainnum(..n)={
    let a=n.pos()
    if research and a.len()==1{[#tr([ГЛАВА],[CHAPTER]) #a.first().]}
    else{numbering("1.1",..a)}
  }
  set heading(numbering:mainnum)
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    if research or h.numbering==none{align(center,h)}else{pad(left:12.5mm,h)}
  }
  show heading.where(level:2):h=>if research{h}else{pad(left:12.5mm,h)}
  show heading.where(level:3):h=>if research{h}else{pad(left:12.5mm,h)}
  set figure(gap:6pt,numbering:"1")
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:gap,justify:false)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  set table(stroke:.5pt,align:left+top,inset:(x:4pt,y:if research{6pt}else{3pt}))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(size:12pt)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header{f}
    else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=210mm - margin.left - margin.right
      let w=if equal{available}else{measure(t,width:available).width}
      // The 2026 qualifying-thesis regulation uses a scale of numbered
      // columns on continued tables. The research guide allows repeated heads.
      let remaining=297mm - margin.bottom - f.location().position().y
      let simple=hd.children.len()==n and hd.children.all(c=>c.fields().at("colspan",default:1)==1 and c.fields().at("rowspan",default:1)==1)
      let scale=not research and simple and measure(t,width:available).height + 24pt>remaining
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let ishead=cell.y==0
        let cont=ishead and here().page()>f.location().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let cap=block(width:w,above:0pt,below:0pt,align(if research{left}else{right},text(size:12pt,[#tr([Продолжение таблицы],[Continuation of the table]) #num])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if ishead and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          if ishead and scale{
            if not cont{
              cell
              line(length:100%,stroke:.5pt)
            }
            align(center,str(cell.x + 1))
          }else{cell}
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#n)],supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:24.15pt,below:24.15pt)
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
  context if query(heading.where(outlined:true)).len()>0{
    part(tr(if research{[Оглавление]}else{[СОДЕРЖАНИЕ]},if research{[Table of contents]}else{[CONTENTS]}),outline(title:none,depth:if research{3}else{4},indent:12pt),listed:false)
    pagebreak(weak:true)
  }
  if not research and has(s("synopsis_en")){block(width:100%,above:6pt,below:6pt,tr([Английский синопсис выводится в формате кандидатской или докторской диссертации.],[The English synopsis is provided in the Candidate or Doctor dissertation format.]))}
  if research{
    if has(s("abstract")){
      set text(lang:"ru")
      show heading.where(body:[Abstract]):h=>align(center,[Реферат])
      part(if en{[Abstract]}else{[Реферат]},s("abstract"))
    }
    if has(s("synopsis_en")){
      set text(lang:"en")
      part([Synopsis],s("synopsis_en"))
    }
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(heading).update(0)
  }else{
    if has(s("abbreviations")){part(tr([СПИСОК СОКРАЩЕНИЙ И УСЛОВНЫХ ОБОЗНАЧЕНИЙ],[LIST OF ABBREVIATIONS AND SYMBOLS]),s("abbreviations"))}
    if has(s("glossary")){part(tr([ТЕРМИНЫ И ОПРЕДЕЛЕНИЯ],[TERMS AND DEFINITIONS]),s("glossary"))}
  }
  if has(s("introduction")){part(tr(if research{[Введение]}else{[ВВЕДЕНИЕ]},if research{[Introduction]}else{[INTRODUCTION]}),s("introduction"),owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr(if research{[Заключение]}else{[ЗАКЛЮЧЕНИЕ]},if research{[Conclusion]}else{[CONCLUSION]}),s("conclusion"))}
  if research and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[List of abbreviations]),s("abbreviations"))}
  if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
  if has(s("bibliography")){part(tr(if research{[Список литературы]}else{[СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ]},if research{[Bibliography]}else{[REFERENCES]}),render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm))}
  else if has(s("bib_manual")){part(tr(if research{[Список литературы]}else{[СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ]},if research{[Bibliography]}else{[REFERENCES]}),s("bib_manual"))}
  if has(s("illustrations")){part(tr([Список иллюстративного материала],[List of graphic materials]),s("illustrations"))}
  if has(s("acknowledgements")){part(tr([Благодарности],[Acknowledgements]),s("acknowledgements"))}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    let app(n)="ABCDEFGHJKLMNPQRSTUVWXYZ".clusters().at(n - 1,default:str(n))
    set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{[#tr([Приложение],[Appendix]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}})
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context centerline([#tr([Приложение],[Appendix]) #app(counter(heading).get().first())])
      centerline(h.body)
    }
    show figure.where(kind:table):set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
    show figure.where(kind:image):set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary materials]))}
    a
  }
  if named and not research and has(s("publications")){block(width:100%,above:6pt,below:6pt,tr([Тексты публикаций выводятся в формате кандидатской или докторской диссертации.],[Publication texts are provided in the Candidate or Doctor dissertation format.]))}
  if research and has(s("publications")){part(tr([Тексты публикаций],[Publications]),s("publications"))}
}
