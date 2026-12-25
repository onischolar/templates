#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let item(k)=slots.at(k,default:none)
  let present(k)=item(k) not in (none,[],[ ])
  let field(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let german=meta.at("lang_code",default:"de")=="de"
  let local(d,e)=if german {d} else {e}
  let named=not meta.is_blind
  let writers=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let leading=if field("spacing")=="double" {12pt} else {6pt}
  let published=field("edition")=="publication"
  let article-based=field("form")=="articles"
  let verso=named and ("supervisor","reviewer1","reviewer2","defence","dean","approval").any(k=>field(k)!="")
  let contents=("abstract","german-summary","dedication","acknowledgements","abbreviations","articles","body","bibliography","appendix","contributions").any(present)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {
      p.words
      p.captions
      v(4pt)
      p.body
    } else {
      p.body
      p.captions
    }
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[],"") {[Dissertation]} else {meta.title},author:writers)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:local("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:leading,spacing:leading)
  {
    set text(lang:"de",size:14pt)
    set par(justify:false,leading:6pt,spacing:6pt)
    align(center,context{
      v(21pt)
      block(width:100%,text(size:18pt,meta.title))
      v(84pt)
      block([Dissertation])
      block([zur Erlangung des Grades Dr. phil.])
      block([der Philosophischen Fakultät])
      block([der Christian-Albrechts-Universität])
      block([zu Kiel])
      v(65pt)
      if writers.len()>0 {
        block([vorgelegt von])
        block(writers.join(", "))
      }
      v(77pt)
      block([Kiel])
      if field("year")!="" {block(field("year"))}
    })
  }
  if contents or verso {
    pagebreak(weak:true)
    if verso {
      set text(lang:"de",size:12pt)
      set par(justify:false,leading:5pt,spacing:5pt)
      v(265pt)
      for (key,label) in (
        ("supervisor",[Hauptbetreuerin/Erstgutachterin oder Hauptbetreuer/Erstgutachter:]),
        ("reviewer1",[(falls abweichend:) Erstgutachterin oder Erstgutachter:]),
        ("reviewer2",[Zweitgutachterin oder Zweitgutachter:]),
      ) {
        if field(key)!="" {
          block(width:100%,sticky:true,label)
          field(key)
          v(12pt)
        }
      }
      if field("defence")!="" {
        [Tag der mündlichen Prüfung: #field("defence")]
        v(18pt)
      }
      if published and field("approval")!="" and field("dean")!="" {
        [Durch die Prodekanin oder den Prodekan für Studium und Lehre, #field("dean") zum Druck genehmigt am: #field("approval")]
      }
      pagebreak(weak:true)
    }
    set page(numbering:"1",footer:context align(center,counter(page).display()))
    set heading(numbering:"1.1",supplement:local([Kapitel],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:leading,below:leading)
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:leading - 2pt,below:leading)
    show heading.where(level:3):set text(size:12pt)
    let section(k,title)=if present(k) {
      heading(level:1,numbering:none,title)
      item(k)
      pagebreak(weak:true)
    }
    if named and present("dedication") {
      align(center+horizon,item("dedication"))
      pagebreak(weak:true)
    }
    if named {section("acknowledgements",local([Danksagung],[Acknowledgements]))}
    context if present("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,local([Inhaltsverzeichnis],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    section("abstract",local([Zusammenfassung],[Summary]))
    section("german-summary",[Zusammenfassung])
    section("abbreviations",local([Abkürzungsverzeichnis],[List of Abbreviations]))
    context if present("body") and query(figure.where(kind:image)).len()>0 {
      heading(level:1,numbering:none,outlined:false,local([Abbildungsverzeichnis],[List of Figures]))
      outline(title:none,target:figure.where(kind:image))
      pagebreak(weak:true)
    }
    context if present("body") and query(figure.where(kind:table)).len()>0 {
      heading(level:1,numbering:none,outlined:false,local([Tabellenverzeichnis],[List of Tables]))
      outline(title:none,target:figure.where(kind:table))
      pagebreak(weak:true)
    }
    if article-based {section("articles",local([Übersicht der Beiträge],[Overview of the Papers]))}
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
    show figure:set block(above:leading,below:leading)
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
    if present("body") {
      set par(spacing:leading + 6pt)
      show table.cell: set par(spacing:leading)
      show figure.caption: set par(spacing:leading)
      show footnote.entry: set par(spacing:leading)
      show heading: set block(above:leading + 8pt)
      show heading.where(level:2): set block(above:leading + 8pt)
      item("body")
    }
    if not article-based {section("articles",local([Übersicht der Beiträge],[Overview of the Papers]))}
    if named {section("contributions",local([Eigenanteile],[Individual Contributions]))}
    if present("bibliography") {
      heading(level:1,numbering:none,local([Literaturverzeichnis],[References]))
      render-bib(item("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:18pt)
    }
    if present("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:local([Anhang],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:leading + 6pt)
        show table.cell: set par(spacing:leading)
        show figure.caption: set par(spacing:leading)
        show footnote.entry: set par(spacing:leading)
        show heading: set block(above:leading + 8pt)
        show heading.where(level:2): set block(above:leading + 8pt)
        item("appendix")
      }
    }
  }
}
