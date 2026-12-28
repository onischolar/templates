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
  let annotation=research and p("output") in ("annotation-ru","annotation-en")
  let en=if annotation{p("output")=="annotation-en"}else{p("document_language")=="en"}
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let margin=(left:30mm,right:15mm,top:20mm,bottom:20mm)
  let sz=14pt
  let gap=10.15pt
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:tr("ru","en"),size:sz,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let org=tr([Федеральное государственное бюджетное образовательное учреждение высшего образования \ РОССИЙСКАЯ АКАДЕМИЯ НАРОДНОГО ХОЗЯЙСТВА \ И ГОСУДАРСТВЕННОЙ СЛУЖБЫ \ ПРИ ПРЕЗИДЕНТЕ РОССИЙСКОЙ ФЕДЕРАЦИИ],[Federal State Budgetary Educational Institution of Higher Education \ RUSSIAN PRESIDENTIAL ACADEMY OF NATIONAL ECONOMY AND PUBLIC ADMINISTRATION])
  let label=if degree=="bachelor"{tr([БАКАЛАВРСКАЯ РАБОТА],[BACHELOR'S THESIS])}else if degree=="specialist"{tr([ДИПЛОМНАЯ РАБОТА],[SPECIALIST THESIS])}else{tr([МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ],[MASTER'S DISSERTATION])}
  let sig(value)=grid(columns:(30%,70%),align:left+bottom,column-gutter:2mm,
    [],value,
    line(length:100%,stroke:.5pt),line(length:100%,stroke:.5pt),
    align(center,text(size:10pt,emph(tr([(подпись)],[(signature)])))),
    align(center,text(size:10pt,emph(tr([(ФИО)],[(name)])))))
  centerline(strong(org))
  if not research{
    v(5mm)
    centerline(strong(if en{if p("unit")=="Институт государственной службы и управления"{[Institute of Public Administration and Civil Service]}else{p("unit")}}else{p("unit")}))
    v(7mm)
    [#tr([Направление подготовки],[Field of study]) #p("field")]
    parbreak()
    [#tr([Образовательная программа],[Educational programme]) #p("programme")]
    v(1fr)
    centerline(text(size:16pt,weight:"bold",label))
    v(4mm)
    centerline(strong(meta.title))
    v(.6fr)
    if named{
      align(right,block(width:60%,align(left,{
        strong(tr([Автор:],[Author:]))
        parbreak()
        [#tr([обучающийся группы],[Group]) #p("group")]
        parbreak()
        if en{
          if p("study_form")=="part-time"{[Part-time study]}else if p("study_form")=="distance"{[Distance study]}else{[Full-time study]}
        }else{
          if p("study_form")=="part-time"{[очно-заочной формы обучения]}else if p("study_form")=="distance"{[заочной формы обучения]}else{[очной формы обучения]}
        }
        v(4mm)
        sig(names)
        v(12mm)
        strong(tr([Руководитель ВКР:],[Supervisor:]))
        parbreak()
        p("supervisor_rank")
        v(4mm)
        sig(p("supervisor"))
        if has(p("consultant")){
          v(5mm)
          strong(tr([Консультант:],[Consultant:]))
          parbreak()
          p("consultant_rank")
          sig(p("consultant"))
        }
      })))
    }
    v(1fr)
    centerline(strong([#p("city"), #p("year") #tr([г.],[])]))
  }else{
    v(.4fr)
    align(right,emph(tr([На правах рукописи],[Manuscript])))
    v(.75fr)
    if named{centerline(strong(names))}
    v(6mm)
    centerline(strong(upper(meta.title)))
    v(.6fr)
    centerline([#tr([Специальность],[Speciality]) #p("specialty")])
    v(9mm)
    if annotation{centerline(strong(tr([АННОТАЦИЯ],[ABSTRACT])))}
    centerline([#if annotation{tr([Диссертации на соискание ученой степени],[Of the dissertation for the degree of])}else{tr([Диссертация \ на соискание ученой степени],[Dissertation \ for the degree of])} \ #if en{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]}])
    v(1fr)
    if named{
      align(right,block(width:65%,align(right,{
        strong(if doctor{tr([Научный консультант:],[Scientific consultant:])}else{tr([Научный руководитель:],[Scientific supervisor:])})
        parbreak()
        p("supervisor_rank")
        parbreak()
        p("supervisor")
      })))
    }
    v(1fr)
    centerline([#p("city") – #p("year")])
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:none,footer:context align(center,counter(page).display("1")))
  set par(leading:gap,spacing:gap,first-line-indent:(amount:12.5mm,all:true),justify:true)
  let heading-num(..nums)={
    let a=nums.pos()
    if research and a.len()==1{[#tr([ГЛАВА],[CHAPTER]) #a.first().]}else{numbering("1.1",..a)}
  }
  set heading(numbering:if annotation{none}else{heading-num})
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and not annotation{pagebreak(weak:true)}
    if research and not annotation{show text:upper;align(center,it)}else{align(center,it)}
  }
  show heading.where(level:2):it=>align(center,it)
  show heading.where(level:3):it=>pad(left:12.5mm,it)
  let part(title,body,listed:true,new-page:true,owned-heading:false)={
    if new-page{pagebreak(weak:true)}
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
  let letters="АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let app(n)=if not research{str(n)}else if en{numbering("A",n)}else{letters.clusters().at(n - 1,default:str(n))}
  set figure(gap:5pt,numbering:"1")
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:if research{tr([Рисунок],[Figure])}else{tr([Рис.],[Fig.])})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:14pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show figure.caption:cap=>context block(width:100%,sticky:true,{
    if cap.kind==table and not research{
      align(right,[#cap.supplement #numbering(cap.numbering,..cap.counter.get())])
      align(center,strong(cap.body))
    }else{align(if cap.kind==table{left}else{center},cap)}
  })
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
        let cap=block(width:w,align(if research{left}else{right},text(size:12pt,[#tr([Продолжение таблицы],[Table]) #num#if en{[, Continued]}])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if cell.y==0 and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          if cell.y==0{align(center,cell)}else{cell}
        })
      }
      f
    }
  }
  set math.equation(numbering:"(1)",supplement:tr([Формула],[Equation]),number-align:right)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{r}
  }
  show math.equation.where(block:true):set block(above:gap,below:gap)
  show footnote.entry:set text(size:10pt)
  let bibtitle=if research{tr([Список использованных источников и литературы],[References])}else{tr([Библиографический список],[Bibliography])}
  let bib()={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      part(bibtitle,s("bib_manual"))
    }else if has(s("bibliography")){
      part(bibtitle,render-bib(s("bibliography"),size:sz,leading:gap,hanging-indent:12.5mm))
    }
  }
  if annotation{
    if has(s("abstract")){s("abstract");parbreak()}
    s("body")
    if has(s("conclusion")){s("conclusion")}
    bib()
  }else{
    let omitted-section-notice={
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Аннотация не включена в этот PDF. Выберите «Русская аннотация» или «Английская аннотация» в настройках экспорта.],[The abstract is not included in this PDF. Select Russian abstract or English abstract in the export options.]))
      }
      if not research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Аннотация не включена в текст работы этого уровня. Сохраните её отдельным документом.],[The abstract is not included in the thesis format for this degree. Keep it as a separate document.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([Содержание],[Contents]),{
        set par(first-line-indent:0pt)
        {outline(title:none,depth:3,indent:12pt);omitted-section-notice}
      },listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if has(s("abbreviations")){part(tr([Обозначения и сокращения],[Abbreviations]),s("abbreviations"))}
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(if research{tr([Выводы и рекомендации],[Conclusions and recommendations])}else{tr([Заключение],[Conclusion])},s("conclusion"))}
    if not research and has(s("ai-report")){part(tr([Аналитический отчет об использовании ИИ],[Analytical report on AI use]),s("ai-report"))}
    bib()
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#tr([Приложение],[Appendix]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
      })
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        context align(if research{center}else{right},[#tr([Приложение],[Appendix]) #app(counter(heading).get().first())])
        centerline(it.body)
      }
      let a=s("appendix")
      let c=if a.has("children"){a.children}else{(a,)}
      if not c.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary material]))}
      a
    }
  }
}
