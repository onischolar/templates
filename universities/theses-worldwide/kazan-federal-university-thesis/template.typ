#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let ba=degree=="bachelor"
  let research=degree in ("candidate","doctor")
  let doctor=degree=="doctor"
  let referat=not ba and p("output",d:"thesis")=="referat"
  let en=research and p("document_language",d:"ru")=="en"
  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let booklet=referat and not research
  let paper=if booklet{"a5"}else{"a4"}
  let margin=(left:if booklet{20mm}else if ba{30mm}else{25mm},right:if booklet{15mm}else if ba{15mm}else{10mm},top:20mm,bottom:20mm)
  let gap=if booklet{3.71pt}else{10.15pt}
  let title-gap=if referat{gap}else if ba{40pt}else{34.3pt}
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:14pt,lang:tr("ru","en"),fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:paper,margin:margin,numbering:none,header:none,footer:none)
  set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  let centerline(b)=block(width:100%,align(center,b))
  let org=[«КАЗАНСКИЙ (ПРИВОЛЖСКИЙ) ФЕДЕРАЛЬНЫЙ УНИВЕРСИТЕТ»]
  let institute=[ИНСТИТУТ ФИЛОЛОГИИ И МЕЖКУЛЬТУРНОЙ КОММУНИКАЦИИ]
  if not research and not booklet{
    set text(size:12pt)
    set par(leading:3pt,spacing:3pt)
    centerline(strong([Министерство науки и высшего образования Российской Федерации]))
    centerline(strong([Федеральное государственное автономное образовательное учреждение высшего образования]))
    centerline(strong(org))
    v(4mm)
    centerline(institute)
    v(3mm)
    centerline([#upper(p("school"))])
    centerline(p("department"))
    v(4mm)
    let field(label,val,desc)=grid(columns:(auto,1fr),column-gutter:4pt,align:left+top,label,block(width:100%,{val;line(length:100%,stroke:.4pt);text(size:9pt,align(center,desc))}))
    field([Направление подготовки (специальность):],p("field"),[(шифр и наименование)])
    v(2mm)
    field([Профиль (магистерская программа):],p("programme"),[(наименование)])
    v(if ba{7mm}else{14mm})
    centerline(text(size:14pt,if ba{strong([ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА])}else{[МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ]}))
    v(if ba{3mm}else{8mm})
    centerline(text(size:14pt,strong(meta.title)))
    v(8mm)
    if named{
      let sig(role,info,person)={
        grid(columns:(1fr,29mm,1fr),column-gutter:4mm,align:left+top,
          block({role;if has(info){parbreak();info}}),
          align(bottom, line(length:100%,stroke:.4pt)),
          align(bottom,person),
        )
      }
      sig([Обучающийся #p("course") курса],[группы #p("group")],names.join(", "))
      v(7mm)
      sig([Научный руководитель],p("supervisor_rank"),p("supervisor"))
      if has(p("supervisor_2")){v(5mm);sig([Научный руководитель],p("supervisor_rank_2"),p("supervisor_2"))}
      if has(p("consultant")){v(5mm);sig([Консультант],p("consultant_rank"),p("consultant"))}
      v(7mm)
      sig([Заведующий кафедрой #p("department")],p("head_rank"),p("head"))
    }
    v(1fr)
    centerline([Казань – #p("year")])
    v(10mm)
  }else{
    let cover(english,extra:false)={
      let t(a,b)=if english{b}else{a}
      set text(lang:t("ru","en"))
      if not referat{
        centerline(t([ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ #org],[Kazan Federal University]))
        if extra and has(p("research_institute_ru")){centerline(p("research_institute_ru"))}
        else if has(p("research_institute")){centerline(p("research_institute"))}
      }
      v(.5fr)
      align(right,emph(t([На правах рукописи],[As a manuscript])))
      if named{align(right,line(length:30mm,stroke:.4pt))}
      v(.55fr)
      if named{centerline(strong(if extra{p("author_ru")}else{names.join(", ")}))}
      v(.55fr)
      centerline(strong(if extra{p("title_ru")}else{meta.title}))
      v(7mm)
      if research{centerline(if extra{p("specialty_ru")}else{p("specialty")})}
      else{centerline(p("field"))}
      v(.55fr)
      if booklet{
        centerline([АВТОРЕФЕРАТ])
        centerline([магистерской диссертации])
      }else{
        centerline(if referat{t([АВТОРЕФЕРАТ ДИССЕРТАЦИИ],[DISSERTATION ABSTRACT])}else{t([ДИССЕРТАЦИЯ],[DISSERTATION])})
        centerline(t([на соискание ученой степени],[for the degree of]))
        centerline(if english{[#if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]})
      }
      v(.55fr)
      if not referat and named and has(p("supervisor")){
        align(right,block(width:65%,align(right,{
          if doctor{t([Научный консультант:],[Scientific consultant:])}else{t([Научный руководитель:],[Scientific supervisor:])}
          linebreak()
          if extra{p("supervisor_ru")}else{p("supervisor")}
          if not extra and has(p("supervisor_rank")){linebreak();p("supervisor_rank")}
        })))
      }
      v(.6fr)
      centerline([#t([Казань],[Kazan]) – #p("year")])
    }
    cover(en)
    if en and not referat{
      pagebreak(weak:true)
      cover(false,extra:true)
    }
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if ba{none}else{context align(center,counter(page).display("1"))},footer:if ba{context align(center,counter(page).display("1"))}else{none})
  set par(first-line-indent:if booklet{10mm}else{12.5mm},leading:gap,spacing:gap,justify:true)
  let mainnum(..n)={
    let a=n.pos()
    if not research and a.len()==1{[Глава #a.first().]}
    else{numbering("1.1",..a)}
  }
  set heading(numbering:if referat{none}else{mainnum})
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show heading:set block(above:title-gap,below:title-gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and not referat{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    align(center,if not research and h.numbering!=none{upper(h)}else{h})
  }
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set align(center)
  show outline.entry.where(level:1):it=>if not research and it.element.numbering==mainnum{upper(it)}else{it}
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
  set figure(gap:6pt,numbering:if referat{"1"}else{chapter-num})
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:14pt,weight:"regular",hyphenate:false)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:gap,justify:false)
  show figure.caption:cap=>block(width:100%,sticky:true,align(if cap.kind==table{left}else{center},cap))
  set table(stroke:.5pt,align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header{f}
    else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let avail=(if booklet{148mm}else{210mm}) - margin.left - margin.right
      let w=if equal{avail}else{measure(t,width:avail).width}
      let key=("kfu-table-end",f.location())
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
          cell
        })
      }
      f
      metadata(key)
    }
  }
  set math.equation(numbering:if referat{n=>[(#n)]}else{n=>[(#chapter-num(n))]},supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:24.15pt,below:24.15pt)
  show footnote.entry:set text(size:10pt)
  if referat{
    if named and has(s("abstract-cover-verso")){s("abstract-cover-verso");pagebreak(weak:true)}
    if has(s("abstract")){part(tr([Общая характеристика работы],[General description]),s("abstract"),listed:false)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"),listed:false)}
    if has(s("publications")){part(tr([Список работ, опубликованных автором],[List of author's publications]),s("publications"),listed:false)}
    if has(s("bibliography")){part(tr([Список литературы],[References]),render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm),listed:false)}
    else if has(s("bib_manual")){part(tr([Список литературы],[References]),s("bib_manual"),listed:false)}
  }else{
    let omitted-section-notice={
      if named and (has(s("abstract-cover-verso")) or has(s("publications"))){block(width:100%,above:8pt,below:8pt,tr([Оборот титульного листа и список работ выводятся отдельно в режиме автореферата.],[The cover verso and publications list are exported separately in Author abstract mode.]))}
      if not ba and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
      if ba and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Аннотация не включена в текст работы этого уровня. Сохраните её отдельным документом.],[The abstract is not included in the thesis format for this degree. Keep it as a separate document.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([ОГЛАВЛЕНИЕ],[CONTENTS]),{outline(title:none,depth:4,indent:12pt);omitted-section-notice},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if has(s("introduction")){part(tr([Введение],[Introduction]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Заключение],[Conclusion]),s("conclusion"))}
    if research and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[List of abbreviations]),s("abbreviations"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    if has(s("bibliography")){part(tr([Список литературы],[References]),render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm))}
    else if has(s("bib_manual")){part(tr([Список литературы],[References]),s("bib_manual"))}
    if not research and has(s("abbreviations")){part([Список сокращений],s("abbreviations"))}
    if not research and has(s("glossary")){part([Словарь терминов],s("glossary"))}
    if has(s("illustrations")){part(tr([Список иллюстративного материала],[List of illustrations]),s("illustrations"))}
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      let letters=if en{"ABCDEFGHJKLMNPQRSTUVWXYZ"}else{"АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ"}
      let app(n)=if research{letters.clusters().at(n - 1,default:str(n))}else{str(n)}
      set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{[#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #app(a.first())]}else{[#app(a.first()).#numbering("1.1",..a.slice(1))]}})
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context align(if ba{right}else{center},[#tr([ПРИЛОЖЕНИЕ],[APPENDIX]) #app(counter(heading).get().first())])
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
