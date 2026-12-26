#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let names = authors.map(a=>a.name)
  let contact(a) = a.at("email",default:"")
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:names)
  let sec(name,content) = {
    if has(content) {
      heading(level:1,numbering:none,name)
      content
    }
  }
  let bib(size:10pt,leading:2pt,hang:1.5em) = {
    if has(s("bibliography")){
      heading(level:1,numbering:none)[References]
      render-bib(s("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:hang)
    }
  }
  let compact(content) = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    content
  }

  set page(paper:"us-letter",margin:0.5in,header:none)

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:false),leading:2pt,spacing:5pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt,font:("Arial",)+latin-sans,weight:"bold")
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:1):set text(font:("Arial",)+latin-sans,size:10pt,weight:"bold")
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(style:"italic",weight:"regular")
  show figure.caption.where(kind:image):set align(center)
  set figure.caption(separator:[—])
  show table:set text(font:("Arial",)+latin-sans,size:8pt)

  if g("event_name")!=""{block(width:100%,below:4pt,compact(g("event_name")))}
  if g("paper_code")!=""{block(width:100%,below:8pt,compact(g("paper_code")))}
  if has(meta.title){block(width:100%,below:12pt,align(center,text(font:("Arial",)+latin-sans,size:24pt,meta.title)))}
  if authors.len()>0{
    let mk(a)=affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    block(width:100%,below:6pt,text(font:("Arial",)+latin-sans,weight:"bold",authors.map(a=>[#a.name#if mk(a)!=""{super(mk(a))}]).join(", ",last:", and ")))
    for (i,u) in units.enumerate(){block(compact([#super(str(i+1)) #u]))}
  }
  sec([Abstract],s("abstract"))
  slots.body
  if not meta.is_blind{sec([Acknowledgments],s("acknowledgements"))}
  sec([Nomenclature],s("nomenclature"))
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }

  bib(size:10pt,leading:2pt)
}
