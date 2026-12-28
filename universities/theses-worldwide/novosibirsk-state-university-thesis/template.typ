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
  let annotation=not research and p("output")=="annotation"
  let referat=research and p("output")=="referat"
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let margin=(left:if research{25mm}else{30mm},right:10mm,top:20mm,bottom:20mm)
  let sz=if research{14pt}else{12pt}
  let gap=if referat{3pt}else if research{10.15pt}else{8.7pt}
  set document(title:meta.title,author:authors,keywords:meta.keywords_list)
  set text(font:latin-serif,lang:"ru",size:sz,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let ministry=[МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ РОССИЙСКОЙ ФЕДЕРАЦИИ]
  let university=[ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ \ «НОВОСИБИРСКИЙ НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ» \ (НОВОСИБИРСКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ, НГУ)]
  let field(label,value)=grid(columns:(auto,1fr),column-gutter:3pt,align:left+top,label,block(width:100%,{value;line(length:100%,stroke:.5pt)}))
  let signature(title,rank,person)=block(width:100%,{
    strong(title)
    linebreak()
    rank
    linebreak()
    person
    linebreak()
    line(length:45mm,stroke:.4pt)
    text(size:9pt,[(Фамилия, И. О.) / (подпись, МП)])
    linebreak()
    p("signature")
  })
  if annotation{
    centerline(strong([АННОТАЦИЯ]))
    v(gap)
    if named{centerline(names)}
    centerline(strong(meta.title))
    v(gap)
    set par(first-line-indent:(amount:12.5mm,all:true),leading:gap,spacing:gap,justify:true)
    if has(s("abstract")){s("abstract")}else{s("body")}
    if has(meta.keywords){parbreak();[Ключевые слова: #meta.keywords]}
    return
  }
  if not research{
    centerline(ministry)
    centerline(university)
    v(9mm)
    field([Факультет], [экономический])
    field([Кафедра],p("department"))
    field([Направление подготовки],p("field"))
    if degree=="master"{field([Магистерская программа:],p("programme"))}
    v(12mm)
    centerline(strong([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА #if degree=="master"{[МАГИСТРА]}else{[БАКАЛАВРА]}]))
    v(4mm)
    centerline(names)
    line(length:100%,stroke:.5pt)
    centerline(text(size:9pt,[(Фамилия, Имя, Отчество автора)]))
    v(8mm)
    field([Тема работы],meta.title)
    v(4mm)
    line(length:100%,stroke:.5pt)
    v(4mm)
    line(length:100%,stroke:.5pt)
    v(12mm)
    if named{
      grid(columns:(1fr,1fr),column-gutter:18mm,align:left+top,
        signature([«К защите допущен» \ Заведующий кафедрой,],p("director_rank"),p("director")),
        signature([Научный руководитель],p("supervisor_rank"),p("supervisor")))
      v(8mm)
      align(right,[Дата защиты: #p("defense_date")])
    }
    v(1fr)
    centerline([Новосибирск \ #p("year")])
  }else{
    if not referat{
      centerline(text(size:12pt,[
        Министерство науки и высшего образования Российской Федерации \
        Федеральное государственное автономное образовательное учреждение высшего образования \
        «Новосибирский национальный исследовательский государственный университет» \
        (Новосибирский государственный университет, НГУ)
      ]))
      v(.5fr)
    }
    align(right,emph([На правах рукописи]))
    if named{align(right,line(length:35mm,stroke:.4pt))}
    v(.9fr)
    if named{centerline(strong(names))}
    v(8mm)
    centerline(strong(upper(meta.title)))
    v(.8fr)
    if referat{centerline([Автореферат])}
    centerline([#if referat{[диссертации]}else{[Диссертация]} на соискание учёной степени \ #if doctor{[доктора]}else{[кандидата]} #p("science_branch",d:"экономических") наук])
    v(8mm)
    centerline([Научная специальность #p("specialty")])
    v(.65fr)
    if named and not referat{
      align(right,block(width:60%,align(right,{
        if doctor{[Научный консультант:]}else{[Научный руководитель:]}
        linebreak()
        p("supervisor_rank")
        linebreak()
        p("supervisor")
        if has(p("consultant")){linebreak();[Консультант: #p("consultant")]}
      })))
    }
    v(.8fr)
    centerline([Новосибирск — #p("year")])
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if research and not referat{context align(center,counter(page).display("1"))}else{none},footer:if research and not referat{none}else{context align(center,counter(page).display("1"))})
  set par(leading:gap,spacing:gap,first-line-indent:(amount:12.5mm,all:true),justify:true)
  let heading-num(..nums)={
    let n=nums.pos()
    if not research{numbering("1.1",..n)}
    else if n.len()==1{[Глава #numbering("I",n.first()).]}
    else if n.len()==2{[§ #n.last().]}
    else{[#n.last().]}
  }
  set heading(numbering:if referat{none}else{heading-num})
  show heading:set text(size:sz,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and not referat{pagebreak(weak:true)}
    if not research{show text:upper;align(center,it)}else{align(center,it)}
  }
  show heading.where(level:2):it=>if research{align(center,it)}else{pad(left:12.5mm,it)}
  show heading.where(level:3):it=>if research{align(center,it)}else{pad(left:12.5mm,it)}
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
  let app(n)=letters.clusters().at(n - 1,default:str(n))
  set figure(gap:5pt,numbering:"1")
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:[Таблица])
  show figure.where(kind:image):set figure(supplement:[Рисунок])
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
  show footnote.entry:set text(size:if research{12pt}else{10pt})
  let bibtitle=[Список использованной литературы]
  let bib() ={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      part(bibtitle,s("bib_manual"))
    }else if has(s("bibliography")){
      part(bibtitle,render-bib(s("bibliography"),size:sz,leading:gap,hanging-indent:12.5mm))
    }
  }
  if referat{
    if named and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
    if has(s("abstract")){part([Общая характеристика работы],s("abstract"),listed:false)}
    part([Содержание работы],s("body"),listed:false,new-page:false)
    if has(s("conclusion")){part([Заключение],s("conclusion"),listed:false,new-page:false)}
    if has(s("publications")){part([Работы, опубликованные автором по теме диссертации],s("publications"),listed:false)}
    bib()
  }else{
    let omitted-section-notice={
      if named and (has(s("abstract-cover-verso")) or has(s("publications"))){block(width:100%,above:8pt,below:8pt,[Оборот титульного листа и список работ выводятся в режиме автореферата кандидатской или докторской диссертации.])}
      if not research and (has(s("research-sources")) or has(s("glossary")) or has(s("illustrations")) or has(s("abbreviations"))){block(width:100%,above:8pt,below:8pt,[Отдельные списки источников, терминов, иллюстраций и сокращений предусмотрены в исследовательской диссертации. Для других работ поместите сведения в текст или приложение.])}
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,[Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.])
      }
      if not research and (has(s("abstract")) or meta.keywords_list.len()>0) {
        block(width:100%,above:8pt,below:8pt,[Аннотация и ключевые слова выводятся отдельным PDF. Выберите «Аннотация» в настройках экспорта для отдельного файла.])
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part([Оглавление],{set par(first-line-indent:0pt);{outline(title:none,depth:4,indent:12pt);omitted-section-notice}},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if has(s("introduction")){part([Введение],s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part([Заключение],s("conclusion"))}
    if research and has(s("research-sources")){part([Список источников],s("research-sources"))}
    if research and has(s("glossary")){part([Словари],s("glossary"))}
    bib()
    if research and has(s("illustrations")){part([Список иллюстративного материала],s("illustrations"))}
    if research and has(s("abbreviations")){part([Список сокращений и условных обозначений],s("abbreviations"))}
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
        context centerline([ПРИЛОЖЕНИЕ #app(counter(heading).get().first())])
        centerline(it.body)
      }
      show figure.where(kind:table):set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
      show figure.where(kind:image):set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
      let a=s("appendix")
      let c=if a.has("children"){a.children}else{(a,)}
      if not c.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,[Дополнительные материалы])}
      a
    }
  }
}
