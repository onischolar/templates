#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(", ")} else {""}
  let en=g("language",default:"de")=="en"
  let tr(a,b)=if en {b} else {a}
  let degree=g("degree",default:"master")
  let dtype=if degree=="bachelor" {tr([Bachelorarbeit],[Bachelor’s thesis])} else {tr([Masterarbeit],[Master’s thesis])}
  let sz=11pt
  let lead=5.5pt
  let next()=pagebreak(weak:true)
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let c(t)=block(width:100%,align(center,t))
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Source Sans Pro",) + latin-sans,size:sz,lang:if en {"en"} else {"de"},region:if en {"GB"} else {"CH"},hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true)
  {
    set par(leading:6pt,spacing:6pt,justify:false,first-line-indent:0pt)
    align(left,[
      #text(size:14pt,weight:"bold",tr([Universität Zürich],[University of Zurich])) #linebreak()
      #tr([Institut für Erziehungswissenschaft],[Institute of Education]) #linebreak()
      #tr([Professur für Gymnasial- und Wirtschaftspädagogik],[Professorship of Secondary School and Business Education])
    ])
    v(1fr)
    c(text(size:14pt,dtype))
    v(8mm)
    c(text(size:20pt,weight:"bold",meta.title))
    if g("subtitle")!="" {c(text(size:14pt,g("subtitle")))}
    v(1fr)
    if named {
      let rows=()
      if author not in (none, "") {rows+=(tr([Verfasser/in:],[Author:]),author)}
      if g("student_id")!="" {rows+=(tr([Matrikelnummer:],[Student ID:]),g("student_id"))}
      if g("address")!="" {rows+=(tr([Adresse:],[Address:]),g("address"))}
      if g("email")!="" {rows+=([E-Mail:],g("email"))}
      if g("advisor")!="" {rows+=(tr([Betreuung:],[Supervisor:]),g("advisor"))}
      if g("second_advisor")!="" {rows+=(tr([Mitbetreuung:],[Co-supervisor:]),g("second_advisor"))}
      if rows.len()>0 {grid(columns:(32%,1fr),column-gutter:5mm,row-gutter:5pt,align:left+top,..rows)}
    }
    v(12mm)
    if g("submission_date")!="" {align(left,g("submission_date"))}
    v(7mm)
  }
  next()
  set page(numbering:"1",footer:context align(right,counter(page).display("1")))
  set heading(numbering:"1.1",supplement:tr([Abschnitt],[Section]))
  show heading: set text(weight:"bold",size:sz)
  show heading: set block(sticky:true,above:11pt,below:lead)
  show heading: set par(first-line-indent:0pt)
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:4): set heading(numbering:none,outlined:false)
  show heading.where(level:5): set text(style:"italic",weight:"regular")
  show heading.where(level:5): set heading(numbering:none,outlined:false)
  show ref: r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)} else {r}
  if has("abstract") {
    h0([Abstract])
    s("abstract")
    if meta.keywords.len()>0 {parbreak();[#emph(tr([Schlüsselwörter:],[Keywords:])) #meta.keywords]}
    next()
  }
  if has("abstract-en") {
    h0(tr([Abstract (Englisch)],[Abstract (English)]))
    s("abstract-en")
    if meta.keywords_en.len()>0 {parbreak();[#emph([Keywords:]) #meta.keywords_en]}
    next()
  }
  if named and has("acknowledgements"){h0(tr([Danksagung],[Acknowledgments]));s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    h0(tr([Inhaltsverzeichnis],[Table of Contents]),listed:false)
    {set par(justify:false,first-line-indent:0pt);outline(title:none,depth:3)}
    next()
  }
  show figure.where(kind:image): set figure(supplement:tr([Abbildung],[Figure]),numbering:"1")
  show figure.where(kind:table): set figure(supplement:tr([Tabelle],[Table]),numbering:"1")
  show figure.where(kind:image): set figure.caption(position:top)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: cap=>context block(width:100%,sticky:true,align(left,{
    set par(justify:false,first-line-indent:0pt,leading:lead)
    strong([#cap.supplement #cap.counter.display(cap.numbering)])
    linebreak()
    emph(cap.body)
  }))
  show figure: set block(above:lead,below:lead)
  context if query(figure.where(kind:image,outlined:true)).len()>0 {
    h0(tr([Abbildungsverzeichnis],[List of Figures]))
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0 {
    h0(tr([Tabellenverzeichnis],[List of Tables]))
    outline(title:none,target:figure.where(kind:table,outlined:true))
    next()
  }
  if has("symbols"){h0(tr([Abkürzungsverzeichnis],[List of Abbreviations]));s("symbols");next()}
  counter(heading).update(0)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:tr([Gleichung],[Equation]))
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(leading:3pt,first-line-indent:0pt)
  {
    set par(spacing:lead+5.5pt)
    show table.cell:set par(spacing:lead)
    show figure.caption:set par(spacing:lead)
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    next()
    h0(tr([Literaturverzeichnis],[References]))
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:12.7mm)
  }
  if has("appendix"){
    next()
    h0(tr([Anhang],[Appendix]))
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]));s("appendix")}
  }
  if named and has("declaration"){
    next()
    h0(tr([Selbstständigkeitserklärung],[Declaration of originality]))
    s("declaration")
  }
}
