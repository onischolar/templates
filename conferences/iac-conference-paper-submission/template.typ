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

  let a4=g("paper_size",d:"letter")=="a4"
  set page(paper:if a4{"a4"}else{"us-letter"},margin:if a4{(x:22.5mm,y:33.5mm)}else{25mm},columns:2,numbering:"1",number-align:bottom+center,
    header:if g("meeting_line")!=""{align(center,text(g("meeting_line"),size:8pt))}else{none})
  set columns(gutter:17pt)

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:14pt,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")

  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if g("paper_code")!=""{block(width:100%,below:8pt,align(center,g("paper_code")))}
    if has(meta.title){block(width:100%,below:9pt,align(center,strong(meta.title)))}
    if authors.len()>0{
      let marks(a)=affiliations(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
      block(width:100%,below:4pt,align(center,strong(authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", "))))
      for (i,u) in units.enumerate(){
        block(width:100%,below:2pt,[#super(numbering("a",i+1)) #u #let emails=authors.filter(a=>u in affiliations(a) and contact(a)!="").map(contact);#if emails.len()>0{[ (#emails.join("; "))]}])
      }
      for a in authors.filter(a=>affiliations(a).len()==0 and contact(a)!=""){block(text(size:9pt,[#a.name: #contact(a)]))}
      if authors.any(a=>a.at("corresponding",default:false)){block([#text("*") Corresponding author])}
    }
    if has(s("abstract")){block(width:100%,above:8pt,below:2pt,align(center,strong([Abstract])));s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  })
  if has(meta.title) or authors.len()>0 or has(s("abstract")){place(top,scope:"parent",float:true,clearance:8pt,front)}
  sec([Nomenclature],s("nomenclature"))
  sec([Acronyms/Abbreviations],s("abbreviations"))
  slots.body
  if not meta.is_blind{sec([Acknowledgments],s("acknowledgements"))}
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }
  bib(size:10pt,leading:2pt)
}
