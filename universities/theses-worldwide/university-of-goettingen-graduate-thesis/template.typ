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
  let phd=val("degree")=="phd"
  let manuscript=val("form")=="manuscripts"
  let base=if val("spacing")=="2" {24pt} else {18pt}
  let lead=base - 12pt
  let has-back=named and ("committee","reviewer1","reviewer2","reviewer3","board","oral_date").any(k=>val(k)!="")
  let work=("abstract","summary-other","acknowledgements","abbreviations","body","manuscripts","contributions","discussion","summary","ai-disclosure","bibliography","appendix").any(has)
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,[], "") {tr([Dissertation],[Dissertation])} else {meta.title},author:authors)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  show link:set text(fill:black)
  {
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(justify:false,leading:13pt,spacing:13pt)
    align(center,context {
      v(46pt)
      block(height:auto,below:0pt,meta.title)
      let title-height=measure(block(width:454pt,meta.title)).height
      v(46pt + calc.max(0pt,(if de {125pt} else {102pt}) - title-height))
      [Dissertation]
      parbreak()
      tr([zur Erlangung des mathematisch-naturwissenschaftlichen Doktorgrades],[for the award of the degree])
      parbreak()
      if phd {["Doctor of Philosophy" (Ph.D.)\
        Division of Mathematics and Natural Sciences]} else {tr(["Doctor rerum naturalium"],["Doctor rerum naturalium" (Dr.rer.nat.)])}
      parbreak()
      tr([der Georg-August-Universität Göttingen],[of the Georg-August-Universität Göttingen])
      v(23pt)
      if val("program")!="" {block([#tr([im Promotionsprogramm/Promotionsstudiengang],[within the doctoral program]) #val("program")])}
      block(tr([der Georg-August University School of Science (GAUSS)],[of the Georg-August University School of Science (GAUSS)]))
      if authors.len()>0 {
        v(58pt)
        block(tr([vorgelegt von],[submitted by]))
        block(authors.join(", "))
      }
      if val("date")!="" {
        v(46pt)
        [Göttingen, #val("date")]
      }
    })
  }
  if work or has-back {
    pagebreak(weak:true)
    if has-back {
      set text(font:("Arial",)+latin-sans,size:10pt)
      set par(justify:false,leading:6pt,spacing:6pt)
      v(18pt)
      let people(k,gap)={
        for n in val(k).split("\n").filter(x=>x!="") {block(above:12pt,below:12pt,n);v(gap)}
      }
      if val("committee")!="" {block(underline(tr([Betreuungsausschuss],[Thesis Committee])));people("committee",38pt)}
      if ("reviewer1","reviewer2","reviewer3","board").any(k=>val(k)!="") {
        v(20pt)
        block(underline(tr([Mitglieder der Prüfungskommission],[Members of the Examination Board])))
        for (key,label) in (("reviewer1",tr([Gutachter/in:],[Reviewer:])),("reviewer2",tr([Gutachter/in:],[Reviewer:])),("reviewer3",tr([ggf. Gutachter/in:],[Additional Reviewer:]))) {
          if val(key)!="" {
            grid(columns:(if de {142pt} else {106pt},1fr),align:left+top,column-gutter:4pt,label,val(key))
            v(44pt)
          }
        }
        if val("board")!="" {block(underline(tr([Weitere Mitglieder der Prüfungskommission:],[Further members of the Examination Board:])));people("board",28pt)}
      }
      if val("oral_date")!="" {v(25pt);block([#tr([Tag der mündlichen Prüfung:],[Date of the oral examination:]) #val("oral_date")])}
      pagebreak(weak:true)
    }
    set page(numbering:"1",footer:context align(center,counter(page).display()))
    set heading(numbering:"1.1",supplement:tr([Kapitel],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:lead - 2pt,below:lead)
    show heading.where(level:3):set text(size:12pt)
    let front(k,label)=if has(k) {heading(level:1,numbering:none,label);s(k);pagebreak(weak:true)}
    counter(page).update(1)
    front("abstract",tr([Zusammenfassung],[Abstract]))
    front("summary-other",tr([Abstract],[Zusammenfassung]))
    if named {front("acknowledgements",tr([Danksagung],[Acknowledgments]))}
    front("abbreviations",tr([Abkürzungsverzeichnis],[List of Abbreviations]))
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhaltsverzeichnis],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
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
    if has("manuscripts") {
      heading(level:1,if manuscript {tr([Wissenschaftliche Manuskripte],[Scientific Manuscripts])} else {tr([Ergänzende Veröffentlichungen],[Supplementary Publications])})
      s("manuscripts")
    }
    if named and has("contributions") {
      heading(level:1,tr([Eigene Beiträge],[Author Contributions]))
      s("contributions")
    }
    if has("discussion") {heading(level:1,tr([Diskussion],[Discussion]));s("discussion")}
    if has("summary") {heading(level:1,tr([Zusammenfassung],[Summary]));s("summary")}
    if named and has("ai-disclosure") {
      heading(level:1,numbering:none,tr([Erklärung zur KI-Nutzung],[AI Use Disclosure]))
      s("ai-disclosure")
    }
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literaturverzeichnis],[References]))
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:lead + 6pt)
        show table.cell: set par(spacing:lead)
        show figure.caption: set par(spacing:lead)
        show footnote.entry: set par(spacing:lead)
        show heading: set block(above:lead + 8pt)
        show heading.where(level:2): set block(above:lead + 8pt)
        s("appendix")
      }
    }
  }
}
