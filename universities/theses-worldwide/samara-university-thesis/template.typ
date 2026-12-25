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
  let author-names=if named{meta.authors.map(a=>a.name)}else{()}
  let scheme=p("numbering",d:"auto")
  let by-chapter=scheme=="chapter" or (scheme=="auto" and research)
  let body-size=if not research and p("body_size",d:"14")=="12"{12pt}else{14pt}
  let gap=body-size*.725
  let margin=(left:30mm,right:if research{15mm}else{10mm},top:20mm,bottom:20mm)
  set document(title:meta.title,author:author-names)
  set text(font:latin-serif,lang:"ru",size:14pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set text(hyphenate:false)
  let centre(x)=block(width:100%,align(center,x))
  let ministry=[МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ \ РОССИЙСКОЙ ФЕДЕРАЦИИ]
  let university=[Федеральное государственное автономное образовательное учреждение высшего образования \ «Самарский национальный исследовательский университет имени академика С. П. Королева» \ (Самарский университет)]
  let level=if degree=="bachelor"{[бакалавриата]}else if degree=="specialist"{[специалитета]}else{[магистратуры]}
  let academic-info()={
    centre(ministry)
    v(5pt)
    centre(university)
    v(7pt)
    align(center,block(width:77%,grid(columns:(auto,1fr),align:left+top,column-gutter:5pt,row-gutter:5pt,
      [Институт],p("institute"),
      [Факультет],p("faculty"),
      [Кафедра],p("department"))))
  }
  let sign(label,value)=grid(columns:(34%,1fr,38%),align:(left+bottom,center+bottom,left+bottom),column-gutter:3pt,label,line(length:100%,stroke:.5pt),value)
  if research{
    centre(ministry)
    centre(university)
    v(.5fr)
    align(right,emph([На правах рукописи]))
    v(.6fr)
    if named{centre(author-names.join(", "))}
    v(.55fr)
    centre(strong(upper(meta.title)))
    v(.55fr)
    centre(p("specialty"))
    v(.6fr)
    centre([ДИССЕРТАЦИЯ \ на соискание ученой степени \ #if degree=="doctor"{[доктора]}else{[кандидата]} #p("science_branch") наук])
    v(.6fr)
    if named and has(p("supervisor")){
      align(right,block(width:55%,align(left,[
        #if degree=="doctor"{[Научный консультант:]}else{[Научный руководитель:]} \
        #p("supervisor_rank") \
        #p("supervisor")
      ])))
    }
    v(.66fr)
    centre([Самара – #p("year")])
  }else{
    academic-info()
    v(.7fr)
    centre([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА])
    v(.5fr)
    centre(strong([«#upper(meta.title)»]))
    v(.8fr)
    centre([#if degree=="specialist"{[по специальности]}else{[по направлению подготовки]} #p("field") \ (уровень #level) \ направленность (профиль) «#p("profile")»])
    v(.65fr)
    if named{
      for author in author-names{sign([Студент],author);v(4pt)}
      [Руководитель ВКР,]
      sign(if has(p("supervisor_rank")){p("supervisor_rank")}else{[степень, звание]},p("supervisor"))
      v(4pt)
      if has(p("consultant")){sign([Консультант],p("consultant"));v(4pt)}
      if has(p("consultant2")){sign([Консультант],p("consultant2"));v(4pt)}
      if has(p("norm_reviewer")){sign([Нормоконтролер],p("norm_reviewer"))}
    }
    v(.65fr)
    centre([Самара #p("year")])
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if research{context align(center,text(size:12pt,counter(page).display("1")))}else{none},footer:if research{none}else{context align(center,text(size:12pt,counter(page).display("1")))})
  set text(size:body-size,hyphenate:true)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:gap,spacing:gap,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:body-size,weight:if research{"bold"}else{"regular"},hyphenate:false)
  show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      if by-chapter{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    if h.numbering==none or research{align(center,if research{upper(h)}else{h})}
    else{pad(left:12.5mm,h)}
  }
  show heading.where(level:2):h=>if research{align(center,h)}else{pad(left:12.5mm,h)}
  show heading.where(level:3):h=>if research{align(center,h)}else{pad(left:12.5mm,h)}
  let part(title,body,listed:true,owned-root:none)={
    pagebreak(weak:true)
    if owned-root==none{heading(numbering:none,outlined:listed,upper(title))}else{{set heading(numbering:none,outlined:listed);owned-root}}
    body
  }
  let letters="АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let app(n)=letters.clusters().at(n - 1,default:str(n))
  set figure(numbering:if by-chapter{n=>[#counter(heading).get().first().#n]}else{"1"},gap:5pt)
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:image):set figure(supplement:[Рисунок])
  show figure.where(kind:table):set figure(supplement:[Таблица])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:body-size,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  set table(stroke:.5pt,inset:4pt,align:left+top)
  show table.cell:set text(size:12pt,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  // Use the original header cells, reserving space only on continued pages.
  show figure.where(kind:table):f=>context{
    let table-body=f.body.fields().at("children",default:(f.body,)).first()
    let header=table-body.fields().at("children",default:()).first(default:none)
    if f.caption==none or header==none or header.func()!=table.header{f}
    else{
      let cols=table-body.columns.len()
      let equal=table-body.columns.all(x=>x==auto)
      let width=210mm - margin.left - margin.right
      let table-width=if equal{width}else{measure(table-body,width:width).width}
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let continued=cell.y==0 and here().page()>f.location().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let continued-title=block(width:table-width,align(left,text(size:12pt,[Продолжение таблицы #num])))
        let reserve=if continued{measure(continued-title,width:table-width).height+5pt}else{0pt}
        block(width:if equal{table-width*cell.colspan/cols}else{auto},above:0pt,below:0pt,{
          if cell.y==0 and cell.x==0{
            if continued{place(top+left,pdf.artifact(continued-title))}
            place(top+left,dy:reserve,line(length:table-width,stroke:.5pt))
          }
          if continued{v(reserve,weak:false)}
          if cell.y==0{
            if not research{
              show strong: it=>it.body
              set text(weight:"regular")
              v(2pt)
              align(center,cell.body)
              v(2pt)
            }else{
            v(2pt)
            align(center,cell.body)
            v(2pt)
            }
          }else{align(left,cell)}
        })
      }
      f
    }
  }
  set math.equation(numbering:if by-chapter{n=>[(#counter(heading).get().first().#n)]}else{"(1)"},supplement:[Формула],number-align:right)
  show math.equation.where(block:true):set block(above:body-size+gap,below:body-size+gap)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let ch=counter(heading).at(e.location()).first()
      let in-app=state("samara-app",false).at(e.location())
      let num=if in-app{[#app(ch).#n]}else if by-chapter{[#ch.#n]}else{[#n]}
      link(e.location(),[#if e.kind==table{[таблица]}else{[рисунок]} #num])
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      let ch=counter(heading).at(e.location()).first()
      let in-app=state("samara-app",false).at(e.location())
      link(e.location(),if in-app{[(#app(ch).#n)]}else if by-chapter{[(#ch.#n)]}else{[(#n)]})
    }else{r}
  }
  if not research{
    if named and has(s("assignment")){
      {
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
        academic-info()
        v(8mm)
        align(right,block(width:50%,align(left,[УТВЕРЖДАЮ \ Заведующий кафедрой \ #p("head") \ #p("approval_date")])))
        v(8mm)
        centre([ЗАДАНИЕ НА ВЫПУСКНУЮ КВАЛИФИКАЦИОННУЮ РАБОТУ])
        v(8pt)
        [Студенту: #author-names.join(", ")]
        parbreak()
        [Группа: #p("group")]
        parbreak()
        [Тема работы: #meta.title]
        parbreak()
        s("assignment")
        v(1fr)
        grid(columns:(1fr,1fr),column-gutter:12mm,align:left+top,
          [Научный руководитель \ #p("supervisor_rank") \ #p("supervisor")], [Задание принял к исполнению \ #author-names.join(", ")])
      }
      pagebreak(weak:true)
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      part([Реферат],{
        context {
          let appendices=query(heading.where(level:1)).filter(h=>state("samara-app",false).at(h.location())).len()
          let entries=slots.at("bib_entries",default:()).len()
          [Пояснительная записка: #counter(page).final().first() с., #query(figure.where(kind:image)).len() рис., #query(figure.where(kind:table)).len() табл.#if entries>0{[, #entries источ.]}else if has(p("manual_reference_count")){[, #p("manual_reference_count") источ.]}, #appendices прил.]
        }
        parbreak()
        if has(p("graphic_sheets")){[Графическая часть: #p("graphic_sheets")];parbreak()}
        if meta.keywords_list.len()>0{upper(meta.keywords_list.join(", "));parbreak()}
        if has(s("abstract")){s("abstract")}
      },listed:false)
    }
    if has(s("abstract-en")){part([Abstract],text(lang:"en",s("abstract-en")),listed:false)}
  }
  context if query(heading.where(outlined:true)).len()>0{
    part(if research{[Оглавление]}else{[Содержание]},{
      set par(first-line-indent:0pt)
      outline(title:none,depth:4,indent:12pt)
    },listed:false)
  }
  if has(s("introduction")) or (research and (has(s("abstract")) or has(s("abstract-en")))){
    let intro-content=if has(s("introduction")){s("introduction")}else{[]}
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-root=intro-nodes.position(it=>it.func()==heading and it.depth==1)
    part([Введение],{
      if research{
        if has(s("abstract")){s("abstract");parbreak()}
        if has(s("abstract-en")){text(lang:"en",s("abstract-en"));parbreak()}
        if meta.keywords_list.len()>0{[Ключевые слова: #meta.keywords_list.join(", ")];parbreak()}
      }
      if has(s("introduction")){if intro-root==none{intro-content}else{(intro-nodes.slice(0,intro-root)+intro-nodes.slice(intro-root+1)).join()}}
    },owned-root:if intro-root!=none{intro-nodes.at(intro-root)})
  }
  if named and has(s("acknowledgements")){s("acknowledgements")}
  s("body")
  if has(s("conclusion")){part([Заключение],s("conclusion"))}
  if has(s("abbreviations")){part(if research{[Список сокращений и условных обозначений]}else{[Определения, обозначения и сокращения]},s("abbreviations"))}
  if has(s("glossary")){part([Словарь терминов],s("glossary"))}
  if has(s("publications")){part([Список публикаций],s("publications"))}
  if has(s("bib_manual")) or has(s("bibliography")){
    part(if research{[Список литературы]}else{[Список использованных источников]},{
      if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
      else if has(s("bibliography")){render-bib(s("bibliography"),size:body-size,leading:gap,hanging-indent:12.5mm)}
    })
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    state("samara-app",false).update(true)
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
      context centre([ПРИЛОЖЕНИЕ #app(counter(heading).get().first())])
      centre(h.body)
    }
    set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
    let a=s("appendix")
    let ch=if a.has("children"){a.children}else{(a,)}
    if not ch.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,[Дополнительные материалы])}
    a
  }
}
