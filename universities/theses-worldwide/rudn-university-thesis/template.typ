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
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let margin=(left:30mm,right:15mm,top:20mm,bottom:20mm)
  let sz=14pt
  let gap=if referat{3pt}else{10.15pt}
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:"ru",size:sz,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let legal=[Федеральное государственное автономное образовательное учреждение высшего образования]
  let institution=[«Российский университет дружбы народов имени Патриса Лумумбы»]
  let degree-label=if degree=="master"{[магистра]}else{[бакалавра]}
  if not research{
    centerline(strong([Министерство науки и высшего образования Российской Федерации]))
    centerline(strong(legal))
    centerline(strong(upper(institution)))
    v(5mm)
    centerline(strong([Филологический факультет]))
    if has(p("department")){centerline(strong(p("department")))}
    v(7mm)
    if named{
      align(right,block(width:58%,align(right,[
        «Допустить к защите» \
        Заведующий кафедрой \
        #p("director_rank") #p("director") \
        #line(length:40mm,stroke:.5pt) \
        #p("defense_date")
      ])))
    }
    v(1fr)
    centerline(strong([Выпускная квалификационная работа #degree-label]))
    v(5mm)
    centerline([Направление #p("field")])
    v(4mm)
    centerline(strong(upper(meta.title)))
    v(5mm)
    if named{
      centerline([Выполнил(а) студент(ка) #names])
      v(5mm)
      if has(p("group")){[Группа #p("group")];linebreak()}
      if has(p("student_id")){[Студенческий билет № #p("student_id")]}
      v(8mm)
      align(right,block(width:52%,align(right,[
        Руководитель выпускной квалификационной работы \
        #p("supervisor") #p("supervisor_rank") \
        #line(length:47mm,stroke:.5pt) \
        Автор #line(length:40mm,stroke:.5pt)
      ])))
    }
    v(1fr)
    centerline([г. Москва \ #p("year") г.])
    let annotation(a,english:false)={
      pagebreak(weak:true)
      set text(lang:if english{"en"}else{"ru"})
      set par(leading:gap,spacing:gap,first-line-indent:0pt)
      centerline(strong(if english{[Federal State Autonomous Educational Institution of Higher Education \ “Peoples' Friendship University of Russia named after Patrice Lumumba”]}else{[#legal \ #institution]}))
      v(4mm)
      centerline(strong(if english{[ABSTRACT \ final qualification work]}else{[АННОТАЦИЯ \ выпускной квалификационной работы]}))
      if named{centerline(if english{p("name_en",d:names)}else{names})}
      line(length:100%,stroke:.5pt)
      centerline(text(size:10pt,if english{[(Full name)]}else{[(ФИО)]}))
      centerline([#if english{[on the topic:]}else{[на тему:]} #underline(if english{p("title_en")}else{meta.title})])
      v(6mm)
      set par(leading:gap,spacing:gap,justify:true,first-line-indent:(amount:12.5mm,all:true))
      a
      if named{
        v(5mm)
        set par(first-line-indent:0pt,justify:false)
        align(center,grid(columns:(auto,30mm,40mm),column-gutter:4mm,align:center+horizon,
          if english{[Author of the thesis]}else{[Автор ВКР]},
          block(width:100%,{line(length:100%,stroke:.5pt);text(size:8pt,if english{[(signature)]}else{[(подпись)]})}),
          block(width:100%,{line(length:100%,stroke:.5pt);text(size:8pt,if english{[(full name)]}else{[(ФИО)]})})))
      }
    }
    if has(s("abstract")){annotation(s("abstract"))}
    if has(s("abstract-en")){annotation(s("abstract-en"),english:true)}
  }else{
    if not referat{
      centerline(strong([Министерство науки и высшего образования РФ \ #legal]))
      centerline(institution)
      v(.4fr)
    }
    align(right,emph([На правах рукописи]))
    v(.7fr)
    if named{centerline(strong(names))}
    v(8mm)
    centerline(strong(meta.title))
    v(.7fr)
    centerline([Специальность #p("specialty")])
    v(7mm)
    centerline(strong(if referat{[АВТОРЕФЕРАТ]}else{[ДИССЕРТАЦИЯ]}))
    v(4mm)
    centerline([#if referat{[диссертации ]} на соискание ученой степени \ #if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук])
    v(.8fr)
    if named and not referat{
      align(right,block(width:60%,align(right,[
        #if doctor{[Научный консультант:]}else{[Научный руководитель:]} \
        #p("supervisor_rank") \
        #p("supervisor")
      ])))
    }
    v(.7fr)
    centerline([МОСКВА – #p("year")])
  }
  pagebreak(weak:true)
  counter(page).update(2)
  set page(numbering:"1",header:if research and not referat{context align(center,counter(page).display("1"))}else{none},footer:if research and not referat{none}else{context align(center,counter(page).display("1"))})
  set par(leading:gap,spacing:gap,first-line-indent:(amount:12.5mm,all:true),justify:true)
  let heading-num(..nums)={
    let a=nums.pos()
    if a.len()==1{[Глава #a.first().]}else{numbering("1.1",..a)}
  }
  set heading(numbering:if referat{none}else{heading-num})
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and not referat{pagebreak(weak:true)}
    show text:upper
    align(center,it)
  }
  show heading.where(level:2):set block(above:if research or referat{gap}else{2*sz+3*gap},below:if research or referat{gap}else{2*sz+3*gap})
  show heading.where(level:2):it=>align(center,it)
  show heading.where(level:3):it=>align(center,it)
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
  let app(n)=if research{letters.clusters().at(n - 1,default:str(n))}else{str(n)}
  set figure(gap:5pt,numbering:"1")
  
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:[Таблица])
  show figure.where(kind:image):set figure(supplement:[Рисунок])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table or not research{left}else{center},cap))
  show ref: r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      let count=counter(figure.where(kind:e.kind))
      let n=count.at(e.location()).first()
      let rendered=if e.numbering!="1"{[#app(counter(heading).at(e.location()).first()).#n]}else{numbering(e.numbering,n)}
      link(e.location(),if e.kind==table{[табл. #rendered]}else{[рис. #rendered]})
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let c=counter(math.equation).at(e.location()).first()
      let n=if e.numbering!="(1)"{[(#app(counter(heading).at(e.location()).first()).#c)]}else{numbering(e.numbering,c)}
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
        let cap=block(width:w,align(left,text(size:12pt,[Продолжение таблицы #num])))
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
  set math.equation(numbering:"(1)",supplement:[Формула],number-align:right)
  show math.equation.where(block:true):set block(above:sz+gap,below:sz+gap)
  show footnote.entry:set text(size:10pt)
  let bibtitle=if research{[Библиография]}else{[Список использованных источников и литературы]}
  let bib()={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      part(bibtitle,s("bib_manual"))
    }else if has(s("bibliography")){
      part(bibtitle,render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm))
    }
  }
  if referat{
    if named and has(s("abstract-cover-verso")){
      s("abstract-cover-verso")
      pagebreak(weak:true)
    }
    if has(s("introduction")){part([Общая характеристика работы],s("introduction"),listed:false,owned-heading:true)}
    part([Основное содержание работы],s("body"),listed:false,new-page:false)
    if has(s("conclusion")){part([Заключение],s("conclusion"),listed:false,new-page:false)}
    if has(s("publications")){part([Список работ, опубликованных по теме диссертации],s("publications"),listed:false,new-page:false)}
    bib()
    if has(s("abstract")) or has(s("abstract-en")){
      pagebreak(weak:true)
      if has(s("abstract")){
        if named{centerline(strong([#names \ (#p("country"))]))}
        centerline(strong(meta.title))
        s("abstract")
      }
      if has(s("abstract-en")){
        v(8mm)
        set text(lang:"en")
        if named{centerline(strong([#p("name_en") \ (#p("country_en"))]))}
        centerline(strong(p("title_en")))
        s("abstract-en")
      }
    }
  }else{
    let omitted-section-notice={
      if research and (has(s("abstract")) or has(s("abstract-en"))) {
        block(width:100%,above:8pt,below:8pt,[Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.])
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part([Оглавление],{set par(first-line-indent:0pt);{outline(title:none,depth:4,indent:12pt);omitted-section-notice}},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if has(s("abbreviations")){part([Список сокращений и условных обозначений],s("abbreviations"))}
    if has(s("glossary")){part([Словарь терминов],s("glossary"))}
    if has(s("introduction")){part([Введение],s("introduction"),owned-heading:true)}
    if research{s("body")}else{
      show heading.where(level:1):it=>{
        if it.numbering!=none{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        it
      }
      set figure(numbering:n=>[#counter(heading).get().first().#n])
      set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
      s("body")
    }
    if has(s("conclusion")){part([Заключение],s("conclusion"))}
    if named and has(s("abstract-cover-verso")) {block(width:100%,above:6pt,below:6pt,[Оборот титульного листа автореферата не входит в этот PDF. Выберите научную степень и вывод «Автореферат».])}
    if named and has(s("publications")) {block(width:100%,above:6pt,below:6pt,[Список публикаций по теме диссертации выводится в автореферате: выберите научную степень и вывод «Автореферат».])}
    bib()
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[ПРИЛОЖЕНИЕ #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
      })
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context align(right,[ПРИЛОЖЕНИЕ #app(counter(heading).get().first())])
        centerline(it.body)
      }
      set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
      let a=s("appendix")
      let c=if a.has("children"){a.children}else{(a,)}
      if not c.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,[Дополнительные материалы])}
      a
    }
  }
}
