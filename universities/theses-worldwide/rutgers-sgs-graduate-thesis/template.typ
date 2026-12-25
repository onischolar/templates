#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)={let v=slots.at(k,default:[]);if v==none{[]}else{v}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let name=names.join(", ")
 let title=m("title")
 let form=if m("kind",d:"doctoral")=="masters"{"Thesis"}else{"Dissertation"}
 let director=if blind{""}else{m("director")}
 let degree=m("degree",d:if form=="Dissertation" {"Doctor of Philosophy"}else{""})
 let db=15.6pt
 let flip()=pagebreak(weak:true)
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let flat(c)={set par(first-line-indent:0pt,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,flat(c)))
 let head(c,listed:true,source:none)=align(center,preserve-heading(source,heading(level:1,numbering:none,outlined:listed,c)))
 let part(c,k)=if s(k)!=[]{flip();head(c);s(k)}
 let foot=context align(center,box(counter(page).display("i")))
 let header=context align(right,box(counter(page).display("1")))
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:db,spacing:db,justify:false)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:db,below:db,sticky:true)
 show link:set text(fill:black)
 let spaced(..rows)={
  for (i,x) in rows.pos().enumerate(){if i>0{v(db)};row(x)}
 }
 if name not in (none, "") and m("copyright_year")!=""{
  v(282.8pt)
  spaced([©#m("copyright_year")],name,[ALL RIGHTS RESERVED])
  flip()
 }
 context {
  let details=spaced(upper(title),[By],upper(name),[A #lower(form) submitted to the],[School of Graduate Studies],[Rutgers, The State University of New Jersey],[In partial fulfillment of the requirements],[For the degree of],degree,[Graduate Program in #m("program")],[Written under the direction of],director,[And approved by])
  let n=if blind{0}else{calc.max(0,int(m("signature_lines",d:0)))}
  let end=spaced([New Brunswick, New Jersey],m("conferral"))
  let available=648pt - measure(details,width:468pt).height - measure(end,width:468pt).height - db - 1pt
  // Retain source double spacing unless the actual title/program and signature count need more space.
  let rule-pitch=if n==0 {27.6pt} else {calc.max(17pt,calc.min(27.6pt,available / n))}
  details
  for _ in range(n){
   v(rule-pitch - 12pt)
   block(width:100%,height:12pt,above:0pt,below:0pt,align(center+bottom,pdf.artifact(line(length:222pt,stroke:.55pt))))
  }
  v(db);end
 }
 flip()
 set page(numbering:"i",footer:foot,footer-descent:24pt)
 counter(page).update(2)
 v(40.4pt)
 head([ABSTRACT OF THE #upper(form)])
 row(title)
 v(db)
 row(if name not in (none, ""){[by #upper(name)]}else{[]})
 if director!=""{
  v(43.2pt)
  row([#form Director:])
  v(1.8pt);row(director)
  v(43.2pt)
 }else{v(43.2pt)}
 flat(s("abstract"))
 if not blind {
  part([ACKNOWLEDGEMENTS],"acknowledgements")
  part([ACKNOWLEDGMENT OF PREVIOUS PUBLICATIONS],"publications")
  if s("dedication")!=[]{
   flip()
   [#metadata("dedication") <rutgers-dedication>]
   v(1fr);align(center,single(s("dedication")));v(1fr)
  }
 }
 flip()
 let ol(sel,depth:none)={
  show outline.entry:e=>block(width:100%,above:0pt,below:db,breakable:false,single(e))
  outline(title:none,target:sel,depth:depth,indent:18pt)
 }
 head([TABLE OF CONTENTS])
 // Dedication has no visible heading; its paginated listing is linked to the actual page.
 show outline.entry: e=>context {
  let d=query(<rutgers-dedication>).first(default:none)
  let loc=e.element.location()
  if d!=none and e.element.func()==heading and e.element.body==[TABLE OF CONTENTS] {
   let at=d.location()
   block(width:100%,above:0pt,below:db,single(link(at,[Dedication #box(width:1fr,repeat[.]) #numbering("i",counter(page).at(at).first())])))
  }
  e
 }
 ol(heading,depth:4)
 context{
  let tables=figure.where(kind:table,outlined:true)
  let figures=figure.where(kind:image,outlined:true)
  if query(tables).len()>0{flip();head([LIST OF TABLES]);ol(tables)}
  if query(figures).len()>0{flip();head([LIST OF FIGURES]);ol(figures)}
 }
 flip()
 set page(numbering:"1",header:header,header-ascent:24.8pt,footer:none)
 counter(page).update(1)
 set heading(numbering:none)
 show heading.where(level:2):set text(weight:"bold")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set block(above:27.6pt,below:27.6pt)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):q=>single(pad(left:36pt,q))
 set math.equation(numbering:"(1)")
 {
  show heading.where(level:1):h=>{flip();align(center,h)}
  s("body")
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();head([BIBLIOGRAPHY]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:36pt)
 }
 if s("appendix")!=[]{
  flip()
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let all=seq(s("appendix"))
  let total=all.filter(top).len()
  if total>0{
   let first=all.position(top)
   let prefix=all.slice(0,first)
   let k=prefix.enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
   let at=if k!=none and prefix.at(k).func()==(context []).func(){k}else{first}
   all=prefix.slice(at)+(all.at(first),)+prefix.slice(0,at)+all.slice(first+1)
  }
  let n=0
  if total==0{head([APPENDIX])}
  for x in all{
   if top(x){
    n+=1;flip()
    let a=if total==1{[Appendix]}else{[Appendix #numbering("A",n)]}
    head([#a: #x.body],source:x)
   }else{x}
  }
 }
}
