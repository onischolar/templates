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
  let ba=degree=="laurea"
  let master=degree=="magistrale"
  let large=ba and p("body_size",d:"12")=="14"
  let font=if p("body_font",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let fs=if large{14pt}else{12pt}
  let lead=if large{7pt}else{12pt}
  let ymargin=if p("vertical_margin",d:"25")=="30"{30mm}else{25mm}
  let cover()={
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    let coverfont=if phd{latin-sans}else{latin-serif}
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      align(center,s("cover-logo"))
    }else{
      v(27mm)
      c([UNIVERSITÀ DI PARMA],size:16pt,weight:"bold",font:coverfont)
    }
    v(.35fr)
    if phd{
      c(text(fill:rgb("#125b8b"),[UNIVERSITÀ DEGLI STUDI DI PARMA]),size:23pt,font:latin-sans)
      v(.35fr)
      c([DOTTORATO DI RICERCA IN],size:14pt,font:coverfont)
      if has(p("programme")){c(p("programme"),size:14pt,font:coverfont)}
      if has(p("cycle")){v(8pt);c([CICLO #p("cycle")],font:coverfont)}
      if has(p("cotutelle")){v(8pt);c([in CO-TUTELA con],font:coverfont);c(p("cotutelle"),font:coverfont)}
    }else{
      c([DIPARTIMENTO DI MEDICINA E CHIRURGIA],size:16pt,weight:"bold")
      v(10pt)
      c(if ba{[CORSO DI LAUREA IN]}else{[CORSO DI LAUREA MAGISTRALE IN]},size:14pt,weight:"bold")
      if has(p("programme")){c(p("programme"),size:14pt,weight:"bold")}
      if has(p("campus")){c([Sede di #p("campus")])}
    }
    v(.8fr)
    if en and has(p("title_it")){c(p("title_it"),size:18pt,weight:"bold",font:coverfont);v(12pt)}
    c(meta.title,size:18pt,weight:"bold",font:coverfont)
    if has(p("subtitle")){c(p("subtitle"),size:14pt,font:coverfont)}
    v(.85fr)
    if named{
      if phd and has(p("coordinator")){
        [Coordinatore:];linebreak();text(font:coverfont,p("coordinator"));v(14pt)
      }
      if has(p("supervisor")){
        text(weight:if phd{"regular"}else{"bold"},if phd{[Tutore:]}else{[Relatore:]})
        linebreak()
        text(font:coverfont,style:if phd{"normal"}else{"italic"},p("supervisor"))
      }
      if not phd and has(p("co_supervisor")) and ba{
        v(14pt);strong([Correlatore:]);linebreak();emph(p("co_supervisor"))
      }
      if not phd and has(p("tutor")){
        v(14pt);strong([Tutore:]);linebreak();emph(p("tutor"))
      }
      v(.35fr)
      if has(author){
        align(right,block(width:48%,align(left,{
          text(weight:if phd{"regular"}else{"bold"},if phd{[Dottorando/a:]}else{[Laureando/a:]})
          linebreak()
          text(font:coverfont,style:if phd{"normal"}else{"italic"},author)
        })))
      }
    }
    v(.25fr)
    if has(p("academic_year")){c([#if phd{[Anni Accademici]}else{[ANNO ACCADEMICO]} #p("academic_year")],size:12pt,weight:if phd{"regular"}else{"bold"},font:coverfont)}
  }
  cover()
  if not phd{pagebreak(weak:true);cover()}
  pagebreak(weak:true)
  set page(margin:(left:40mm,right:25mm,y:ymargin),numbering:none)
  set text(font:font,size:fs)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:10mm)
  let chapter-no(..ns)={
    let nums=ns.pos()
    if nums.len()==1{[#tr("CAPITOLO","CHAPTER") #nums.first()]}else{numbering("1.1",..nums)}
  }
  set heading(numbering:chapter-no)
  show heading:set text(size:fs,weight:"bold")
  show heading.where(level:2):set text(size:fs,weight:"bold")
  show heading.where(level:3):set text(size:fs,weight:"bold",style:"normal")
  show heading.where(level:4):set text(size:fs,weight:"bold")
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+fs,below:lead,sticky:true)
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set block(inset:(left:0pt))
  show quote.where(block:true):set block(inset:(left:12.7mm),above:12pt,below:12pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
  let app=state("parma-appendix",false)
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if app.get(){numbering("A",n)}else{n}
  }
  show heading.where(level:1):h=>context{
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
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set text(size:fs)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  set figure.caption(separator:text(" - "))
  show figure.caption: c=>context block(width:100%,align(left,{
    if c.numbering!=none{
      strong(c.supplement + [ ] + c.counter.display(c.numbering))
      c.separator
    }
    c.body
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
  context if query(heading.where(outlined:true)).len()>0{
    part(tr([Indice],[Contents]),outline(title:none,depth:3))
    pagebreak(weak:true)
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  if en and has(s("abstract-en")){
    part([Abstract],s("abstract-en"))
    if meta.keywords.len()>0{v(fs);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
    if has(s("abstract")){part([Riassunto],s("abstract"))}
  }else{
    if has(s("abstract")){
      part(if en{[Abstract]}else{[Abstract (Riassunto)]},s("abstract"))
      if meta.keywords.len()>0{v(fs);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
    }
    if has(s("abstract-en")){part([Abstract in English],s("abstract-en"))}
  }
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
  if has(s("appendix")){
    pagebreak(weak:true)
    app.update(true)
    counter(heading).update(0)
    let appnum(..ns)={
      let nums=ns.pos()
      if nums.len()==1{[#tr("Allegato","Appendix") #numbering("A",..nums)]}
      else{numbering("A.1",..nums)}
    }
    set heading(numbering:appnum)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
    a
  }

  let references()={
    if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:fs,leading:lead,hanging-indent:10mm),listed:true)} else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
    if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
  }
  references()
  if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"),listed:true)}
}
