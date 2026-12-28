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
  let en=research and not referat and p("document_language")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let margin=(left:if research{25mm}else{30mm},right:10mm,top:20mm,bottom:20mm)
  let sz=14pt
  let gap=if referat{3pt}else{10.15pt}
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:tr("ru","en"),size:sz,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let org=[Федеральное государственное автономное образовательное учреждение высшего образования \ «Национальный исследовательский ядерный университет «МИФИ» \ (НИЯУ МИФИ)]
  let label=if degree=="bachelor"{[бакалавра]}else if degree=="specialist"{[специалиста]}else{[магистра]}
  let signature-table()=grid(columns:(34%,22%,44%),row-gutter:5mm,column-gutter:1mm,align:left+top,
    [Группа],p("group"),[],
    [Студент],block(width:100%,{line(length:100%,stroke:.5pt);text(size:10pt,[(подпись)])}),names,
    [Руководитель],block(width:100%,{line(length:100%,stroke:.5pt);text(size:10pt,[(подпись)])}),p("supervisor"),
    [Научный консультант],block(width:100%,{line(length:100%,stroke:.5pt);text(size:10pt,[(подпись)])}),p("consultant"))
  if not research{
    centerline(text(size:11pt,[МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ РОССИЙСКОЙ ФЕДЕРАЦИИ]))
    centerline(text(size:11pt,org))
    line(length:100%,stroke:.7pt)
    v(12mm)
    centerline(strong([Институт интеллектуальных кибернетических систем]))
    v(7mm)
    centerline(strong([Кафедра кибернетики (№ 22)]))
    v(7mm)
    centerline([Направление подготовки #p("field")])
    if has(p("udc")){align(right,[УДК #p("udc")])}
    v(4mm)
    centerline(text(size:16pt,weight:"bold",[Пояснительная записка]))
    centerline([к ВКР #label на тему:])
    v(6mm)
    centerline(strong(meta.title))
    line(length:100%,stroke:.5pt)
    v(6mm)
    if named{signature-table()}
    v(1fr)
    if named{
      grid(columns:(1fr,1fr),column-gutter:4mm,align:left+top,
        [Оценка руководителя #p("grade_supervisor")],[Оценка комиссии #p("grade_committee")])
    }
    v(1fr)
    centerline([Москва #p("year")])
    if named{
      pagebreak(weak:true)
      centerline(strong([ЛИСТ СОГЛАСОВАНИЯ]))
      v(8mm)
      centerline(strong(meta.title))
      v(10mm)
      signature-table()
      v(8mm)
      grid(columns:(1fr,1fr),column-gutter:6mm,align:left+top,
        [Заведующий кафедрой],block(width:100%,{p("director");line(length:100%,stroke:.5pt)}))
      if has(s("signature-sheet")){v(10mm);s("signature-sheet")}
    }
    if has(s("assignment")){pagebreak(weak:true);centerline(strong([ЗАДАНИЕ]));v(8mm);s("assignment")}
  }else{
    centerline(tr(org,[Federal State Autonomous Educational Institution of Higher Education \ National Research Nuclear University MEPhI]))
    v(.5fr)
    if not referat{align(right,emph(tr([На правах рукописи],[As a manuscript])))}
    v(.8fr)
    if named{centerline(strong(names))}
    v(8mm)
    centerline(strong(meta.title))
    v(.8fr)
    centerline([#tr([Специальность],[Specialty]) #p("specialty")])
    v(10mm)
    if referat{centerline(strong([Автореферат]))}
    centerline([#if referat{[диссертации на соискание ученой степени]}else{tr([Диссертация на соискание ученой степени],[Dissertation for the degree of])} \ #if en{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]}])
    v(.7fr)
    if named{
      centerline([#if doctor{tr([Научный консультант],[Scientific consultant])}else{tr([Научный руководитель],[Scientific supervisor])} \ #p("supervisor_rank") #p("supervisor")])
    }
    v(.8fr)
    centerline([#tr([Москва],[Moscow]) – #p("year")])
  }
  pagebreak(weak:true)
  if not research{counter(page).update(2)}
  set page(numbering:"1",header:if research{context align(center,counter(page).display("1"))}else{none},footer:if research{none}else{context align(center,counter(page).display("1"))})
  set par(leading:gap,spacing:gap,first-line-indent:(amount:12.5mm,all:true),justify:true)
  let heading-num(..nums)={
    let a=nums.pos()
    if research and a.len()==1{[#tr([ГЛАВА],[CHAPTER]) #a.first()]}else{numbering("1.1",..a)}
  }
  set heading(numbering:if referat{none}else{heading-num})
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and not referat{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    show text:upper
    align(center,it)
  }
  show heading.where(level:2):it=>align(center,it)
  show heading.where(level:3):it=>pad(left:12.5mm,it)
  show heading.where(level:4):it=>pad(left:12.5mm,it)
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
  let app(n)=if en{numbering("A",n)}else{letters.clusters().at(n - 1,default:str(n))}
  set figure(gap:5pt,numbering:if referat{"1"}else{n=>[#counter(heading).get().first().#n]})
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  show ref: r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      let count=counter(figure.where(kind:e.kind))
      let n=count.at(e.location()).first()
      let rendered=if e.numbering=="1"{numbering(e.numbering,n)}else{
        let ch=counter(heading).at(e.location()).first()
        let is-app=state("mephi-appendix",false).at(e.location())
        [#if is-app{app(ch)}else{str(ch)}.#n]
      }
      link(e.location(),if e.kind==table{[#tr([Таблица],[Table]) #rendered]}else{[#tr([Рисунок],[Figure]) #rendered]})
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let c=counter(math.equation).at(e.location()).first()
      let n=if e.numbering=="(1)"{numbering(e.numbering,c)}else{
        let ch=counter(heading).at(e.location()).first()
        let is-app=state("mephi-appendix",false).at(e.location())
        [(#if is-app{app(ch)}else{str(ch)}.#c)]
      }
      link(e.location(),n)
    }else{r}
  }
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
          if cell.y==0{align(center,cell)}else{cell}
        })
      }
      f
    }
  }
  set math.equation(numbering:if referat{"(1)"}else{n=>[(#counter(heading).get().first().#n)]},supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:sz+gap,below:sz+gap)
  show footnote.entry:set text(size:if research{12pt}else{10pt})
  let bibtitle=if research{tr([Список литературы],[References])}else{[Список литературы]}
  let bib()={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      part(bibtitle,s("bib_manual"))
    }else if has(s("bibliography")){
      part(bibtitle,render-bib(s("bibliography"),size:sz,leading:gap,hanging-indent:12.5mm))
    }
  }
  if referat{
    if named and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
    if has(s("abstract")){part([Введение],s("abstract"),listed:false)}
    part([Основное содержание работы],s("body"),listed:false,new-page:false)
    if has(s("conclusion")){part([Основные результаты работы],s("conclusion"),listed:false,new-page:false)}
    if has(s("publications")){part([Основные публикации по теме диссертации],s("publications"),listed:false,new-page:false)}
    bib()
  }else{
    if not research and has(s("abstract")){
      part([Реферат],{
        if has(meta.keywords){upper(meta.keywords);parbreak()}
        s("abstract")
      },listed:false)
    }
    let omitted-section-notice={
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([Оглавление],[Contents]),{
        set par(first-line-indent:0pt)
        {outline(title:none,depth:3,indent:12pt);omitted-section-notice}
      },listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if not research and has(s("abbreviations")){part([Перечень сокращений],s("abbreviations"))}
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"))}
    if research and has(s("abbreviations")){part(tr([Перечень используемых сокращений],[Abbreviations]),s("abbreviations"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    if not research and has(s("glossary")) {block(width:100%,above:6pt,below:6pt,tr([Словарь терминов включается в диссертацию на степень кандидата или доктора наук. Выберите соответствующую степень.],[The glossary is included in a Candidate or Doctor of Sciences dissertation. Select the applicable degree.]))}
    if not research and has(s("illustrations")) {block(width:100%,above:6pt,below:6pt,tr([Список иллюстративного материала включается в научную диссертацию. Выберите соответствующую степень.],[The list of illustrations is included in a research dissertation. Select the applicable degree.]))}
    if named and has(s("abstract-cover-verso")) {block(width:100%,above:6pt,below:6pt,tr([Оборот титульного листа автореферата не входит в этот PDF. Выберите научную степень и вывод «Автореферат».],[The reverse of the abstract title page is not included in this PDF. Select a research degree and Author’s abstract output.]))}
    if named and has(s("publications")) {block(width:100%,above:6pt,below:6pt,tr([Список публикаций по теме диссертации выводится в автореферате: выберите научную степень и вывод «Автореферат».],[The list of publications is included in the author’s abstract. Select a research degree and Author’s abstract output.]))}
    bib()
    if research and has(s("illustrations")){part(tr([Список иллюстративного материала],[Illustrations]),s("illustrations"))}
    if has(s("appendix")){
      pagebreak(weak:true)
      state("mephi-appendix",false).update(true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
      })
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context centerline([#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #app(counter(heading).get().first())])
        centerline(it.body)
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
