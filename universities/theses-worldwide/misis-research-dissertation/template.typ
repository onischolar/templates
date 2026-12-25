#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ])
  let doctoral = p("degree",d:"candidate") == "doctor"
  let authors = if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let names = authors.join(", ")
  let bychapter = p("numbering",d:"chapter") == "chapter"
  let size = 14pt
  let gap = 10.15pt
  let margin = (left:30mm,right:15mm,top:20mm,bottom:20mm)
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:"ru",size:size,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let center-line(x) = block(width:100%,align(center,x))
  center-line(if has(p("organisation")){p("organisation")}else{[
    Федеральное государственное автономное образовательное учреждение высшего образования \
    «Национальный исследовательский технологический университет «МИСИС»
  ]})
  v(.65fr)
  align(right,[На правах рукописи])
  v(.55fr)
  if authors.len()>0 {center-line(names)}
  v(.6fr)
  center-line(strong(upper(meta.title)))
  v(.6fr)
  center-line([Специальность #p("specialty")])
  v(.6fr)
  center-line([ДИССЕРТАЦИЯ \ на соискание ученой степени \ #if doctoral{[доктора]}else{[кандидата]} #p("science_branch") наук])
  v(.6fr)
  if not meta.is_blind and has(p("supervisor")) {
    align(right,block(width:65%,align(right,[
      #if doctoral{[Научный консультант]}else{[Научный руководитель]} \
      #p("supervisor_rank") \
      #p("supervisor")
    ])))
  }
  v(.7fr)
  center-line([#p("city",d:"Москва") – #p("year")])
  pagebreak(weak:true)
  set page(numbering:"1",header:context align(center,text(size:12pt,counter(page).display("1"))),footer:none)
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:(amount:12.5mm,all:true))
  set heading(numbering:"1.1")
  show heading:set text(size:size,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      if bychapter {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    align(center,upper(h))
  }
  show heading.where(level:2):h=>align(center,h)
  show heading.where(level:3):h=>align(left,h)
  let part(label,body,listed:true,owned-root:none) = {
    pagebreak(weak:true)
    if owned-root==none{heading(numbering:none,outlined:listed,upper(label))}else{{set heading(numbering:none,outlined:listed);owned-root}}
    body
  }
  let letters = "АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let app(n) = letters.clusters().at(n - 1,default:str(n))
  set figure(gap:5pt,numbering:if bychapter{n=>[#counter(heading).get().first().#n]}else{"1"})
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:table):set figure(supplement:[Таблица])
  show figure.where(kind:image):set figure(supplement:[Рисунок])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  set table(stroke:.5pt,align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set math.equation(numbering:if bychapter{n=>[(#counter(heading).get().first().#n)]}else{"(1)"},supplement:[Формула],number-align:right)
  show math.equation.where(block:true):set block(above:gap,below:gap)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none {
      let n=counter(math.equation).at(e.location()).first()
      let a=state("misis-appendix",false).at(e.location())
      link(e.location(),if a{[(#app(counter(heading).at(e.location()).first()).#n)]}else if bychapter{[(#counter(heading).at(e.location()).first().#n)]}else{[(#n)]})
    }else if e!=none and e.func()==figure and e.kind in (table,image) and e.numbering!=none{
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let a=state("misis-appendix",false).at(e.location())
      let num=if a{[#app(counter(heading).at(e.location()).first()).#n]}else if bychapter{[#counter(heading).at(e.location()).first().#n]}else{[#n]}
      link(e.location(),[#if e.kind==table{[таблица]}else{[рисунок]} #num])
    } else {r}
  }
  context if query(heading.where(outlined:true)).len()>0{
    part([Оглавление],{
      set par(first-line-indent:0pt)
      outline(title:none,depth:3,indent:12pt)
    },listed:false)
  }
  if has(s("introduction")) or has(s("abstract")) or has(s("abstract-en")){
    let intro-content=if has(s("introduction")){s("introduction")}else{[]}
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-root=intro-nodes.position(it=>it.func()==heading and it.depth==1)
    part([Введение],{
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("abstract-en")){text(lang:"en",s("abstract-en"));parbreak()}
      if meta.keywords_list.len()>0{parbreak();[Ключевые слова: #meta.keywords_list.join(", ")];parbreak()}
      if has(s("introduction")){if intro-root==none{intro-content}else{(intro-nodes.slice(0,intro-root)+intro-nodes.slice(intro-root+1)).join()}}
    },owned-root:if intro-root!=none{intro-nodes.at(intro-root)})
  }
  if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
  s("body")
  if has(s("conclusion")){part([Заключение],s("conclusion"))}
  if has(s("abbreviations")){part([Список сокращений и условных обозначений],s("abbreviations"))}
  if has(s("glossary")){part([Словарь терминов],s("glossary"))}
  if has(s("publications")){part([Список опубликованных работ],s("publications"))}
  if has(s("bib_manual")) or has(s("bibliography")){
    part([Список литературы],{
      if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
      else if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:gap,hanging-indent:12.5mm)}
    })
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    state("misis-appendix",false).update(true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if a.len()==1{[Приложение #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
    })
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context center-line([Приложение #app(counter(heading).get().first())])
      center-line(h.body)
    }
    set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,[Дополнительные материалы])}
    a
  }
}
