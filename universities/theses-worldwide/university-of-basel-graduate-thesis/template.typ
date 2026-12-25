#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = {
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let de=meta.at("lang_code",default:"de")=="de"
  let tr(d,e)=if de {d} else {e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let compact=val("paper")=="a5"
  let f=if compact {0.707} else {1}
  let fs=if compact {10.5pt} else {12pt}
  let leading=if compact {4pt} else {5pt}
  let edoc=val("deposit") not in ("print","signed")
  let license=val("license")
  let work=("dedication","preface","acknowledgements","abstract","summary-de","summary-en","abbreviations","body","bibliography","appendix","assistance","vita").any(has)
  let title-text=if val("degree_wording")=="doktorin" {[Erlangung der Würde einer Doktorin der Philosophie]} else {[Erlangung der Würde eines Doktors der Philosophie]}
  let licenses=(
    "cc-by":("by","Attribution"),
    "cc-by-nc":("by-nc","Attribution-NonCommercial"),
    "cc-by-nd":("by-nd","Attribution-NoDerivatives"),
    "cc-by-nc-nd":("by-nc-nd","Attribution-NonCommercial-NoDerivatives"),
    "cc-by-sa":("by-sa","Attribution-ShareAlike"),
    "cc-by-nc-sa":("by-nc-sa","Attribution-NonCommercial-ShareAlike"),
  )
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if meta.title in (none,"",[]) {[University of Basel doctoral thesis]} else {meta.title},author:names)
  set text(font:latin-serif,size:fs,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set page(paper:if compact {"a5"} else {"a4"},margin:(inside:if compact {17mm} else {25mm},outside:if compact {15mm} else {23mm},top:if compact {18mm} else {25mm},bottom:if compact {18mm} else {25mm}),binding:left,numbering:none)
  set par(justify:true,leading:leading,spacing:leading)
  show link:set text(fill:black)
  {
    set text(lang:"de")
    set par(justify:false,leading:3pt*f)
    align(center,{
      v(15mm*f)
      block(text(size:20pt*f,weight:"bold",meta.title))
      if meta.at("subtitle",default:"") not in (none,[], "") {v(4mm*f);block(text(size:14pt*f,meta.subtitle))}
      v(1fr)
      block([
        Inauguraldissertation\
        zur\
        #title-text\
        vorgelegt der\
        Philosophisch-Naturwissenschaftlichen Fakultät\
        der Universität Basel
      ])
      v(8mm*f)
      if names.len()>0 {
        block([von])
        v(3mm*f)
        block(text(weight:"bold",names.join(", ")))
      }
      v(1fr)
      if val("year")!="" {block(val("year"))}
      if edoc {
        v(8mm*f)
        text(size:10pt*f,[
          Originaldokument gespeichert auf dem Dokumentenserver der Universität Basel\
          #link("https://edoc.unibas.ch")[edoc.unibas.ch]
        ])
      }
      if license in licenses {
        v(5mm*f)
        let c=licenses.at(license)
        block(text(size:9pt*f,lang:"en",[
          This work is licensed under a Creative Commons #link("https://creativecommons.org/licenses/"+c.first()+"/4.0/")[#c.last() 4.0 International License].
        ]))
      }
      v(5mm*f)
    })
  }
  if work {
    pagebreak(weak:true)
    {
      set text(lang:"de",size:12pt*f)
      set par(justify:false,leading:3pt*f)
      block([Genehmigt von der Philosophisch-Naturwissenschaftlichen Fakultät])
      v(7mm*f)
      block([auf Antrag von])
      v(7mm*f)
      grid(columns:(auto,1fr),column-gutter:5mm*f,row-gutter:5mm*f,align:left+top,
        [Erstbetreuer/in:],val("supervisor"),
        [Zweitbetreuer/in:],val("cosupervisor"),
        [Externe/r Experte/in:],val("expert"))
      v(16mm*f)
      if val("approval_date")!="" {block([Basel, den #val("approval_date")])}
      v(1fr)
      if val("deposit")=="signed" {
        block([Unterschrift Gruppierung I Mitglied des Doktoratskomitees])
        v(10mm*f)
        line(length:65mm*f,stroke:.5pt)
        v(12mm*f)
      }
      if named and val("dean")!="" {
        block(val("dean"))
        block([Dekanin/Dekan])
      }
      v(5mm*f)
    }
    pagebreak(weak:true)
    set page(numbering:"1",number-align:center)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:17pt)
    show heading.where(level:1):set block(above:0pt,below:13pt)
    show heading.where(level:2):set text(size:13.5pt)
    show heading.where(level:2):set block(above:12pt,below:11pt)
    show heading.where(level:3):set text(size:fs)
    show heading.where(level:3):set block(above:10pt,below:9pt)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    let sec(k,t)=if has(k) {heading(level:1,numbering:none,t);s(k)}
    if named {
      if has("dedication") {v(1fr);align(right,s("dedication"));v(2fr);pagebreak(weak:true)}
      sec("preface",tr([Vorwort],[Preface]))
      sec("acknowledgements",tr([Danksagung],[Acknowledgements]))
    }
    sec("abstract",tr([Zusammenfassung],[Abstract]))
    sec("summary-de",[Deutsche Zusammenfassung])
    sec("summary-en",[English Summary])
    sec("abbreviations",tr([Abkürzungsverzeichnis],[List of Abbreviations]))
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of Contents]))
      outline(title:none,depth:3)
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:image):set figure(supplement:tr([Abbildung],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabelle],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:if compact {9pt} else {10pt})
    show figure.caption:set par(justify:false,leading:3pt)
    show figure:set block(above:9pt,below:9pt)
    set table(inset:4pt,align:left+top)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {
      set par(spacing:leading + fs/2)
      show table.cell: set par(spacing:leading)
      show figure.caption: set par(spacing:leading)
      show footnote.entry: set par(spacing:leading)
      s("body")
    }
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(s("bibliography"),size:fs,leading:leading,entry-spacing:leading,hanging-indent:5mm)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:leading + fs/2)
        show table.cell: set par(spacing:leading)
        show figure.caption: set par(spacing:leading)
        show footnote.entry: set par(spacing:leading)
        s("appendix")
      }
    }
    if named {sec("assistance",tr([Hilfsmittel und Unterstützung],[Resources and Assistance]))}
    if named and (not edoc or val("cv")!="omit") {
      sec("vita",tr([Lebenslauf],[Curriculum vitae]))
    }
  }
}
