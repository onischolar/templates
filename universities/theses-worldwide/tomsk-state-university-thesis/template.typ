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
  let title-gap=if research{20.5pt}else{gap}
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:size,fill:black,lang:tr("ru","en"),top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:4pt,spacing:4pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let institution=[НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ \ ТОМСКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ (НИ ТГУ)]
  let institution-full=[Федеральное государственное автономное образовательное учреждение высшего образования \ «Национальный исследовательский Томский государственный университет»]
  let front()={
    centerline([Министерство науки и высшего образования Российской Федерации])
    centerline(institution)
    centerline(p("research_institute"))
  }
  let signed(role,rank,name)={
    block(width:67mm,align(left,{
      role
      linebreak()
      if has(rank){rank;linebreak()}
      grid(columns:(22mm,1fr),align:left+bottom,column-gutter:3pt,
        block(width:100%,{line(length:100%,stroke:.4pt);align(center,text(size:10pt,[подпись]))}),name)
      [«\_\_\_» \_\_\_\_\_\_\_\_\_\_\_\_\_\_ 20\_\_ г.]
    }))
  }
  if not research{
    set text(size:12pt)
    front()
    v(8mm)
    if named{align(right,signed([ДОПУСТИТЬ К ЗАЩИТЕ В ГЭК \ Руководитель ООП],p("approval_rank"),p("approval")))}
    v(1fr)
    centerline(if degree=="bachelor"{[ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА БАКАЛАВРА]}else if degree=="specialist"{[ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА СПЕЦИАЛИСТА \ (ДИПЛОМНАЯ РАБОТА)]}else{[ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА МАГИСТРА \ (МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ)]})
    v(6mm)
    centerline(upper(meta.title))
    v(5mm)
    centerline([#if degree=="specialist"{[по специальности]}else{[по направлению подготовки]} #p("field")])
    if has(p("programme")){centerline([#if degree=="specialist"{[специализация]}else{[направленность (профиль)]} «#p("programme")»])}
    v(5mm)
    if named{centerline(names.join(", "))}
    v(.55fr)
    if named{
      align(right,signed([Руководитель ВКР],p("supervisor_rank"),p("supervisor")))
      v(10mm)
      align(right,signed([Автор работы \ студент группы № #p("group")],[],names.join(", ")))
    }
    v(.8fr)
    centerline([Томск – #p("year")])
  }else{
    let cover(english,extra:false)={
    let tr(a,b)=if english{b}else{a}
    set text(lang:tr("ru","en"))
    if not referat{centerline(tr(institution-full,[National Research Tomsk State University]));if has(p("research_institute")){centerline(if extra{p("institution_ru")}else{p("research_institute")})}}
    v(.5fr)
    align(right,tr([На правах рукописи],[As a manuscript]))
    v(.6fr)
    if named{centerline(if referat{strong(names.join(", "))}else{if extra{p("author_ru")}else{names.join(", ")}})}
    v(.5fr)
    centerline(if referat{strong(upper(if extra{p("title_ru")}else{meta.title}))}else{upper(if extra{p("title_ru")}else{meta.title})})
    v(.5fr)
    centerline(if extra{p("specialty_ru")}else{p("specialty")})
    v(.5fr)
    centerline(if referat{tr([Автореферат],[Dissertation abstract])}else{tr([Диссертация],[Dissertation])})
    centerline(tr([на соискание ученой степени],[for the degree of]))
    centerline(if english{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]})
    v(.6fr)
    if not referat and named and has(p("supervisor")){
      align(left,block(width:72%,[
        #if doctor{tr([Научный консультант],[Scientific consultant])}else{tr([Научный руководитель],[Scientific supervisor])} \
         #if not extra{p("supervisor_rank")} \
         #if extra{p("supervisor_ru")}else{p("supervisor")}
      ]))
    }
    v(.5fr)
    centerline([#tr([Томск],[Tomsk]) – #p("year")])
    }
    cover(en)
    if en and not referat{pagebreak(weak:true);cover(false,extra:true)}
  }
  pagebreak(weak:true)
  if not research{
    if has(s("assignment")){
      set text(size:12pt)
      front()
      if named{align(right,signed([УТВЕРЖДАЮ \ Руководитель ООП],p("approval_rank"),p("approval")))}
      v(4mm)
      centerline([ЗАДАНИЕ])
      centerline([по выполнению выпускной квалификационной работы #if degree=="master"{[магистра]}else if degree=="specialist"{[специалиста]}else{[бакалавра]}])
      if named{centerline(names.join(", "))}
      [по направлению подготовки #p("field"), #p("programme")]
      parbreak()
      [1 Тема выпускной квалификационной работы]
      parbreak()
      meta.title
      parbreak()
      s("assignment")
      if named{
        v(5mm)
        grid(columns:(1fr,1fr),align:left+top,column-gutter:5mm,
          signed([Руководитель выпускной квалификационной работы],p("supervisor_rank"),p("supervisor")),
          signed([Задание принял к исполнению],[],names.join(", ")))
      }
      pagebreak(weak:true)
    }
    if has(s("abstract")){
      centerline(strong([АННОТАЦИЯ]))
      set par(first-line-indent:12.5mm,leading:gap,spacing:gap,justify:true)
      v(gap)
      s("abstract")
      if has(meta.keywords){parbreak();[Ключевые слова: #meta.keywords]}
      pagebreak(weak:true)
    }
    counter(page).update(2)
  }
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
      let key=("tsu-table-end",f.location())
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let cont=cell.y==0 and here().page()>f.location().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let end=query(metadata).find(m=>m.value==key)
        let final=end!=none and end.location().page()==here().page()
        let word=if final{tr([Окончание таблицы],[End of Table])}else{tr([Продолжение таблицы],[Continuation of Table])}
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
  let bib-title=tr(if research{[Список литературы]}else{[СПИСОК ИСПОЛЬЗОВАННОЙ ЛИТЕРАТУРЫ]},[REFERENCES])
  let bib()={
    if has(s("bibliography")){part(bib-title,render-bib(s("bibliography"),size:size,leading:gap,hanging-indent:12.5mm))}
    else if has(s("bib_manual")){part(bib-title,s("bib_manual"))}
  }
  if referat{
    if named and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
    if has(s("abstract")){part(tr([Общая характеристика работы],[General description]),s("abstract"),listed:false)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"),listed:false)}
    if has(s("publications")){part(tr([Список работ, опубликованных автором],[List of author's publications]),s("publications"),listed:false)}
    bib()
  }else{
    let omitted-section-notice={
      if named and (has(s("abstract-cover-verso")) or has(s("publications"))){block(width:100%,above:8pt,below:8pt,tr([Оборот титульного листа и список работ выводятся в автореферате кандидатской или докторской диссертации.],[The cover verso and list of publications are printed in the Candidate/Doctor author abstract.]))}
      if not research and has(s("illustrations")){block(width:100%,above:8pt,below:8pt,tr([Отдельный список иллюстраций предусмотрен в исследовательской диссертации; для других работ разместите сведения в тексте или приложении.],[A separate illustration list is provided in research dissertations; for other degrees put necessary material in the text or appendix.]))}
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr(if research{[Оглавление]}else{[ОГЛАВЛЕНИЕ]},[CONTENTS]),{outline(title:none,depth:4,indent:12pt);omitted-section-notice},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if not research and has(s("glossary")){part([ПЕРЕЧЕНЬ ТЕРМИНОВ],s("glossary"))}
    if not research and has(s("abbreviations")){part([ПЕРЕЧЕНЬ УСЛОВНЫХ ОБОЗНАЧЕНИЙ],s("abbreviations"))}
    if has(s("introduction")){part(tr(if research{[Введение]}else{[ВВЕДЕНИЕ]},[INTRODUCTION]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr(if research{[Заключение]}else{[ЗАКЛЮЧЕНИЕ]},[CONCLUSION]),s("conclusion"))}
    if research and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[List of abbreviations]),s("abbreviations"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    bib()
    if research and has(s("illustrations")){part(tr([Список иллюстраций и таблиц],[List of illustrations and tables]),s("illustrations"))}
    if has(s("appendix")){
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
      let a=s("appendix")
      let children=if a.has("children"){a.children}else{(a,)}
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary materials]))}
      a
    }
  }
}
