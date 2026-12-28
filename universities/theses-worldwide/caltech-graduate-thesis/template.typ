#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let bare-app=[Appendix#metadata("oni-bare-appendix")]
  show: oni-academic-defaults
  let get(k,d:"")={
    let a=meta.at(k,default:d)
    if a in (none,""){d}else{a}
  }
  let s(k)=slots.at(k,default:none)
  let has(c)=c not in (none,[],[ ],"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let person=names.first(default:"")
  let year=get("year")
  let degree=get("degree",d:"doctor")
  let award=get("degree_name",d:if degree=="master"{"Master of Science"}else if degree=="engineer"{"Engineer"}else{"Doctor of Philosophy"})
  let fontsize=if get("font_size",d:"12")=="11"{11pt}else{12pt}
  let lead=if fontsize==11pt{14.3pt}else{15.6pt}
  let pg=get("margins",d:"binding")
  let margin-left=1.5in
  let margin-right=if pg=="double"{1.5in}else{1in}
  let numbered=get("section_numbering",d:false)==true
  let next()=pagebreak(weak:true)
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
  let section-title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,c)
  set document(title:meta.title,author:if person!=""{(person,)}else{()})
  set page(paper:"us-letter",margin:(top:1in,bottom:1in,left:margin-left,right:margin-right),numbering:none,header:none,footer:none)
  set text(font:latin-serif,lang:"en",region:"US",size:fontsize,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  show heading: set text(size:fontsize,weight:"regular")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(weight:"bold")
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(style:"italic")
  show link: set text(fill:black)
  set table(align:left+top)
  show table.cell: set par(leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption: set par(leading:1.8pt,spacing:1.8pt,justify:false)
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show footnote.entry: set par(leading:1.8pt,spacing:1.8pt)
  show quote.where(block:true): set par(leading:1.8pt,spacing:1.8pt)
  // Title page as in Appendix A: same centered groups, with space to wrap long titles.
  {
    set par(justify:false,leading:lead,spacing:0pt)
    v(39pt)
    centerline(upper(meta.title))
    v(28pt)
    centerline([Thesis by])
    v(lead)
    centerline(person)
    v(26pt)
    centerline([In Partial Fulfillment of the Requirements\ for the Degree of\ #award])
    v(1fr)
    centerline([California Institute of Technology\ Pasadena, California])
    if year!=""{v(lead);centerline(year)}
    if not blind and has(get("defense_date")){v(lead);centerline([(#get("defense_date"))])}
    v(35pt)
  }
  next()
  // All following preliminary pages use Roman page numbers at the top.
  set page(numbering:"i",number-align:top+right,header:auto,header-ascent:0pt)
  {
    set par(justify:false,leading:lead,spacing:0pt)
    v(1fr)
    let copyright=if get("rights",d:"all")=="except"{[All rights reserved except where otherwise noted]}else if get("rights",d:"all")=="license" and has(get("license")){[Some rights reserved. This thesis is distributed under a #get("license").]}else{[All rights reserved]}
    if year!="" {centerline([© #year])}
    if person!=""{v(lead);centerline(person)}
    if not blind and has(get("orcid")){v(lead);centerline([ORCID: #get("orcid")])}
    v(lead)
    centerline(copyright)
    v(1fr)
  }
  next()
  section-title([ACKNOWLEDGEMENTS])
  if not blind and has(s("acknowledgements")){s("acknowledgements")}
  next()
  section-title([ABSTRACT])
  if has(s("abstract")){s("abstract")}
  next()
  section-title([PUBLISHED CONTENT AND CONTRIBUTIONS])
  if has(s("publications")){s("publications")}
  next()
  section-title([TABLE OF CONTENTS])
  {
    set par(leading:1.8pt,spacing:8pt,justify:false)
    show outline.entry: set block(above:1pt,below:1pt)
    show outline.entry.where(level:1): set block(above:7pt,below:1pt)
    show outline.entry: e=>if e.element.func()==heading and e.element.body==bare-app { link(e.element.location(), e.indented(e.prefix(), [#box(width:1fr,e.fill) #text("\u{2060}")#e.page()])) } else { e }
    outline(title:none,depth:3)
  }
  let figs=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  context if query(figs).len()>0{
    next();section-title([LIST OF ILLUSTRATIONS])
    outline(title:none,target:figs)
  }
  context if query(tabs).len()>0{
    next();section-title([LIST OF TABLES])
    outline(title:none,target:tabs)
  }
  if has(s("symbols")){
    next();section-title([NOMENCLATURE]);s("symbols")
  }
  next()
  set page(numbering:"1",number-align:top+right,header:auto,header-ascent:0pt)
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:"1")
  set math.equation(numbering:"(1)")
  let body-number(..n)={
    let a=n.pos()
    if a.len()==1{[Chapter #numbering("I",a.first()): ]}else if numbered{numbering("1.1",..a)}else{[]}
  }
  {
    set heading(numbering:body-number)
    show heading.where(level:1): x=>block(width:100%,sticky:true,above:lead,below:lead,align(center,x))
    show heading.where(level:1): it=>{pagebreak(weak:true);it}
    s("body")
  }
  if has(s("bib_manual")) or has(s("bibliography")){
    next()
    section-title([BIBLIOGRAPHY])
    if has(s("bibliography")){render-bib(s("bibliography"),size:fontsize,leading:1.8pt,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    {
      set heading(numbering:(..n)=>{
        let a=n.pos()
        if a.len()==1{[Appendix #numbering("A",a.first()): ]}else if numbered{numbering("A.1",..a)}else{[]}
      })
      show heading.where(level:1): x=>block(width:100%,sticky:true,above:lead,below:lead,align(center,if x.body==bare-app{context counter(heading).display(x.numbering)}else{x}))
      show heading.where(level:1): it=>{pagebreak(weak:true);it}
      let raw=s("appendix")
      let rr=if raw.has("children"){raw.children}else{(raw,)}
      if not rr.any(x=>x.func()==heading and x.depth==1){heading(level:1,bare-app)}
      raw
    }
  }
}
