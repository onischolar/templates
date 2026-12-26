#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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

  let review=g("format",d:"proceedings")=="soda-review"
  let authors=if meta.is_blind or review{()}else{meta.authors}
  let cm=("New Computer Modern",)+latin-serif
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:if review{1in}else{(left:61.25pt,right:60.5pt,top:77pt,bottom:77pt)},columns:if review{1}else{2},
    footer:context{if not review and not meta.is_blind and has(g("copyright_line")){align(left,text(size:8pt,g("copyright_line")))}})
  set columns(gutter:12pt)

  set text(font:cm,size:if review{11pt}else{10pt},lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:18pt,all:false),leading:4pt,spacing:4pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:if review{11pt}else{10pt})
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show heading:set text(size:if review{12pt}else{10pt})
  show heading:set block(above:12pt,below:5pt,sticky:true)
  let front = block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if has(meta.title) {block(above:4pt,below:12pt,align(center,text(size:if review{17pt}else{17.2pt},meta.title)))}
    if authors.len()>0{
      block(below:4pt,align(center,text(size:12pt,authors.map(a=>a.name).join(", ",last:" and "))))
      for u in authors.map(affiliations).flatten().dedup(){block(below:3pt,align(center,text(size:9pt,u)))}
    }
    if has(s("abstract")){block(above:8pt,below:10pt,[*Abstract.* #s("abstract")])}
  })
  if review {
    front
    if has(meta.title) or has(s("abstract")){pagebreak(weak:true)}
  } else {
    if authors.len()>0 or has(s("abstract")) or has(meta.title){place(top,scope:"parent",float:true,clearance:8pt,front)}
  }
  slots.body
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if not meta.is_blind and not review {sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding]);sec("author-contributions",[Author Contributions])}
  sec("data-availability",[Data availability])
  bib(size:if review{11pt}else{8pt},lead:3pt)
}
