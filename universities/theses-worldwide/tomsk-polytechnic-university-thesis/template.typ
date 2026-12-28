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
  let margin=(left:if research{25mm}else{30mm},right:if research{10mm}else{15mm},top:20mm,bottom:20mm)
  let size=if not research and p("body_size",d:"14")=="12"{12pt}else{14pt}
  let gap=if size==12pt{8.7pt}else{10.15pt}
  let title-gap=gap
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:size,lang:tr("ru","en"),fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  let centerline(x)=block(width:100%,align(center,x))
  let org=[Федеральное государственное автономное образовательное учреждение высшего образования «Национальный исследовательский Томский политехнический университет»]
  let front()=centerline(text(size:16pt,weight:"bold",[ТОМСКИЙ ПОЛИТЕХНИЧЕСКИЙ УНИВЕРСИТЕТ]))
  let field(label,value)=grid(columns:(auto,1fr),column-gutter:4pt,align:left+top,label,block(width:100%,{value;line(length:100%,stroke:.4pt)}))
  let role-grid(title,person,position,rank)={
    block(width:100%,above:3pt,below:3pt,{
      title
      grid(columns:(25%,29%,22%,12%,12%),stroke:.4pt,inset:(left:2pt,right:2pt,top:1pt,bottom:6pt),align:left+top,
        ..([Должность],[ФИО],[Ученая степень, звание],[Подпись],[Дата]).map(x=>text(size:9pt,align(center,x))),
        position,person,rank,[],[])
    })
  }
  if not research{
    set text(size:11pt)
    front()
    v(5mm)
    field([Школа],p("research_institute"))
    field([Направление подготовки],p("field"))
    field([ООП/ОПОП],p("programme"))
    field([Отделение школы (НОЦ)],p("department"))
    v(4mm)
    centerline(strong(if degree=="bachelor"{[ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА БАКАЛАВРА]}else if degree=="specialist"{[ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА СПЕЦИАЛИСТА]}else{[ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА МАГИСТРАНТА]}))
    grid(columns:(1fr,),stroke:.4pt,inset:(left:3pt,right:3pt,top:2pt,bottom:7pt),align:left+top,align(center,text(size:9pt,[Тема работы])),meta.title)
    block(width:100%,[УДК #p("udc")])
    if named{
      [Обучающийся]
      grid(columns:(20%,50%,15%,15%),stroke:.4pt,align:left+top,inset:(left:2pt,right:2pt,top:1pt,bottom:6pt),
        ..([Группа],[ФИО],[Подпись],[Дата]).map(x=>text(size:9pt,align(center,x))),
        p("group"),names.join(", "),[],[])
      role-grid([Руководитель ВКР],p("supervisor"),p("supervisor_position"),p("supervisor_rank"))
      if has(p("consultant")){role-grid([Консультант (при наличии)],p("consultant"),[],p("consultant_rank"))}
      centerline(strong([КОНСУЛЬТАНТЫ ПО РАЗДЕЛАМ:]))
      role-grid([По разделу «Финансовый менеджмент, ресурсоэффективность и ресурсосбережение»],p("finance_consultant"),[],p("finance_rank"))
      role-grid([По разделу «Социальная ответственность»],p("social_consultant"),[],p("social_rank"))
      if has(p("norm_controller")){role-grid([Нормоконтроль (при наличии)],p("norm_controller"),[],p("norm_rank"))}
      centerline(strong([ДОПУСТИТЬ К ЗАЩИТЕ:]))
      role-grid([Руководитель ООП/ОПОП],p("approval"),p("approval_position"),p("approval_rank"))
    }
    v(1fr)
    centerline([Томск – #p("year") г.])
    v(12mm)
  }else{
    let cover(english,extra:false)={
      let t(a,b)=if english{b}else{a}
      set text(lang:t("ru","en"))
      if referat{
        centerline(text(font:latin-sans,weight:"bold",t([ТОМСКИЙ ПОЛИТЕХНИЧЕСКИЙ УНИВЕРСИТЕТ],[TOMSK POLYTECHNIC UNIVERSITY])))
      }else{
        centerline(strong(if extra{if has(p("institution_ru")){p("institution_ru")}else{org}}else if has(p("research_organization")){p("research_organization")}else{t(org,[National Research Tomsk Polytechnic University])}))
        if not extra and has(p("research_institute")){centerline(p("research_institute"))}
      }
      v(.5fr)
      align(right,emph(t([На правах рукописи],[As a manuscript])))
      v(.8fr)
      if named{centerline(strong(if extra{p("author_ru")}else{names.join(", ")}))}
      v(.5fr)
      centerline(strong(upper(if extra{p("title_ru")}else{meta.title})))
      v(.5fr)
      if referat{
        centerline(t([АВТОРЕФЕРАТ],[DISSERTATION ABSTRACT]))
        centerline(t([диссертации на соискание ученой степени],[of a dissertation for the degree of]))
      }else{
        centerline(if extra{p("specialty_ru")}else{p("specialty")})
        centerline(t([Диссертация на соискание ученой степени],[Dissertation for the degree of]))
      }
      centerline(if english{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]})
      if referat{v(8mm);centerline(p("specialty"))}
      v(.65fr)
      if not referat and named and has(p("supervisor")){
        align(right,block(width:65%,align(right,[
          #strong(if doctor{t([Научный консультант:],[Scientific consultant:])}else{t([Научный руководитель:],[Scientific supervisor:])}) \
          #if extra{p("supervisor_ru")}else{p("supervisor_rank");linebreak();p("supervisor")}
        ])))
      }
      v(.5fr)
      centerline([#if english and p("city")=="Томск"{[Tomsk]}else{p("city")} – #p("year")])
    }
    cover(en)
    if en and not referat{pagebreak(weak:true);cover(false,extra:true)}
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if research and not referat{context align(center,counter(page).display("1"))}else{none},footer:if research and not referat{none}else{context align(center,counter(page).display("1"))})
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:12.5mm)
  set heading(numbering:if referat{none}else{"1.1"})
  show heading:set text(size:size,weight:"bold",hyphenate:false)
  show heading:set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  show heading:set block(above:title-gap,below:title-gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and not referat{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    if research or h.numbering==none{align(center,h)}else{pad(left:12.5mm,h)}
  }
  show heading.where(level:2):h=>if research{align(center,h)}else{pad(left:12.5mm,h)}
  show heading.where(level:3):h=>if research{align(center,h)}else{pad(left:12.5mm,h)}
  show heading.where(level:4):h=>if research{align(center,h)}else{pad(left:12.5mm,h)}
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
  let chapter-num(n)={
    let ch=counter(heading).get().first()
    if ch==0{str(n)}else{[#ch.#n]}
  }
  set figure(gap:5pt,numbering:if referat{"1"}else{chapter-num})
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:12pt,weight:"regular")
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
      let key=("tpu-table-end",f.location())
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let cont=cell.y==0 and here().page()>f.location().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let end=query(metadata).find(m=>m.value==key)
        let final=end!=none and end.location().page()==here().page()
        let word=if final and research{tr([Окончание таблицы],[End of Table])}else{tr([Продолжение таблицы],[Continuation of Table])}
        let cap=block(width:w,align(left,text(size:12pt,[#word #num])))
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
      metadata(key)
    }
  }
  set math.equation(numbering:if referat{"(1)"}else{n=>[(#chapter-num(n))]},supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:gap,below:gap)
  show footnote.entry:set text(size:if size==14pt{12pt}else{10pt})
  let bib-title=tr(if research{[Список литературы]}else{[Список используемых источников]},[REFERENCES])
  let bib()={
    if has(s("bibliography")){part(bib-title,render-bib(s("bibliography"),size:size,leading:gap,hanging-indent:12.5mm))}
    else if has(s("bib_manual")){part(bib-title,s("bib_manual"))}
  }
  if referat{
    if named and (has(s("abstract-cover-verso")) or has(s("referat-qr"))){
      s("abstract-cover-verso")
      if has(s("referat-qr")){align(left,s("referat-qr"))}
      pagebreak(weak:true)
    }
    if has(s("abstract")){part(tr([Общая характеристика работы],[General description]),s("abstract"),listed:false)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"),listed:false)}
    if has(s("publications")){part(tr([Список работ, опубликованных автором],[List of author's publications]),s("publications"),listed:false)}
    bib()
  }else{
    if not research{
      if has(s("learning-outcomes")){part([ПЛАНИРУЕМЫЕ РЕЗУЛЬТАТЫ ОСВОЕНИЯ ООП/ОПОП],s("learning-outcomes"),listed:false)}
      if has(s("assignment")){part([ЗАДАНИЕ НА ВЫПОЛНЕНИЕ ВКР],{
        if named{grid(columns:(20%,80%),stroke:.4pt,inset:(left:3pt,right:3pt,top:2pt,bottom:7pt),align:left+top,[Группа],[ФИО],p("group"),names.join(", "))}
        block(width:100%,[Тема работы: #meta.title])
        s("assignment")
      },listed:false)}
      if has(s("calendar-plan")){part([КАЛЕНДАРНЫЙ РЕЙТИНГ-ПЛАН],s("calendar-plan"),listed:false)}
      if has(s("group-contributions")){part([Описание работ, выполненных совместно всеми участниками групповой ВКР],s("group-contributions"),listed:false)}
      if has(s("abstract")){part([РЕФЕРАТ],{if has(p("abstract_counts")){[Выпускная квалификационная работа #p("abstract_counts")];parbreak()};if has(meta.keywords){[Ключевые слова: #meta.keywords];parbreak()};s("abstract")},listed:false)}
    }
    let omitted-section-notice={
      if named and (has(s("abstract-cover-verso")) or has(s("referat-qr"))){block(width:100%,above:8pt,below:8pt,tr([Оборот титульного листа и QR-код выводятся в автореферате кандидатской или докторской диссертации.],[The cover verso and QR code are printed in the Candidate/Doctor author abstract.]))}
      if not research and has(s("illustrations")){block(width:100%,above:8pt,below:8pt,tr([Отдельный список иллюстраций предусмотрен в исследовательской диссертации; для других работ разместите сведения в тексте или приложении.],[A separate illustration list is provided in research dissertations; for other degrees put necessary material in the text or appendix.]))}
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr(if research{[Оглавление]}else{[Содержание]},[CONTENTS]),{outline(title:none,depth:4,indent:12pt);omitted-section-notice},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if has(s("introduction")){part(tr(if research{[Введение]}else{[ВВЕДЕНИЕ]},[INTRODUCTION]),s("introduction"),owned-heading:true)}
    if not research and has(s("glossary")){part([Определения],s("glossary"))}
    if not research and has(s("abbreviations")){part([Обозначения, сокращения],s("abbreviations"))}
    s("body")
    if not research and has(s("finance-assignment")){part([ЗАДАНИЕ К РАЗДЕЛУ «ФИНАНСОВЫЙ МЕНЕДЖМЕНТ, РЕСУРСОЭФФЕКТИВНОСТЬ И РЕСУРСОСБЕРЕЖЕНИЕ»],s("finance-assignment"),listed:false)}
    if not research and has(s("finance")){heading(level:1,[Финансовый менеджмент, ресурсоэффективность и ресурсосбережение]);s("finance")}
    if not research and has(s("social-assignment")){part([ЗАДАНИЕ К РАЗДЕЛУ «СОЦИАЛЬНАЯ ОТВЕТСТВЕННОСТЬ»],s("social-assignment"),listed:false)}
    if not research and has(s("social")){heading(level:1,[Социальная ответственность]);s("social")}
    if has(s("conclusion")){part(tr(if research{[Заключение]}else{[ЗАКЛЮЧЕНИЕ]},[CONCLUSION]),s("conclusion"))}
    if research and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[List of abbreviations]),s("abbreviations"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    if not research and has(s("publications")){part([Список публикаций],s("publications"))}
    bib()
    if research and has(s("illustrations")){part(tr([Список иллюстраций и таблиц],[List of illustrations and tables]),s("illustrations"))}
    if has(s("appendix")) or (not research and has(s("foreign-section"))){
      pagebreak(weak:true)
      set text(size:12pt) if research
      show heading:set text(size:if research{12pt}else{size})
      counter(heading).update(0)
      let letters=if en{"ABCDEFGHJKLMNPQRSTUVWXYZ"}else{"АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"}
      let app(n)=letters.clusters().at(n - 1,default:str(n))
      set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{[#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}})
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context centerline([#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #app(counter(heading).get().first())])
        centerline(h.body)
      }
      show figure.where(kind:table):set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
      show figure.where(kind:image):set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
      if not research and has(s("foreign-section")){
        heading(level:1,if has(p("foreign_title")){p("foreign_title")}else{[Раздел на иностранном языке]})
        v(1fr)
        centerline(if has(p("foreign_title")){p("foreign_title")}else{[Раздел на иностранном языке]})
        v(1fr)
        if named{
          [Обучающийся]
          grid(columns:(20%,50%,15%,15%),stroke:.4pt,align:left+top,inset:(left:3pt,right:3pt,top:2pt,bottom:7pt),
            ..([Группа],[ФИО],[Подпись],[Дата]).map(x=>align(center,x)),p("group"),names.join(", "),[],[])
          role-grid([Консультант школы отделения (НОЦ)],p("foreign_consultant"),[],p("foreign_rank"))
          role-grid([Консультант – лингвист отделения (НОЦ) школы],p("linguist"),[],p("linguist_rank"))
        }
        pagebreak(weak:true)
        s("foreign-section")
      }
      let a=s("appendix")
      let children=if not has(a){()}else if a.has("children"){a.children}else{(a,)}
      if has(a) and not children.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary materials]))}
      if has(a){a}
    }
  }
}
