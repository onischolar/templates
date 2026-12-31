#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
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
  let faculty=(
    fb02:[dem Fachbereich 02 – Sozialwissenschaften, Medien und Sport],
    fb05:[dem Fachbereich 05 – Philosophie und Philologie],
    fb06:[dem Fachbereich 06 – Translations-, Sprach- und Kulturwissenschaft],
    fb07:[dem Fachbereich 07 – Geschichts- und Kulturwissenschaften],
    fb09:[dem Fachbereich 09 – Chemie, Pharmazie, Geographie und Geowissenschaften],
    fb10:[dem Fachbereich 10 – Biologie],
    theology:[der Katholisch-Theologischen Fakultät],
    music:[der Hochschule für Musik Mainz],
    art:[der Kunsthochschule Mainz],
  ).at(val("faculty"),default:[dem Fachbereich 02 – Sozialwissenschaften, Medien und Sport])
  let final=val("edition")!="submission"
  let cumulative=val("form")=="cumulative"
  let lead=if val("spacing")=="2" {12pt} else {6pt}
  let back=(named and (("reviewer1","reviewer2","license").any(k=>val(k)!="") or (final and val("oral_date")!=""))) or val("edition")=="press"
  let work=("abstract","summary-other","acknowledgements","abbreviations","body","bibliography","appendix","publications","contributions","ai-use","vita").any(has)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[], "") {[Inauguraldissertation]} else {meta.title},author:authors)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  {
    set text(font:latin-sans,size:11pt,lang:"de")
    set par(justify:false,leading:5pt,spacing:5pt)
    align(center,context{
      v(58pt)
      let title-block=block(width:453pt,text(size:18pt,weight:"bold",meta.title))
      let title-height=measure(title-block).height
      block(width:100%,height:calc.max(77pt,title-height+20pt),align(top,title-block))
      [Inauguraldissertation]
      v(16.6pt)
      [zur Erlangung des akademischen Grades]
      v(16.6pt)
      [#if val("degree_word")=="einer" {[einer]} else {[eines]} Dr. phil.,]
      v(16.6pt)
      [vorgelegt #faculty]
      v(16.6pt)
      [der Johannes Gutenberg-Universität]
      v(16.6pt)
      [Mainz]
      if authors.len()>0 {
        v(16.6pt)
        [von]
        v(16.6pt)
        authors.join(", ")
        if val("birthplace")!="" {
          v(16.6pt)
          [aus #val("birthplace")]
        }
      }
      if val("year")!="" {
        v(16.6pt)
        if val("place")!="" {val("place");v(16.6pt)} else {[Mainz];v(16.6pt)}
        val("year")
      }
    })
  }
  if work or back {
    pagebreak(weak:true)
    if back {
      set text(font:latin-sans,size:11pt,lang:"de")
      set par(justify:false,leading:5pt,spacing:5pt)
      for (key,label) in (("reviewer1",[Referent/in:]),("reviewer2",[Korreferent/in:])) {
        if named and val(key)!="" {
          grid(columns:(74pt,1fr),column-gutter:4pt,align:left+top,label,val(key))
          v(13pt)
        }
      }
      if named and final and val("oral_date")!="" {
        [Tag des Prüfungskolloquiums: #val("oral_date")]
        v(18pt)
      }
      if val("edition")=="press" {[D77];v(18pt)}
      if named and val("license")!="" {val("license")}
      pagebreak(weak:true)
    }
    set page(numbering:"1",footer:context align(center,counter(page).display()))
    counter(page).update(1)
    set heading(numbering:"1.1",supplement:tr([Kapitel],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:lead - 2pt,below:lead)
    show heading.where(level:3):set text(size:12pt)
    let front(k,label)=if has(k) {heading(level:1,numbering:none,label);s(k);pagebreak(weak:true)}
    front("abstract",tr([Zusammenfassung],[Abstract]))
    front("summary-other",tr([Abstract],[Zusammenfassung]))
    if named {front("acknowledgements",tr([Danksagung],[Acknowledgments]))}
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Abkürzungsverzeichnis],[List of Abbreviations]))
    context if has("body") and query(figure.where(kind:image)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Abbildungsverzeichnis],[List of Figures]))
      outline(target:figure.where(kind:image),title:none)
      pagebreak(weak:true)
    }
    context if has("body") and query(figure.where(kind:table)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Tabellenverzeichnis],[List of Tables]))
      outline(target:figure.where(kind:table),title:none)
      pagebreak(weak:true)
    }
    if cumulative {front("publications",tr([Liste der Publikationen],[List of Publications]))}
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
    if has("body") {
      set par(spacing:lead + 6pt)
      show table.cell: set par(spacing:lead)
      show figure.caption: set par(spacing:lead)
      show footnote.entry: set par(spacing:lead)
      show heading: set block(above:lead + 8pt)
      show heading.where(level:2): set block(above:lead + 8pt)
      s("body")
    }
    if not cumulative and has("publications") {heading(level:1,numbering:none,tr([Liste der Publikationen],[List of Publications]));s("publications")}
    if named and has("contributions") {heading(level:1,numbering:none,tr([Eigene Beiträge],[Individual Contributions]));s("contributions")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)
    }
    if has("appendix") or has("ai-use") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      if has("appendix") {
        set par(spacing:lead + 6pt)
        show table.cell: set par(spacing:lead)
        show figure.caption: set par(spacing:lead)
        show footnote.entry: set par(spacing:lead)
        show heading: set block(above:lead + 8pt)
        show heading.where(level:2): set block(above:lead + 8pt)
        s("appendix")
      }
      if has("ai-use") {heading(level:1,tr([Nutzung KI-Tools],[Use of AI Tools]));s("ai-use")}
    }
    if named and has("vita") {heading(level:1,numbering:none,tr([Lebenslauf],[Curriculum Vitae]));s("vita")}
  }
}
