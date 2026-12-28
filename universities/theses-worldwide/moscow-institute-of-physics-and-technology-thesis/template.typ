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
  let en=research and p("document_language")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let margin=(left:if research{25mm}else{30mm},right:if research{10mm}else{15mm},top:20mm,bottom:20mm)
  let sz=if p("body_size")=="12"{12pt}else{14pt}
  let gap=if referat{3pt}else if sz==12pt{8.7pt}else{10.15pt}
  let htgap=if research and not referat{2*sz+3*gap}else{gap}
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:tr("ru","en"),size:sz,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let cover-field(label,value)=[#label #value]
  let university=[Федеральное государственное автономное образовательное учреждение высшего образования \ «Московский физико-технический институт (государственный университет)»]
  let sign(title,value,rank:"")=block(width:100%,align(left,{
    title
    linebreak()
    value
    if has(rank){linebreak();rank}
    linebreak()
    line(length:60mm,stroke:.5pt)
    text(size:10pt,[(подпись)])
  }))
  if not research{
    set text(size:14pt)
    centerline(university)
    centerline(p("research_institute"))
    centerline(p("department"))
    v(6mm)
    cover-field([Направление подготовки / специальность:],p("field"))
    linebreak()
    cover-field([Направленность (профиль) подготовки:],p("programme"))
    v(1fr)
    centerline(strong(upper(meta.title)))
    centerline(if degree=="bachelor"{[(бакалаврская работа)]}else if degree=="specialist"{[(дипломная работа)]}else{[(магистерская диссертация)]})
    v(1fr)
    if named{
      align(right,block(width:61%,{
        sign([Студент:],names)
        v(5mm)
        sign([Научный руководитель:],p("supervisor"),rank:p("supervisor_rank"))
        if has(p("consultant")){
          v(5mm)
          sign([Консультант:],p("consultant"),rank:p("consultant_rank"))
        }
      }))
    }
    v(1fr)
    centerline([Москва #p("year")])
  }else{
    let cover(english,translated:false)={
      let t(a,b)=if english{b}else{a}
      set text(lang:t("ru","en"))
      if not referat{
        centerline(t([Федеральное государственное автономное образовательное учреждение высшего образования \ «Московский физико-технический институт \ (национальный исследовательский университет)» \ (МФТИ, Физтех)],[Federal State Autonomous Educational Institution of Higher Education \ Moscow Institute of Physics and Technology \ (National Research University) \ (MIPT, Phystech)]))
        v(.4fr)
      }
      align(right,emph(t([На правах рукописи],[As a manuscript])))
      v(1fr)
      if named{centerline(strong(if translated{p("author_ru")}else{names}))}
      v(7mm)
      centerline(strong(if translated{p("title_ru")}else{meta.title}))
      v(.7fr)
      centerline([#t([Специальность:],[Specialty:]) #if translated{p("specialty_ru")}else{p("specialty")}])
      v(8mm)
      centerline(strong(if referat{t([Автореферат],[Dissertation abstract])}else{t([Диссертация],[Dissertation])}))
      centerline(t([#if referat{[диссертации ]}на соискание ученой степени \ #if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук],[for the degree of \ #if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]))
      v(.8fr)
      if named and not referat{
        align(right,block(width:64%,align(right,[
          #strong(t([Научный руководитель:],[Scientific supervisor:])) \
          #if translated{p("supervisor_ru")}else{p("supervisor");linebreak();p("supervisor_rank")}
        ])))
      }
      v(.7fr)
      centerline([#if english{if p("city")=="Москва"{[Moscow]}else{p("city")}}else{p("city")} – #p("year")])
    }
    cover(en)
    if en and not referat{
      pagebreak(weak:true)
      cover(false,translated:true)
    }
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if research and not referat{context align(center,counter(page).display("1"))}else{none},footer:if research and not referat{none}else{context align(center,counter(page).display("1"))})
  set par(leading:gap,spacing:gap,first-line-indent:(amount:12.5mm,all:true),justify:true)
  let heading-num(..nums)={
    let a=nums.pos()
    if research and a.len()==1{[#tr([Глава],[Chapter]) #a.first().]}else{numbering("1.1",..a)}
  }
  set heading(numbering:if referat{none}else{heading-num})
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:htgap,below:htgap,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and not referat{pagebreak(weak:true)}
    align(center,it)
  }
  show heading.where(level:2):it=>align(center,it)
  show heading.where(level:3):it=>align(center,it)
  show heading.where(level:4):it=>align(center,it)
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
  set figure(gap:5pt,numbering:"1")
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
      let rendered=if e.numbering!="1"{[#app(counter(heading).at(e.location()).first()).#n]}else{numbering(e.numbering,n)}
      link(e.location(),if e.kind==table{[#tr([Таблица],[Table]) #rendered]}else{[#tr([Рисунок],[Figure]) #rendered]})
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
  set math.equation(numbering:"(1)",supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:sz+gap,below:sz+gap)
  show footnote.entry:set text(size:if research{12pt}else{10pt})
  let bibtitle=if research{tr([Список литературы],[References])}else{[Список использованных источников]}
  let bib()={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      part(bibtitle,s("bib_manual"))
    }else if has(s("bibliography")){
      part(bibtitle,render-bib(s("bibliography"),size:sz,leading:gap,hanging-indent:12.5mm))
    }
  }
  if referat{
    if named and has(s("abstract-cover-verso")){
      s("abstract-cover-verso")
      pagebreak(weak:true)
    }
    if has(s("abstract")){part(tr([Общая характеристика работы],[General description]),s("abstract"),listed:false)}
    part(tr([Основное содержание работы],[Main content]),s("body"),listed:false,new-page:false)
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"),listed:false,new-page:false)}
    if has(s("publications")){part(tr([Работы, опубликованные по теме диссертации],[Publications on the dissertation topic]),s("publications"),listed:false,new-page:false)}
    bib()
  }else{
    if not research and has(s("abstract")){
      part([Аннотация],s("abstract"),listed:false)
    }
    let omitted-section-notice={
      if named and (has(s("abstract-cover-verso")) or has(s("publications"))){block(width:100%,above:8pt,below:8pt,tr([Оборот титульного листа и публикуемые работы выводятся в режиме автореферата кандидатской или докторской диссертации.],[Cover verso and publications belong to the Candidate/Doctor author abstract.]))}
      if not research and (has(s("glossary")) or has(s("illustrations"))){block(width:100%,above:8pt,below:8pt,tr([Отдельный словарь и список иллюстраций предусмотрены в исследовательской диссертации; для других работ поместите сведения в текст или приложение.],[Separate glossary and illustration list are provided in the research dissertation format; for other degrees put the material in the text or appendix.]))}
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(if research{tr([Оглавление],[Contents])}else{[Содержание]},{
        set par(first-line-indent:0pt)
        {outline(title:none,depth:4,indent:12pt);omitted-section-notice}
      },listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if not research and has(s("abbreviations")){part([Обозначения и сокращения],s("abbreviations"))}
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"))}
    if research and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[Abbreviations]),s("abbreviations"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    bib()
    if research and has(s("illustrations")){part(tr([Список иллюстративного материала],[Illustrations]),s("illustrations"))}
    if has(s("appendix")){
      pagebreak(weak:true)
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
