#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let lang=meta.at("lang_code",default:"nb")
  let en=lang=="en"
  let tr(a,b)=if en {b} else {a}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let print=val("output")=="print"
  let b5=val("paper")=="b5"
  let duplex=val("binding")=="double"
  let sz=if b5 {11pt} else {12pt}
  let base=1.5*sz
  let lead=base - sz
  let work=("abstract","summary-other","preface","acknowledgements","abbreviations","publications","contributions","body","bibliography","appendix","papers").any(has)
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,[],"") {tr([Doktoravhandling],[Doctoral thesis])} else {meta.title},author:authors)
  set text(font:("Times New Roman",)+latin-serif,size:sz,lang:tr("nb","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set page(paper:if b5 {"iso-b5"} else {"a4"},margin:(top:if b5 {20mm} else {25mm},bottom:if b5 {20mm} else {25mm},inside:if b5 {30mm} else {35mm},outside:if b5 {20mm} else {25mm}),binding:left,numbering:none)
  show link:set text(fill:black)
  let divide()=if duplex {
    [#metadata(none)<ntnu-recto-end>]
    pagebreak(to:"odd",weak:true)
  } else {pagebreak(weak:true)}
  let folio(fmt)=context {
    let n=here().page()
    let blank=duplex and calc.even(n) and query(<ntnu-recto-end>).any(x=>x.location().page()==n - 1)
    if not blank {align(center,text(size:9pt,counter(page).display(fmt)))}
  }
  if not print or not work {
    align(center,{
      set par(justify:false,leading:lead,spacing:lead)
      v(1fr)
      if authors.len()>0 {block(text(size:sz+1pt,authors.join(", ")))}
      v(base)
      block(text(size:sz+7pt,weight:"bold",meta.title))
      v(2*base)
      block(tr([Avhandling for graden philosophiae doctor (ph.d.)],[Thesis for the degree of Philosophiae Doctor (PhD)]))
      block(tr([Norges teknisk-naturvitenskapelige universitet],[Norwegian University of Science and Technology]))
      if val("faculty")!="" {block(val("faculty"))}
      if val("department")!="" {block(val("department"))}
      if val("year")!="" {block([Trondheim, #val("year")])}
      if named and val("supervisor")!="" {v(base);block([#tr([Veileder],[Supervisor]): #val("supervisor")])}
      v(1fr)
    })
  }
  if work {
    if not print {divide()}
    counter(page).update(1)
    set page(numbering:"i",footer:folio("i"))
    set heading(numbering:"1.1",supplement:tr([Kapittel],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:sz+5pt)
    show heading.where(level:2):set text(size:sz+2pt)
    show heading.where(level:2):set block(above:lead - 2pt,below:lead)
    show heading.where(level:3):set text(size:sz)
    let front(k,title,language:tr("nb","en"))=if has(k) {
      heading(level:1,numbering:none,title)
      {set text(lang:language);get(k)}
      divide()
    }
    front("abstract",tr([Sammendrag],[Abstract]))
    front("summary-other",tr([Abstract],[Sammendrag]),language:tr("en","nb"))
    if named {front("preface",tr([Forord],[Preface]));front("acknowledgements",tr([Takk],[Acknowledgements]))}
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Innholdsfortegnelse],[Contents]))
      {set par(justify:false,leading:lead,spacing:lead);outline(title:none,depth:3,indent:12pt)}
      divide()
    }
    front("abbreviations",tr([Forkortelser],[Abbreviations]))
    if named {front("publications",tr([Liste over artikler],[List of papers]));front("contributions",tr([Forfatterbidrag],[Author contributions]))}
    if has("body") {
      context if query(figure.where(kind:image)).len()>0 {
        heading(level:1,numbering:none,outlined:false,tr([Figurliste],[List of figures]))
        outline(target:figure.where(kind:image),title:none)
        divide()
      }
      context if query(figure.where(kind:table)).len()>0 {
        heading(level:1,numbering:none,outlined:false,tr([Tabelliste],[List of tables]))
        outline(target:figure.where(kind:table),title:none)
        divide()
      }
    }
    counter(page).update(1)
    set page(numbering:"1",footer:folio("1"))
    show heading.where(level:1):h=>{divide();if h.numbering!=none {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)};h}
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:5pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:sz - 1pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:sz - 1pt)
    show footnote.entry:set text(size:sz - 2pt)
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {
      set par(spacing:lead + sz/2)
      show table.cell: set par(spacing:lead)
      show figure.caption: set par(spacing:lead)
      show footnote.entry: set par(spacing:lead)
      show heading: set block(above:lead + sz/2)
      show heading.where(level:2): set block(above:lead + sz/2)
      get("body")
    }
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Referanser],[References]))
      render-bib(get("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:18pt)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Vedlegg],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:lead + sz/2)
        show table.cell: set par(spacing:lead)
        show figure.caption: set par(spacing:lead)
        show footnote.entry: set par(spacing:lead)
        show heading: set block(above:lead + sz/2)
        show heading.where(level:2): set block(above:lead + sz/2)
        get("appendix")
      }
    }
    if has("papers") {
      heading(level:1,numbering:none,tr([Artikler],[Papers]))
      get("papers")
    }
  }
}
