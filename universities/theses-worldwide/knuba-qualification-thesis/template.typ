#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let en=meta.lang_code=="en"
  let tr(uk,english)=if en{english}else{uk}
  let current-table=state("knuba-current-table",none)
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0{none}else{
    let number=current-table.get()
    if number==none{tr([Продовження таблиці],[Continued table])}
    else if en{[Continued #number]}
    else{[Продовження #lower(number)]}
  })
  let s(k)=slots.at(k,default:[])
  let p(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ])
  let dash(x)=if has(x){x}else{[–]}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.slice(0,calc.min(3,names.len())).join(", ")
  let master=p("degree",default:"bachelor")=="master"
  let degree=if master{tr("магістр","Master’s")}else{tr("бакалавр","Bachelor’s")}
  let school=tr("КИЇВСЬКИЙ НАЦІОНАЛЬНИЙ УНІВЕРСИТЕТ БУДІВНИЦТВА І АРХІТЕКТУРИ","KYIV NATIONAL UNIVERSITY OF CONSTRUCTION AND ARCHITECTURE")
  let work=tr("КВАЛІФІКАЦІЙНА РОБОТА","QUALIFICATION WORK")
  let lead=7pt
  set document(title:meta.title,author:names)
  set text(font:latin-serif,lang:tr("uk","en"),size:14pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:lead,justify:true)
  set page(paper:"a4",margin:(left:25mm,right:10mm,top:20mm,bottom:20mm),numbering:none)
  let centered(body,size:14pt,weight:"regular")=block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,text(size:size,weight:weight,body))
  })
  let field(label,value)={
    block(width:100%,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      [#label: #dash(value)]
    })
  }
  let institution()={
    centered(school,weight:"bold")
    v(22pt)
    centered(dash(p("faculty")))
    centered(text(size:10pt,tr("(факультет)","(faculty)")))
    centered(dash(p("department")))
    centered(text(size:10pt,tr("(назва випускової кафедри)","(department)")))
  }
  let approval()=block(width:100%,align(right,block(width:70mm,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    strong(tr("ЗАТВЕРДЖУЮ","APPROVED"))
    parbreak()
    tr("Завідувач кафедри","Head of department")
    parbreak()
    dash(p("head"))
    parbreak()
    dash(p("approval_date"))
  })))
  let work-heading()={
    centered(work,weight:"bold")
    centered([#tr("ЗДОБУВАЧА СТУПЕНЯ ВИЩОЇ ОСВІТИ","FOR THE DEGREE OF HIGHER EDUCATION") #degree],weight:"bold")
  }
  institution()
  v(105pt)
  work-heading()
  v(35pt)
  centered(tr("на тему:","Title:"))
  centered(meta.title)
  v(48pt)
  centered(if names.len()>3{[#author #linebreak() #text(size:10pt,[#tr("Для перевірки: КР — до 3 здобувачів. Інші вказані імена:","For review: maximum three candidates. Additional entered names:") #names.slice(3).join(", ")])]}else{dash(author)})
  centered(text(size:10pt,tr("(прізвище, ім’я та по батькові здобувача повністю)","(candidate’s full name)")))
  v(1fr)
  centered([#tr("Київ","Kyiv") #dash(p("year")) #tr("р.","")])
  pagebreak()
  if not meta.is_blind{
    institution()
    v(10pt)
    approval()
    v(18pt)
    work-heading()
    v(12pt)
    centered(meta.title)
    v(20pt)
    grid(columns:(.8fr,1.2fr),column-gutter:14pt,align:left+top,
      block(width:100%,{
        set text(size:11pt,style:"italic")
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
        tr([Я як здобувач вищої освіти КНУБА розумію і підтримую політику закладу з академічної доброчесності. Я не надавав(-ла) і не одержував(-ла) недозволену допомогу під час підготовки цієї роботи. Використання ідей, результатів і текстів інших авторів мають посилання на відповідне джерело.],[As a candidate for higher education at KNUCA, I understand and support the institution's academic integrity policy. I have neither given nor received unauthorised assistance in preparing this work. Other authors' ideas, results and texts are attributed to their sources.])
      }),
      block(width:100%,{
        set text(size:12pt)
        field(tr("Здобувач","Candidate"),author)
        field(tr("Спеціальність","Speciality"),p("specialty"))
        field(tr("Освітня програма","Programme"),p("program"))
        field(tr("Група","Group"),p("group"))
        field(tr("Керівник","Supervisor"),p("supervisor"))
        field(tr("Вчене звання, науковий ступінь","Academic title and degree"),p("supervisor_title"))
        field(tr("Рецензент","Reviewer"),p("reviewer"))
        text(style:"italic",tr("Ідентичність підтверджую","I confirm identity"))
      }))
    v(1fr)
    centered([#tr("Київ","Kyiv") #dash(p("year")) #tr("р.","")])
    pagebreak()
  }
  set page(numbering:"1",number-align:center+bottom)
  set heading(numbering:"1.1",supplement:tr([Розділ],[Chapter]))
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:lead+6pt,below:lead+6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead+8pt)
  let section(title,body,listed:true,owned-heading:false)={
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
  if not meta.is_blind{
    section(tr("ЗАВДАННЯ ДО ВИКОНАННЯ КВАЛІФІКАЦІЙНОЇ РОБОТИ","INDIVIDUAL QUALIFICATION WORK ASSIGNMENT"),{
      if has(s("assignment")){s("assignment")}else{
        set text(size:12pt)
        institution()
        field(tr("Факультет","Faculty"),p("faculty"))
        field(tr("Випускова кафедра","Department"),p("department"))
        field(tr("Ступінь вищої освіти","Degree"),degree)
        field(tr("Спеціальність","Speciality"),p("specialty"))
        field(tr("Освітня програма","Programme"),p("program"))
        approval()
        v(12pt)
        centered(tr("ЗАВДАННЯ","ASSIGNMENT"),weight:"bold")
        field(tr("Здобувач","Candidate"),author)
        field(tr("1. Тема роботи","1. Title"),meta.title)
        field(tr("Наказ ректора","Rector’s order"),p("order"))
        field(tr("2. Керівник роботи","2. Supervisor"),p("supervisor"))
        field(tr("3. Термін подання роботи","3. Submission deadline"),p("deadline"))
        field(tr("4. Зміст пояснювальної записки за розділами","4. Chapter contents"),[])
        s("assignment-chapters")
      }
    })
    if not has(s("assignment")){
      pagebreak()
      set text(size:12pt)
      field(tr("5. Графічний матеріал за розділами","5. Graphic materials by chapter"),[])
      s("graphic-materials")
      v(12pt)
      field(tr("6. Консультанти розділів","6. Chapter consultants"),[])
      s("consultants")
      v(12pt)
      field(tr("7. Календарний план виконання роботи","7. Schedule of work"),[])
      s("schedule")
      v(12pt)
      field(tr("8. Дата видачі завдання","8. Date of assignment"),p("assignment_date"))
      field(tr("Керівник (підпис)","Supervisor (signature)"),p("supervisor"))
      field(tr("Здобувач (підпис)","Candidate (signature)"),author)
    }
  }
  let summary-row(label,value)=(text(size:11pt,label),block(width:100%,{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    dash(value)
  }))
  section(tr("РЕЗЮМЕ (SUMMARY)","SUMMARY (РЕЗЮМЕ)"),{
    let vals=(
      (tr("ЗВО","University"),school),
      (tr("Здобувач","Candidate"),if meta.is_blind{[]}else{[#author #linebreak() #p("author_other")]}),
      (tr("Тема (українською та англійською)","Title (Ukrainian and English)"),[#meta.title #linebreak() #p("title_other")]),
      (tr("Освітній ступінь","Degree"),degree),
      (tr("Факультет","Faculty"),p("faculty")),
      (tr("Випускова кафедра","Department"),p("department")),
      (tr("Спеціальність","Speciality"),p("specialty")),
      (tr("Освітня програма","Programme"),p("program")),
      (tr("Керівник","Supervisor"),if meta.is_blind{[]}else{p("supervisor")}),
      (tr("Обсяг роботи","Extent of work"),p("extent")),
      (tr("Зміст розділів","Chapter summaries"),s("abstract")),
      ..range(1,6).map(i=>([#tr("Розділ","Chapter") #i],s("summary-chapter-"+str(i)))),
      (tr("Висновки по роботі","Conclusions"),s("summary-conclusion")),
      ("Ключові слова",if en{p("keywords_other")}else{meta.keywords_list.join(", ")}),
      ("Keywords",if en{meta.keywords_list.join(", ")}else{meta.at("keywords_en_list",default:()).join(", ")}),
    )
    {
      grid(columns:(42mm,1fr),stroke:.5pt,align:left+top,inset:4pt,..vals.map(((a,b))=>summary-row(a,b)).flatten())
    }
    if has(s("abstract-en")){
      set text(lang:"en")
      s("abstract-en")
    }
    if not meta.is_blind{
      v(18pt)
      field(tr("Здобувач (підпис)","Candidate (signature)"),author)
      field(tr("Керівник (підпис)","Supervisor (signature)"),p("supervisor"))
      field(tr("Дата","Date"),p("approval_date"))
    }
  })
  pagebreak(weak:true)
  heading(numbering:none,outlined:false,tr("ЗМІСТ","CONTENTS"))
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    outline(title:none,depth:4,indent:14pt)
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{current-table.update(p.number)}
    oni-figure-layout(p)
    if p.kind==table{current-table.update(none)}
  })
  let fn(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(numbering:fn,supplement:tr([Рис.],[Fig.]))
  show figure.where(kind:table):set figure(numbering:fn,supplement:tr([Табл.],[Table]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,{
    set text(size:14pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(if it.position==top{left}else{center},[#if it.numbering!=none{it.supplement;[ ];it.counter.display(it.numbering);[. ]}#it.body])
  })
  show figure:set block(above:lead,below:lead)
  set table(align:left+top,stroke:.5pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:none)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==none{link(it.target,e.body)}else{it}
  }
  if has(s("introduction")){section(tr("ВСТУП","INTRODUCTION"),s("introduction"),owned-heading:true)}
  if has(s("body")){pagebreak(weak:true)}
  counter(heading).update(0)
  {
    show heading.where(level:1,numbering:"1.1"):h=>{
      pagebreak(weak:true)
      reset()
      h
    }
    s("body")
  }
  if has(s("conclusion")){section(tr("ВИСНОВКИ","CONCLUSIONS"),s("conclusion"),owned-heading:true)}
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr("СПИСОК ВИКОРИСТАНИХ ДЖЕРЕЛ","REFERENCES"),render-bib(s("bibliography"),size:14pt,leading:lead,hanging-indent:12.5mm))
  }
  if has(s("appendix")){
    section(tr("ДОДАТКИ","APPENDICES"),{
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Додаток],[Appendix]))
      let an(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:an)
      show figure.where(kind:table):set figure(numbering:an)
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      show heading.where(level:1,numbering:"A.1"):h=>{reset();h}
      s("appendix")
    })
  }
}
