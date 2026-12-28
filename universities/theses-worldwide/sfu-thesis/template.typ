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
  let project=degree in ("project-eskd","project-spds")
  let spds=degree=="project-spds"
  let referat=research and p("output")=="referat"
  let en=p("document_language")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let names=authors.join(", ")
  let bychapter=p("numbering_scope")=="chapter" and not referat
  let gap=if research or p("line_spacing")!="1"{14pt*.725}else{14pt*.15}
  let margin=if research{(left:25mm,right:10mm,top:20mm,bottom:20mm)}else if project{(left:25mm,right:10mm,top:20mm,bottom:35mm)}else{(left:30mm,right:10mm,top:20mm,bottom:20mm)}
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,lang:tr("ru","en"),size:14pt,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set page(paper:"a4",margin:(left:30mm,right:10mm,top:20mm,bottom:20mm),numbering:none,header:none,footer:none)
  set par(leading:2pt,spacing:2pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let org=tr([Федеральное государственное автономное \ образовательное учреждение высшего образования \ *«СИБИРСКИЙ ФЕДЕРАЛЬНЫЙ УНИВЕРСИТЕТ»*],[Federal State Autonomous Educational Institution of Higher Education \ *SIBERIAN FEDERAL UNIVERSITY*])
  let ministry=tr([Министерство науки и высшего образования РФ],[Ministry of Science and Higher Education of the Russian Federation])
  let title=if degree=="bachelor"{tr([БАКАЛАВРСКАЯ РАБОТА],[BACHELOR'S THESIS])}else if degree=="specialist"{tr([ДИПЛОМНАЯ РАБОТА],[DIPLOMA THESIS])}else if project{tr([ДИПЛОМНЫЙ ПРОЕКТ],[DIPLOMA PROJECT])}else{tr([МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ],[MASTER'S THESIS])}
  let ruled-field(v,label,always:false,size:10pt)=block(width:100%,{
    align(center,v)
    if always or not has(v){line(length:100%,stroke:.4pt)}
    align(center,text(size:size,label))
  })
  let sign-cell(v,label)=ruled-field(v,label,always:true,size:9pt)
  let sign-row(role,rank,person,ranked:true)=block(width:100%,{
    set text(size:12pt,hyphenate:false)
    grid(columns:(24%,20%,26%,30%),column-gutter:1.5mm,align:(left+bottom,center+bottom,center+bottom,center+bottom),
      role,sign-cell([],tr([подпись, дата],[signature, date])),
      if ranked{sign-cell(rank,tr([должность, ученая степень],[position, degree]))}else{[]},sign-cell(person,tr([инициалы, фамилия],[initials, surname])))
  })
  let optional-sign(role,rank,person,ranked:true)=if has(person){
    v(5pt)
    sign-row(role,rank,person,ranked:ranked)
  }
  let extra=not research and named and has(s("approval-supplement"))
  if not research{
    centerline(ministry)
    centerline(org)
    v(5mm)
    ruled-field(p("faculty"),tr([институт],[institute]))
    v(3mm)
    ruled-field(p("department"),tr([кафедра],[department]))
    v(.35fr)
    if named{
      align(right,block(width:47%,align(left,{
        strong(tr([УТВЕРЖДАЮ],[APPROVED]))
        parbreak()
        tr([Заведующий кафедрой],[Head of department])
        grid(columns:(43%,57%),column-gutter:2mm,align:center+bottom,sign-cell([],tr([подпись],[signature])),sign-cell(p("head"),tr([инициалы, фамилия],[initials, surname])))
        if has(p("approval_date")){p("approval_date")}else{tr("«____» __________ 20__ г.","Date: ______________")}
      })))
    }
    v(.5fr)
    centerline(strong(title))
    v(5mm)
    if degree=="master"{
      ruled-field(strong(meta.title),tr([тема],[title]))
      v(3mm)
      ruled-field(p("field"),tr([код и наименование направления],[field code and name]))
      v(3mm)
      ruled-field(p("profile"),tr([код и наименование магистерской программы],[programme code and name]))
    }else{
      ruled-field(p("field"),tr([код и наименование направления (специальности)],[field code and name]))
      v(3mm)
      ruled-field(strong(meta.title),tr([тема],[title]))
      if project{
        if has(p("project_code")){centerline(p("project_code"))}
        centerline(tr([Пояснительная записка],[Explanatory text]))
      }
    }
    v(.65fr)
    if named{
      sign-row(tr([Руководитель],[Supervisor]),p("supervisor_rank"),p("supervisor"))
      v(5pt)
      sign-row(tr([Выпускник],[Graduate]),[],names,ranked:false)
      optional-sign(tr([Рецензент],[Reviewer]),p("reviewer_rank"),p("reviewer"))
      if not extra{
        for i in ("1","2").filter(i=>has(p("consultant"+i))){
          v(5pt)
          sign-row([#tr([Консультант],[Consultant]) \ #p("consultant"+i+"_section")],[],p("consultant"+i),ranked:false)
        }
        optional-sign(tr([Нормоконтролер],[Standards reviewer]),[],p("review_control"),ranked:false)
      }
    }
    v(.45fr)
  }else{
    if not referat{centerline(org)}
    v(.5fr)
    align(right,tr([На правах рукописи],[As a manuscript]))
    v(.45fr)
    if named{centerline(names)}
    for x in (strong(meta.title),p("specialty")){
      v(.5fr)
      centerline(x)
    }
    v(.5fr)
    centerline(if referat{tr([АВТОРЕФЕРАТ],[AUTHOR ABSTRACT])}else{tr([ДИССЕРТАЦИЯ],[DISSERTATION])})
    centerline([#if referat{tr([диссертации на соискание учёной степени],[of the dissertation for the degree of])}else{tr([на соискание учёной степени],[for the degree of])} \ #if en{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]}])
    v(.65fr)
    if not referat and named{
      align(right,block(width:58%,align(right,[
        #if doctor{tr([Научный консультант:],[Scientific consultant:])}else{tr([Научный руководитель:],[Scientific supervisor:])} \
        #p("supervisor_rank") \ #p("supervisor")
      ])))
    }
    v(.65fr)
  }
  centerline([#tr("Красноярск","Krasnoyarsk") #p("year")])
  pagebreak(weak:true)
  if extra{
    set text(size:14pt)
    centerline([#tr([Продолжение титульного листа ВКР по теме],[Continuation of the thesis title page:]) #meta.title])
    v(10mm)
    tr([Консультанты по разделам:],[Section consultants:])
    s("approval-supplement")
    v(10mm)
    if has(p("review_control")){sign-row(tr([Нормоконтролер],[Standards reviewer]),[],p("review_control"),ranked:false)}
    pagebreak(weak:true)
  }
  if not research and named and has(s("assignment")){
    for x in (ministry,org,p("faculty"),p("department")){centerline(x)}
    v(10mm)
    centerline(strong(tr([ЗАДАНИЕ НА ВЫПУСКНУЮ КВАЛИФИКАЦИОННУЮ РАБОТУ],[ASSIGNMENT FOR THE FINAL QUALIFYING WORK])))
    set par(leading:4pt,spacing:8pt)
    [#tr([Студенту],[Student]) #names]
    parbreak()
    [#tr([Группа],[Group]) #p("group") #tr([Направление (специальность)],[Field]) #p("field")]
    parbreak()
    [#tr([Тема ВКР:],[Thesis topic:]) #meta.title]
    s("assignment")
    v(1fr)
    sign-row(tr([Руководитель ВКР],[Supervisor]),[],p("supervisor"),ranked:false)
    v(5mm)
    sign-row(tr([Задание принял к исполнению],[Assignment accepted by]),[],names,ranked:false)
    pagebreak(weak:true)
    counter(page).update(if extra{3}else{2})
  }
  let project-frame(first:false)=context{
    pdf.artifact({
      place(top+left,dx:20mm,dy:5mm,rect(width:185mm,height:287mm,stroke:.6pt,fill:none))
      place(bottom+left,dx:20mm,dy:-5mm,{
        set text(size:8pt)
        set par(leading:1pt,spacing:0pt,first-line-indent:0pt)
        let leftcols=if spds{(10mm,10mm,10mm,10mm,15mm,10mm)}else{(7mm,10mm,23mm,15mm,10mm)}
        let headings=if spds{([Изм.],[Кол.уч],[Лист],[№ док.],[Подп.],[Дата])}else{([Изм.],[Лист],[№ докум.],[Подп.],[Дата])}
        let cell(w,h,v)=block(width:w,height:h,stroke:.4pt,align(center+horizon,text(size:7pt,v)))
        let small=grid(columns:leftcols,rows:(5mm,5mm,5mm),gutter:0pt,align:center,
          ..range(leftcols.len()*2).map(i=>cell(leftcols.at(calc.rem(i,leftcols.len())),5mm,[])),
          ..headings.enumerate().map(((i,x))=>cell(leftcols.at(i),5mm,x)))
        if first{
          let roles=([Разраб.],[Пров.],[Н. контр.],[Утв.],[])
          let values=if named{(p("stamp_author"),p("stamp_supervisor"),p("stamp_control"),p("stamp_head"),[])}else{([],[],[],[],[])}
          let rolecells=roles.zip(values).map(((r,v))=>(cell(20mm,5mm,r),cell(25mm,5mm,v),cell(12mm,5mm,[]),cell(8mm,5mm,[]))).flatten()
          grid(columns:(65mm,120mm),align:top,block(width:65mm,height:40mm,{
              small
              grid(columns:(20mm,25mm,12mm,8mm),rows:5mm,align:center,..rolecells)
            }),block(width:120mm,height:40mm,{
              cell(120mm,10mm,p("project_code"))
              cell(120mm,20mm,meta.title)
              grid(columns:(70mm,15mm,15mm,20mm),rows:(5mm,5mm),align:center,
                cell(70mm,5mm,[]),cell(15mm,5mm,if spds{[Стадия]}else{[Лит.]}),cell(15mm,5mm,[Лист]),cell(20mm,5mm,[Листов]),
                cell(70mm,5mm,p("department_short")),cell(15mm,5mm,[]),cell(15mm,5mm,counter(page).display("1")),cell(20mm,5mm,str(counter(page).final().first())))
            }))
        }else{
          grid(columns:(65mm,110mm,10mm),align:top,block(width:65mm,height:15mm,small),cell(110mm,15mm,p("project_code")),
            grid(rows:(7mm,8mm),columns:(10mm,),cell(10mm,7mm,[Лист]),cell(10mm,8mm,counter(page).display("1"))))
        }
      })
    })
  }
  set page(margin:if project{(left:25mm,right:10mm,top:20mm,bottom:60mm)}else{margin},numbering:"1",header:if research{context align(center,text(size:12pt,counter(page).display("1")))}else{none},footer:if research or project{none}else{context align(center,counter(page).display("1"))},background:if project{project-frame(first:true)}else{none})
  set text(size:14pt,hyphenate:false)
  let indent=if research{15mm}else{12.5mm}
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:(amount:indent,all:true))
  set heading(numbering:"1.1")
  let reset-numbering()=for target in (figure.where(kind:image),figure.where(kind:table),math.equation){
    counter(target).update(0)
  }
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and not referat{
      pagebreak(weak:true)
      if bychapter{reset-numbering()}
    }
    if research or h.numbering==none{align(center,h)}else{pad(left:indent,h)}
  }
  show heading.where(level:2):h=>if research{align(center,h)}else{pad(left:indent,h)}
  show heading.where(level:3).or(heading.where(level:4)):h=>pad(left:indent,h)
  let part(title,body,listed:true,new-page:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}
    if new-page{pagebreak(weak:true)}
    let h=if owned-root==none{heading(numbering:none,outlined:listed,title)}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    if referat and not new-page{block(width:100%,sticky:true,h)}else{h}
    remaining-slot
  }
  show heading.where(numbering:none):h=>align(center,text(weight:"bold",upper(h.body)))
  let letters="АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let app(n)=if en{numbering("A",n)}else{letters.clusters().at(n - 1,default:str(n))}
  set figure(gap:5pt,numbering:if bychapter{n=>[#counter(heading).get().first().#n]}else{"1"})
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:if research{12pt}else{14pt},weight:"regular",hyphenate:false)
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
      let in-appendix=state("sfu-appendix",false).at(f.location())
      let chapter=if in-appendix or bychapter{counter(heading).at(f.location()).first()}else{0}
      let tail=state("sfu-end-"+str(if in-appendix{1}else{0})+"-"+str(chapter)+"-"+str(counter(figure.where(kind:table)).at(f.location()).first()),0)
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let cont=cell.y==0 and here().page()>f.location().page()
        let final=here().page()==tail.final()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let app-only=in-appendix and p("appendix_continuation")=="appendix"
        let cap=block(width:w,align(left,text(size:if research{12pt}else{14pt},[#if en{[#if app-only{[Appendix #app(chapter)]}else{[Table #num]}#if final{[, End]}else{[, Continued]}]}else{[#if app-only{if final{[Окончание приложения]}else{[Продолжение приложения]}}else{if final{[Окончание таблицы]}else{[Продолжение таблицы]}} #if app-only{app(chapter)}else{num}]}])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if cell.y==0 and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          if cell.y==0{
            align(center,strong(cell.body))
            v(2pt)
            if cell.x==0{place(bottom+left,dy:4pt,line(length:w,stroke:.5pt))}
          }else{align(left,cell)}
        })
      }
      f
      context tail.update(here().page())
    }
  }
  set math.equation(numbering:if bychapter{n=>[(#counter(heading).get().first().#n)]}else{"(1)"},supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:14pt+gap,below:14pt+gap)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      let a=state("sfu-appendix",false).at(e.location())
      link(e.location(),if a{[(#app(counter(heading).at(e.location()).first()).#n)]}else if bychapter{[(#counter(heading).at(e.location()).first().#n)]}else{[(#n)]})
    }else if e!=none and e.func()==figure and e.kind in (table,image) and e.numbering!=none{
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let a=state("sfu-appendix",false).at(e.location())
      let num=if a{[#app(counter(heading).at(e.location()).first()).#n]}else if bychapter{[#counter(heading).at(e.location()).first().#n]}else{[#n]}
      link(e.location(),[#if e.kind==table{tr([таблица],[Table])}else{tr([рисунок],[Figure])} #num])
    }else{r}
  }
  let bibtitle=if research{tr([Список литературы],[References])}else{tr([Список использованных источников],[References])}
  let bib()={
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{part(bibtitle,s("bib_manual"))}
    else if has(s("bibliography")){part(bibtitle,render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:indent))}
  }
  if referat{
    set heading(numbering:none)
    if named and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
    if has(s("abstract")){part(tr([Общая характеристика работы],[General description]),s("abstract"),listed:false)}
    part(tr([Основное содержание работы],[Main content]),s("body"),listed:false,new-page:false)
    for (key,title) in (("conclusion",tr([Заключение],[Conclusion])),("publications",tr([Список работ, опубликованных по теме диссертации],[Publications related to the dissertation]))).filter(v=>has(s(v.first()))){part(title,s(key),listed:false,new-page:false)}
    bib()
  }else{
    let omitted-section-notice=if research and (has(s("abstract")) or has(s("abstract-en"))){
      block(width:100%,above:8pt,below:8pt,tr(
        [Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],
        [The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]
      ))
    }
    if not research and has(s("abstract")){
      part(tr([Реферат],[Abstract]),{
        context{
          let plural(n,one,few,many)=if calc.rem(n,100) in range(11,15){many}else if calc.rem(n,10)==1{one}else if calc.rem(n,10) in range(2,5){few}else{many}
          let count(n,ru,en-forms)=if en{[#n #if n==1{en-forms.at(0)}else{en-forms.at(1)}]}else{[#n #plural(n,..ru)]}
          let pg=counter(page).final().first()
          let figs=query(figure.where(kind:image)).len()
          let tbls=query(figure.where(kind:table)).len()
          let eqs=query(math.equation.where(block:true)).len()
          let apps=query(heading.where(level:1)).filter(h=>state("sfu-appendix",false).at(h.location())).len()
          let refs=if p("manual_reference_count").match(regex("^[0-9]+$"))!=none{int(p("manual_reference_count"))}else{slots.at("bib_entries",default:()).len()}
          [#tr([Выпускная квалификационная работа по теме],[Final qualifying work entitled]) «#meta.title» #tr([содержит],[contains]) #count(pg,("страницу","страницы","страниц"),("page","pages")), #count(figs,("иллюстрацию","иллюстрации","иллюстраций"),("illustration","illustrations")), #count(tbls,("таблицу","таблицы","таблиц"),("table","tables")), #count(eqs,("формулу","формулы","формул"),("equation","equations")), #count(apps,("приложение","приложения","приложений"),("appendix","appendices")), #count(refs,("использованный источник","использованных источника","использованных источников"),("reference","references"))#if has(p("graphic_sheets")){[, #p("graphic_sheets") #tr([листов графического материала],[drawing sheets])]}#text(".")]
          parbreak()
        }
        if meta.keywords.len()>0{upper(meta.keywords);parbreak()}
        s("abstract")
      })
      pagebreak(weak:true)
    }
    set page(margin:margin,background:if project{project-frame()}else{none})
    if not research and has(s("abstract-en")){part([Annotation],text(lang:"en",s("abstract-en")))}
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([Содержание],[Contents]),{
        set par(first-line-indent:0pt)
        outline(title:none,depth:3,indent:7pt)
        omitted-section-notice
      },listed:false)
    }else{omitted-section-notice}
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    for (key,ru,eng) in (("conclusion",[Заключение],[Conclusion]),("abbreviations",[Список сокращений],[Abbreviations]),("glossary",[Словарь терминов],[Glossary])){
      if has(s(key)) and (key!="glossary" or research){part(tr(ru,eng),s(key))}
    }
    if not research and has(s("glossary")) {block(width:100%,above:6pt,below:6pt,tr([Словарь терминов включается в диссертацию на степень кандидата или доктора наук. Выберите соответствующую степень.],[The glossary is included in a Candidate or Doctor of Sciences dissertation. Select the applicable degree.]))}
    if named and has(s("abstract-cover-verso")) {block(width:100%,above:6pt,below:6pt,tr([Оборот титульного листа автореферата не входит в этот PDF. Выберите научную степень и вывод «Автореферат».],[The reverse of the abstract title page is not included in this PDF. Select a research degree and Author’s abstract output.]))}
    if named and has(s("publications")) {block(width:100%,above:6pt,below:6pt,tr([Список публикаций по теме диссертации выводится в автореферате: выберите научную степень и вывод «Автореферат».],[The list of publications is included in the author’s abstract. Select a research degree and Author’s abstract output.]))}
    bib()
    if has(s("appendix")){
      pagebreak(weak:true)
      state("sfu-appendix",false).update(true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#tr([Приложение],[Appendix]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
      })
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        reset-numbering()
        context centerline([#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #app(counter(heading).get().first())])
        centerline(h.body)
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
