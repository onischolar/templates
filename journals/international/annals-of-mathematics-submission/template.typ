#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) {
      heading(level:1,numbering:none,outlined:false)[References]
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
    }
  }

  let lin=g("line_numbers",d:false)
  let cm=("New Computer Modern",)+latin-serif
  set page(paper:"us-letter",margin:(left:119pt,right:119pt,top:90pt,bottom:89pt),numbering:"1",number-align:bottom+center)

  set text(font:cm,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:12pt,all:false),leading:3pt,spacing:3pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  set par.line(numbering:if lin{"1"}else{none},number-margin:left,number-clearance:6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:2):set text(size:11pt,style:"italic",weight:"regular")
  show heading:set block(above:13pt,below:6pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  if has(meta.title){block(above:14pt,below:15pt,align(center,text(size:17.2pt,weight:"bold",meta.title)))}
  if authors.len()>0{block(below:16pt,align(center,[By #smallcaps(authors.map(a=>a.name).join(", ",last:" and "))]))}
  if has(s("abstract")){block(inset:(x:24pt),above:12pt,below:12pt,{block(align(center,strong[Abstract]));v(5pt);text(size:9pt,s("abstract"))})}
  if has(s("abstract-en")){block(inset:(x:24pt),below:12pt,{block(align(center,strong[Abstract (English)]));v(5pt);text(size:9pt,s("abstract-en"))})}
  if g("show_contents",d:true) {outline(title:align(center,[Contents]),depth:3,indent:15pt);v(7pt)}
  if meta.keywords_list.len()>0{block(above:5pt,[#text(size:9pt,[Keywords: #meta.keywords_list.join(", ")])])}
  if has(g("msc")){block(below:6pt,text(size:9pt,[AMS Classification: #g("msc")]))}
  slots.body
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding]);sec("author-contributions",[Author Contributions]);sec("competing-interests",[Competing interests])}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    s("appendix")
  }
  heading(level:1,numbering:none,outlined:false)[AI USE DECLARATION]
  if has(s("ai-declaration")){s("ai-declaration")}
  bib(size:10pt,lead:3pt)
  if authors.len()>0 {
    v(12pt)
    for a in authors {
      block(above:7pt,below:4pt,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        smallcaps(a.name)
        for u in affiliations(a){linebreak();u}
        if a.at("email",default:"")!=""{linebreak();[E-mail: #a.email]}
      })
    }
  }
}
