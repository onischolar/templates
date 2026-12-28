#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,[],[ ],"",())
  let named = not meta.is_blind
  let authors = if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let idx(a)=units(a).map(u=>orgs.position(x=>x.name==u.name)+1)
  let face=("Calibri",)+latin-sans
  let navy=rgb("#002846")
  let orange=rgb("#f15f3b")
  let marks(a)=idx(a).map(n=>numbering("a",n)).join(",")
  let byline=authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}]).join([, ])
  let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>a.email).dedup()
  let short-title=if has(g("running_title")){g("running_title")}else{meta.title}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25.4mm,bottom:30mm,left:24.9mm,right:24.9mm),numbering:none,
    header:context {
      let p=counter(page).get().first()
      set text(font:face,size:11pt,style:"italic")
      if p>1 {
        if calc.rem(p,2)==0 {
          if named {align(left,authors.map(a=>a.name).join(", "))}
        }else {
          align(right,block(width:100%,short-title))
        }
      }
    },
    footer:context {
      let p=counter(page).get().first()
      set text(font:face,size:10pt)
      if p==1 {
        if named {align(center,text("This work is licensed under a Creative Commons Attribution-NonCommercial 4.0 International Licence."))}
      }else{align(center,text(str(p)))}
    })
  set text(font:face,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:7pt)
  set heading(numbering:"1.1.")
  show heading:set text(font:face,size:16pt,weight:"bold",fill:navy)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(size:14pt,style:"italic",weight:"regular",fill:black)
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"bold",fill:navy)
  show heading.where(level:4):set text(size:12pt,style:"normal",weight:"bold",fill:navy)
  show heading.where(level:5):set text(size:12pt,style:"normal",weight:"bold",fill:navy)
  set figure(gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(font:face,size:11pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  show figure.caption.where(position:bottom):set block(above:6pt,below:8pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:11pt)
  set table(stroke:(x:none,y:.5pt),inset:(x:5pt,y:3pt),align:(x,y)=>if x==0{left}else{center})
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  v(60pt)
  block(width:100%,below:16pt,text(font:face,size:20pt,weight:"bold",fill:orange,meta.title))
  if named {
    if authors.len()>0 {block(byline)}
    for (j,u) in orgs.enumerate() {
      block(text(size:10pt,[#super(numbering("a",j+1))#u.name]))
    }
    if corr.len()>0 {block(text(size:10pt,[\*Corresponding author e-mail: #corr.join(", ")]))}
    if has(g("doi")) {block(text(size:10pt,g("doi")))}
  }else{
    // Official template says leave author, affiliation, correspondence and DOI blank for review.
    v(54pt)
  }
  if has(s("abstract")) {
    block(width:100%,above:24pt,below:12pt,{
      set text(size:11pt)
      set par(justify:true,first-line-indent:0pt,leading:3pt,spacing:3pt)
      pad(left:42.5pt,right:28pt,[#strong([Abstract: ])#s("abstract")])
    })
  }
  if meta.keywords_list.len()>0 {
    block(width:100%,above:6pt,below:12pt,pad(left:42.5pt,right:42.5pt,text(size:11pt,[#strong([Keywords: ])#meta.keywords_list.join("; ")])))
  }
  slots.body
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if named and has(s("acknowledgements")){
    block(above:12pt,below:12pt,pad(left:28pt,right:28pt,text(size:11pt,[#strong([Acknowledgements: ])#s("acknowledgements")])))
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:6pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:11pt,leading:3pt,entry-spacing:6pt)}
  }
  if named and has(s("author-bio")){
    heading(numbering:none)[About the authors]
    s("author-bio")
  }
}
