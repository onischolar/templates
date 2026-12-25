#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let de=meta.at("lang_code",default:"de")=="de"
  let tr(a,b)=if de {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let cumulative=val("form")=="cumulative"
  let base=if val("spacing")=="2" {24pt} else {18pt}
  let lead=base - 12pt
  let back=named and ("exam_date","dean","reviewer1","reviewer2","reviewer3").any(k=>val(k)!="")
  let work=("abstract","summary-other","acknowledgements","abbreviations","body","publications","contributions","discussion","bibliography","appendix","manuscripts").any(has)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[], "") {[Dissertation]} else {meta.title},author:authors)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  {
    set par(justify:false,leading:8.7pt,spacing:8.7pt)
    align(center,context{
      let title-block=block(width:453pt,text(size:18pt,weight:"bold",meta.title))
      let height=measure(title-block).height
      block(width:100%,height:calc.max(209pt,height + 24pt),align(top,title-block))
      strong[Dissertation]
      parbreak()
      [der Mathematisch-Naturwissenschaftlichen Fakultät]
      parbreak()
      [der Eberhard Karls Universität Tübingen]
      parbreak()
      [zur Erlangung des Grades eines]
      parbreak()
      [Doktors der Naturwissenschaften]
      parbreak()
      [(Dr. rer. nat.)]
      if authors.len()>0 {
        v(124pt)
        [vorgelegt von]
        parbreak()
        authors.join(", ")
        if val("birthplace")!="" {parbreak();[aus #val("birthplace")]}
      }
      if val("year")!="" {
        v(81pt)
        [Tübingen]
        parbreak()
        val("year")
      }
    })
  }
  if work or back {
    pagebreak(weak:true)
    if back {
      set par(justify:false,leading:8.7pt,spacing:8.7pt)
      v(1fr)
      [Gedruckt mit Genehmigung der Mathematisch-Naturwissenschaftlichen Fakultät der Eberhard Karls Universität Tübingen.]
      v(40pt)
      for (k,label) in (("exam_date",[Tag der mündlichen Qualifikation:]),("dean",[Dekan:]),("reviewer1",[1. Berichterstatter/-in:]),("reviewer2",[2. Berichterstatter/-in:]),("reviewer3",[3. Berichterstatter/-in:])) {
        if val(k)!="" {
          grid(columns:(249pt,1fr),column-gutter:5pt,align:left+top,label,val(k))
        }
      }
      v(6pt)
      pagebreak(weak:true)
    }
    set page(numbering:"1",footer:context align(center,counter(page).display()))
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:tr([Kapitel],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:lead - 2pt,below:lead)
    show heading.where(level:3):set text(size:12pt)
    let front(k,label)=if has(k) {heading(level:1,numbering:none,label);s(k);pagebreak(weak:true)}
    if named {front("acknowledgements",tr([Danksagung],[Acknowledgments]))}
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Abkürzungsverzeichnis],[List of Abbreviations]))
    if de {
      front("abstract",[Zusammenfassung])
      front("summary-other",[Abstract])
    } else {
      front("summary-other",[Zusammenfassung])
      front("abstract",[Abstract])
    }
    if cumulative {
      front("publications",tr([Liste der Publikationen und Manuskripte],[List of Publications and Manuscripts]))
      if named {front("contributions",tr([Darstellung der Eigenanteile],[Statement of Individual Contributions]))}
    }
    show heading.where(level:2):set block(above:lead + base - 2pt,below:lead)
    set par(spacing:lead + base/2)
    show heading:set block(above:lead + base,below:lead)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:11pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {s("body")}
    if has("discussion") {heading(level:1,tr([Zusammenfassung der Ergebnisse und Diskussion],[Summary of Results and Discussion]));s("discussion")}
    if not cumulative {
      front("publications",tr([Liste der Publikationen],[List of Publications]))
      if named {front("contributions",tr([Darstellung der Eigenanteile],[Statement of Individual Contributions]))}
    }
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)
    }
    if has("appendix") or has("manuscripts") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      if has("appendix") {s("appendix")}
      if has("manuscripts") {heading(level:1,tr([Publikationen und Manuskripte],[Publications and Manuscripts]));s("manuscripts")}
    }
  }
}
