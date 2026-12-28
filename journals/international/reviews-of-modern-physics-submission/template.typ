#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k},default:[])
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
      heading(level:1,numbering:none,outlined:false)[REFERENCES]
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
    }
  }

  let single=g("column_layout",d:"reprint")=="preprint"
  set page(paper:"us-letter",margin:if single{(left:72pt,right:74pt,top:72pt,bottom:57pt)}else{(x:54pt,top:54pt,bottom:54pt)},columns:if single{1}else{2},numbering:"1",number-align:top+right)
  set columns(gutter:14pt)

  set text(font:latin-serif,size:if single{12pt}else{10pt},lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:15pt,all:true),leading:if single{11.3pt}else{2pt},spacing:if single{11.3pt}else{2pt},justify:true)
  set heading(numbering:(..n)=>numbering(("I.","A.","1.","a.").at(calc.min(n.pos().len(),4)-1),n.pos().last()))
  show heading:set text(weight:"bold",size:if single{12pt}else{10pt})
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:if single{11pt}else{9pt})
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(kind:image): c => context {
    if c.numbering==none {c.body} else {[FIG. #c.counter.display(c.numbering). #c.body]}
  }
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:if single{11pt}else{9pt})
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show figure.where(kind:table):set figure(numbering:"I")
  show heading.where(level:1):set align(center)
  show heading.where(level:1): hd=>context {
    if hd.numbering!=none {counter(heading).display(hd.numbering);h(0.5em)}
    upper(hd.body)
  }
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    if has(meta.title){block(width:100%,above:0pt,below:9pt,align(center,text(size:if single{16pt}else{14pt},weight:"bold",meta.title)))}

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(center,text(size:if single{12pt}else{10pt},authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(center,text(size:if single{11pt}else{9pt},[#super(str(i+1)) #u])))
    }
    for a in contacts {
      let email=a.at("email",default:"")
      if email!=""{block(width:100%,below:3pt,align(center,text(size:if single{11pt}else{9pt},[#text("*") Corresponding author: #a.name, #link("mailto:"+email,email)])))}
    }
  }

    if not meta.is_blind and has(g("collaboration")){block(width:100%,below:4pt,align(center,g("collaboration")))}
    if has(g("date")){block(width:100%,below:5pt,align(center,[(Dated: #g("date"))]))}
    if has(s("abstract")){pad(x:if single{25pt}else{30pt},block(above:8pt,below:4pt,s("abstract")))}
    if meta.keywords_list.len()>0{pad(x:if single{25pt}else{30pt},block(text(size:9pt,[Keywords: #meta.keywords_list.join(", ")])))}
  })
  if single {front} else {if has(meta.title) or authors.len()>0 or has(s("abstract")){place(top,scope:"parent",float:true,clearance:8pt,front)}}
  {
    set text(size:if single{12pt}else{9pt})
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    outline(title:[CONTENTS],depth:3,indent:1em)
  }
  slots.body
  if not meta.is_blind {sec("acknowledgements",[ACKNOWLEDGMENTS]);sec("funding",[FUNDING]);sec("author-contributions",[AUTHOR CONTRIBUTIONS]);sec("competing-interests",[COMPETING INTERESTS])}
  sec("data-availability",[DATA AVAILABILITY])
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context {
      let n=counter(heading).at(h.location()).first()
      block(width:100%,above:12pt,below:5pt,sticky:true,align(center,strong([APPENDIX #numbering("A",n): #upper(h.body)])))
    }
    s("appendix")
  }
  bib(size:if single{11pt}else{9pt},lead:if single{5pt}else{2pt})
  sec("supplementary-material",[SUPPLEMENTAL MATERIAL])
}
