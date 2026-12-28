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
  let gap=10.15pt
  set document(title:meta.title,author:names)
  set text(font:latin-serif,size:14pt,fill:black,lang:tr("ru","en"),top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
  set par(leading:4pt,spacing:4pt,justify:false,first-line-indent:0pt)
  let centerline(x)=block(width:100%,align(center,x))
  let org=[Федеральное государственное автономное образовательное учреждение высшего образования «Уральский федеральный университет имени первого Президента России Б. Н. Ельцина»]
  if not research{
    set text(size:12pt)
    centerline([Министерство науки и высшего образования Российской Федерации])
    centerline(org)
    v(8mm)
    let field(label,value)=grid(columns:(36mm,1fr),align:left+top,column-gutter:4mm,label,
      block(width:100%,{value;line(length:100%,stroke:.4pt)}))
    field([Институт],p("research_institute"))
    field([Кафедра/департамент],p("department"))
    if named and (has(p("agreement")) or has(p("approval"))){
      v(7mm)
      grid(columns:(1fr,1fr),align:left+top,column-gutter:12mm,
        if has(p("agreement")){[СОГЛАСОВАНО \ #p("agreement") \ #line(length:35mm,stroke:.4pt) \ Дата: #line(length:23mm,stroke:.4pt)]}else{[]},
        if has(p("approval")){[УТВЕРЖДАЮ \ #p("approval") \ #line(length:35mm,stroke:.4pt) \ Дата: #line(length:23mm,stroke:.4pt)]}else{[]})
    }
    v(1.1fr)
    centerline(text(size:14pt,if degree=="master"{[МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ]}else if degree=="specialist-work"{[ДИПЛОМНАЯ РАБОТА]}else if degree=="specialist-project"{[ДИПЛОМНЫЙ ПРОЕКТ]}else{[ВЫПУСКНАЯ КВАЛИФИКАЦИОННАЯ РАБОТА]}))
    v(9mm)
    centerline(text(size:14pt,upper(meta.title)))
    if has(p("field")){centerline(p("field"))}
    v(.5fr)
    if named{
      let signed(role,name)={
        grid(columns:(58mm,1fr),align:left+top,column-gutter:8mm,role,
          block(width:100%,{align(center,name);line(length:100%,stroke:.4pt);align(center,text(size:9pt,[Ф.И.О.]));v(5mm);line(length:100%,stroke:.4pt);align(center,text(size:9pt,[подпись]))}))
      }
      signed([Руководитель/Научный руководитель:],p("supervisor"))
      if has(p("supervisor_rank")){field([Должность, ученая степень, ученое звание:],p("supervisor_rank"))}
      v(3mm)
      signed([Нормоконтролер:],p("norm_controller"))
      v(3mm)
      signed([Студент группы #p("group")],names.join(", "))
    }
    v(1fr)
    centerline([Екатеринбург])
    centerline(p("year"))
  }else{
    centerline(tr(org,[Ural Federal University named after the First President of Russia B. N. Yeltsin]))
    if not referat{
      centerline(p("research_institute"))
      centerline(p("department"))
    }
    v(.5fr)
    align(right,tr([На правах рукописи],[As a manuscript]))
    if referat and named{align(right,line(length:30mm,stroke:.4pt))}
    v(.8fr)
    if named{centerline(strong(names.join(", ")))}
    v(.5fr)
    centerline(strong(upper(meta.title)))
    v(.5fr)
    centerline([#tr([Специальность],[Specialty]) #p("specialty")])
    v(.5fr)
    centerline(if en{[#if referat{[Dissertation abstract]}else{[Dissertation]} for the degree of #if doctor{[Doctor]}else{[Candidate]} of #p("science_branch_en")]}else{[#if referat{[Автореферат диссертации]}else{[Диссертация]} на соискание ученой степени #if doctor{[доктора]}else{[кандидата]} #p("science_branch") наук]})
    v(.8fr)
    if not referat and named and has(p("supervisor")){
      align(right,block(width:70%,align(right,[
        #if doctor{tr([Научный консультант:],[Scientific consultant:])}else{tr([Научный руководитель:],[Scientific supervisor:])} \
        #p("supervisor_rank") \
        #p("supervisor")
      ])))
    }
    v(.5fr)
    centerline([#tr([Екатеринбург],[Yekaterinburg]) – #p("year")])
    v(7mm)
  }
  pagebreak(weak:true)
  set page(numbering:"1",header:if research and not referat{context align(center,counter(page).display("1"))}else{none},footer:if research and not referat{none}else{context align(center,counter(page).display("1"))})
  set par(leading:gap,spacing:gap,justify:true,first-line-indent:12.5mm)
  set heading(numbering:if referat{none}else{"1.1"})
  show heading:set text(size:14pt,weight:"bold",hyphenate:false)
  show heading:set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none and not referat{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    align(center,if research and not referat{h}else{upper(h)})
  }
  show heading.where(level:2):h=>pad(left:12.5mm,h)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:3):h=>pad(left:12.5mm,h)
  show heading.where(level:4):h=>pad(left:12.5mm,h)
  show outline.entry.where(level:1):it=>if not research{upper(it)}else{it}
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
      set table(stroke:(_,y)=>(top:if y==0{none}else{.5pt},bottom:.5pt,left:if y==0{none}else{.5pt},right:if y==0{none}else{.5pt}))
      show table.cell:cell=>context{
        let cont=cell.y==0 and here().page()>f.location().page()
        let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let cap=block(width:w,align(left,text(size:12pt,[#tr([Продолжение таблицы],[Continuation of Table]) #num])))
        let space=if cont{measure(cap,width:w).height+5pt}else{0pt}
        block(width:if equal{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if cell.y==0 and cell.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:space,line(length:w,stroke:.5pt))
          }
          if cont{v(space,weak:false)}
          cell
        })
      }
      f
    }
  }
  set math.equation(numbering:if referat{"(1)"}else{n=>[(#chapter-num(n))]},supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:gap,below:gap)
  show footnote.entry:set text(size:10pt)
  let bib-title=tr(if research{[СПИСОК ЛИТЕРАТУРЫ]}else{[СПИСОК ИСПОЛЬЗОВАННЫХ ИСТОЧНИКОВ]},[REFERENCES])
  let bib()={
    if has(s("bibliography")){part(bib-title,render-bib(s("bibliography"),size:14pt,leading:gap,hanging-indent:12.5mm))}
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
    if not research and has(s("assignment")){part([ЗАДАНИЕ НА ВЫПОЛНЕНИЕ ВКР],s("assignment"),listed:false)}
    if not research and has(s("abstract")){
      part([РЕФЕРАТ],{
        if has(p("abstract_counts")){p("abstract_counts");parbreak()}
        if has(meta.keywords){block(width:100%,upper(meta.keywords))}
        s("abstract")
      },listed:false)
    }
    let omitted-section-notice={
      if research and has(s("abstract")) {
        block(width:100%,above:8pt,below:8pt,tr([Автореферат не включён в этот PDF. Выберите «Автореферат» в настройках экспорта для отдельного файла.],[The author abstract is not included in this PDF. Select Author abstract in the export options to create the separate file.]))
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([СОДЕРЖАНИЕ],[CONTENTS]),{outline(title:none,depth:4,indent:12pt);omitted-section-notice},listed:false)
      pagebreak(weak:true)
    }else{omitted-section-notice}
    if not research and has(s("graphic-materials")){part([ПЕРЕЧЕНЬ ГРАФИЧЕСКИХ МАТЕРИАЛОВ],s("graphic-materials"))}
    if not research and has(s("glossary")){part([ТЕРМИНЫ И ОПРЕДЕЛЕНИЯ],s("glossary"))}
    if not research and has(s("abbreviations")){part([ПЕРЕЧЕНЬ СОКРАЩЕНИЙ И ОБОЗНАЧЕНИЙ],s("abbreviations"))}
    if has(s("introduction")){part(tr([ВВЕДЕНИЕ],[INTRODUCTION]),s("introduction"),owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([ЗАКЛЮЧЕНИЕ],[CONCLUSION]),s("conclusion"))}
    if research and has(s("abbreviations")){part(tr([Список сокращений и условных обозначений],[List of abbreviations]),s("abbreviations"))}
    if research and has(s("glossary")){part(tr([Словарь терминов],[Glossary]),s("glossary"))}
    bib()
    if has(s("appendix")){
      pagebreak(weak:true)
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
        centerline(upper(h.body))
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
  if named and not referat and (has(s("abstract-cover-verso")) or has(s("publications"))){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([Оборот обложки автореферата и отдельный список публикаций не включены в этот формат. Для их экспорта выберите кандидатскую или докторскую степень и автореферат.],[The abstract cover verso and separate publications list are not included in this format. Select the Candidate or Doctor degree and dissertation abstract to export them.])))}
}
