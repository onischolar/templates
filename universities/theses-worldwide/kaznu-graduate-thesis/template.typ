#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let field(k,default:"")={
    let v=meta.at(k,default:default)
    if v in (none,""){default}else{v}
  }
  let section(k)=slots.at(k,default:none)
  let has(k)=section(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let degree=field("degree",default:"master")
  let doctor=degree in ("phd","profile")
  let international=field("layout",default:"national")=="international"
  let size=if international{12pt}else{14pt}
  let lead=if international{15.6pt}else{2.1pt}
  let indent=if international{if doctor{12.7mm}else{10mm}}else{12.5mm}
  let margins=if international{if doctor{25.4mm}else{25mm}}else{(left:30mm,top:20mm,right:if doctor{10mm}else{15mm},bottom:20mm)}
  let page-next()=pagebreak(weak:true)
  let center-text(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);align(center,c)})
  let term(c)=block(width:100%,above:0pt,below:lead,sticky:true,center-text(text(weight:"regular",upper(c))))
  let table-marker=context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none and f.numbering!=none{
      let n=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
      block(width:100%,align(left,text(size:size)[Продолжение Таблицы #n]))
    }
  }
  show: if international{oni-academic-defaults}else{oni-academic-defaults.with(continued:(none,table-marker,table-marker),table-align:left)}
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:size,lang:"ru",region:"KZ",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:indent,all:true),justify:not international,leading:lead,spacing:lead)
  set page(paper:"a4",margin:margins,numbering:none,header:none,footer:none)
  show link:set text(fill:black)
  let university=[Казахский национальный университет имени аль-Фараби]
  let programme()=[#field("programme_code")#if field("programme")!=""{[ – «#field("programme")»]}]
  let signed-row(l,n,what:[подпись])=grid(
    columns:(34%,1fr,41%),
    align:(left+top,center+top,left+top),
    column-gutter:4pt,
    l,
    block(width:100%,{v(12pt);line(length:100%,stroke:.45pt);center-text(text(size:10pt,[(#what)]))}),
    n,
  )
  {
    set par(first-line-indent:0pt,justify:false,leading:2.1pt,spacing:2.1pt)
    set text(size:14pt)
    if doctor{
      center-text(university)
      v(11pt)
      grid(columns:(1fr,1fr),align:(left+top,right+top),[УДК #field("udc")],[На правах рукописи])
      v(1.5fr)
      if named{center-text(authors.map(a=>upper(a)).join([\ ]))}
      v(.55fr)
      center-text(meta.title)
      if programme()!=[]{center-text(programme())}
      v(.8fr)
      center-text([Диссертация на соискание степени #if degree=="profile"{[доктора по профилю]}else{[доктора философии (PhD)]}])
      v(.85fr)
      if named{
        align(right,block(width:54%,{
          set align(left)
          if field("supervisor")!=""{[Научный консультант: #field("supervisor")]}
          if field("external_consultant")!=""{parbreak();[Зарубежный научный консультант: #field("external_consultant")]}
        }))
      }
      v(1.9fr)
      center-text([Республика Казахстан])
      center-text([Алматы, #field("year")])
    }else{
      center-text([Министерство науки и высшего образования Республики Казахстан])
      v(10pt)
      center-text(university)
      v(10pt)
      align(center,block(width:84%,grid(columns:(auto,1fr),column-gutter:18pt,row-gutter:9pt,align:left+top,
        [Факультет],field("faculty"),
        [Кафедра],field("department")
      )))
      v(.6fr)
      center-text(if degree=="project"{[МАГИСТЕРСКИЙ ПРОЕКТ]}else{[МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ]})
      v(10pt)
      center-text([на тему: «#meta.title»])
      v(10pt)
      center-text([по образовательной программе #programme()])
      v(.7fr)
      if named{
        for a in authors{signed-row([Выполнил(а):],a)}
        signed-row([Научный руководитель:],field("supervisor"))
        if field("supervisor_rank")!=""{field("supervisor_rank")}
      }
      v(.8fr)
      if named{
        [Допущен(а) к защите]
        parbreak()
        [Протокол № #field("protocol")#if field("defense_date")!=""{[ от #field("defense_date")]}]
        parbreak()
        signed-row([Зав. кафедрой],field("chair"),what:[подпись и печать])
        signed-row([Нормоконтролер],field("reviewer"))
      }
      v(.9fr)
      center-text([Алматы #field("year") г.])
    }
  }
  page-next()
  set page(numbering:"1",header:if international{context align(right,counter(page).display("1"))}else{none},
    footer:if international{none}else{context align(center,counter(page).display("1"))})
  let abstract(k,label,language,words)={
    block(width:100%,above:lead,below:lead,sticky:true,center-text(strong(label)))
    set text(lang:language)
    section(k)
    if words!=""{parbreak();words}
  }
  if has("abstract-kk") or has("abstract") or has("abstract-en"){
    if not doctor{
      if has("abstract-kk"){abstract("abstract-kk",[АҢДАТПА],"kk",if field("keywords_kk")==""{""}else{[Түйін сөздер: #field("keywords_kk")]})}
      if has("abstract"){abstract("abstract",[АННОТАЦИЯ],"ru",if meta.keywords==""{""}else{[Ключевые слова: #meta.keywords]})}
      if has("abstract-en"){abstract("abstract-en",[ABSTRACT],"en",if meta.keywords_en_list.len()==0{""}else{[Keywords: #meta.keywords_en_list.join("; ")]})}
      page-next()
    }else{
      if has("abstract"){abstract("abstract",[АННОТАЦИЯ],"ru","");page-next()}
      if has("abstract-kk"){abstract("abstract-kk",[АҢДАТПА],"kk","");page-next()}
      if has("abstract-en"){abstract("abstract-en",[ABSTRACT],"en","");page-next()}
    }
  }
  let alphabet="АБВГДЕЖИКЛМНПРСТУФХЦШЭЮЯ"
  let letter(i)=alphabet.clusters().at(i - 1,default:str(i))
  context if query(heading.where(outlined:true)).len()>0{
    term([Содержание])
    set par(first-line-indent:0pt,justify:false)
    show outline.entry:e=>{
      let h=e.element
      let is-app=h.supplement==[Приложение]
      let prefix=if is-app{[Приложение #e.prefix() –]}else if international and h.depth==1 and h.numbering!=none{[Глава #e.prefix().]}else{e.prefix()}
      let body=if h.depth==1 and h.numbering!=none and not is-app{if international{strong(e.body())}else{upper(e.body())}}else{e.body()}
      link(h.location(),pad(left:(h.depth - 1)*10pt,[#prefix #body #box(width:1fr,e.fill) #e.page()]))
    }
    outline(title:none,depth:5)
    page-next()
  }
  let front(k,label)={
    if has(k){
      term(label)
      section(k)
      page-next()
    }
  }
  front("normative-references",[Нормативные ссылки])
  front("definitions",[Определения])
  front("abbreviations",[Обозначения и сокращения])
  if named and has("acknowledgements"){front("acknowledgements",[Благодарности])}
  let count-chapter=field("numbering",default:"continuous")=="chapter" and not international
  let appendix-state=state("kaznu-appendix",false)
  let hno(h)=context if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))}
  set heading(numbering:"1.1",supplement:[Раздел])
  show heading:set text(size:size,weight:"regular")
  show heading.where(level:1):h=>{
    page-next()
    if count-chapter{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    block(width:100%,above:0pt,below:lead,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      if h.numbering==none{center-text(if international{strong(upper(h.body))}else{upper(h.body)})}
      else if international{center-text(strong([Глава #hno(h). #h.body]))}
      else{pad(left:indent,if doctor{strong([#hno(h) #h.body])}else{[#hno(h) #h.body]})}
    })
  }
  let sub(h)=block(width:100%,above:if international{lead}else{size+2*lead+size},below:lead,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    let c=[#hno(h) #h.body]
    if international{strong(c)}else{pad(left:indent,if doctor{strong(c)}else{c})}
  })
  show heading.where(level:2):sub
  show heading.where(level:3):sub
  show heading.where(level:4):h=>if international{strong([#hno(h) #h.body.])+[ ]}else{sub(h)}
  show heading.where(level:5):h=>if international{strong(emph([#hno(h) #h.body.]))+[ ]}else{sub(h)}
  set figure(numbering:if count-chapter{n=>[#counter(heading).get().first().#n]}else{"1"},gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Рисунок])
  show figure.where(kind:table):set figure(supplement:[Таблица])
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:size)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead)
  show figure.caption:set block(sticky:true)
  show figure.where(kind:image):set figure.caption(position:if international{top}else{bottom})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>if international{
    context block(width:100%,sticky:true,align(left,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      strong([#c.supplement #numbering(c.numbering,..c.counter.get())])
      parbreak()
      emph(c.body)
    }))
  }else{
    block(width:100%,sticky:true,align(if c.kind==table{left}else{center},c))
  }
  show figure:set block(above:lead,below:lead)
  set table(stroke:(x,y)=>(top:.45pt,bottom:none,left:.45pt,right:.45pt),inset:4pt,align:left+top) if not international
  show table.cell:set text(size:if international{12pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show table.cell.where(y:0):set align(center)
  set math.equation(numbering:if count-chapter{n=>[(#counter(heading).get().first().#n)]}else{"(1)"},supplement:[Формула],number-align:right)
  show math.equation.where(block:true):set block(above:size+lead,below:size+lead)
  show ref:r=>context {
    let e=r.element
    if not international and e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      let ch=counter(heading).at(e.location()).first()
      let key=if appendix-state.at(e.location()){[#letter(ch).#n]}else if count-chapter{[#ch.#n]}else{[#n]}
      link(e.location(),[(#key)])
    }else{r}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  if has("introduction"){let intro-content=section("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{heading(level:1,numbering:none)[Введение];intro-content}}
  if has("body"){if international{oni-run-in-headings(section("body"))}else{section("body")}}
  if has("conclusions"){heading(level:1,numbering:none)[Заключение];section("conclusions")}
  if has("bibliography") or has("bib_manual"){
    heading(level:1,numbering:none,if international{[Список литературы]}else{[Список использованных источников]})
    if has("bibliography"){
      render-bib(section("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:if international{12.7mm}else{0pt})
    }else{
      set par(first-line-indent:if international{0pt}else{indent},hanging-indent:if international{12.7mm}else{0pt},leading:lead,spacing:lead,justify:false)
      section("bib_manual")
    }
  }
  if has("appendix"){
    appendix-state.update(true)
    counter(heading).update(0)
    let appbody=section("appendix")
    let headings=appbody.fields().at("children",default:(appbody,)).filter(h=>h.func()==heading and h.depth==1)
    set heading(numbering:(..n)=>[ #letter(n.pos().first()) #if n.pos().len()>1{[.#n.pos().slice(1).map(str).join(".")]} ],supplement:[Приложение])
    set figure(numbering:n=>[#letter(counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#letter(counter(heading).get().first()).#n)])
    show heading.where(level:1):h=>{
      page-next()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,{
        center-text([ПРИЛОЖЕНИЕ #hno(h)])
        center-text(strong(h.body))
      })
    }
    if headings.len()==0{heading(level:1)[Дополнительный материал]}
    if international{oni-run-in-headings(appbody)}else{appbody}
  }
}
