#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if g("is_blind",d:false) { () } else { g("authors",d:()) }
  let units = authors.map(a => {
    let xs = a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if xs.len()>0 {xs} else if has(a.at("affiliation",default:"")) {(a.affiliation,)} else {()}
  })
  let orgs = units.flatten().dedup()
  set document(title:g("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.5pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(weight:"bold")
  show heading: set block(width:100%,sticky:true,above:11pt,below:6pt)
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:1): it=>upper(it)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:3): set text(size:11pt)
  show heading.where(level:4): set text(size:10pt)
  show heading.where(level:5): set text(size:10pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.caption: set text(size:10pt,style:"italic",weight:"regular")
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set align(center)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation: set block(above:6pt,below:6pt)
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  if has(g("title")) {
    block(width:100%,below:10pt,sticky:true,align(center,text(size:14pt,weight:"bold",upper(g("title")))))
  }
  if authors.len()>0 {
    block(width:100%,below:3pt,align(center,text(size:12pt,weight:"bold",authors.enumerate().map(((i,a))=>[
      #a.at("name",default:"")#if orgs.len()>1 and units.at(i).len()>0 {super(units.at(i).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}
    ]).join([, ]))))
    if orgs.len()>0 {
      block(width:100%,below:10pt,align(center,text(size:11pt,style:"italic",orgs.enumerate().map(((i,o))=>[
        #if orgs.len()>1 {super(str(i+1))}#o
      ]).join(linebreak()))))
    }
  }
  if has(s("abstract")) {
    block(width:100%,above:8pt,below:6pt,sticky:true,align(center,text(size:12pt,weight:"bold",[Abstract])))
    s("abstract")
    parbreak()
  }
  let keywords=g("keywords_list",d:())
  if keywords.len()>0 {
    block(width:100%,above:6pt,below:8pt,[Keywords: #keywords.join(", ").])
  }
  s("body")
  if not g("is_blind",d:false) and has(s("acknowledgements")) {
    heading(numbering:none)[ACKNOWLEDGEMENTS]
    s("acknowledgements")
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")) {
      render-bib(s("bibliography"),size:10pt,leading:1.5pt,hanging-indent:27pt,entry-spacing:6pt)
    } else { s("bib_manual") }
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1")
    s("appendix")
  }
}
