#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"magistrale")
  let phd=degree=="dottorato"
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  set document(title:meta.title,author:authors)
  let bmb=phd and p("doctoral_layout",d:"bmb")=="bmb"
  let a4=p("doctoral_paper",d:"b5")=="a4"
  let psych=degree=="laurea"
  let size=if bmb{11pt}else{12pt}
  let ld=if bmb{2pt}else if psych{12pt}else{6pt}
  let m=if bmb{if a4{(x:45mm,y:58.5mm)}else{(x:25mm,y:30mm)}}else{(x:25.4mm,y:25.4mm)}
  let pw=if bmb and not a4{170mm}else{210mm}
  let ph=if bmb and not a4{240mm}else{297mm}
  set page(width:pw,height:ph,margin:(x:20mm,top:20mm,bottom:30mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular",font:latin-serif)=block(width:100%,align(center,text(size:size,weight:weight,font:font,b)))
  let logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      align(center,s("cover-logo"))
    }else if phd{c(tr([TOR VERGATA – UNIVERSITÀ DEGLI STUDI DI ROMA],[TOR VERGATA UNIVERSITY OF ROME]),size:13pt,weight:"bold",font:latin-sans)}
    else{v(22mm)}
  }
  if phd{
    logo()
    v(.8fr)
    if has(p("programme")){c([#tr("DOTTORATO DI RICERCA IN","PhD in") #p("programme")],size:14pt,font:latin-sans)}
    v(.45fr)
    if has(p("cycle")){c([#tr("CICLO DEL CORSO DI DOTTORATO","PhD Cycle") #p("cycle")],size:14pt,font:latin-sans)}
    v(.85fr)
    c(meta.title,size:14pt,font:latin-sans)
    if has(p("subtitle")){c(p("subtitle"),size:14pt,font:latin-sans)}
    v(.85fr)
    if named and authors.len()>0{c(author,size:14pt,font:latin-sans)}
    v(.6fr)
    if has(p("academic_year")){c([#tr("A.A.","A.Y.") #p("academic_year")],size:14pt,font:latin-sans)}
    v(.5fr)
    if named{
      if has(p("supervisor")){text(font:latin-sans,size:14pt,[#tr("Docente Guida/Tutor:","Tutor:") #p("supervisor")])}
      if has(p("co_supervisor")){v(8pt);text(font:latin-sans,size:14pt,[#tr("Co-Tutor:","Co-Tutor:") #p("co_supervisor")])}
      v(12pt)
      if has(p("coordinator")){text(font:latin-sans,size:14pt,[#tr("Coordinatore:","Coordinator:") #p("coordinator")])}
    }
    v(.8fr)
  }else{
    c([UNIVERSITÀ DEGLI STUDI DI ROMA TOR VERGATA],size:14pt,weight:"bold")
    c([FACOLTÀ DI MEDICINA E CHIRURGIA],size:13pt,weight:"bold")
    v(.45fr)
    logo()
    v(.55fr)
    c(if has(p("programme")){[CORSO DI STUDIO IN]}else{[CORSO DI STUDIO]},size:14pt)
    if has(p("programme")){c(p("programme"),size:14pt)}
    if has(p("subject")){
      v(13pt)
      c([TESI DI LAUREA IN],size:14pt)
      c(p("subject"),size:14pt)
    }
    v(.4fr)
    c(meta.title,size:19pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:15pt)}
    v(.6fr)
    if named{
      grid(columns:(1fr,1fr),column-gutter:12mm,align:(left+top,left+top),
        {if has(p("supervisor")){strong([Relatore/Relatrice:]);linebreak();p("supervisor")}
        if not psych and has(p("co_supervisor")){v(10pt);strong([Correlatore/Correlatrice:]);linebreak();p("co_supervisor")}},
        {if authors.len()>0{strong([Laureando/Laureanda:]);linebreak();if has(p("student_id")){[matricola: #p("student_id")];linebreak()};author}})
    }
    v(.75fr)
    if has(p("academic_year")){c([Anno Accademico #p("academic_year")],weight:"bold")}
  }
  pagebreak(weak:true)
  let isblank()={
    let pg=here().page()
    query(metadata.where(value:"torvergata-blank")).any(x=>x.location().page()==pg) and not query(heading.where(level:1)).any(h=>h.location().page()==pg)
  }
  set page(margin:m,numbering:"1",footer:context if not isblank(){align(if bmb{center}else{right},text(size:if bmb{8pt}else{10pt},style:if bmb{"italic"}else{"normal"},counter(page).display("1")))},footer-descent:if bmb{15mm}else{10mm})
  set text(size:size)
  set par(justify:not psych,leading:ld,spacing:ld,first-line-indent:if bmb{5mm}else{12.7mm})
  let chapter-no(..ns)={
    let nums=ns.pos()
    numbering("1.1",..nums)
  }
  set heading(numbering:if psych{none}else{chapter-no})
  show heading:set text(size:if bmb{11pt}else{12pt},weight:"bold")
  show heading.where(level:1):set text(size:if psych{12pt}else{14pt},weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading:set par(leading:ld,spacing:ld,first-line-indent:0pt,justify:false) if not psych
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(leading:ld,spacing:ld,first-line-indent:0pt,justify:false) if psych
  show heading:set block(above:if bmb{26pt}else{24pt},below:if bmb{13pt}else{ld+4pt},sticky:true) if not psych
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:if bmb{26pt}else{24pt},below:if bmb{13pt}else{ld+4pt},sticky:true) if psych
  show heading.where(level:1):set block(above:0pt,below:if bmb{13pt}else{ld+6pt},sticky:true)
  show heading.where(level:1):set align(if psych{center}else{left})
  show heading.where(level:4):h=>if psych{strong[#h.body.] + [ ]}else{h}
  show heading.where(level:5):h=>if psych{emph(strong[#h.body.]) + [ ]}else{h}
  show quote.where(block:true):set block(inset:(left:12.7mm),above:12pt,below:12pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:if bmb{9pt}else{10pt})
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  let app=state("torvergata-appendix",false)
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if app.get(){numbering("A",n)}else{n}
  }
  show heading.where(level:1):h=>{
    if h.numbering!=none or (psych and h.outlined){
      pagebreak(weak:true)
      if bmb{metadata("torvergata-blank");pagebreak(to:"odd",weak:true)}
      if not psych or h.numbering!=none{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    h
  }
  show figure:set block(above:18pt,below:18pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:n=>if psych{if app.get(){[#prefix()#n]}else{str(n)}}else{[#prefix().#n]})
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:n=>if psych{if app.get(){[#prefix()#n]}else{str(n)}}else{[#prefix().#n]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:if psych{top}else{bottom})
  show figure.where(kind:image):f=>{if bmb{pagebreak(weak:true)};f;if bmb{pagebreak(weak:true)}}
  show figure.caption:set text(size:if bmb{9pt}else{12pt})
  show figure.caption:set par(leading:if bmb{2pt}else{6pt},spacing:if bmb{2pt}else{6pt},first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption: c=>context block(width:100%,align(left,{
    if c.numbering!=none{
      strong(c.supplement + [ ] + c.counter.display(c.numbering))
      if psych{linebreak()}else{c.separator}
    }
    if psych{emph(c.body)}else{c.body}
  }))
  set math.equation(numbering:n=>if psych{if app.get(){[(#prefix()#n)]}else{[(#n)]}}else{[(#prefix().#n)]},supplement:tr([Equazione],[Equation]),number-align:right)
  set table(align:left+top)
  show table: t=> {
    if t.columns.len()>6 {
      set table(inset:3pt)
      show table.cell: set text(size:if bmb{8pt}else{10pt})
      t
    } else {t}
  }
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let part(t,body,listed:false,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      body
    }
  }
  context if query(heading.where(outlined:true)).len()>0{part(tr([Indice],[Contents]),outline(title:none,depth:3))}
  if has(s("abstract")){
    part(if en and has(s("abstract-en")){[Riassunto in italiano]}else{if phd and not en{[Riassunto]}else{[Abstract]}},s("abstract"))
    if meta.keywords.len()>0 and (not en or not has(s("abstract-en"))){v(18pt);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
  }
  if has(s("abstract-en")){
    part(if en or phd{[Abstract]}else{[Abstract in English]},s("abstract-en"))
    if en and meta.keywords.len()>0{v(18pt);strong([Keywords: ]);meta.keywords}
  }
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  if has(s("research-aim")){part(tr([Scopo del lavoro e disegno sperimentale],[Research Aim and Experimental Design]),s("research-aim"),listed:true)}
  if psych{oni-run-in-headings(s("body"))}else{s("body")}
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
  let references()={
    if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:size,leading:ld,hanging-indent:12.7mm),listed:true)} else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
    if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
  }
  references()
  if has(s("appendix")){
    pagebreak(weak:true)
    app.update(true)
    counter(heading).update(0)
    let appnum(..ns)={
      let nums=ns.pos()
      if nums.len()==1{[#tr("Appendice","Appendix") #numbering("A",..nums)]}
      else{numbering("A.1",..nums)}
    }
    set heading(numbering:appnum)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
    if psych{oni-run-in-headings(a)}else{a}
  }

  if phd and named and has(s("vita")){
    part(tr([Curriculum Vitae],[Curriculum Vitae]),s("vita"),listed:true)
  }
  if named and not phd and has(s("vita")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([Il curriculum vitae non è incluso in questa versione. Selezionare Dottorato per esportarlo nel formato previsto.],[The curriculum vitae is not included in this degree format. Select Dottorato to export the doctoral version.])))}
}
