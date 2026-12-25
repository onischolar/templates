#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let get(k, d: "") = meta.at(k, default: d)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let degree = get("degree", d: "master")
  let research = degree in ("candidate", "doctor")
  let finance = get("format", d: "finance") == "finance" and not research
  let en = get("document-language") == "en"
  let tr(a,b) = if en { b } else { a }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let name = if names.len() > 0 { names.join(", ") } else { [] }
  let named = not meta.is_blind
  let val(k,d)=if has(get(k)){get(k)}else{d}
  let continue-label = context {
    let fs = query(selector(figure.where(kind: table)).before(here()))
    if fs.len() > 0 {
      let f = fs.last()
      [#tr([Продолжение таблицы], [Table]) #numbering(f.numbering, ..f.caption.counter.at(f.location()))#if en{[, continued]}]
    } else { tr([Продолжение таблицы], [Continued table]) }
  }
  show: oni-academic-defaults.with(continued: (none, continue-label, continue-label), table-align: left)
  let sz = 14pt
  let gap = 10.15pt
  let margin = if research { (left: 25mm, right: 10mm, top: 20mm, bottom: 20mm) } else { (left: 30mm, right: 10mm, top: 25mm, bottom: 25mm) }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: margin, numbering: none)
  set text(font: latin-serif, size: sz, lang: tr("ru", "en"), fill: black, hyphenate: false, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 2pt, justify: false, first-line-indent: 0pt)
  let org = tr([Федеральное государственное бюджетное образовательное учреждение высшего образования \ «Российский экономический университет имени Г.В. Плеханова»], [Federal State Budgetary Institution of Higher Education \ Plekhanov Russian University of Economics])
  let ministry = tr([Министерство науки и высшего образования Российской Федерации], [Ministry of Science and Higher Education of the Russian Federation])
  let centered(c) = block(width: 100%, align(center, c))
  let sign = block(width:100%, align(center, line(length: 80%, stroke: .5pt)))
  let city = get("city", d: tr("Москва","Moscow"))
  if research {
    centered(org)
    v(.65fr)
    align(right, tr([На правах рукописи], [As a manuscript]))
    v(.7fr)
    if named { centered(strong(name)) }
    v(.4fr)
    centered(strong(meta.title))
    v(.5fr)
    centered(get("field"))
    v(.6fr)
    centered([#tr([Диссертация на соискание ученой степени], [Dissertation for the degree of]) \ #if degree == "doctor" { tr([доктора], [Doctor of]) } else { tr([кандидата], [Candidate of]) } #val("science-branch",tr("экономических наук", "Economic Sciences"))])
    v(.9fr)
    if named {
      block(width: 100%, align(left, [
        #if degree == "doctor" { tr([Научный консультант –], [Scientific consultant –]) } else { tr([Научный руководитель –], [Scientific supervisor –]) } \
        #get("supervisor-rank") \
        #get("supervisor")
      ]))
    }
    v(1fr)
  } else {
    centered(strong(upper(ministry)))
    centered(strong(upper(org)))
    v(8mm)
    centered(val("school",tr("Высшая школа финансов", "Higher School of Finance")))
    centered(get("department"))
    v(5mm)
    if named {
      align(right, block(width: 53%, align(left, {
        tr([«Допустить к защите»], [«Admitted to defense»])
        parbreak()
        tr([Заведующий кафедрой], [Head of Department])
        parbreak()
        get("department")
        parbreak()
        get("department-head")
        parbreak()
        sign
        val("approval-date","«___» ____________")
      })))
    }
    v(.65fr)
    centered(strong(if en {
      [Graduation qualification work of the #if degree == "master" { [master] } else if degree == "specialist" { [specialist] } else { [bachelor] }]
    } else { [Выпускная квалификационная работа] }))
    centered([#tr([направление], [Specialty]) #get("field")])
    centered([#if degree == "master" { tr([магистерская программа], [Program]) } else { tr([профиль программы], [Program]) } «#get("programme")»])
    v(4mm)
    centered(strong(upper(meta.title)))
    if named {
      centered([#tr([Выполнил(а) обучающийся(ая)], [Prepared by a student]) #name])
      v(4mm)
      [#tr([Группа], [Group]) #get("group")]
      align(right, block(width: 56%, align(left, {
        tr([Научный руководитель выпускной квалификационной работы], [Scientific supervisor])
        parbreak()
        get("supervisor-rank")
        parbreak()
        get("supervisor")
        parbreak()
        sign
        align(center,text(size:10pt,tr([(подпись)],[(signature)])))
        v(4mm)
        tr([Автор],[Author])
        sign
      })))
    }
    v(.65fr)
  }
  centered([#city – #get("year")])
  pagebreak()
  set par(leading: gap, spacing: gap, justify: true, first-line-indent: (amount: 12.5mm, all: true))
  let abstract-page(english, c) = {
    set text(lang: if english { "en" } else { "ru" })
    set par(leading:gap,spacing:gap,first-line-indent:0pt)
    align(center, if english {[Ministry of Science and Higher Education of the Russian Federation \ Federal State Budgetary Institution of Higher Education \ Plekhanov Russian University of Economics]} else {[Министерство науки и высшего образования Российской Федерации \ Федеральное государственное бюджетное образовательное учреждение высшего образования \ «Российский экономический университет им. Г.В. Плеханова»]})
    v(10mm)
    centered(strong(if english {[ABSTRACT]} else {[АННОТАЦИЯ]}))
    centered(if english {[graduation qualification work]} else {[выпускной квалификационной работы]})
    if named { centered(if english { val("author-en",name) } else { val("author-genitive",name) }) }
    centered([#if english {[on the topic]} else {[на тему:]} «#if english != en { val("translated-title",meta.title) } else { meta.title }»])
    set par(first-line-indent:(amount:12.5mm,all:true))
    c
    if meta.keywords.len() > 0 {
      parbreak()
      [#if english {[Keywords:]} else {[Ключевые слова:]} #meta.keywords]
    }
    if named {
      v(12mm)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(1fr,1fr,1fr),align:(left,center,right),if english {[Author]} else {[Автор ВКР]},line(length:85%,stroke:.5pt),if english{val("author-en",name)}else{name})
    }
    pagebreak(weak:true)
  }
  if not research {
    if has(slot("abstract")) { abstract-page(en and not has(slot("abstract-en")),slot("abstract")) }
    if has(slot("abstract-en")) { abstract-page(true,slot("abstract-en")) }
  }
  set page(numbering:"1",header:if research { context align(center,counter(page).display("1")) } else {none},footer:if research {none} else {context align(center,counter(page).display("1"))})
  counter(page).update(2)
  let chapter(n) = if research { [#tr([Глава],[Chapter]) #n] } else { [#tr([ГЛАВА],[CHAPTER]) #n.] }
  set heading(numbering:(..ns)=>if ns.pos().len()==1 {chapter(ns.pos().first())} else {numbering("1.1",..ns.pos())})
  show heading:set text(size:sz,weight:"bold",hyphenate:false)
  show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show heading:set block(above:gap,below:gap,sticky:true)
  show heading.where(level:1): h=>{
    if h.numbering!=none {
      pagebreak(weak:true)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
    }
    align(center,if not research and h.numbering!=none{upper(h)}else{h})
  }
  show heading.where(level:2):set block(above:sz+2*gap,below:sz+gap,sticky:true)
  show heading.where(level:2): h=>align(center,h)
  let section(title,body,listed:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if body.has("children"){body.children}else{(body,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{body}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    pagebreak(weak:true)
    if owned-root==none{heading(level:1,numbering:none,outlined:listed,if research{title}else{upper(title)})}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    remaining-slot
  }
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:gap)
  show figure:set block(above:gap,below:gap)
  show figure.where(kind:table):set figure(supplement:tr([Таблица],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:sz,weight:"regular")
  show figure.caption:set par(leading:gap,spacing:gap,justify:false,first-line-indent:0pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if c.position==top{left}else{center},c))
  set table(stroke:.5pt,inset:4pt,align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:tr([Формула],[Equation]),number-align:right)
  show math.equation.where(block:true):set block(above:sz+gap,below:sz+gap)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  let app(n)=if en{numbering("A",n)}else{"АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ".clusters().at(n - 1,default:str(n))}

  context if query(heading.where(outlined:true)).len()>0{
    section(if research{tr([Оглавление],[Contents])}else{tr([Содержание],[Contents])},{
      set par(first-line-indent:0pt,justify:false)
      if not research{show outline.entry.where(level:1):e=>upper(e);outline(title:none,depth:3,indent:12pt)}else{outline(title:none,depth:3,indent:12pt)}
    },listed:false)
  }
  if research and has(slot("abstract")){section(tr([Аннотация],[Abstract]),slot("abstract"),listed:false)}
  if has(slot("introduction")){section(tr([Введение],[Introduction]),slot("introduction"),owned-heading:true)}
  slot("body")
  if has(slot("conclusion")){section(tr([Заключение],[Conclusion]),slot("conclusion"))}
  if has(slot("abbreviations")){section(tr([Список сокращений и условных обозначений],[List of abbreviations]),slot("abbreviations"))}
  let bt=if research{tr([Список литературы],[References])}else{tr([Список использованных источников],[References])}
  if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{section(bt,slot("bib_manual"))}
  else if has(slot("bibliography")){section(bt,render-bib(slot("bibliography"),size:sz,leading:gap,hanging-indent:12.5mm))}
  if has(slot("appendix")){
    if finance{
      pagebreak(weak:true)
      block(width:100%,height:100%,align(center+horizon,text(size:28pt,weight:"bold",tr([ПРИЛОЖЕНИЕ],[APPENDIX]))))
    }
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#tr([Приложение],[Appendix]) #app(ns.pos().first()).]}else{[#app(ns.pos().first()).#numbering("1.1",..ns.pos().slice(1))]})
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context align(if finance{right}else{center},[#counter(heading).display(h.numbering) #h.body])
    }
    set figure(numbering:n=>[#app(counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#app(counter(heading).get().first()).#n)])
    let a=slot("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Дополнительные материалы],[Supplementary material]))}
    a
  }
}
