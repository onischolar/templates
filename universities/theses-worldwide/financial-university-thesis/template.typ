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
  let en=not referat and p("document_language")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let margin=if referat{(left:20mm,right:15mm,top:15mm,bottom:15mm)}else{(left:30mm,right:15mm,top:20mm,bottom:20mm)}
  let sz=if p("font_size")=="13"{13pt}else{14pt}
  let gap=sz*.725
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:tr("ru","en"),size:sz,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let org=tr([Федеральное государственное образовательное бюджетное учреждение высшего образования \ *«Финансовый университет при Правительстве Российской Федерации» \ (Финансовый университет)*],[Federal State Educational Budgetary Institution of Higher Education \ *Financial University under the Government of the Russian Federation*])
  let fieldline(v,label)=block(width:100%,{
    align(center,v)
    line(length:100%,stroke:.5pt)
    align(center,text(size:10pt,label))
  })
  centerline(org)
  if not research{
    v(4mm)
    fieldline(p("faculty"),tr([(наименование факультета/института/филиала)],[(faculty/institute/branch)]))
    v(3mm)
    fieldline(p("department"),tr([(наименование кафедры)],[(department)]))
    v(.8fr)
    centerline(tr([Выпускная квалификационная работа],[Final qualifying work]))
    v(5mm)
    centerline([#tr([на тему],[entitled]) «#meta.title»])
    if p("work_type") in ("project","startup","collective"){
      align(left,[#tr([в формате:],[format:]) #if p("work_type")=="project"{tr([ВКР как проект],[project])}else if p("work_type")=="startup"{tr([ВКР-стартапа],[startup])}else{tr([коллективной ВКР],[collective thesis])}])
    }
    v(4mm)
    fieldline([#tr([Направление подготовки],[Field of study]) #p("field")],tr([(код и наименование направления подготовки)],[(field code and name)]))
    fieldline(p("profile"),tr([(наименование профиля/направленности)],[(profile)]))
    v(.45fr)
    if named{
      align(right,block(width:57%,align(left,{
        tr([Выполнил студент учебной группы],[Student group])
        fieldline(p("group"),tr([(номер учебной группы)],[(group number)]))
        fieldline(names,tr([(фамилия, имя, отчество полностью)],[(full name)]))
        tr([Руководитель],[Supervisor])
        fieldline(p("supervisor_rank"),tr([(ученая степень, ученое звание)],[(degree and rank)]))
        fieldline(p("supervisor"),tr([(И.О. Фамилия)],[(initials and surname)]))
        if has(p("consultant")){
          tr([Консультант],[Consultant])
          fieldline(p("consultant"),tr([(И.О. Фамилия)],[(initials and surname)]))
        }
        v(4mm)
        strong(tr([ВКР соответствует предъявляемым требованиям],[The qualifying work meets the requirements]))
        parbreak()
        tr([Заведующий кафедрой],[Head of department])
        fieldline(p("director_rank"),tr([(ученая степень, ученое звание)],[(degree and rank)]))
        fieldline(p("director"),tr([(И.О. Фамилия)],[(initials and surname)]))
        align(right,p("approval_date"))
      })))
    }
    v(.55fr)
    centerline([#p("city") – #p("year") #tr([г.],[])])
  }else{
    v(.4fr)
    align(right,emph(tr([На правах рукописи],[As a manuscript])))
    v(.8fr)
    if named{centerline(names)}
    v(7mm)
    centerline(text(size:22pt,upper(meta.title)))
    v(.75fr)
    centerline(p("specialty"))
    v(8mm)
    centerline(if referat{[АВТОРЕФЕРАТ]}else{tr([ДИССЕРТАЦИЯ],[DISSERTATION])})
    centerline([#if referat{[диссертации на соискание учёной степени]}else{tr([на соискание учёной степени],[for the degree of])} \ #if en{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]}])
    v(1fr)
    if named{
      grid(columns:(40%,60%),column-gutter:3mm,align:left+top,
        if doctor{tr([Научный консультант],[Scientific consultant])}else{tr([Научный руководитель],[Scientific supervisor])},
        [#p("supervisor") \ #p("supervisor_rank")])
    }
    v(.9fr)
    centerline([#p("city") – #p("year")])
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if research{context align(center,text(size:12pt,counter(page).display("1")))}else{none},footer:if research{none}else{context align(center,counter(page).display("1"))})
  set text(hyphenate:not research)
  let indent=if research{16mm}else{12.5mm}
  set par(leading:gap,spacing:gap,first-line-indent:(amount:indent,all:true),justify:true)
  set heading(numbering:if referat{none}else{"1.1"})
  show heading:set text(size:sz,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:if research{gap}else{3pt},spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and not referat{pagebreak(weak:true)}
    align(center,text(size:if research and it.numbering!=none{16pt}else{sz},it))
  }
  show heading.where(level:2):it=>pad(left:indent,it)
  show heading.where(level:3):it=>pad(left:indent,it)
  let part(title,body,listed:true,new-page:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    if new-page{pagebreak(weak:true)}
    if owned-root==none{heading(numbering:none,outlined:listed,if research{title}else{upper(title)})}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    remaining-slot
  }
  let letters="АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let app(n)=if not research{str(n)}else if en{numbering("A",n)}else{letters.clusters().at(n - 1,default:str(n))}
  set figure(gap:5pt,numbering:"1")
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:if research{12pt}else{sz},weight:"regular",hyphenate:false)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  set table(stroke:.5pt,align:left+top,inset:if research{(x:4pt,y:6pt)}else{4pt})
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
      let measured=measure(t,width:avail)
      let w=if equal{avail}else{measured.width}
      let colnums=research and measured.height > 235mm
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
          if cell.y==0{
            align(center,cell.body)
            if colnums{
              v(3pt)
              align(center,text(size:10pt,str(cell.x + 1)))
              if cell.x==0{place(bottom+left,dy:-13pt,line(length:w,stroke:.5pt))}
            }
            if research{
              v(2pt)
              if cell.x==0{place(bottom+left,dy:4pt,line(length:w,stroke:.5pt))}
            }
          }else{
            align(left,cell)
          }
        })
      }
      f
    }
  }
  set math.equation(numbering:"(1)",supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:sz+gap,below:sz+gap)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      let a=state("fa-appendix",false).at(e.location())
      let num=if a and research{[(#app(counter(heading).at(e.location()).first()).#n)]}else{[(#n)]}
      link(e.location(),num)
    }else if e!=none and e.func()==figure and e.kind in (table,image) and e.numbering!=none{
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let a=state("fa-appendix",false).at(e.location())
      let num=if a{[#app(counter(heading).at(e.location()).first()).#n]}else{[#n]}
      link(e.location(),[#if e.kind==table{tr([таблица],[Table])}else{tr([рисунок],[Figure])} #num])
    }else{r}
  }
  let bibtitle=if research{tr([Список литературы],[References])}else{tr([Список использованных источников],[References])}
  let bib()={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      part(bibtitle,s("bib_manual"))
    }else if has(s("bibliography")){
      part(bibtitle,render-bib(s("bibliography"),size:sz,leading:gap,hanging-indent:indent))
    }
  }
  if referat{
    if has(s("abbreviations")) or has(s("glossary")) or has(s("illustrations")){block(width:100%,above:8pt,below:8pt,tr([Списки сокращений, терминов и иллюстраций выводятся в полной диссертации.],[The abbreviation, glossary and illustration lists are exported with the full dissertation.]))}
    if named and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
    if has(s("abstract")){part([I Общая характеристика работы],s("abstract"),listed:false)}
    part([II Основное содержание работы],s("body"),listed:false,new-page:false)
    if has(s("conclusion")){part([III Заключение],s("conclusion"),listed:false,new-page:false)}
    if has(s("publications")){part([IV Список работ, опубликованных по теме диссертации],s("publications"),listed:false,new-page:false)}
    bib()
  }else{
    let omitted-section-notice={
      if named and (has(s("abstract-cover-verso")) or has(s("publications"))){
        block(width:100%,above:8pt,below:8pt,tr([Оборот титульного листа и список работ относятся к автореферату. Выберите степень кандидата или доктора и режим автореферата.],[The cover verso and publication list belong to the author abstract. Choose Candidate/Doctor and Author abstract output.]))
      }
      if not research and (has(s("abbreviations")) or has(s("glossary")) or has(s("illustrations"))){
        block(width:100%,above:8pt,below:8pt,tr([Отдельный список сокращений, словарь и список иллюстраций предусмотрены в кандидатской или докторской диссертации. Для других работ разместите необходимые сведения в тексте или приложении.],[Separate abbreviation, glossary and illustration lists are provided in Candidate/Doctor dissertations. For other degrees, put necessary material in the text or appendix.]))
      }
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
      if not research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Аннотация не включена в текст работы этого уровня. Сохраните её отдельным документом.],[The abstract is not included in the thesis format for this degree. Keep it as a separate document.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(if research{tr([Оглавление],[Contents])}else{tr([Содержание],[Contents])},{
        set par(first-line-indent:0pt)
        {outline(title:none,depth:3,indent:12pt);omitted-section-notice}
      },listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"))}
    if research and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[Abbreviations]),s("abbreviations"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    bib()
    if research and has(s("illustrations")){part(tr([Список иллюстративного материала],[Illustrations]),s("illustrations"))}
    if has(s("appendix")){
      pagebreak(weak:true)
      state("fa-appendix",false).update(true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#tr([Приложение],[Appendix]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
      })
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        if research{counter(math.equation).update(0)}
        context centerline([#if research{tr([Приложение],[Appendix])}else{tr([Приложение №],[Appendix])} #app(counter(heading).get().first())])
        centerline(it.body)
      }
      set text(size:if research{12pt}else{sz})
      set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
      set math.equation(numbering:if research{n=>[(#app(counter(heading).get().first()).#n)]}else{"(1)"})
      let a=s("appendix")
      let c=if a.has("children"){a.children}else{(a,)}
      if not c.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary material]))}
      a
    }
  }
}
