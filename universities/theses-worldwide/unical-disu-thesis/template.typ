#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let degree=p("degree",d:"master")
  let phd=degree=="doctorate"
  let en=p("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let author=authors.join(", ")
  let output=p("output",d:"thesis")
  let signatures=p("signature_lines",d:true)
  let pnrr=phd and has(p("pnrr_decree"))
  set document(title:meta.title,author:authors)
  set text(font:if phd{latin-serif}else{("Goudy Old Style",)+latin-serif},size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:if phd{20mm}else{25mm},numbering:none,header:none,footer:none)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  let c(b,size:12pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,b)))
  let programme=if has(p("programme")){p("programme")}else{if phd{tr("Studi umanistici","Humanities")}else{[]}}
  let cover-logo()={
    if named and has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      align(center,s("cover-logo"))
    }else{v(18mm)}
  }
  if phd and output=="summary"{
    c([Abstract],size:14pt,weight:"bold")
    if has(s("abstract-en")){s("abstract-en")}else if en and has(s("abstract")){s("abstract")}
  }else{
    if phd{
      cover-logo()
      v(10mm)
      c([UNIVERSITÀ DELLA CALABRIA],weight:"bold")
      c([Dipartimento di Studi Umanistici])
      v(14mm)
      c([Dottorato di Ricerca in],weight:"bold")
      c(programme)
      v(12mm)
      c([CICLO],weight:"bold")
      if has(p("cycle")){c(p("cycle"))}
      v(1fr)
      c(meta.title,weight:"bold")
      if has(p("subtitle")){c(p("subtitle"))}
      v(7mm)
      if has(p("ssd")){c([*Settore Scientifico Disciplinare* #p("ssd")])}
      v(.8fr)
      if named{
        let sig()=if signatures{v(4pt);[Firma #line(length:45mm,stroke:.5pt)]}
        grid(columns:(38mm,1fr),gutter:2mm,align:left+top,
          [*Coordinatore:*],{p("coordinator");sig()},
          [*Supervisore:*],{p("supervisor");sig()}
        )
        v(12mm)
        align(right,block(width:55%,grid(columns:(auto,1fr),column-gutter:4mm,align:left+top,[*Dottorando:*],{author;sig()})))
      }
      v(.7fr)
      if pnrr{
        block(width:100%,[La borsa di dottorato è stata cofinanziata con risorse del D.M. #p("pnrr_decree"), fondi NextGenerationEU del Piano Nazionale di Ripresa e Resilienza (PNRR).])
      }
    }else{
      cover-logo()
      v(4mm)
      c([Università della Calabria],size:28pt,weight:"bold")
      line(length:100%,stroke:.8pt)
      c([Dipartimento di Studi Umanistici],size:18pt,weight:"bold")
      v(12mm)
      c([#if degree=="bachelor"{[Corso di Laurea]}else{[Corso di Laurea Magistrale]} #if has(programme){[in #programme]}],size:16pt)
      v(1.1fr)
      c(meta.title,size:20pt,weight:"bold")
      if has(p("subtitle")){c(p("subtitle"),size:16pt)}
      v(1.25fr)
      if named{
        set text(size:14pt)
        grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,
          {if has(p("supervisor")){strong(emph([Relatore]));linebreak();p("supervisor")}
           if has(p("co_supervisor")){v(5pt);strong(emph([Correlatore]));linebreak();p("co_supervisor")}},
          {if has(author){strong(emph([Candidato]));linebreak();author}
           if has(p("student_id")){v(6pt);[Matricola: #p("student_id")]}}
        )
      }
      v(.6fr)
      line(length:100%,stroke:.8pt)
      if has(p("academic_year")){c([Anno Accademico #p("academic_year")],size:16pt)}
    }
    if output!="cover" or not phd{
      pagebreak(weak:true)
      set page(margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
      set text(font:latin-serif,size:12pt)
      set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:10mm)
      set heading(numbering:"1.1")
      show heading:set text(size:12pt,weight:"bold")
      show heading:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
      show heading:set block(above:6pt,below:6pt,sticky:true)
      show heading.where(level:1):set text(size:14pt)
      show heading.where(level:1):set align(center)
      show heading.where(level:1):h=>{
        if h.numbering!=none{pagebreak(weak:true)}
        h
      }
      show quote.where(block:true):set text(size:11pt)
      show quote.where(block:true):set block(inset:(x:10mm),above:18pt,below:18pt)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:true)
      show figure:set block(above:6pt,below:6pt)
      show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
      show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:"1")
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:11pt)
      show figure.caption:set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt,justify:false)
      show figure.caption:set block(width:100%)
      set figure.caption(separator:text(": "))
      show figure.caption:c=>context block(width:100%,sticky:true,align(center,{
        if c.numbering!=none{
          c.supplement + [ ] + c.counter.display(c.numbering)
          c.separator
        }
        c.body
      }))
      set table(align:left+top)
      show table.cell:set text(size:10pt)
      show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      set math.equation(numbering:n=>[(#n)],supplement:tr([Equazione],[Equation]),number-align:right)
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
      counter(page).update(1)
      set page(numbering:"1",footer:context align(center,counter(page).display("1")))
      context if query(heading.where(outlined:true)).len()>0{part(tr([Indice],[Contents]),outline(title:none,depth:3,indent:auto))}
      if en and has(s("abstract-en")){
        part([Abstract],s("abstract-en"))
        if meta.keywords.len()>0{v(6pt);strong([Keywords: ]);meta.keywords}
        if has(s("abstract")){part([Riassunto],s("abstract"))}
      }else{
        if has(s("abstract")){
          part(tr([Riassunto],[Abstract]),s("abstract"))
          if meta.keywords.len()>0{v(6pt);strong(tr([Parole chiave: ],[Keywords: ]));meta.keywords}
        }
        if has(s("abstract-en")){part([Abstract in English],s("abstract-en"))}
      }
      if named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
      if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
      s("body")
      if has(s("conclusion")){part(tr([Conclusioni],[Conclusions]),s("conclusion"),listed:true)}
      if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:12pt,leading:6pt,hanging-indent:10mm),listed:true)}
      else if has(s("bib_manual")){part(tr([Bibliografia],[References]),s("bib_manual"),listed:true)}
      if has(s("sitografia")){part(tr([Sitografia],[Web resources]),s("sitografia"),listed:true)}
      if has(s("appendix")){
        pagebreak(weak:true)
        counter(heading).update(0)
        set heading(numbering:(..ns)=>{
          let n=ns.pos()
          if n.len()==1{[#tr("Appendice","Appendix") #numbering("A",..n)]}else{numbering("A.1",..n)}
        })
        let a=s("appendix")
        let ns=if a.has("children"){a.children}else{(a,)}
        if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Materiali supplementari],[Supplementary materials]))}
        a
      }
    }
  }
}
