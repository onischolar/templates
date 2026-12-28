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
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular",font:latin-serif)=block(width:100%,align(center,text(size:size,weight:weight,font:font,b)))
  let abstract-only=p("document_kind",d:"thesis")=="abstract"
  let dep=p("department")
  let department=if has(dep){dep}else{if phd{"Dipartimento di Scienze Politiche e della Comunicazione"}else{"Dipartimento di Scienze Umane, Filosofiche e della Formazione"}}
  let cover()={
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    let crest()={
      if named and has(s("cover-logo")){
        show figure:set figure(outlined:false,numbering:none)
        show figure:f=>f.body
        align(center,s("cover-logo"))
      }else{v(28mm)}
    }
    if phd{crest();v(6pt)}
    c([UNIVERSITÀ DEGLI STUDI DI SALERNO],size:16pt,weight:"bold")
    if not phd{v(6pt);crest();v(8pt)}
    c(department,size:14pt,weight:"bold")
    v(.35fr)
    c(if phd{[CORSO DI DOTTORATO DI RICERCA]}else{[Corso di laurea]},size:14pt,weight:"bold")
    if has(p("programme")){c([in #p("programme")],size:14pt,weight:"bold")}
    if has(p("degree_class")){c(p("degree_class"))}
    if phd{
      v(8pt)
      if has(p("cycle")){c([#p("cycle") ciclo])}
      if named and has(p("coordinator")){c([Coordinatore: #p("coordinator")])}
      if has(p("curriculum")){c([Curriculum: #p("curriculum")])}
    }
    v(.45fr)
    c(if phd{[TESI DI DOTTORATO]}else if degree=="laurea"{[TESI DI LAUREA]}else{[TESI DI LAUREA MAGISTRALE]},size:14pt,weight:"bold")
    v(10pt)
    c(meta.title,size:18pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:14pt)}
    if abstract-only{c([Abstract],size:14pt,weight:"bold")}
    if has(p("subject")){c([Tesi in #p("subject")],size:14pt)}
    if has(p("volume_total")) and has(p("volume_number")){c([Volume #p("volume_number") di #p("volume_total")])}
    v(.7fr)
    if named{
      grid(columns:(1fr,1fr),gutter:20mm,align:(left+top,left+top),
        [
          #if has(p("supervisor")){strong(if phd{[Il Tutor:]}else{[Relatore:]});linebreak();p("supervisor")}
          #if has(p("co_supervisor")){v(10pt);strong(if phd{[Il Co-Tutor:]}else{[Correlatore:]});linebreak();p("co_supervisor")}
        ],
        [
          #if has(author){strong([Candidato/a:]);linebreak();author}
          #if has(p("student_id")){linebreak();[Matricola: #p("student_id")]}
        ])
    }
    v(.65fr)
    if has(p("academic_year")){c([ANNO ACCADEMICO #p("academic_year")],size:12pt,weight:"bold")}
  }
  cover()
  pagebreak(weak:true)
  cover()
  pagebreak(weak:true)
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:10mm)
  if abstract-only{
    if has(s("abstract")){
      heading(numbering:none,outlined:false,[Abstract (italiano)])
      text(lang:"it",s("abstract"))
    }
    if has(s("abstract-en")){
      if has(s("abstract")){pagebreak(weak:true)}
      heading(numbering:none,outlined:false,[Abstract (English)])
      text(lang:"en",s("abstract-en"))
    }
  }else{
    let chapter-no(..ns)={
      let nums=ns.pos()
      if nums.len()==1{numbering("1",..nums)}else{numbering("1.1",..nums)}
    }
    set heading(numbering:chapter-no)
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"normal")
    show heading.where(level:4):set text(size:12pt,weight:"bold")
    show heading:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
    show heading:set block(above:18pt,below:9pt,sticky:true)
    show heading.where(level:1):set block(above:0pt,below:12pt,sticky:true)
    show heading.where(level:1):set align(left)
    show heading.where(level:3):set block(inset:(left:0pt))
    show quote.where(block:true):set block(inset:(left:12.7mm),above:12pt,below:12pt)
    show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
    let app=state("salerno-appendix",false)
    let prefix()={
      let n=calc.max(1,counter(heading).get().at(0,default:1))
      if app.get(){numbering("A",n)}else{n}
    }
    show heading.where(level:1):h=>{
      if h.numbering!=none{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    show figure:set block(above:18pt,below:18pt)
    show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:n=>[#prefix().#n])
    show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:n=>[#prefix().#n])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
    show figure.caption:set block(width:100%)
    show figure.caption: c=>context block(width:100%,align(left,{
      if c.numbering!=none{
        strong(c.supplement + [ ] + c.counter.display(c.numbering))
        c.separator
      }
      strong(c.body)
    }))
    set math.equation(numbering:n=>[(#prefix().#n)],supplement:tr([Equazione],[Equation]),number-align:right)
    set table(align:left+top)
    show table: t=> {
      if t.columns.len()>6 {
        show table.cell: set text(size:10pt)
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
    let omitted-section-notice={
    if has(s("abstract")) or has(s("abstract-en")){
      block(width:100%,above:8pt,below:8pt,tr(
        [Il riassunto non è incluso in questo PDF. Selezionare «Abstract separato» nelle opzioni di esportazione per creare il documento separato.],
        [The abstract is not included in this PDF. Select “Abstract separato” in the export options to create the separate file.]
      ))
    }
    }
    omitted-section-notice
    if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
    if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
    s("body")
    if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
    let references()={
      if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:10mm),listed:true)} else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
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
      a
    }
  
    context if query(heading.where(outlined:true)).len()>0{
      part(tr([Indice sommario],[Table of contents]),{outline(title:none,depth:3)})
    }
    
  }
}
