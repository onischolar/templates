#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={
    let a=meta.at(k,default:"")
    if a==none {""} else {a}
  }
  let da=meta.at("lang_code",default:"en")=="da"
  let tr(a,b)=if da {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let compact=val("paper")=="print"
  let body-size=if compact {10pt} else {12pt}
  let lead=if compact {3pt} else {8.7pt}
  let heading-size=if compact {13pt} else {18pt}
  let span=if compact {13pt} else {20.7pt}
  let meta-font=("Arial",)+latin-sans
  let work=("preface","abstract","abstract-da","popular-summary","acknowledgements","papers","contributions","abbreviations","body","bibliography","appendix","publications").any(has)
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,"",[]) {[Technical University of Denmark Thesis]} else {meta.title},author:authors)
  set text(font:meta-font,size:body-size,lang:tr("da","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:if compact {170mm} else {210mm},height:if compact {240mm} else {297mm},margin:(top:if compact {21mm} else {30mm},bottom:if compact {20mm} else {30mm},left:if compact {18mm} else {20mm},right:if compact {18mm} else {20mm}),numbering:if work {"i"} else {none},footer:if work {context align(right,counter(page).display())} else {none})
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:if compact {10pt} else {36pt})
  show link:set text(fill:black)
  {
    set par(justify:false,leading:if compact {3pt} else {8.7pt},first-line-indent:0pt)
    v(if compact {25mm} else {36mm})
    block({
      set par(leading:if compact {4pt} else {17.4pt})
      text(size:if compact {19pt} else {24pt},weight:"bold",meta.title)
    })
    if val("subtitle")!="" {v(span);block(text(size:if compact {14pt} else {18pt},meta.subtitle))}
    v(if compact {15mm} else {22mm})
    block(text(size:if compact {14pt} else {18pt},tr([Ph.d.-afhandling],[PhD Thesis])))
    if authors.len()>0 {block(text(size:if compact {14pt} else {18pt},authors.join(", ")))}
    v(1fr)
    if val("date")!="" {block(val("date"));v(span)}
    block(tr([Danmarks Tekniske Universitet],[Technical University of Denmark]))
    if val("department")!="" {block(val("department"))}
    if val("section")!="" {block(val("section"))}
  }
  if work {
    pagebreak(weak:true)
    if named and (authors.len()>0 or ("department","date","supervisor","co_supervisors","contact","address","cover_art_credit").any(k=>val(k)!="")) {
      {
        set par(first-line-indent:0pt,justify:false)
        block(text(weight:"bold",meta.title))
        v(span)
        block(tr([Ph.d.-afhandling],[PhD Thesis]))
        if val("date")!="" {block(val("date"))}
        if authors.len()>0 {v(span);block(tr([Forfatter:],[Author:]));block(authors.join(", "))}
        if val("contact")!="" {block([#tr([E-mail:],[Email:]) #val("contact")])}
        if val("supervisor")!="" {v(span);block(tr([Hovedvejleder:],[Main supervisor:]));block(val("supervisor"))}
        if val("co_supervisors")!="" {v(span);block(tr([Medvejledere:],[Co-supervisors:]));block(val("co_supervisors"))}
        v(span)
        block(tr([Danmarks Tekniske Universitet],[Technical University of Denmark]))
        if val("department")!="" {block(val("department"))}
        if val("section")!="" {block(val("section"))}
        if val("address")!="" {v(span);block(val("address"))}
        if val("cover_art_credit")!="" {v(span);block([#tr([Forsidefoto:],[Cover picture:]) #val("cover_art_credit")])}
      }
      pagebreak(weak:true)
    }
    set heading(numbering:"1.1.")
    show heading:set text(font:meta-font,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading.where(level:1):set text(size:heading-size)
    show heading.where(level:1):set block(above:span,below:if compact {8pt} else {31.3pt})
    show heading.where(level:2):set text(size:body-size)
    show heading.where(level:2):set block(above:span,below:lead)
    show heading.where(level:3):set text(size:body-size,style:"italic")
    show heading.where(level:3):set block(above:span,below:lead)
    show heading.where(level:4):set text(size:body-size)
    show heading.where(level:4):set block(above:span,below:lead)
    let front(k,title,outlined:true)=if has(k) {
      heading(level:1,numbering:none,outlined:outlined,title)
      get(k)
      pagebreak(weak:true)
    }
    if named {front("preface",tr([Forord],[Preface]))}
    front("abstract",[Abstract])
    front("abstract-da",[Dansk resumé])
    front("popular-summary",tr([Populærvidenskabeligt resumé],[Popular science summary]))
    if named {front("acknowledgements",tr([Tak],[Acknowledgements]))}
    if has("body") {
      heading(level:1,numbering:none,outlined:false,tr([Indholdsfortegnelse],[Table of contents]))
      {
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        outline(title:none,depth:4,indent:12pt)
      }
      pagebreak(weak:true)
    }
    if val("form")!="monograph" {front("papers",tr([Publikationsliste],[List of publications]))}
    front("contributions",tr([Forfatterbidrag],[Author contributions]))
    front("abbreviations",tr([Forkortelser],[Abbreviations]))
    if has("body") {
      context if query(figure.where(kind:image)).len()>0 {
        heading(level:1,numbering:none,tr([Figurliste],[List of figures]))
        {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:image))}
        pagebreak(weak:true)
      }
      context if query(figure.where(kind:table)).len()>0 {
        heading(level:1,numbering:none,tr([Tabelliste],[List of tables]))
        {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:table))}
        pagebreak(weak:true)
      }
    }
    if has("body") or has("bibliography") or has("appendix") or has("publications") {
      pagebreak(weak:true)
      counter(page).update(1)
      set page(numbering:"1",footer:context align(right,counter(page).display()))
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        if not compact {v(17pt)}
        h
      }
      show figure:set block(above:span,below:span)
      show figure:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      set figure(numbering:"1",gap:4pt)
      show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
      show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
      show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
      show figure.caption:set text(size:if compact {9pt} else {10pt})
      show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
      show figure.caption:set block(sticky:true)
      set table(inset:4pt,align:left+top)
      show table.cell:set text(size:if compact {9pt} else {10pt})
      show footnote.entry:set text(size:if compact {8pt} else {9pt})
      show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
      set math.equation(numbering:"(1)",number-align:right)
      if has("body"){get("body")}
      if has("bibliography") {
        heading(level:1,numbering:none,tr([Referencer],[References]))
        render-bib(get("bibliography"),size:if compact {9pt} else {10pt},leading:3pt,entry-spacing:4pt,hanging-indent:24pt)
      }
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Bilag],[Appendix]))
        show heading.where(level:1):h=>{
          pagebreak(weak:true)
          if h.numbering!=none {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
          }
          h
        }
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        get("appendix")
      }
      if named and has("publications") {
        heading(level:1,numbering:none,tr([Vedlagte publikationer],[Appended publications]))
        get("publications")
      }
    }
  }
}
