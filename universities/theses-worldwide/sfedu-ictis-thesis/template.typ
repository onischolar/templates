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
  let referat=research and p("output")=="referat"
  let en=p("document_language")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let city=if has(p("city")){p("city")}else if research{tr("Ростов-на-Дону","Rostov-on-Don")}else{tr("Таганрог","Taganrog")}
  let bychapter=p("numbering_scope")=="chapter" and not referat
  let sz=14pt
  let gap=sz*.725
  let margin=if referat{(left:25mm,right:10mm,top:20mm,bottom:20mm)}else{(left:30mm,right:15mm,top:20mm,bottom:20mm)}
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:tr("ru","en"),size:if research{14pt}else{13pt},fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set page(paper:"a4",margin:if research{margin}else{(left:25mm,right:15mm,top:10mm,bottom:15mm)},numbering:none,header:none,footer:none)
  set par(leading:2pt,spacing:2pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let org=tr([Федеральное государственное автономное образовательное \ учреждение высшего образования \ «ЮЖНЫЙ ФЕДЕРАЛЬНЫЙ УНИВЕРСИТЕТ»],[Federal State Autonomous Educational Institution of Higher Education \ SOUTHERN FEDERAL UNIVERSITY])
  let ministry=tr([Министерство науки и высшего образования Российской Федерации],[Ministry of Science and Higher Education of the Russian Federation])
  let institute=tr([Институт компьютерных технологий и информационной безопасности],[Institute of Computer Technologies and Information Security])
  let sign-row(label,position,value)=block(width:100%,{
    set text(hyphenate:false)
    label
    parbreak()
    grid(columns:(35%,30%,35%),align:(left+bottom,center+bottom,right+bottom),
      position,
      line(length:94%,stroke:.5pt),
      value)
    grid(columns:(35%,30%,35%),align:center,[],text(size:10pt,style:"italic",tr([(подпись, дата)],[(signature, date)])),[])
  })
  if not research{
    centerline(ministry)
    v(5pt)
    centerline(org)
    centerline(tr([(ФГАОУ ВО «ЮФУ»)],[(SFedU)]))
    v(5pt)
    centerline(institute)
    centerline([#tr([Кафедра],[Department of]) #p("department")])
    v(if degree=="specialist"{7mm}else{12mm})
    if named{
      align(right,block(width:43%,align(left,{
        tr([К защите допустить:],[Approved for defence:])
        parbreak()
        [#tr([Зав. кафедрой],[Head of department]) #p("head_department")]
        parbreak()
        [#text("________________") #p("head")]
        parbreak()
        if has(p("approval_date")){p("approval_date")}else{tr("«___» ____________","Date: ______________")}
      })))
    }
    v(.4fr)
    centerline(tr([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА],[FINAL QUALIFYING WORK]))
    v(5pt)
    centerline([#tr([по образовательной программе],[educational programme]) \ «#p("profile")» \ #if degree=="specialist"{tr([специальности],[specialty])}else{tr([направления],[field])} #p("field") \ #tr([на тему:],[entitled:])])
    v(5pt)
    centerline(strong([«#upper(meta.title)»]))
    v(.55fr)
    if named{
      sign-row(tr([Руководитель ВКР:],[Thesis supervisor:]),p("supervisor_rank"),p("supervisor"))
      v(.35fr)
      sign-row(tr([Нормоконтроль:],[Standards review:]),p("reviewer_rank"),p("reviewer"))
      if degree=="specialist"{
        v(.25fr)
        sign-row(tr([Консультант по БЧМВ:],[Safety consultant:]),[],p("safety_consultant"))
        v(.25fr)
        sign-row(tr([Консультант по ТЭО:],[Economic feasibility consultant:]),[],p("economic_consultant"))
      }
      v(.35fr)
      sign-row(tr([Выполнил:],[Prepared by:]),[#tr([студент группы],[student group]) #p("group")],names)
    }
    v(.65fr)
    centerline([#city #p("year")])
  }else{
    centerline(strong(org))
    v(.5fr)
    align(right,tr([На правах рукописи],[As a manuscript]))
    v(.45fr)
    if named{centerline(names)}
    v(.5fr)
    centerline(strong(upper(meta.title)))
    v(.5fr)
    centerline(p("specialty"))
    v(.5fr)
    centerline(strong(if referat{tr([АВТОРЕФЕРАТ],[AUTHOR ABSTRACT])}else{tr([ДИССЕРТАЦИЯ],[DISSERTATION])}))
    centerline([#if referat{tr([диссертации на соискание учёной степени],[of the dissertation for the degree of])}else{tr([на соискание учёной степени],[for the degree of])} \ #if en{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]}])
    v(.65fr)
    if not referat and named{
      align(right,block(width:58%,align(right,[
        #if doctor{tr([Научный консультант:],[Scientific consultant:])}else{tr([Научный руководитель:],[Scientific supervisor:])} \
        #p("supervisor_rank") \ #p("supervisor")
      ])))
    }
    v(.65fr)
    centerline([#city — #p("year")])
  }
  pagebreak(weak:true)
  set page(margin:margin,numbering:"1",header:if research{context align(center,text(size:12pt,counter(page).display("1")))}else{none},footer:if research{none}else{context align(center,counter(page).display("1"))})
  set text(size:sz,hyphenate:not research)
  let indent=if research{15mm}else{12.5mm}
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:(amount:indent,all:true))
  let chapter(n)=if research and p("research_heading")!="numeric"{[#tr([Глава],[Chapter]) #n.]}else{str(n)}
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{chapter(a.first())}else{numbering("1.1",..a)}
  })
  show heading:set text(size:sz,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and not referat{
      pagebreak(weak:true)
      if bychapter{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    align(center,h)
  }
  show heading.where(level:2):h=>if research{align(center,h)}else{pad(left:indent,h)}
  show heading.where(level:3):h=>if research{align(center,h)}else{pad(left:indent,h)}
  let part(title,body,listed:true,new-page:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    if new-page{pagebreak(weak:true)}
    if owned-root==none{heading(numbering:none,outlined:listed,upper(title))}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    remaining-slot
  }
  let letters="АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let app(n)=if en{numbering("A",n)}else{letters.clusters().at(n - 1,default:str(n))}
  set figure(gap:5pt,numbering:if bychapter{n=>[#counter(heading).get().first().#n]}else{"1"})
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:12pt,weight:"regular",hyphenate:false)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  set table(stroke:.5pt,align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header{f}
    else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let avail=210mm - margin.left - margin.right
      let w=if equal{avail}else{measure(t,width:avail).width}
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let cont=cell.y==0 and here().page()>f.location().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let cap=block(width:w,align(left,text(size:12pt,[#tr([Продолжение таблицы],[Table]) #num#if en{[, Continued]}])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if cell.y==0 and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          if cell.y==0{align(center,cell.body)}else{align(left,cell)}
        })
      }
      f
    }
  }
  set math.equation(numbering:if bychapter{n=>[(#counter(heading).get().first().#n)]}else{"(1)"},supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:sz+gap,below:sz+gap)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      let a=state("sfedu-appendix",false).at(e.location())
      link(e.location(),if a{[(#app(counter(heading).at(e.location()).first()).#n)]}else if bychapter{[(#counter(heading).at(e.location()).first().#n)]}else{[(#n)]})
    }else if e!=none and e.func()==figure and e.kind in (table,image) and e.numbering!=none{
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let a=state("sfedu-appendix",false).at(e.location())
      let num=if a{[#app(counter(heading).at(e.location()).first()).#n]}else if bychapter{[#counter(heading).at(e.location()).first().#n]}else{[#n]}
      link(e.location(),[#if e.kind==table{tr([таблица],[Table])}else{tr([рисунок],[Figure])} #num])
    }else{r}
  }
  let bibtitle=if research and p("research_bib_title")=="literature"{tr([Список литературы],[References])}else{tr([Список использованных источников],[References])}
  let bib()={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      part(bibtitle,s("bib_manual"))
    }else if has(s("bibliography")){
      part(bibtitle,render-bib(s("bibliography"),size:sz,leading:gap,hanging-indent:indent))
    }
  }
  if referat{
    set heading(numbering:none)
    if named and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
    if has(s("abstract")){part(tr([Общая характеристика работы],[General description]),s("abstract"),listed:false)}
    part(tr([Основное содержание работы],[Main content]),s("body"),listed:false,new-page:false)
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"),listed:false,new-page:false)}
    if has(s("publications")){part(tr([Список работ, опубликованных по теме диссертации],[Publications related to the dissertation]),s("publications"),listed:false,new-page:false)}
    bib()
  }else{
    if not research{
      if named and has(s("assignment")){
        pagebreak(weak:true)
        {
          set page(margin:(left:25mm,right:15mm,top:15mm,bottom:15mm))
          set text(size:13pt)
          set par(leading:3pt,spacing:9pt,first-line-indent:0pt,justify:false)
          centerline(strong(tr([ТЕХНИЧЕСКОЕ ЗАДАНИЕ \ НА ВЫПУСКНУЮ КВАЛИФИКАЦИОННУЮ РАБОТУ],[TECHNICAL ASSIGNMENT \ FOR THE FINAL QUALIFYING WORK])))
          centerline([#tr([по образовательной программе],[educational programme]) \ «#p("profile")» \ #p("field")])
          centerline([#tr([студенту группы],[student group]) #p("group") \ #names])
          v(7mm)
          s("assignment")
          v(1fr)
          sign-row(tr([Руководитель образовательной программы],[Programme director]),p("programme_head_rank"),p("programme_head"))
          v(6mm)
          sign-row(tr([Руководитель ВКР:],[Thesis supervisor:]),p("supervisor_rank"),p("supervisor"))
          v(6mm)
          sign-row(tr([Исполнитель:],[Prepared by:]),[#tr([студент группы],[student group]) #p("group")],names)
          pagebreak(weak:true)
        }
      }
      if has(s("abstract")){
        part(if en and has(s("abstract-en")){[Аннотация]}else{tr([Аннотация],[Abstract])},text(lang:if has(s("abstract-en")){"ru"}else{tr("ru","en")},s("abstract")),listed:false)
      }
      if has(s("abstract-en")){
        part([Abstract],text(lang:"en",s("abstract-en")),listed:false)
      }
      if has(s("abbreviations")){
        part(tr([Список использованных сокращений],[Abbreviations]),s("abbreviations"))
      }
    }
    let omitted-section-notice={
      if research and (has(s("abstract")) or has(s("abstract-en"))) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(if research{tr([Оглавление],[Contents])}else{tr([Содержание],[Contents])},{
        set par(first-line-indent:0pt)
        {outline(title:none,depth:3,indent:12pt);omitted-section-notice}
      },listed:false)
    }else{omitted-section-notice}
    if research and has(s("abbreviations")){
      part(tr([Список сокращений и условных обозначений],[Abbreviations]),s("abbreviations"))
    }
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    if not research and has(s("glossary")) {block(width:100%,above:6pt,below:6pt,tr([Словарь терминов включается в диссертацию на степень кандидата или доктора наук. Выберите соответствующую степень.],[The glossary is included in a Candidate or Doctor of Sciences dissertation. Select the applicable degree.]))}
    if named and has(s("abstract-cover-verso")) {block(width:100%,above:6pt,below:6pt,tr([Оборот титульного листа автореферата не входит в этот PDF. Выберите научную степень и вывод «Автореферат».],[The reverse of the abstract title page is not included in this PDF. Select a research degree and Author’s abstract output.]))}
    if named and has(s("publications")) {block(width:100%,above:6pt,below:6pt,tr([Список публикаций по теме диссертации выводится в автореферате: выберите научную степень и вывод «Автореферат».],[The list of publications is included in the author’s abstract. Select a research degree and Author’s abstract output.]))}
    bib()
    if has(s("appendix")){
      pagebreak(weak:true)
      state("sfedu-appendix",false).update(true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#tr([Приложение],[Appendix]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
      })
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context centerline([#tr([Приложение],[Appendix]) #app(counter(heading).get().first())])
        centerline(h.body)
      }
      set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
      let a=s("appendix")
      let c=if a.has("children"){a.children}else{(a,)}
      if not c.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary material]))}
      a
    }
  }
}
