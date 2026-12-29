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

  set page(paper:"us-letter",margin:(x:0.75in,top:1.25in,bottom:0.75in))

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:4).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9)))))))):set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt,style:"italic")
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading:set text(font:("Arial",)+latin-sans)
  show heading.where(level:1):it=>context{
    let title=if it.numbering!=none{[#it.supplement #numbering(it.numbering,..counter(heading).at(it.location())): #it.body]}else{it.body}
    block(width:100%,sticky:true,above:12pt,below:6pt,text(font:("Arial",)+latin-sans,weight:"bold",upper(title)))
  }
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):it=>strong[#it.body. ] 
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(style:"italic")

  if has(meta.title){block(width:100%,below:24pt,text(size:24pt,font:("Arial",)+latin-sans,weight:"bold",meta.title))}
  if authors.len()>0{
    let author(a)=block(width:100%,{
      set text(font:("Arial",)+latin-sans,size:10pt)
      set par(first-line-indent:0pt,spacing:2pt,leading:2pt)
      strong(a.name)
      parbreak()
      for u in affiliations(a){block(u)}
    })
    grid(columns:(1fr,)*calc.min(3,authors.len()),column-gutter:12pt,row-gutter:9pt,align:left+top,..authors.map(author))
  }
  if not meta.is_blind and has(s("author-note")) {
    let note=block(width:100%,text(size:9pt,s("author-note")))
    context if measure(note,width:504pt).height<=32pt{
      place(bottom,float:true,clearance:7pt,note)
    }else{note}
  }
  sec([Abstract],s("abstract"))
  oni-run-in-headings(slots.body,levels:(3,))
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
