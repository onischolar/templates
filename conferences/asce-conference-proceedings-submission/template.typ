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

  set page(paper:"us-letter",margin:1in,header:none,numbering:"1",number-align:bottom+center)

  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:1):it=>block(width:100%,sticky:true,above:12pt,below:8pt,strong(upper(it.body)))
  show heading.where(level:2):it=>strong[#it.body. ]
  show heading.where(level:3):it=>emph[#it.body. ]
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  show table:set text(size:10pt)

  if has(meta.title){block(width:100%,above:0pt,below:12pt,align(center,strong(compact(meta.title))))}
  if authors.len()>0{
    let mark(a)=affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    block(width:100%,below:8pt,align(center,compact(authors.map(a=>[#a.name#if mark(a)!=""{super(mark(a))}]).join("; ",last:"; and "))))
    for (i,u) in units.enumerate(){
      block(width:100%,compact([#super(str(i+1)) #u#if authors.any(a=>u in affiliations(a) and contact(a)!=""){[. Email: #authors.filter(a=>u in affiliations(a) and contact(a)!="").map(contact).join("; ")]}]))
    }
    for a in authors.filter(a=>affiliations(a).len()==0 and contact(a)!=""){block(compact([#a.name: #contact(a)]))}
  }
  sec([Abstract],s("abstract"))
  oni-run-in-headings(slots.body,levels:(2,3))
  if not meta.is_blind{sec([Acknowledgments],s("acknowledgements"))}
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }
  bib(size:12pt,leading:2pt,hang:18pt)
}
