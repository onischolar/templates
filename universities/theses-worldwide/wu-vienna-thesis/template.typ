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
  let dtype=if doctor {[DISSERTATION]} else if degree=="bachelor" {[BACHELORARBEIT / #linebreak() BACHELOR'S THESIS]} else {[MASTERARBEIT / MASTER'S THESIS]}
  let acad=g("academic_degree",default:"")
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  let sz=12pt
  let lead=6pt
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-sans,lang:"de",region:"AT",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead + 6pt)
  {
    set par(justify:false,spacing:4pt,leading:4pt,first-line-indent:0pt)
    align(right,text(size:10pt,[Wirtschaftsuniversität Wien#linebreak() Vienna University of Economics and Business]))
    v(if doctor {29mm} else {36mm})
    c(text(size:24pt,weight:"bold",dtype))
    v(if doctor {10mm} else {8mm})
    if not doctor {
      c(text(size:11pt,if degree=="master" {[Titel und ggf. Untertitel der Masterarbeit / Title and, if applicable, subtitle of the Master's Thesis]} else {[Titel und ggf. Untertitel der Bachelorarbeit / Title and, if applicable, subtitle of the Bachelor's Thesis]}))
    }
    c(text(size:18pt,meta.title))
    if g("subtitle")!="" {c(text(size:14pt,g("subtitle")))}
    v(1fr)
    if named and author not in (none, "") {
      c(text(size:11pt,[verfasst von / submitted by]))
      c(text(size:14pt,[#author#if g("prior_degrees")!="" {[, #g("prior_degrees")]}]))
    }
    v(1fr)
    c(text(size:11pt,if doctor {[zur Erlangung des akademischen Grades / intended academic degree]} else {[angestrebter akademischer Grad / intended degree]}))
    c(text(size:14pt,acad))
    v(1fr)
    set text(size:if doctor {12pt} else {11pt})
    if doctor {
      let rows=(
        [Matrikelnummer / student ID number],if named {g("student_id")} else {""},
        [Studienrichtung / degree program],g("program"),
        [Fachgebiet / subject area],g("subject"),
        [1. Beurteiler\*in / first examiner],if named {g("first_examiner")} else {""},
        [2. Beurteiler\*in / second examiner],if named {g("second_examiner")} else {""},
        [3. Beurteiler\*in / third examiner],if named {g("third_examiner")} else {""},
      )
      grid(columns:(46%,1fr),stroke:.4pt,align:left+top,inset:4pt,..rows)
    } else {
      let rows=()
      if named and g("student_id")!="" {rows+=([Matrikelnummer / student ID number:],g("student_id"))}
      if g("program")!="" {rows+=([Studium / degree program:],g("program"))}
      if named and g("advisor")!="" {rows+=([Betreut von / Supervisor:],g("advisor"))}
      if named and g("second_advisor")!="" {rows+=([Mitbetreut von / Co-Supervisor:],g("second_advisor"))}
      if rows.len()>0 {grid(columns:(43%,1fr),align:left+top,column-gutter:4mm,row-gutter:5pt,..rows)}
    }
    v(if doctor {13mm} else {7mm})
    if g("submission_date")!="" {text(weight:if doctor {"regular"} else {"bold"},if doctor {[Wien, im / Vienna, #g("submission_date")]} else {g("submission_date")})}
    v(if doctor {20mm} else {2mm})
  }
  next()
  set heading(numbering:"1.1",supplement:[Abschnitt])
  show heading: set text(font:latin-sans,size:sz,weight:"bold")
  show heading: set block(sticky:true,above:12pt,below:lead)
  show heading: set par(first-line-indent:0pt)
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:2): set text(size:14pt)
  counter(page).update(1)
  set page(numbering:"I",footer:context align(right,counter(page).display("I")))
  if named and has("acknowledgements"){h0([Danksagung]);s("acknowledgements");next()}
  if has("abstract"){h0([Kurzfassung]);s("abstract");next()}
  if has("abstract-en"){h0([Abstract]);s("abstract-en");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    h0([Inhaltsverzeichnis],listed:false)
    {set par(justify:false,first-line-indent:0pt,spacing:3pt);outline(title:none,depth:3)}
    next()
  }
  show figure.where(kind:image): set figure(supplement:[Abbildung],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[Tabelle],numbering:"1")
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:bottom)
  show figure.caption: set text(size:11pt)
  show figure.caption: cap=>block(width:100%,align(left,cap))
  show figure: set block(above:8pt,below:8pt)
  context if query(figure.where(kind:image,outlined:true)).len()>0 {
    h0([Abbildungsverzeichnis])
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  context if query(figure.where(kind:table,outlined:true)).len()>0 {
    h0([Tabellenverzeichnis])
    outline(title:none,target:figure.where(kind:table,outlined:true))
    next()
  }
  if has("symbols"){h0([Abkürzungsverzeichnis]);s("symbols");next()}
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering:"1",footer:context align(right,counter(page).display("1")))
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Gleichung])
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:3pt,first-line-indent:0pt)
  s("body")
  if has("bibliography") or has("bib_manual"){
    next()
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:5mm)
  }
  if has("appendix"){
    next()
    h0([Anhang])
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:[Anhang]);s("appendix")}
  }
}
