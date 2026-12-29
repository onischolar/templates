#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(x:10mm))
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let phd=p("degree",d:"magistrale")=="dottorato"
  let bachelor=p("degree",d:"magistrale")=="laurea"
  let lingue=not phd and p("body_format",d:"dams")=="lingue"
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  let lead=6pt
  let pitch=18pt
  let margin=if lingue{if bachelor{30mm}else{(top:30mm,bottom:25mm,left:45mm,right:25mm)}}else{(x:30mm,y:25mm)}
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:30mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  let c(body,size:12pt,weight:"regular",fill:black)=block(width:100%,align(center,text(size:size,weight:weight,fill:fill,body)))
  if named and has(s("cover-logo")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center,s("cover-logo"))
    v(8pt)
  }
  c([UNIVERSITÀ DEGLI STUDI DI BARI ALDO MORO],size:if phd{14pt}else{16pt},weight:"bold")
  if has(p("department")){c(if phd{p("department")}else{upper(p("department"))},weight:if phd{"regular"}else{"bold"})}
  if phd{
    line(length:100%,stroke:.5pt)
    v(15pt)
    c([Dottorato di Ricerca in #p("programme")],size:13pt)
    if has(p("cycle")){c([Ciclo #p("cycle")])}
    v(8pt)
    if has(p("ssd")){c([Settore Scientifico Disciplinare: #p("ssd")])}
    v(12pt)
    c([Tesi di Dottorato],size:14pt)
    v(.7fr)
    c(meta.title,size:23pt,weight:"bold",fill:rgb("#176783"))
    if has(p("subtitle")){c(p("subtitle"),size:15pt)}
    v(.75fr)
    if named{
      grid(columns:(1fr,1fr),gutter:16pt,align:left+top,
        { [Dottorando:];linebreak();strong(author) },
        {
          if has(p("supervisor")){[Supervisore (Tutor):];linebreak();strong(p("supervisor"))}
          if has(p("co_supervisor")){linebreak();p("co_supervisor")}
          if has(p("coordinator")){v(24pt);[Coordinatore di Dottorato:];linebreak();strong(p("coordinator"))}
        })
    }
    v(1fr)
    align(center,block(width:60%,[
      #line(length:100%,stroke:.55pt)
      #if has(p("exam_year")){c([Esame Finale #p("exam_year")])}else{hide(c([Esame Finale]))}
      #line(length:100%,stroke:.55pt)
    ]))
  }else{
    v(10pt)
    c([#if bachelor{[CORSO DI LAUREA TRIENNALE IN]}else{[CORSO DI LAUREA MAGISTRALE IN]} #upper(p("programme"))],weight:"bold")
    line(length:100%,stroke:.6pt)
    v(12pt)
    c([Tesi di Laurea in],weight:"bold")
    if has(p("subject")){c(p("subject"),weight:"bold")}
    v(1fr)
    c(meta.title,size:18pt,weight:"bold")
    if has(p("subtitle")){c(p("subtitle"),size:14pt)}
    v(.8fr)
    if named{
      if has(p("supervisor")){
        [Relatore/Relatrice:]
        linebreak()
        p("supervisor")
      }
      if has(p("co_supervisor")){
        v(10pt)
        [Correlatore/Correlatrice:]
        linebreak()
        p("co_supervisor")
      }
      v(18pt)
      align(right,block(width:47%,align(left,text([Laureando/a: #author #linebreak() #if has(p("student_id")){[Matricola: #p("student_id")]}],size:12pt))))
    }
    v(.6fr)
    line(length:100%,stroke:.6pt)
    if has(p("academic_year")){c([Anno Accademico #p("academic_year")],weight:"bold")}else{hide(c([Anno Accademico],weight:"bold"))}
  }
  pagebreak(weak:true)
  set page(margin:margin,numbering:none,number-align:center,footer-descent:1em)
  set text(size:12pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:10mm)
  set heading(numbering:none)
  show heading:set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"regular",style:"italic")
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(above:pitch,below:lead,sticky:true)
  show heading.where(level:1):set block(above:0pt,below:pitch,sticky:true)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set block(above:pitch,below:pitch)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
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
  if has(s("abstract")){
    part(if en and has(s("abstract-en")){[Riassunto in italiano]}else{[Abstract]},s("abstract"))
    if meta.keywords.len()>0 and (not en or not has(s("abstract-en"))){v(pitch);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
  }
  if has(s("abstract-en")){
    part(if en{[Abstract]}else{[Abstract in English]},s("abstract-en"))
    if en and meta.keywords.len()>0{v(pitch);strong([Keywords: ]);meta.keywords}
  }
  if named and has(s("dedication")){part(tr([Dedica],[Dedication]),emph(s("dedication")))}
  if named and has(s("epigraph")){pagebreak(weak:true);align(right,emph(s("epigraph")))}
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{part(tr([Indice],[Contents]),outline(title:none,depth:3))}
  context for (kind,title) in ((image,tr([Elenco delle figure],[List of figures])),(table,tr([Elenco delle tabelle],[List of tables]))){
    let sel=figure.where(kind:kind,outlined:true)
    if query(sel).len()>0{part(title,outline(title:none,target:sel))}
  }
  if has(s("preface")){
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,text(size:10pt,counter(page).display("i"))))
    counter(page).update(1)
    part(tr([Premessa],[Preface]),s("preface"))
    pagebreak(weak:true)
  }
  pagebreak(weak:true)
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  let app=state("bari-appendix",false)
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if app.get(){numbering("A",n)}else{n}
  }
  let chapnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[#tr("Capitolo","Chapter") #numbering("1",..n)]}else{numbering("1.1",..n)}
  }
  set heading(numbering:chapnum)
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    h
  }
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:tr([Fig.],[Figure]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  set math.equation(numbering:n=>[(#prefix().#n)],supplement:tr([Equazione],[Equation]),number-align:right)
  set table(align:left+top)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
  if has(s("bibliography")){
    part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:lead),listed:true)
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    app.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: tr([Appendice],[Appendix]))
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Appendice],[Appendix]))}
    a
  }
}
