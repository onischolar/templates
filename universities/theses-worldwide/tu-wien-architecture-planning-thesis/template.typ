#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"") = meta.at(k,default:default)
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[])
  let named = not meta.is_blind
  let author = if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(", ")} else {""}
  let degree = g("degree",default:"master")
  let doctor = degree != "master"
  let fmt = if doctor {"a4"} else {g("paper",default:"a4")}
  let paper = fmt.split("-").first()
  let flip = fmt.ends-with("landscape")
  let compact = paper=="a5" or (paper=="a4" and flip)
  let sz = 11pt
  let lead = if doctor {1.7pt} else {11.3pt}
  let next() = pagebreak(weak:true)
  let c(x) = block(width:100%,align(center,x))
  let h0(x,listed:true) = heading(level:1,numbering:none,outlined:listed,x)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:paper,flipped:flip,margin:(inside:if compact {20mm} else {30mm},outside:if compact {15mm} else {25mm},top:if paper=="a5" and flip {9mm} else if compact {16mm} else {25mm},bottom:if paper=="a5" and flip {9mm} else if compact {16mm} else {25mm}),numbering:none)
  set text(font:if doctor {latin-sans} else {latin-serif},lang:"de",region:"AT",size:sz,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:if doctor {4pt} else {lead+6pt})
  {
    set text(size:if compact {10pt} else {12pt})
    set par(justify:false,leading:if paper=="a5" and flip {1pt} else {3pt},spacing:if paper=="a5" and flip {1pt} else {3pt},first-line-indent:0pt)
    c(text(size:if compact {11pt} else {13pt},font:latin-sans,[Technische Universität Wien]))
    c(text(size:if compact {10pt} else {11pt},font:latin-sans,[Architektur + Raumplanung]))
    v(if compact {4mm} else {10mm})
    c(text(weight:"bold",size:if compact {12pt} else {16pt},if doctor {[DISSERTATION]} else {[DIPLOMARBEIT]}))
    if not doctor {c([(Diploma Thesis)])}
    v(if compact {3mm} else {8mm})
    c(text(weight:"bold",size:if compact {14pt} else {18pt},meta.title))
    if g("english_title")!="" {c(text(weight:"bold",g("english_title")))}
    v(if compact {3mm} else {8mm})
    if doctor {
      c([Ausgeführt zur Erlangung des akademischen Grades])
      c(if degree=="doctor-social" {[Doktorin/Doktor der Sozial- und Wirtschaftswissenschaften (Dr. rer. soc. oec.)]} else {[Doktorin/Doktor der Technischen Wissenschaften (Dr. techn.)]})
      v(4mm)
      if named and g("advisor")!="" {c([unter der Leitung von #g("advisor")])}
      if g("research_unit")!="" {c(g("research_unit"))}
      if g("institute")!="" {c(g("institute"))}
      c([Fakultät für Architektur und Raumplanung])
      if named and (g("reviewer1")!="" or g("reviewer2")!="") {
        v(4mm)
        c([Begutachtung durch])
        if g("reviewer1")!="" {c(g("reviewer1"))}
        if g("reviewer2")!="" {c(g("reviewer2"))}
      }
      v(4mm)
      c([Eingereicht an der Technischen Universität Wien])
      c([Fakultät für Architektur und Raumplanung])
    } else {
      c([ausgeführt zum Zwecke der Erlangung des akademischen Grades])
      c(text(weight:"bold",g("academic_degree",default:"Diplom-Ingenieur / Diplom-Ingenieurin")))
      c([eingereicht an der TU Wien, Fakultät für Architektur und Raumplanung])
      v(if compact {1mm} else {3mm})
      align(center,line(length:75%,stroke:.5pt))
      c([Submitted in satisfaction of the requirements for the degree of])
      c(g("academic_degree",default:"Diplom-Ingenieur / Diplom-Ingenieurin"))
      c([at the TU Wien, Faculty of Architecture and Planning])
    }
    v(if compact {2mm} else {5mm})
    if named and author not in (none, "") {
      c([von])
      c(text(weight:"bold",author))
      if g("student_id")!="" {c([Matrikelnummer #g("student_id")])}
    }
    v(1fr)
    let affiliations = {
      if named and g("advisor")!="" {[Betreuer: #g("advisor")];linebreak()}
      if named and g("second_advisor")!="" {[Mitbetreuung: #g("second_advisor")];linebreak()}
      if g("institute")!="" {g("institute");linebreak()}
      if g("research_unit")!="" {g("research_unit");linebreak()}
    }
    let address = [Technische Universität Wien,#linebreak() Karlsplatz 13, 1040 Wien, Österreich]
    if not doctor {
      if paper=="a5" and flip {
        grid(columns:(1.5fr,1fr),align:left+top,column-gutter:4mm,affiliations,address)
      } else {affiliations;address}
      v(if compact {2mm} else {6mm})
    }
    if named {
      grid(columns:(1fr,1fr),align:(left,bottom+right),column-gutter:5mm,[Wien, am #g("submission_date")],if paper=="a5" and flip {[eigenhändige Unterschrift #h(1mm)#line(length:25%)]} else {[#line(length:65%)#linebreak() eigenhändige Unterschrift]})
    } else if g("submission_date")!="" {[Wien, am #g("submission_date")]}
  }
  next()
  set page(margin:(inside:if compact {20mm} else {30mm},outside:if compact {15mm} else {25mm},top:if compact {16mm} else {25mm},bottom:if compact {16mm} else {25mm}))
  set heading(numbering:"1.1",supplement:[Abschnitt])
  show heading: set text(size:sz,weight:"bold")
  show heading: set block(sticky:true,above:if doctor {8pt} else {lead+6pt},below:if doctor {lead} else {lead+6pt})
  show heading: set par(first-line-indent:0pt)
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:2): set text(size:13pt,weight:"regular")
  counter(page).update(2)
  let folio = if doctor {"1"} else {"I"}
  set page(numbering:folio,footer:context align(center,counter(page).display(folio)))
  if has("abstract"){h0([Kurzfassung],listed:false);s("abstract");next()}
  if has("abstract-en"){h0([Abstract],listed:false);s("abstract-en");next()}
  if named and has("acknowledgements"){h0([Danksagung],listed:false);s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    h0([Inhaltsverzeichnis],listed:false)
    {set par(justify:false,spacing:4pt,first-line-indent:0pt);outline(title:none,depth:4)}
    next()
  }
  if has("symbols"){h0([Abkürzungsverzeichnis]);s("symbols");next()}
  if not doctor {counter(page).update(1)}
  counter(heading).update(0)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  show figure.where(kind:image): set figure(supplement:[Abbildung],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[Tabelle],numbering:"1")
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure: set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:[Gleichung])
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(leading:3pt)
  s("body")
  if has("bibliography") or has("bib_manual") {
    next()
    h0([Literaturverzeichnis])
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:12pt)
  }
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
  if named and has("ai-documentation"){next();h0([Dokumentation KI-basierter Hilfsmittel]);s("ai-documentation")}
  if has("appendix"){
    next()
    h0([Anhang])
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:[Anhang]);s("appendix")}
  }
  if named and has("declaration"){next();h0([Eigenständigkeitserklärung]);s("declaration")}
  if named and doctor and has("biography"){next();h0([Lebenslauf]);s("biography")}
}
