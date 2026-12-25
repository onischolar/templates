#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let value(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let german=meta.at("lang_code",default:"de")=="de"
  let tr(d,e)=if german {d} else {e}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let kind=(
    diploma:tr([Diplomarbeit],[Diploma Thesis]),
    master:tr([Masterarbeit],[Master’s Thesis]),
    doctorate:tr([Dissertation],[Doctoral Dissertation])
  ).at(value("degree_type"),default:tr([Diplomarbeit],[Diploma Thesis]))
  let front-any=named and ("declaration","acknowledgements","preface").any(has)
  let core-any=("abstract","abstract-other","body","bibliography","appendix","abbreviations","tools","glossary").any(has)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[],"") {kind} else {meta.title},author:names)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:tr("de","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:6pt,spacing:6pt)
  {
    set text(font:("Lucida Sans",)+latin-sans,size:14pt)
    set par(justify:false,leading:3pt,spacing:3pt)
    block(width:100%,height:47pt,{
      if has("cover-logo") {
        show figure:set figure(numbering:none,outlined:false)
        show figure.caption:_=>none
        show figure:set align(left)
        show image:set image(width:50mm,height:16mm,fit:"contain")
        part("cover-logo")
      }
    })
    align(center,{
      block(text(font:("Georgia",)+latin-serif,size:24pt,weight:"bold",kind))
      v(22pt)
      block(text(font:("Georgia",)+latin-serif,size:20pt,weight:"bold",meta.title))
      if value("title_other")!="" {v(4pt);block(text(size:14pt,weight:"bold",value("title_other")))}
      if value("subtitle")!="" {v(4pt);block(text(size:14pt,value("subtitle")))}
      if value("degree")!="" or value("programme")!="" {
        v(14pt)
        block(text(weight:"bold",tr([Zur Erlangung des akademischen Grades],[Submitted for the academic degree of])))
        if value("degree")!="" {block(value("degree"))}
        if value("programme")!="" {block(value("programme"))}
      }
      v(13pt)
      block(tr([an der],[at the]))
      block(text(weight:"bold",tr([Medizinischen Universität Wien],[Medical University of Vienna])))
      if value("unit")!="" {
        v(14pt)
        block(text(weight:"bold",tr([ausgeführt am/an der:],[carried out at:])))
        block(value("unit"))
      }
      if named and (value("advisor")!="" or value("coadvisor")!="") {
        v(14pt)
        block(text(weight:"bold",tr([unter der Anleitung von:],[under the supervision of:])))
        if value("advisor")!="" {block(value("advisor"))}
        if value("coadvisor")!="" {block(value("coadvisor"))}
      }
      if names.len()>0 {
        v(14pt)
        block(text(weight:"bold",tr([eingereicht von],[submitted by])))
        block(names.join(", "))
        if value("orcid")!="" {v(8pt);block(text(size:12pt,[ORCID: #value("orcid")]))}
      }
      if value("date")!="" {
        v(1fr)
        block([#tr([Wien],[Vienna]), #value("date")])
      }
    })
  }
  if front-any or core-any {
    pagebreak(weak:true)
    set heading(numbering:"1.1",supplement:tr([Kapitel],[Chapter]))
    show heading:set text(font:("Arial",)+latin-sans,weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:6pt,below:6pt)
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:4pt,below:6pt)
    show heading.where(level:3):set text(size:12pt)
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    let section(k,title)=if has(k) {
      heading(level:1,title)
      part(k)
      pagebreak(weak:true)
    }
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    counter(page).update(2)
    if named and has("declaration") {
      heading(level:1,numbering:none,outlined:false,[Eidesstattliche Erklärung])
      part("declaration")
      if value("declaration_date")!="" or value("signature")!="" {
        v(30pt)
        grid(columns:(1fr,1fr),align:(left+top,right+top),
          if value("declaration_date")!="" {[Wien, am #value("declaration_date")]} else {[]},
          if value("signature")!="" {[#value("signature"), eh]} else {[]}
        )
      }
      pagebreak(weak:true)
    }
    if named {
      section("acknowledgements",tr([Danksagung],[Acknowledgements]))
      section("preface",tr([Vorwort],[Preface]))
    }
    // Roman series is resumed after the Arabic main text.
    [#metadata(none)#<meduni-front-end>]
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    counter(page).update(1)
    if german {
      section("abstract",[Zusammenfassung])
      section("abstract-other",[Abstract])
    } else {
      section("abstract-other",[Zusammenfassung])
      section("abstract",[Abstract])
    }
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,tr([Inhaltsverzeichnis],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    show heading.where(level:1):h=>{
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(font:("Arial",)+latin-sans,size:10pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:11pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {
      set par(spacing:22.5pt)
      show table.cell: set par(spacing:6pt)
      show figure.caption: set par(spacing:6pt)
      show footnote.entry: set par(spacing:6pt)
      show heading: set block(above:18pt)
      show heading.where(level:2): set block(above:18pt)
      part("body")
    }
    [#metadata(none)#<meduni-body-end>]
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
    context counter(page).update(counter(page).at(<meduni-front-end>).first())
    context if query(figure.where(kind:image)).filter(x=>x.numbering!=none).len()>0 {
      heading(level:1,tr([Abbildungsverzeichnis],[List of Figures]))
      outline(title:none,target:figure.where(kind:image))
    }
    context if query(figure.where(kind:table)).len()>0 {
      heading(level:1,tr([Tabellenverzeichnis],[List of Tables]))
      outline(title:none,target:figure.where(kind:table))
    }
    context if query(math.equation.where(block:true)).filter(x=>x.numbering!=none).len()>0 {
      heading(level:1,tr([Formelverzeichnis],[List of Equations]))
      outline(title:none,target:math.equation)
    }
    if has("abbreviations") {
      heading(level:1,tr([Abkürzungs- und Symbolverzeichnis],[List of Abbreviations and Symbols]))
      part("abbreviations")
    }
    if has("tools") {
      heading(level:1,tr([Hilfsmitteltabelle],[Table of Tools]))
      part("tools")
    }
    [#metadata(none)#<meduni-lists-end>]
    if has("bibliography") {
      pagebreak(weak:true)
      set page(numbering:"1",footer:context align(center,counter(page).display("1")))
      context counter(page).update(counter(page).at(<meduni-body-end>).first()+1)
      heading(level:1,tr([Literaturverzeichnis],[References]))
      render-bib(part("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:18pt)
    }
    if has("glossary") or has("appendix") {
      pagebreak(weak:true)
      set page(numbering:"i",footer:context align(center,counter(page).display("i")))
      context counter(page).update(counter(page).at(<meduni-lists-end>).first()+1)
      if has("glossary") {
        heading(level:1,tr([Glossar],[Glossary]))
        part("glossary")
      }
      if has("appendix") {
        pagebreak(weak:true)
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix]))
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        {
          set par(spacing:22.5pt)
          show table.cell: set par(spacing:6pt)
          show figure.caption: set par(spacing:6pt)
          show footnote.entry: set par(spacing:6pt)
          show heading: set block(above:18pt)
          show heading.where(level:2): set block(above:18pt)
          part("appendix")
        }
      }
    }
  }
}
