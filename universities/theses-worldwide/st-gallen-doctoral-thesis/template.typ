#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(n => n not in (none, "")) }
  let title = meta.at("title", default: "")
  let local = val("language") == "de"
  let tr(a,b) = if local { b } else { a }
  let mode = val("original_type")
  let work = ("body","abstract","abstract-en","abstract-de","acknowledgements","bibliography","appendix","vita","approval","abbreviations").any(has)
  show: oni-academic-defaults
  set document(title: if title in (none,"",[]) { [Thesis] } else { title }, author:names)

  let big=val("paper")=="a4"
  let sans=val("font")=="sans"
  let ft=if sans {("Helvetica",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let fs=if big{if sans{12pt}else{13pt}}else{10pt}
  let leading=fs * if sans{0.2}else{0.35}
  set page(paper:if big{"a4"}else{"a5"},margin:(x:if big{22.5mm}else{16.5mm},top:if big{20mm}else{15mm},bottom:if big{25mm}else{20mm}),numbering:none)
  set text(font:ft,size:fs,lang:tr("en","de"),top-edge:.85em,bottom-edge:-.15em)
  set par(leading:leading,spacing:fs,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:fs,weight:"bold")
  show heading.where(level:1):set text(size:fs+4pt)
  show heading.where(level:2):set text(size:fs+2pt)
  show heading:set par(justify:false,leading:leading)
  show heading:set block(width:100%,above:fs*1.5,below:fs,sticky:true)
  show footnote.entry:set text(size:if big{10pt}else{8pt})
  set table(stroke:1pt,align:left+top)
  show table:set par(justify:false,spacing:3pt,leading:leading)
  set figure(gap:6pt)
  show figure.caption:set par(justify:false)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  {
    set align(center)
    set par(justify:false,leading:leading,spacing:fs*.7)
    v(12mm)
    block(width:100%,text(size:fs+2pt,weight:"bold",title))
    v(1fr)
    block(width:100%,text(weight:"bold",tr([DISSERTATION],[DISSERTATION])))
    block(width:100%,tr([of the University of St.Gallen, School of Management, Economics, Law, Social Sciences, International Affairs and Computer Science],[der Universität St.Gallen, Hochschule für Wirtschafts-, Rechts- und Sozialwissenschaften sowie Internationale Beziehungen und Informatik]))
    if val("degree")!="" {
      v(6pt)
      block(width:100%,tr([to obtain the title of],[zur Erlangung der Würde eines]))
      block(width:100%,val("degree"))
    }
    if names.len()>0 {
      v(6pt)
      block(width:100%,tr([submitted by],[vorgelegt von]))
      block(width:100%,names.join(linebreak()))
    }
    if val("origin")!="" and not meta.is_blind{
      block(width:100%,tr([from],[von]))
      block(width:100%,val("origin"))
    }
    if val("approved_by")!="" and not meta.is_blind{
      v(6pt)
      block(width:100%,tr([Approved on the application of],[Genehmigt auf Antrag von]))
      block(width:100%,val("approved_by"))
    }
    v(1fr)
    if val("number")!=""{block(width:100%,[Dissertation Nr. #val("number")])}
    if val("printer")!=""{block(width:100%,val("printer"))}
  }
  if work{
    pagebreak(weak:true)
    if has("approval") and not meta.is_blind{
      set par(justify:false)
      s("approval")
      if val("approval_date")!=""{v(12pt);val("approval_date")}
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    let front(k,l)=if has(k){heading(numbering:none,l);s(k);pagebreak(weak:true)}
    let summary(k,alt,l)=if has(k) or (alt!=none and has(alt)){
      heading(numbering:none,l)
      if alt!=none and has(alt) and has(k){s(alt);if s(alt)!=s(k){parbreak();s(k)}}
      else if has(k){s(k)}else{s(alt)}
      pagebreak(weak:true)
    }
    front("acknowledgements",tr([Preface],[Vorwort]))
    summary("abstract-de",if local{"abstract"}else{none},[Zusammenfassung])
    summary("abstract-en",if not local{"abstract"}else{none},[Abstract])
    context if query(heading.where(outlined:true)).len()>0{
      heading(numbering:none,outlined:false,tr([Contents],[Inhaltsverzeichnis]))
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):set block(above:fs,below:2pt)
      outline(title:none,depth:3)
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Abbreviations],[Abkürzungsverzeichnis]))
    if has("body"){s("body")}
    if has("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[Literaturverzeichnis]))
      render-bib(s("bibliography"),size:fs,leading:leading,entry-spacing:leading,hanging-indent:5mm)
    }
    if has("appendix"){
      pagebreak(weak:true)
      heading(numbering:none,tr([Appendices],[Anhang]))
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Appendix],[Anhang]))
      s("appendix")
    }
    if has("vita"){pagebreak(weak:true);heading(numbering:none,tr([Curriculum Vitae],[Lebenslauf]));s("vita")}
  }
}
