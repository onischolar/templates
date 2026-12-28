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

  let summary=g("export_type",d:"body")=="summary"
  set page(paper:"a4",margin:1in,header-ascent:5pt,
    header:if not summary{if has(s("event-banner")){set figure(numbering:none);show figure.where(kind:image):it=>{let p=oni-parts(it);if p==none{it}else{p.body}};align(center,s("event-banner"))}else{align(center,text(size:9pt,weight:"bold",g("header_text",d:"88th EAGE Annual Conference & Exhibition")))}}else{none},
    footer:if not summary{align(left,text(size:9pt)[88th EAGE Annual Conference & Exhibition])}else{none})

  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:13pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt,style:"italic")
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  

  set par(justify:true)
  if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
  if summary {
    if authors.len()>0{
      block(authors.map(a=>a.name).join(", "))
      for u in units{block(u)}
    }
    sec([Summary],s("abstract"))
  }else{
    if has(s("abstract")){block(above:6pt,text(style:"italic")[Summary not included in the four-page manuscript. Select Separate summary to export it for the submission portal.])}
    slots.body
    if not meta.is_blind{sec([Acknowledgements],s("acknowledgements"))}
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }

    bib(size:11pt,leading:2pt)
  }
}
