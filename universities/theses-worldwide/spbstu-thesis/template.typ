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
  let en=p("document_language",d:"ru")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let margin=(left:if research{25mm}else{20mm},right:if research{10mm}else{20mm},top:20mm,bottom:20mm)
  let gap=if research{10.15pt}else{5.32pt}
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:14pt,lang:tr("ru","en"),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  let centerline(b)=block(width:100%,align(center,b))
  let school-ru=[Санкт-Петербургский политехнический университет Петра Великого]
  let school-en=[Peter the Great St. Petersburg Polytechnic University]
  let alt(k,other)=if other{p(k+"_"+ "other")}else{p(k)}
  let deg(english)=if english{
    if degree=="bachelor"{[BACHELOR'S THESIS]}else if degree=="specialist"{[GRADUATE WORK]}else{[MASTER'S DISSERTATION]}
  }else{
    if degree=="bachelor"{[РАБОТА БАКАЛАВРА]}else if degree=="specialist"{[ДИПЛОМНАЯ РАБОТА]}else{[МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ]}
  }
  if not research{
    let cover(english)={
      let t(a,b)=if english{b}else{a}
      let other=english!=en
      let value(k)=alt(k,other)
      set text(size:12pt,lang:t("ru","en"))
      set par(leading:3pt,spacing:3pt)
      centerline(t([Министерство науки и высшего образования Российской Федерации],[Ministry of Science and Higher Education of the Russian Federation]))
      centerline(t(school-ru,school-en))
      centerline(t([Институт промышленного менеджмента, экономики и торговли],[Institute of Industrial Management, Economics and Trade]))
      centerline(if has(value("school")){value("school")}else{t([Высшая школа],[Graduate School])})
      v(6mm)
      align(right,block(width:76mm,align(left,{
        t([Работа допущена к защите],[The work is admitted to defend])
        parbreak()
        t([Директор Высшей школы],[Head of the Graduate School])
        parbreak()
        if named{value("director")}
        line(length:58mm,stroke:.4pt)
        p("approval_date")
      })))
      v(10mm)
      centerline(strong(text(14pt,t([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА],[GRADUATE QUALIFICATION PAPER]))))
      centerline(strong(text(14pt,deg(english))))
      v(9mm)
      centerline(strong(text(14pt,if other{p("title_other")}else{meta.title})))
      v(6mm)
      let field(label,val,caption)={
        grid(columns:(auto,1fr),column-gutter:5pt,align:left+top,label,block(width:100%,{val;line(length:100%,stroke:.4pt);text(size:9pt,align(center,caption))}))
      }
      field(t(if degree=="specialist"{[по специальности]}else{[по направлению подготовки]},if degree=="specialist"{[Specialty]}else{[Field of study]}),value("field"),t([(код и наименование направления подготовки)],[(code and name)]))
      v(5mm)
      field(t([Направленность (профиль)],[Educational program]),value("programme"),t([(код и наименование образовательной программы)],[(code and name)]))
      v(8mm)
      if named{
        let signature(label,val,rank:none)=(
          block({label;if has(rank){parbreak();rank}}),
          align(center,line(length:100%,stroke:.4pt)),
          val,
        )
        let rows=(
          ..signature(t([Выполнил студент гр. #p("group")],[Completed by student gr. #p("group")]),if other{p("author_other")}else{names.join(", ")}),
          ..signature(if degree=="master"{t([Научный руководитель],[Scientific Supervisor])}else{t([Руководитель],[Supervisor])},value("supervisor"),rank:value("supervisor_rank")),
        )
        if has(value("consultant")){rows+=signature(t([Консультант],[Consultant]),value("consultant"))}
        if has(value("norm_controller")){rows+=signature(t([Консультант по нормоконтролю],[Consultant for standards compliance]),value("norm_controller"))}
        grid(columns:(1.1fr,26mm,1fr),column-gutter:4mm,row-gutter:8mm,align:left+top,..rows)
      }
      v(1fr)
      centerline([#t([Санкт-Петербург –],[St. Petersburg]) #p("year")])
      v(15mm)
    }
    cover(en)
    pagebreak(weak:true)
    cover(not en)
    pagebreak(weak:true)
  }else{
    let cover(english,other:false)={
      let t(a,b)=if english{b}else{a}
      set text(lang:t("ru","en"))
      set par(leading:gap,spacing:gap)
      if not referat{centerline(t(school-ru,school-en))}
      v(if referat{0pt}else{.7fr})
      align(right,emph(t([На правах рукописи],[As a manuscript])))
      v(.7fr)
      if named{centerline(strong(if other{p("author_other")}else{names.join(", ")}))}
      v(.5fr)
      centerline(strong(if other{p("title_other")}else{meta.title}))
      v(7mm)
      centerline(if other{p("specialty_other")}else{p("specialty")})
      v(.6fr)
      centerline(if referat{t([АВТОРЕФЕРАТ],[DISSERTATION ABSTRACT])}else{t([ДИССЕРТАЦИЯ],[DISSERTATION])})
      if referat{centerline(t([диссертации на соискание ученой степени],[for the degree of]))}
      else{centerline(t([на соискание ученой степени],[for the degree of]))}
      centerline(if english{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]})
      v(.6fr)
      if named and not referat and has(p("supervisor")){
        align(right,block(width:65%,align(right,{
          if doctor{t([Научный консультант:],[Scientific consultant:])}else{t([Научный руководитель:],[Scientific supervisor:])}
          parbreak()
          if other{p("supervisor_rank_other")}else{p("supervisor_rank")}
          parbreak()
          if other{p("supervisor_other")}else{p("supervisor")}
        })))
      }
      v(.7fr)
      centerline([#t([Санкт-Петербург],[St. Petersburg]) – #p("year")])
    }
    cover(en)
    if en and not referat{
      pagebreak(weak:true)
      cover(false,other:true)
    }
    pagebreak(weak:true)
  }
  set par(first-line-indent:if research{12.5mm}else{10mm},leading:gap,spacing:gap,justify:true)
  set heading(numbering:if referat{none}else if research{"1.1"}else{"1.1."})
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show heading:set block(above:if research{34.3pt}else{gap},below:if research{34.3pt}else{gap},sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and not referat{pagebreak(weak:true)}
    block(width:100%,below:if research{34.3pt}else{gap+19.32pt},align(center,if research{h}else{upper(h)}))
  }
  show outline.entry.where(level:1):it=>if research{it}else{upper(it)}
  show heading.where(level:2):h=>if research{align(center,h)}else{pad(left:10mm,h)}
  show heading.where(level:3):h=>if research{align(center,h)}else{pad(left:10mm,h)}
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
  if not research{
    if has(s("assignment")){part([ЗАДАНИЕ НА ВЫПОЛНЕНИЕ ВКР],s("assignment"),listed:false)}
    if has(s("assignment-back")){part([КАЛЕНДАРНЫЙ ГРАФИК],s("assignment-back"),listed:false)}
    let abstract(english,b)={
      if has(b){
        set text(lang:if english{"en"}else{"ru"})
        part(if english{[ABSTRACT]}else{[РЕФЕРАТ]},{
          context {
            let start=query(metadata).find(m=>m.value=="spbstu-main-start")
            let end=query(metadata).find(m=>m.value=="spbstu-main-end")
            let ap=query(metadata).find(m=>m.value=="spbstu-appendix-start")
            if start!=none and end!=none{
              let a=start.location().page()
              let b=end.location().page()
              let count(kind)=query(figure.where(kind:kind)).filter(f=>f.location().page()>=a and f.location().page()<=b).len()
              let apps=if ap==none{0}else{query(heading.where(level:1,outlined:true)).filter(h=>h.location().page()>=ap.location().page()).len()}
              centerline(if english{[#(b - a + 1) pages, #count(image) #if count(image)==1{[figure]}else{[figures]}, #count(table) #if count(table)==1{[table]}else{[tables]}, #apps #if apps==1{[appendix]}else{[appendices]}]}else{[#(b - a + 1) стр., #count(image) рис., #count(table) табл., #apps прил.]})
            }
          }
          if not english and meta.keywords.len()>0{set par(first-line-indent:0pt);[КЛЮЧЕВЫЕ СЛОВА: #upper(meta.keywords)];parbreak()}
          if english and has(p("keywords_en")){set par(first-line-indent:0pt);[KEYWORDS: #upper(p("keywords_en"))];parbreak()}
          b
        },listed:false)
      }
    }
    if en{abstract(true,s("abstract-en"));abstract(false,s("abstract"))}
    else{abstract(false,s("abstract"));abstract(true,s("abstract-en"))}
    pagebreak(weak:true)
    counter(page).update(7)
  }
  set page(numbering:"1",header:if research{context align(center,counter(page).display("1"))}else{none},footer:if research{none}else{context align(center,counter(page).display("1"))})
  if named and not referat and has(s("abstract-cover-verso")) {block(width:100%,above:6pt,below:6pt,tr([Оборот титульного листа автореферата выводится отдельно. Выберите научную степень и вывод «Автореферат».],[The reverse of the abstract title page is exported separately. Select a research degree and Author’s abstract output.]))}
  if referat and has(s("abstract-cover-verso")){
    s("abstract-cover-verso")
    pagebreak(weak:true)
  }
  set figure(gap:if research{6pt}else{19.32pt},numbering:"1")
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:14pt,hyphenate:false)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:gap,justify:false)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  set table(stroke:.5pt,align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:12pt,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:cell=>{
    show strong:it=>it.body
    cell
  }
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header{f}
    else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let avail=210mm - margin.left - margin.right
      let w=if equal{avail}else{measure(t,width:avail).width}
      let key=("spbstu-table-end",f.location())
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let ishead=cell.y==0
        let cont=ishead and here().page()>f.location().page()
        let end=query(metadata).find(m=>m.value==key)
        let final=end!=none and end.location().page()==here().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let label=if final and not research{tr([Окончание таблицы],[End of Table])}else{tr([Продолжение таблицы],[Continuation of Table])}
        let cap=block(width:w,above:0pt,below:0pt,align(left,text(size:12pt,[#label #num])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if ishead and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          show strong:it=>it.body
          cell
        })
      }
      f
      metadata(key)
    }
  }
  set math.equation(numbering:n=>[(#n)],supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:if research{24.15pt}else{19.32pt},below:if research{24.15pt}else{19.32pt})
  set footnote(numbering:"1)")
  show footnote.entry:set text(size:10pt)
  if not referat{
    let omitted-section-notice={
      if research and not referat and (has(s("abstract")) or has(s("abstract-en"))) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr(if research{[Оглавление]}else{[СОДЕРЖАНИЕ]},[CONTENTS]),{outline(title:none,depth:4,indent:12pt);omitted-section-notice},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
  }
  if not research and has(s("glossary")){part(tr([ОПРЕДЕЛЕНИЯ],[DEFINITIONS]),s("glossary"))}
  if not research and has(s("abbreviations")){part(tr([ОБОЗНАЧЕНИЯ И СОКРАЩЕНИЯ],[SYMBOLS AND ABBREVIATIONS]),s("abbreviations"))}
  if not research{pagebreak(weak:true);metadata("spbstu-main-start")}
  if has(s("introduction")){part(tr([ВВЕДЕНИЕ],[INTRODUCTION]),s("introduction"),owned-heading:true)}
  if referat and has(s("abstract")){part(tr([ОБЩАЯ ХАРАКТЕРИСТИКА РАБОТЫ],[GENERAL CHARACTERISTICS]),s("abstract"))}
  s("body")
  if has(s("conclusion")){part(tr([ЗАКЛЮЧЕНИЕ],[CONCLUSION]),s("conclusion"))}
  if research and has(s("abbreviations")){part(tr([СПИСОК СОКРАЩЕНИЙ И УСЛОВНЫХ ОБОЗНАЧЕНИЙ],[LIST OF ABBREVIATIONS]),s("abbreviations"))}
  if research and has(s("glossary")){part(tr([СЛОВАРЬ ТЕРМИНОВ],[GLOSSARY]),s("glossary"))}
  if has(s("bibliography")){part(tr(if research{[СПИСОК ЛИТЕРАТУРЫ]}else{[СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ]},[REFERENCES]),render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:if research{12.5mm}else{10mm}))}
  else if has(s("bib_manual")){part(tr([СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ],[REFERENCES]),s("bib_manual"))}
  if has(s("illustrations")){part(tr([СПИСОК ИЛЛЮСТРАТИВНОГО МАТЕРИАЛА],[LIST OF ILLUSTRATIONS]),s("illustrations"))}
  if has(s("publications")){part(tr(if research{[СПИСОК РАБОТ, ОПУБЛИКОВАННЫХ АВТОРОМ]}else{[СВЕДЕНИЯ ОБ УЧАСТИИ АВТОРА В НАУЧНОЙ РАБОТЕ]},[LIST OF AUTHOR'S PUBLICATIONS]),s("publications"))}
  if not research{metadata("spbstu-main-end")}
  if has(s("appendix")){
    pagebreak(weak:true)
    metadata("spbstu-appendix-start")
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
