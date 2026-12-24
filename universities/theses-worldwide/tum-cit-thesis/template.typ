#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let degree = g("degree_type", default: "master")
  let doctoral = degree == "doctor"
  let program = g("program", default: "Informatik")
  let school = g("school", default: "TUM School of Computation, Information and Technology")
  let degree-line = if degree == "bachelor" {"Bachelorarbeit in " + program} else {"Masterarbeit in " + program}
  let next() = pagebreak(weak:true)
  let serif = latin-serif
  let chapter = state("tum-chapter", "")
  let numbering-of(n) = {
    let c = chapter.get()
    if c == "" {str(n)} else { [#c.#n] }
  }
  let pitch = 15.6pt
  let size = 11pt
  let lead = pitch - size
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(x:30mm,top:25mm,bottom:25mm),numbering:none,
    number-align:right + bottom)
  set text(font:serif,size:size,lang:"de",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:6pt,first-line-indent:0pt)
  let center-line(c,size:12pt,weight:"regular") = block(width:100%,align(center,text(font:serif,size:size,weight:weight,c)))
  let cover-title(c) = center-line(c,size:23pt,weight:"bold")
  if doctoral {
    {
      set text(font:latin-sans,size:11pt)
      set par(justify:false,leading:3pt,spacing:3pt)
      align(left,[Technische Universität München#linebreak()#school])
      v(32mm)
      align(center,text(size:14pt,meta.title))
      v(10mm)
      if names!="" {align(center,text(size:12pt,names))}
      v(14mm)
      align(left,[Vollständiger Abdruck der von der #school der Technischen Universität München zur Erlangung])
      align(center,g("doctor_degree",default:"eines Doktors der Naturwissenschaften (Dr. rer. nat.)"))
      align(left,[genehmigten Dissertation.])
      v(12mm)
      if named and g("chair")!="" {
        grid(columns:(31mm,1fr),column-gutter:5mm,align:left+top,[Vorsitz:],g("chair"))
      }
      if named and g("examiner")!="" {
        v(8mm)
        [Prüfende der Dissertation:]
        let rows=g("examiner").split("\n").filter(x=>x!="")
        grid(columns:(12mm,1fr),column-gutter:4mm,row-gutter:4pt,align:left+top,
          ..rows.enumerate().map(((i,n))=>([#(i+1).],n)).flatten())
      }
      v(8mm)
      if named and (g("submission_date")!="" or g("acceptance_date")!="") {
        [Die Dissertation wurde am #g("submission_date") bei der Technischen Universität München eingereicht und durch die #school am #g("acceptance_date") angenommen.]
      }
    }
  } else {
    center-line("Technische Universität München",size:16pt,weight:"bold")
    center-line([School of Computation, Information and Technology – Informatik],size:13pt)
    v(.8fr)
    center-line(degree-line,size:18pt)
    v(14mm)
    cover-title(meta.title)
    v(12mm)
    if names!="" {center-line(names,size:15pt)}
    v(1fr)
    next()
    center-line("Technische Universität München",size:16pt,weight:"bold")
    center-line([School of Computation, Information and Technology – Informatik],size:13pt)
    v(.5fr)
    center-line(degree-line,size:18pt)
    v(12mm)
    cover-title(meta.title)
    if g("title_en")!="" {center-line(g("title_en"),size:16pt)}
    if names!="" {center-line(names,size:14pt)}
    v(.7fr)
    let rows=(
      if named and g("examiner")!=""{([Prüfer:in:],g("examiner"))},
      if named and g("advisor")!=""{([Betreuer:in:],g("advisor"))},
      if named and g("submission_date")!=""{([Abgabedatum:],g("submission_date"))},
    ).filter(x=>x!=none).flatten()
    if rows.len()>0{grid(columns:(39mm,1fr),column-gutter:7mm,row-gutter:8pt,align:left+top,..rows)}
  }
  next()
  set page(numbering:"i",number-align:right+bottom)
  counter(page).update(1)
  set heading(numbering:"1.1",supplement:[Kapitel])
  show heading:set text(font:serif,weight:"bold")
  show heading.where(level:1):set text(size:20pt)
  show heading.where(level:2):set text(size:15pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:11pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  let plain(title, outlined:false)=heading(level:1,numbering:none,outlined:outlined,title)
  if has("abstract"){
    plain(if doctoral{[Zusammenfassung]}else{[Kurzfassung]})
    s("abstract")
    if meta.keywords_list.len()>0{block[Schlüsselwörter: #meta.keywords_list.join("; ")]}
    next()
  }
  if has("abstract-en"){
    plain([Abstract])
    s("abstract-en")
    if meta.keywords_en_list.len()>0{block[Keywords: #meta.keywords_en_list.join("; ")]}
    next()
  }
  if named and has("acknowledgements"){plain([Danksagung]);s("acknowledgements");next()}
  if named and not doctoral {
    plain([Erklärung])
    if has("declaration-originality"){s("declaration-originality")} else {
      [Ich versichere hiermit, dass ich die vorliegende Arbeit selbstständig verfasst und keine anderen als die im Literaturverzeichnis angegebenen Quellen benutzt habe.]
      parbreak()
      [Alle Stellen, die wörtlich oder sinngemäß aus veröffentlichten oder noch nicht veröffentlichten Quellen entnommen sind, sind als solche kenntlich gemacht.]
      parbreak()
      [Die Zeichnungen oder Abbildungen in dieser Arbeit sind von mir selbst erstellt worden oder mit einem entsprechenden Quellennachweis versehen.]
      parbreak()
      [Diese Arbeit ist in gleicher oder ähnlicher Form noch bei keiner anderen Prüfungsbehörde eingereicht worden.]
    }
    v(20mm)
    grid(columns:(1fr,1fr),column-gutter:16mm,align:left+top,
      [#g("submission_date")], [#line(length:100%,stroke:.5pt)],
      [Ort, Datum], [Unterschrift])
    next()
  }
  if named and has("ai-declaration"){plain([Erklärung zur Nutzung von KI]);s("ai-declaration");next()}
  plain([Inhaltsverzeichnis])
  outline(title:none,depth:3,indent:auto)
  next()
  if has("symbols"){plain([Verzeichnis der verwendeten Symbole]);s("symbols");next()}
  if has("abbreviations"){plain([Abkürzungsverzeichnis]);s("abbreviations");next()}
  context if query(figure.where(kind:image)).len()>0 {
    plain([Abbildungsverzeichnis])
    outline(title:none,target:figure.where(kind:image))
    next()
  }
  context if query(figure.where(kind:table)).len()>0 {
    plain([Tabellenverzeichnis])
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  set page(numbering:"1",number-align:right+bottom)
  counter(page).update(1)
  set figure(numbering:numbering-of,gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Abbildung])
  show figure.where(kind:table):set figure(supplement:[Tabelle])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:lead,below:lead)
  set math.equation(numbering:n=>[(#numbering-of(n))],supplement:[Gleichung])
  set footnote.entry(gap:4pt,clearance:12pt,separator:line(length:33%,stroke:.4pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let chapter-start(h)={
    next()
    if h.numbering!=none {
      chapter.update(numbering(h.numbering,counter(heading).at(h.location()).first()))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    h
  }
  {
    show heading.where(level:1):chapter-start
    s("body")
  }
  if has("bibliography"){
    next()
    plain([Literaturverzeichnis],outlined:true)
    render-bib(s("bibliography"),size:10pt,leading:4pt,hanging-indent:1.5em)
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Anhang])
    show heading.where(level:1):chapter-start
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if ns.any(top){
      let first=ns.position(top)
      let prefix=ns.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      ns.at(first)
      prefix.join()
      ns.slice(first+1).join()
    }else{
      heading(level:1)[Anhang]
      a
    }
  }
}
