#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("Arial",)+latin-sans
  let conf=g("conference_name",d:"COMPDYN · ECCOMAS Thematic Conference on Computational Methods in Structural Dynamics and Earthquake Engineering")
  let editor=g("editors")
  let short-conf=g("conference_short",d:"COMPDYN")
  let brand=rgb("#0C5072")
  let location=g("conference_place")
  let names=authors.map(a=>a.name)
  let idx(a)=units(a).map(u=>str(orgs.position(o=>o.name==u.name)+1)).join(",")
  set page(paper:"a4",margin:(top:28.5mm,bottom:28.5mm,left:25mm,right:25mm),numbering:none,
    header:context if counter(page).get().first()>1{
      set text(font:face,size:8.5pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      if named{align(center,names.join(", "))}
      align(center,conf)
    })
  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:5mm,justify:true,leading:2pt,spacing:2pt)
  set heading(numbering:"1.1")
  show heading:set text(font:face,size:10.5pt,weight:"bold")
  show heading:set block(above:12pt,below:4pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:16pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show table:set text(size:9pt)
  set table(inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:9pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    grid(columns:(45mm,1fr),column-gutter:6mm,align:(left,right),
      {
        image("eccomas-logo.png",width:12mm,alt:"ECCOMAS")
        parbreak()
        text(size:14pt,weight:"bold",fill:brand,short-conf)
      },
      align(right,{
        set text(size:7.5pt)
        conf
        if has(editor){parbreak();editor}
        if has(location){parbreak();location}
      }))
    v(3pt)
    line(length:100%,stroke:(paint:brand,thickness:1pt))
    v(18pt)
    block(width:100%,text(size:17pt,weight:"bold",meta.title))
    if authors.len()>0{
      v(16pt)
      text(size:10.5pt,weight:"bold",authors.map(a=>[#a.name#if has(idx(a)){super(idx(a))}]).join([, ]))
    }
    for (j,u) in orgs.enumerate(){
      v(8pt)
      text(size:9.5pt,[#super(str(j+1))#u.name])
      let aa=authors.filter(a=>units(a).any(x=>x.name==u.name))
      let emails=aa.map(a=>a.at("email",default:"")).filter(has).dedup()
      if emails.len()>0{parbreak();text(size:9.5pt,[e-mail: #emails.join(", ")])}
      for a in aa{
        if has(a.at("orcid",default:"")){parbreak();text(size:9.5pt,[ORCID: #a.orcid (#a.name)])}
      }
    }
    if has(s("abstract")){
      v(12pt)
      line(length:100%,stroke:(paint:brand,thickness:.7pt))
      v(6pt)
      text(size:9.5pt,weight:"bold",fill:brand,[Abstract])
      parbreak()
      block(width:100%,{
        set text(size:9.5pt)
        set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{
      v(8pt)
      text(size:9.5pt,[#text(weight:"bold",fill:brand,[Keywords])  #meta.keywords_list.join(", ").])
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      v(6pt)
      line(length:100%,stroke:(paint:brand,thickness:.7pt))
    }
  }
  if has(s("body")){pagebreak(weak:true);slots.body}
  if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgements];s("acknowledgements")}
  if has(s("ai-disclosure")){heading(numbering:none)[Use of generative AI];s("ai-disclosure")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:10pt,leading:2pt,entry-spacing:2pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

