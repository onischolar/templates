#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(", ")} else {""}
  let degree=g("degree",default:"master")
  let doctor=degree=="doctor"
  let dtype=if degree=="bachelor" {[Bachelorarbeit]} else if doctor {[Dissertation]} else {[Masterarbeit]}
  let acad=if g("academic_degree")!="" {g("academic_degree")} else if doctor {"Dr. rer. nat."} else if degree=="bachelor" {"Bachelor of Science (BSc)"} else {"Master of Science (MSc)"}
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let sz=12pt
  let lead=if doctor {2pt} else {12.5pt}
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:20mm,bottom:if doctor {20mm} else {32mm}),numbering:none)
  set text(font:if doctor {latin-serif} else {("Franklin Gothic Book",)+latin-sans},lang:"de",region:"AT",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead + if g("paragraph_mode",default:"spaced")=="spaced" and not doctor {6pt} else {0pt})
  {
    set par(justify:false,leading:4pt,spacing:4pt)
    if doctor {
      v(35mm)
      c(text(size:16pt,[Universität Graz, Institut für Biologie]))
      v(5mm)
      c(text(size:16pt,dtype))
      v(5mm)
      c(text(size:22pt,meta.title))
      if g("subtitle")!="" {c(text(size:20pt,g("subtitle")))}
      v(1fr)
      if named and author!="" {c([eingereicht von]);c(text(size:16pt,author))}
      c([zur Erlangung des Doktorgrades #acad an der Universität Graz, Institut für Biologie])
      v(5mm)
      if named and g("advisor")!="" {c([Betreuung: #g("advisor")])}
      if named and g("second_advisor")!="" {c([Mitbetreuung: #g("second_advisor")])}
      v(1fr)
      c([Graz, #if g("submission_date")!="" {g("submission_date")} else {g("submission_year")}])
      v(20mm)
    } else {
      align(right,text(size:11pt,[UNIVERSITÄT GRAZ #linebreak() Institut für Biologie]))
      v(1fr)
      if named and author!="" {c(text(weight:"bold",author))}
      v(1fr)
      c(text(font:("Century Gothic",)+latin-sans,size:16pt,weight:"bold",meta.title))
      if g("subtitle")!="" {c(text(font:("Century Gothic",)+latin-sans,size:16pt,weight:"bold",g("subtitle")))}
      v(1fr)
      c(text(size:14pt,weight:"bold",dtype))
      c([zur Erlangung des akademischen Grades])
      c(acad)
      v(1fr)
      if named and g("advisor")!="" {c(text(weight:"bold",[Betreuer:in:]));c(g("advisor"))}
      if named and g("second_advisor")!="" {c([Mitbetreuer:in:]);c(g("second_advisor"))}
      v(1fr)
      c(text(weight:"bold",[Universität Graz]))
      c(text(weight:"bold",[Institut für Biologie]))
      c(text(weight:"bold",g("submission_year")))
      v(7mm)
    }
  }
  next()
  set heading(numbering:if doctor {"1.1"} else {none},supplement:[Abschnitt])
  show heading: set text(font:if doctor {latin-serif} else {("Century Gothic",)+latin-sans},size:sz,weight:"bold")
  show heading: set block(sticky:true,above:if doctor {8pt} else {lead + if g("paragraph_mode",default:"spaced")=="spaced" {6pt} else {3pt}},below:if doctor {12pt} else {lead+8pt})
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(below:if doctor {12pt} else {lead})
  show heading: set par(first-line-indent:0pt)
  show heading.where(level:1): set text(size:if doctor {12pt} else {16pt})
  show heading.where(level:2): set text(size:if doctor {12pt} else {14pt})
  show heading.where(level:2): set text(style:if doctor {"italic"} else {"normal"})
  show ref: r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)} else {r}
  let header-title = context {
    let hd=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page())
    if hd.len()>0 {
      set text(size:10pt)
      set par(leading:0pt,spacing:0pt)
      stack(dir:ttb,spacing:2pt,align(right,hd.last().body),line(length:100%,stroke:.4pt))
    }
  }
  let foot(num:true)=context {
    set text(size:10pt)
    set par(leading:0pt,spacing:0pt)
    if num {
      stack(dir:ttb,spacing:2pt,line(length:100%,stroke:.4pt),align(right,counter(page).display("1")))
    } else {line(length:100%,stroke:.4pt)}
  }
  let toc() = {
    h0([Inhaltsverzeichnis],listed:false)
    {set par(justify:false,spacing:4pt,first-line-indent:0pt);outline(title:none,depth:3)}
    next()
  }
  if doctor {
    counter(page).update(1)
  }
  set page(header:if doctor {none} else {header-title},header-ascent:if doctor {0pt} else {5.5mm},footer-descent:if doctor {0pt} else {4mm},numbering:if doctor {"1"} else {none},footer:if doctor {context align(right,counter(page).display("1"))} else {foot(num:false)})
  if doctor {
    context if query(heading.where(outlined:true)).len()>0 {toc()}
  }
  if not doctor and named and has("acknowledgements"){h0([Danksagung],listed:false);s("acknowledgements");next()}
  if has("abstract"){h0([Kurzfassung],listed:doctor);s("abstract");next()}
  if has("abstract-en"){h0([Abstract],listed:doctor);s("abstract-en");next()}
  set page(numbering:"1",footer:if doctor {context align(right,counter(page).display("1"))} else {foot()})
  if not doctor {
    context if query(heading.where(outlined:true)).len()>0 {toc()}
  }
  if has("symbols"){h0([Abkürzungsverzeichnis]);s("symbols");next()}
  counter(heading).update(0)
  show figure.where(kind:image): set figure(supplement:[Abbildung],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[Tabelle],numbering:"1")
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure: set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set text(size:10pt)
  show table.cell: set par(justify:false,first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)",supplement:[Gleichung])
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:3pt,first-line-indent:0pt)
  {
    show heading.where(level:1): it=>{if not doctor {pagebreak(weak:true)};it}
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    next()
    h0(if doctor {[Literaturverzeichnis]} else {[Literaturliste]})
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:12pt)
  }
  if not doctor {
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      next()
      h0([Abbildungsverzeichnis])
      outline(title:none,target:figure.where(kind:image,outlined:true))
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0 {
      next()
      h0([Tabellenverzeichnis])
      outline(title:none,target:figure.where(kind:table,outlined:true))
    }
  }
  if has("appendix"){
    next()
    h0([Anhang])
    counter(heading).update(0)
    {set heading(numbering:if doctor {"A.1"} else {none},supplement:[Anhang]);s("appendix")}
  }
  if named and doctor and has("acknowledgements"){next();h0([Danksagung]);s("acknowledgements")}
  if named and has("ai-documentation"){next();h0([Dokumentation KI-basierter Hilfsmittel]);s("ai-documentation")}
}
