#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"bachelor-economics")
  let econ=degree=="bachelor-economics"
  let master=degree=="master-philosophy"
  let research=degree in ("candidate","doctor")
  let referat=research and p("output")=="referat"
  let doctor=degree=="doctor"
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let faculty=if has(p("faculty")){p("faculty")}else if econ{[ШКОЛА ЭКОНОМИКИ И МЕНЕДЖМЕНТА]}else{[ШКОЛА ГУМАНИТАРНЫХ НАУК]}
  let department=if has(p("department")){p("department")}else if econ{[Департамент социально-экономических исследований и регионального развития]}else{[Кафедра философии]}
  let field=if has(p("field")){p("field")}else if econ{[38.03.01 Экономика]}else if master{[47.04.01 Философия]}else{[47.03.01 Философия]}
  let profile=if has(p("profile")){p("profile")}else if econ{[Совместная программа бакалавриата по экономике НИУ ВШЭ и ДВФУ]}else{[]}
  let gap=10.15pt
  let margin=(left:if econ{35mm}else if master{20mm}else{25mm},right:10mm,top:20mm,bottom:20mm)
  set document(title:meta.title,author:names)
  set text(lang:"ru",font:latin-serif,size:14pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:if econ{(left:20mm,right:20mm,top:20mm,bottom:20mm)}else{margin},numbering:none,header:none,footer:none)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let centerline(t)=block(width:100%,align(center,t))
  let org=[Федеральное государственное автономное образовательное учреждение высшего образования \ *«Дальневосточный федеральный университет»*]
  let ministry=[МИНИСТЕРСТВО НАУКИ И ВЫСШЕГО ОБРАЗОВАНИЯ РОССИЙСКОЙ ФЕДЕРАЦИИ]
  let academic-header()={
    centerline(text(size:12pt,ministry))
    centerline(text(size:12pt,org))
    if econ{centerline([(ДВФУ)])}
    v(3mm)
    centerline(strong(upper(faculty)))
    centerline(strong(department))
  }
  let signline(v,label:[подпись])=block(width:100%,{
    align(center,v)
    line(length:100%,stroke:.4pt)
    align(center,text(size:9pt,label))
  })
  let signpair(person)=grid(columns:(2fr,3fr),column-gutter:2mm,align:center+bottom,signline([]),signline(person,label:[И.О. Фамилия]))
  let date-line()="«____» ______________ 20___ г."
  let signentry(role,person,rank:[],dated:true)=block(width:100%,{
    role
    if has(rank){parbreak();rank}
    parbreak()
    signpair(person)
    if dated{date-line()}
  })
  if research{
    set par(leading:gap,spacing:gap)
    if not referat{
      centerline([Федеральное государственное автономное образовательное учреждение \ высшего образования \ «Дальневосточный федеральный университет»])
      if has(p("partner")){centerline(p("partner"))}
    }
    v(.42fr)
    align(right,[На правах рукописи])
    v(.56fr)
    if named{centerline(author)}
    v(.35fr)
    centerline(upper(meta.title))
    v(.35fr)
    centerline(p("specialty"))
    v(.48fr)
    centerline(if referat{[АВТОРЕФЕРАТ]}else{[Диссертация]})
    centerline([#if referat{[диссертации]} на соискание ученой степени \ #if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук])
    v(.52fr)
    if named and not referat{
      align(left,block(width:75%,[
        #if doctor{[Научный консультант]}else{[Научный руководитель]} \
        #p("supervisor_rank") \ #p("supervisor")
      ]))
    }
    v(.7fr)
    centerline([Владивосток – #p("year")])
  }else{
    if econ{v(23mm)}
    academic-header()
    v(if econ{.30fr}else{.48fr})
    if named{centerline(author)}
    v(if econ{.12fr}else{.25fr})
    if econ{
      centerline(strong([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА]))
      centerline([бакалаврская работа])
      v(5mm)
      centerline(strong(upper(meta.title)))
      v(5mm)
      centerline([по направлению подготовки #field])
      centerline(profile)
    }else{
      centerline(strong(upper(meta.title)))
      v(6mm)
      centerline(strong([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА]))
      centerline([по образовательной программе подготовки \ #if master{[магистров]}else{[бакалавров]} по направлению #field])
      if has(profile){centerline([образовательная программа #profile])}
      if not master and named{
        v(.40fr)
        align(right,block(width:56%,{
          [Студент гр. #p("group")]
          signline([])
          v(3mm)
          [Научный руководитель #p("supervisor_rank")]
          signpair(p("supervisor"))
          date-line()
        }))
      }
    }
    v(1fr)
    centerline([Владивосток])
    centerline(p("year"))
  }
  pagebreak(weak:true)
  if not research and named{
    set text(size:12pt)
    set par(leading:2pt,spacing:4pt,justify:false)
    let col-a={
      [В материалах данной выпускной квалификационной работы не содержатся сведения, составляющие государственную тайну, и сведения, подлежащие экспортному контролю.]
      v(3mm)
      signentry([Уполномоченный по экспортному контролю],p("controller"))
      v(1fr)
      [Защищена в ГЭК с оценкой #p("mark")]
      line(length:100%,stroke:.4pt)
      signentry([Секретарь ГЭК],p("secretary"))
    }
    let col-b={
      [Автор работы #author]
      if has(p("group")){parbreak();[группа #p("group")]}
      signline([])
      date-line()
      v(5mm)
      signentry([Руководитель ВКР],p("supervisor"),rank:p("supervisor_rank"))
      if econ and has(p("cosupervisor")){
        v(5mm)
        signentry([Назначен руководитель от НИУ ВШЭ],p("cosupervisor"),rank:p("cosupervisor_rank"),dated:false)
      }
      if not econ and has(p("consultant")){
        v(5mm)
        signentry([Консультант],p("consultant"))
      }
      if not econ and has(p("reviewer")){
        v(5mm)
        signentry([Назначен рецензент],p("reviewer"),rank:p("reviewer_rank"),dated:false)
      }
      if econ{
        v(5mm)
        signentry([Нормоконтролер],p("norm_control"))
      }
      v(1fr)
      signentry([«Допустить к защите» \ #if econ{[Директор Департамента]}else{[Зав. кафедрой]}],p("head"))
    }
    grid(columns:(1fr,1fr),column-gutter:9mm,align:left+top,block(height:235mm,col-a),block(height:235mm,col-b))
    pagebreak(weak:true)
    counter(page).update(2)
  }
  set page(margin:margin,numbering:"1",header:if research{context align(center,text(size:12pt,counter(page).display("1")))}else{none},footer:if research{none}else{context align(center,counter(page).display("1"))})
  if not research and named and has(s("assignment")){
    academic-header()
    v(10mm)
    centerline(strong([ЗАДАНИЕ]))
    centerline([на выпускную квалификационную работу])
    [студенту(ке) #author, группа #p("group")]
    parbreak()
    [на тему #meta.title]
    parbreak()
    [Руководитель ВКР #p("supervisor_rank") #p("supervisor")]
    v(5mm)
    s("assignment")
    v(1fr)
    [Срок предоставления работы #date-line()]
    parbreak()
    [Дата выдачи задания #date-line()]
    parbreak()
    signentry([Руководитель ВКР],p("supervisor"),dated:false)
    signentry([Задание получил],author,dated:false)
    pagebreak(weak:true)
  }
  let indent=if research{15mm}else{12.5mm}
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:(amount:indent,all:true))
  set heading(numbering:"1.1")
  let headsize=if research or econ{14pt}else{16pt}
  show heading:set text(size:headsize,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
  show heading:set block(above:gap+14pt-headsize,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if not referat and h.numbering!=none{
      pagebreak(weak:true)
      if research{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
      }
    }
    align(center,h)
  }
  show heading.where(level:2):h=>align(center,h)
  show heading.where(level:3):h=>align(center,h)
  let section(title,body,listed:true,newpage:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    if newpage{pagebreak(weak:true)}
    block(width:100%,sticky:true,if owned-root==none{heading(numbering:none,outlined:listed,title)}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}})
    remaining-slot
  }
  show heading.where(numbering:none):h=>align(center,h)
  let letters="АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"
  let app(n)=if econ{str(n)}else{letters.clusters().at(n - 1,default:str(n))}
  let ins=state("fefu-appendix",false)
  let one-app()=econ and query(heading.where(level:1)).filter(h=>ins.at(h.location())).len()==1
  set figure(numbering:if research and not referat{n=>[#counter(heading).get().first().#n]}else{"1"},gap:5pt)
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:[Таблица])
  show figure.where(kind:image):set figure(supplement:[Рисунок])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:if research{12pt}else{14pt},weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:cap=>context block(width:100%,sticky:true,{
    if cap.kind==table and econ and cap.numbering!=none{
      align(right,[Таблица #numbering(cap.numbering,..cap.counter.get())])
      align(center,cap.body)
    }else{align(if cap.kind==table{left}else{center},cap)}
  })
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
      let in-appendix=ins.at(f.location())
      let chapter=if in-appendix or research{counter(heading).at(f.location()).first()}else{0}
      let tail=state("fefu-end-"+str(if in-appendix{1}else{0})+"-"+str(chapter)+"-"+str(counter(figure.where(kind:table)).at(f.location()).first()),0)
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let cont=cell.y==0 and here().page()>f.location().page()
        let final=here().page()==tail.final()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let cap=block(width:w,align(if econ{right}else{left},text(size:if research{12pt}else{14pt},[#if final{[Окончание таблицы]}else{[Продолжение таблицы]} #num])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if cell.y==0 and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          if cell.y==0{
            align(center,cell.body)
          }else{align(left,cell)}
        })
      }
      f
      context tail.update(here().page())
    }
  }
  set math.equation(numbering:"(1)",supplement:[Формула],number-align:right)
  show math.equation.where(block:true):set block(above:14pt+gap,below:14pt+gap)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      link(e.location(),if ins.at(e.location()) and not econ{[(#app(counter(heading).at(e.location()).first()).#n)]}else{[(#n)]})
    }else if e!=none and e.func()==figure and e.kind in (table,image) and e.numbering!=none{
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let a=ins.at(e.location())
      let num=if a and not econ{[#app(counter(heading).at(e.location()).first()).#n]}else if research and not referat{[#counter(heading).at(e.location()).first().#n]}else{[#n]}
      link(e.location(),[#if e.kind==table{[таблица]}else{[рисунок]} #num])
    }else{r}
  }
  let bib()={
    let title=if research{[Список использованной литературы]}else{[Список использованных источников]}
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{section(title,s("bib_manual"))}
    else if has(s("bibliography")){section(title,render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm))}
  }
  if named and not referat and (has(s("abstract-cover-verso")) or has(s("publications"))){block(width:100%,above:6pt,below:6pt,[Оборот титульного листа и список работ относятся к автореферату кандидатской или докторской диссертации. Выберите режим автореферата.])}
  if referat{
    set heading(numbering:none)
    if named and has(s("abstract-cover-verso")){
      s("abstract-cover-verso")
      pagebreak(weak:true)
    }
    if has(s("introduction")){section([Общая характеристика работы],s("introduction"),listed:false,owned-heading:true)}
    section([Основное содержание работы],s("body"),listed:false,newpage:false)
    if has(s("conclusion")){section([Заключение],s("conclusion"),listed:false,newpage:false)}
    if has(s("publications")){section([Список работ, опубликованных по теме диссертации],s("publications"),listed:false,newpage:false)}
    bib()
  }else{
    context if query(heading.where(outlined:true)).len()>0{
      section(if econ or research{[Оглавление]}else{[Содержание]},{
        set par(first-line-indent:0pt)
        outline(title:none,depth:3,indent:7pt)
      },listed:false)
    }
    if has(s("introduction")){section([Введение],s("introduction"),owned-heading:true)}
    if has(s("abbreviations")){section([Термины, определения и сокращения],s("abbreviations"))}
    s("body")
    if has(s("conclusion")){section([Заключение],s("conclusion"))}
    if has(s("glossary")){section([Глоссарий],s("glossary"))}
    if econ and has(s("ai-disclosure")){section([Описание применения генеративной модели],s("ai-disclosure"))}
    bib()
    if has(s("appendix")){
      pagebreak(weak:true)
      ins.update(true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[Приложение#if not one-app(){[ #app(a.first())]}]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}
      })
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        if not econ{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        context block(width:100%,sticky:true,{
          align(if econ{right}else{center},[Приложение#if not one-app(){[ #app(counter(heading).get().first())]}])
          centerline(h.body)
        })
      }
      let a=s("appendix")
      let c=if a.has("children"){a.children}else{(a,)}
      let apbody={
        if not c.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,[Дополнительные материалы])}
        a
      }
      if not econ{
        set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
        apbody
      }else{apbody}
    }
    if not research and named and p("document_version")=="deposit" and has(s("supervisor-review")){
      pagebreak(weak:true)
      set page(numbering:none,header:none,footer:none)
      s("supervisor-review")
    }
  }
}
