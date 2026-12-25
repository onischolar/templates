#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let research=degree in ("candidate","doctor")
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let qualification=if degree=="bachelor"{[бакалаврская работа]}else if degree=="specialist"{[дипломная работа]}else{[магистерская диссертация]}
  let institution=[федеральное государственное бюджетное образовательное учреждение высшего образования \ «Московский педагогический государственный университет»]
  let gap=10.15pt
  let margin=(left:30mm,right:15mm,top:20mm,bottom:20mm)
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:"ru",size:14pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:if research{margin}else{(left:20mm,right:20mm,top:25mm,bottom:22mm)},numbering:none,header:none,footer:none)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let centre(x)=block(width:100%,align(center,x))
  if research{
    centre(institution)
    v(.8fr)
    align(right,emph([На правах рукописи]))
    v(.7fr)
    if named{centre(strong(authors.join(", ")))}
    v(.5fr)
    centre(strong(meta.title))
    v(.5fr)
    centre([Научная специальность: #p("specialty") \ (#p("science_branch") науки)])
    v(.6fr)
    centre([ДИССЕРТАЦИЯ \ на соискание ученой степени #if degree=="doctor"{[доктора]}else{[кандидата]} #p("science_genitive") наук])
    v(.6fr)
    if named and has(p("supervisor")){
      align(right,block(width:54%,align(if degree=="doctor"{left}else{right},[
        #if degree=="doctor"{[Научный консультант:]}else{[Научный руководитель:]} \
        #p("supervisor") \
        #p("supervisor_rank")
      ])))
    }
    v(.85fr)
    centre([#p("city",d:"Москва") – #p("year")])
  }else{
    centre(text(size:12pt,weight:"bold",[Министерство просвещения Российской Федерации]))
    v(8pt)
    centre(institution)
    v(8pt)
    centre(p("institute"))
    v(.45fr)
    if named{centre(strong(authors.join(", ")))}
    v(.5fr)
    centre(strong(upper(meta.title)))
    v(.65fr)
    align(center,block(width:82%,align(left,{
      [#if degree=="specialist"{[Код и специальность подготовки:]}else{[Код и направление подготовки:]} #p("field")]
      parbreak()
      [#if degree=="master"{[Наименование магистерской программы:]}else if degree=="specialist"{[Специализация (при наличии):]}else{[Направленность (профиль) образовательной программы:]} #p("profile")]
    })))
    v(.7fr)
    centre([Выпускная квалификационная работа \ (#qualification)])
    v(.5fr)
    if named{
      grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
        {
          v(12pt)
          [Заведующий кафедрой]
          parbreak()
          p("department")
          if has(p("head_rank")){parbreak();p("head_rank")}
          if has(p("head")){parbreak();p("head")}
          v(12pt)
          text(size:12pt,[Проверка на объем заимствований: \ #if has(p("originality")){p("originality")}else{"_______"}% авторского текста])
        },
        {
          [Научный руководитель –]
          parbreak()
          p("supervisor_rank")
          parbreak()
          p("supervisor")
          if degree!="bachelor"{
            v(18pt)
            [Рецензент –]
            parbreak()
            p("reviewer_rank")
            parbreak()
            p("reviewer")
          }
        }
      )
    }
    v(.38fr)
    centre([#p("city",d:"Москва") – #p("year")])
  }
  pagebreak(weak:true)
  set page(margin:margin,numbering:"1",header:context align(center,text(size:12pt,counter(page).display("1"))),footer:none)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:gap,spacing:gap,justify:true)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Глава #a.first().]}else{numbering("1.1.",..a)}
  })
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    align(center,upper(h))
  }
  show heading.where(level:2):h=>align(center,h)
  show heading.where(level:3):h=>align(left,h)
  let part(title,body,listed:true,owned-root:none)={
    pagebreak(weak:true)
    if owned-root==none{heading(numbering:none,outlined:listed,upper(title))}else{{set heading(numbering:none,outlined:listed);owned-root}}
    body
  }
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:5pt)
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:image):set figure(supplement:[Рисунок])
  show figure.where(kind:table):set figure(supplement:[Таблица])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:true,align(if c.kind==table{left}else{center},c))
  set table(stroke:.5pt,inset:4pt,align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right,supplement:[Формула])
  show math.equation.where(block:true):set block(above:gap,below:gap)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let alphabet="АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let appendix-key(n)=alphabet.clusters().at(n - 1,default:str(n))
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      let ch=counter(heading).at(e.location()).first()
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let in-app=state("mpgu-app",false).at(e.location())
      let prefix=if in-app{appendix-key(ch)}else{str(ch)}
      link(e.location(),[#if e.kind==image{[рисунок]}else{[таблица]} #prefix.#n])
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let ch=counter(heading).at(e.location()).first()
      let n=counter(math.equation).at(e.location()).first()
      let in-app=state("mpgu-app",false).at(e.location())
      let prefix=if in-app{appendix-key(ch)}else{str(ch)}
      link(e.location(),[(#prefix.#n)])
    }else{r}
  }
  context if query(heading.where(outlined:true)).len()>0{
    part(if research{[Оглавление]}else{[Содержание]},{
      set par(first-line-indent:0pt)
      outline(title:none,depth:3,indent:12pt)
    },listed:false)
  }
  if not research and has(s("abbreviations")){part([Обозначения и сокращения],s("abbreviations"))}
  if has(s("abstract")) or has(s("abstract-en")) or has(s("introduction")){
    let intro-content=if has(s("introduction")){s("introduction")}else{[]}
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-root=intro-nodes.position(it=>it.func()==heading and it.depth==1)
    part([Введение],{
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("abstract-en")){text(lang:"en",s("abstract-en"));parbreak()}
      if meta.keywords_list.len()>0{[Ключевые слова: #meta.keywords_list.join(", ")];parbreak()}
      if has(s("introduction")){if intro-root==none{intro-content}else{(intro-nodes.slice(0,intro-root)+intro-nodes.slice(intro-root+1)).join()}}
    },owned-root:if intro-root!=none{intro-nodes.at(intro-root)})
  }
  if named and has(s("acknowledgements")){s("acknowledgements")}
  s("body")
  if has(s("conclusion")){part([Заключение],s("conclusion"))}
  if research and has(s("abbreviations")){part([Список сокращений и условных обозначений],s("abbreviations"))}
  if has(s("glossary")){part([Список терминов],s("glossary"))}
  if has(s("publications")){part([Список публикаций],s("publications"))}
  if has(s("bib_manual")) or has(s("bibliography")){
    part([Список литературы],{
      if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
      else if has(s("bibliography")){render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm)}
    })
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    state("mpgu-app",false).update(true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if a.len()==1{[Приложение #appendix-key(a.first())]}else{[#appendix-key(a.first()).#numbering("1.1",..a.slice(1))]}
    })
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context centre([Приложение #appendix-key(counter(heading).get().first())])
      centre(h.body)
    }
    set figure(numbering:n=>[#appendix-key(counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#appendix-key(counter(heading).get().first()).#n)])
    let a=s("appendix")
    let ch=if a.has("children"){a.children}else{(a,)}
    if not ch.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,[Дополнительные материалы])}
    a
  }
}
