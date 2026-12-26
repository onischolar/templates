#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none or x=="" {d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let named=not m("is_blind",d:false)
 let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}else{()}
 let author=names.join(", ")
 let ttl=m("title")
 let doctoral=m("kind",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if doctoral {"Doctor of Philosophy"}else{"Master of Science"})
 let school=m("school")
 let date=m("graduation_date")
 let year=m("copyright_year")
 let approval=m("approval_date")
 let staff=if named {m("committee").split("\n").map(str.trim).filter(x=>x!="").map(x=>x.split("|").map(str.trim))}else{()}
 let dedicate=has("dedication") and named
 let trim=(top:1in,bottom:1in,left:1.5in,right:1in)
 let flip()=pagebreak(weak:true)
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let focused(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let front-h(t,listed:true,source:none)=align(center,preserve-heading(source,heading(t,level:1,numbering:none,outlined:listed,bookmarked:true)))
 let part(t,c,listed:true,gap:42.3pt)={
  show heading:set block(above:0pt,below:gap,sticky:true)
  front-h(t,listed:listed)
  c
  flip()
 }
 let folio(fmt)=context align(center,numbering(fmt,counter(page).get().first()))
 let info(row)=block(width:100%,above:0pt,below:0pt,breakable:false,align(left,single({
  if row!=none {
   let role=row.at(1,default:"")
   [#row.at(0,default:"")#if role!=""{[, #role]}]
   for j in (2,3) {let value=row.at(j,default:"");if value!=""{linebreak();emph(value)}}
  }
 })))
 set document(title:ttl,author:names)
 set page(paper:"us-letter",margin:trim,header:none,footer:none)
 set text(font:latin-serif,size:12pt,fill:black,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:15.6pt,spacing:27.6pt,justify:true)
 show link:set text(fill:black)
 show heading:set text(size:12pt,weight:"regular")
 show heading.where(level:1):set text(size:14pt,weight:"bold",top-edge:13.1pt)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(style:"italic")
 show heading.where(level:4):it=>underline(it)
 show heading:set block(above:27.6pt,below:27.6pt,sticky:true)
 show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
 context {
  let groups=(
   (0pt,focused(text(size:14pt,top-edge:13.1pt,weight:"bold",upper(ttl)))),
   (165.9pt,focused(if doctoral {[A Dissertation\ Presented to\ The Academic Faculty]} else {[A Thesis\ Presented to\ The Academic Faculty]})),
   (69pt,focused([by])),
   (55.2pt,focused(if author in (none, ""){box(height:12pt)}else{author})),
   (82.8pt,focused([In Partial Fulfillment\ of the Requirements for the Degree\ #degree#if school!=""{[ in the\ #school]}])),
   (110.4pt,focused([Georgia Institute of Technology#if date!=""{[\ #date]}])),
   ..if named and year!="" {((43.3pt,focused(text(size:14pt,top-edge:13.1pt,weight:"bold",[COPYRIGHT © #year BY #upper(author)]))),)}else{()},
  )
  let h=groups.map(x=>measure(x.last(),width:432pt).height)
  let white=groups.slice(1).map(x=>x.first() - 12pt).sum()
  let ratio=calc.min(1,calc.max(0,(641pt-h.sum())/white))
  for (i,(pitch,c)) in groups.enumerate() {
   if i>0 {
    let edge=if i==6{13.1pt}else{12pt}
    v(calc.max(0pt,pitch - edge)*ratio,weak:false)
   }
   c
  }
 }
 flip()
 focused(text(size:14pt,top-edge:13.1pt,weight:"bold",upper(ttl)))
 if named and staff.len()>0 {
  context {
   let wide=doctoral or staff.len() > 3
   let w=if wide{432pt}else{261.6pt}
   let group=block(width:w,above:0pt,below:0pt,{
    align(left,single([Approved by:]))
    v(if wide{29.4pt}else{21.5pt})
    if wide{
     let r=calc.max(3,staff.len()-3)
     for i in range(r){
      if i>0{v(30.9pt)}
      block(width:100%,above:0pt,below:0pt,breakable:false,grid(columns:(206pt,198.8pt),column-gutter:27.2pt,align:left+top,
       info(if i < 3{staff.at(i,default:none)}else{none}),info(staff.at(i+3,default:none))))
     }
    }else{
     for (i,row) in staff.enumerate(){if i>0{v(30.9pt)};info(row)}
    }
    if approval!=""{
     v(15.4pt)
     align(if wide{right}else{left},single([Date Approved: #approval]))
    }
   })
   let size=measure(group,width:w).height
   let title-height=measure(focused(text(size:14pt,top-edge:13.1pt,weight:"bold",upper(ttl))),width:432pt).height
   v(calc.max(18pt,610.1pt - title-height - size),weak:false)
   align(right,group)
  }
 }
 flip()
 if dedicate {v(1fr);focused(s("dedication"));v(1fr);flip()}
 set page(numbering:"i",footer:folio("i"),footer-descent:21.5pt)
 counter(page).update(if dedicate {4}else{3})
 if named and has("acknowledgements"){part([ACKNOWLEDGEMENTS],s("acknowledgements"))}
 let ol(target:heading.where(outlined:true),depth:4,toc:false)={
  show outline.entry:it=>{
   let e=it.element
   let row=if it.level==1 and e.func()==heading and e.numbering!=none{upper(it)}else{it}
   block(above:if toc and it.level==1 {15.6pt}else{0pt},below:if toc {1.8pt}else if it.level==1{13.8pt}else{1.8pt},breakable:false,single(row))
  }
  outline(title:none,target:target,depth:depth,indent:18pt)
 }
 part([TABLE OF CONTENTS],ol(toc:true),listed:false,gap:15.6pt)
 context{
  let tabs=figure.where(kind:table)
  let imgs=figure.where(kind:image)
  if query(tabs).any(x=>x.outlined){part([LIST OF TABLES],ol(target:tabs,depth:none),gap:15.6pt)}
  if query(imgs).any(x=>x.outlined){part([LIST OF FIGURES],ol(target:imgs,depth:none),gap:15.6pt)}
 }
 if has("symbols"){part([LIST OF SYMBOLS AND ABBREVIATIONS],single(s("symbols")),gap:15.6pt)}
 part([SUMMARY],s("abstract"))
 set page(numbering:"1",footer:folio("1"),footer-descent:21.5pt)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.caption:set text(weight:"bold",size:12pt)
 show figure.caption: it=>block(width:100%,above:0pt,below:0pt,sticky:it.kind==table,align(left,it))
 set figure.caption(separator:[ – ])
 show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)

 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 let ch(..n)={let a=n.pos();if a.len()==1 {[CHAPTER #a.first().]}else{numbering("1.1",..a)}}
 {
  set heading(numbering:ch)
  counter(heading).update(0)
  show heading.where(level:1):set block(above:0pt,below:42.3pt,sticky:true)
  show heading.where(level:1):it=>{flip();upper(align(center,it))}
  s("body")
 }
 if has("appendix") {
  flip()
  let raw=s("appendix")
  let original=if raw.has("children"){raw.children}else{(raw,)}
  let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let k=original.position(top)
  let nodes=if k==none{original}else{
    let prefix=original.slice(0,k);let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    (if anchored{(anchor,)}else{()})+(original.at(k),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(k+1)
  }
  let index=0
  if not nodes.any(top){front-h([APPENDIX A])}
  for x in nodes {
   if top(x){
    index+=1
    if index>1{flip()}
    front-h([APPENDIX #numbering("A",index). #upper(x.body)],source:x)
   }else{x}
  }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){flip();front-h([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt)}
 if doctoral and named and has("author-bio"){flip();front-h([VITA]);s("author-bio")}
}
