#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)={let v=slots.at(k,default:[]);if v==none{[]}else{v}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let name=names.join(", ")
 let title=m("title")
 let year=m("graduation_year")
 let phd=m("kind",d:"doctoral")!="masters"
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{""})
 let form=if phd{"Dissertation"}else{"Thesis"}
 let school=[University of Connecticut]
 let linegap=14.3pt
 let single(c)={set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let flip()=pagebreak(weak:true)
 let folio(fmt)=context align(center,box(counter(page).display(fmt)))
 let linked(c,depth:4)={
  show outline.entry: e=>block(width:100%,above:0pt,below:1.6pt,breakable:false,single(e))
  outline(title:none,target:c,depth:depth,indent:16pt)
 }
 let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    let old-depth=fields.remove("depth",default:none)
    fields.insert("level",2)
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

 let head(c,level:2,listed:true)=align(center,heading(level:level,numbering:none,outlined:listed,c))
 let special(c,level:2)=row(heading(level:level,numbering:none,outlined:false,c))
 let series(g,..rows)={
  for (i,x) in rows.pos().enumerate(){if i>0{v(g - 11pt)};row(x)}
 }
 let lines(x)=x.split("\n").map(str.trim).filter(x=>x!="")
 let old=if blind{()}else{lines(m("previous_degrees"))}
 let major=if blind{""}else{m("major_advisor")}
 let associates=if blind{()}else{lines(m("associate_advisors"))}
 set document(title:title,author:names)
 set text(font:if m("typeface",d:"sans")=="serif"{latin-serif}else{latin-sans},size:11pt,lang:"en",region:"US",top-edge:11pt,bottom-edge:0pt,fill:black)
 set par(first-line-indent:0pt,leading:linegap,spacing:linegap,justify:false)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 show heading:set text(size:11pt)
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:linegap,below:linegap,sticky:true)
 show link:set text(fill:black)
 let astart=<uconn-abstract-start>
 let abstract-page(doctorate:false)={
  set page(numbering:none,footer:none,header:context {
   let mk=query(astart).first(default:none)
   if mk!=none and here().page()>mk.location().page(){row([#if name!=""{[#name – ]}#school#if year!=""{[, #year]}])}
  },header-ascent:20pt)
  [#metadata(none)#astart]
  if doctorate{
   v(42.6pt);special(title,level:1)
   v(10.6pt);row(if name!=""{[#name#if m("degree_suffix")!=""{[, #m("degree_suffix")]}]}else{[]})
   v(10.7pt);row([#school#if year!=""{[, #year]}])
   v(32.3pt)
  }else{special([Abstract]);v(linegap)}
  s("abstract");flip()
 }
 if phd and s("abstract")!=[]{abstract-page(doctorate:true)}
 set page(numbering:none,header:none,footer:none)
 context{
  let title-and-name={
   special(title,level:1)
   v(32.3pt);row(name)
   if old.len()>0{v(65.6pt);series(33.3pt,..old)}
  }
  let nominal=if phd{168.9pt}else{125.6pt}
  let target=if phd{475.3pt}else{420.4pt}
  let lower={
   series(33.3pt,[A #form],[Submitted in Partial Fulfillment of the],[Requirements for the Degree of],degree,[at the],school,year)
  }
  let tall=measure(title-and-name,width:468pt).height
  let low=measure(lower,width:468pt).height
  let shift=calc.max(0pt,nominal - 11pt + tall + low - 719pt)
  v(calc.max(10pt,nominal - 83pt - shift));title-and-name
  v(calc.max(12pt,target - nominal - tall))
  lower
 }
 flip()
 set page(numbering:"i",footer:folio("i"),footer-descent:10pt)
 counter(page).update(2)
 if not blind and name!="" and m("copyright",d:false){
  v(if phd{21pt}else{0pt});row([Copyright by #name])
  v(1fr);row(year);v(if phd{41.5pt}else{63.2pt});flip()
 }
 context{
  let roster=(if major!=""{([Major Advisor: #major],)}else{()})+associates.map(x=>[Associate Advisor: #x])
  let committee={
   if not phd{special([APPROVAL PAGE]);v(32.3pt)}
   row([#degree #form]);v(32.3pt);row(title)
   v(75.6pt);series(21.7pt,[Presented by],[#name#if not blind and m("previous_suffix")!=""{[, #m("previous_suffix")]}])
   if roster.len()>0{v(32.3pt);series(21.7pt,[Approved by],..roster)}
  }
  let available=648pt - measure(committee,width:468pt).height - 35pt
  v(21pt)
  committee
  v(calc.min(183.8pt,calc.max(15pt,available - 22pt)))
  series(13.7pt,school,year)
 }
 flip()
 if not blind and s("dedication")!=[]{head([Dedication],listed:false);s("dedication");flip()}
 if not blind and s("acknowledgements")!=[]{head([Acknowledgements],listed:false);s("acknowledgements");flip()}
 head([Table of Contents],listed:false)
 linked(heading)
 context {
  let fi=figure.where(kind:image,outlined:true)
  let ta=figure.where(kind:table,outlined:true)
  if query(fi).len()>0{flip();head([List of Figures],listed:false);linked(fi)}
  if query(ta).len()>0{flip();head([List of Tables],listed:false);linked(ta)}
 }
 flip()
 if not phd and s("abstract")!=[]{abstract-page()}
 set page(numbering:"1",footer:folio("1"),footer-descent:10pt,header:none)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set block(above:25.3pt,below:25.3pt)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
 show quote.where(block:true):q=>single(pad(left:36pt,q))
 show footnote.entry:set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt)
 set math.equation(numbering:"(1)")
 {
   set par(spacing:linegap+8pt)
   show heading:set block(above:linegap+8pt,below:linegap+8pt,sticky:true)
   set heading(offset:1,numbering:(..a)=>{
    let n=a.pos().slice(1)
    if n.len()==1{[Chapter #n.first():]}else{numbering("1.1",..n)}
   })
   show heading.where(level:2): h=>{flip();align(center,h)}
   s("body")
 }
 let refs()=if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();head([References]);render-bib(s("bibliography"),size:11pt,leading:1.6pt,entry-spacing:linegap,hanging-indent:36pt)
 }
 let apps()=if s("appendix")!=[]{
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let nodes=seq(s("appendix"))
  let count=nodes.filter(top).len()
  if count>0{
   let first=nodes.position(top)
   let prefix=nodes.slice(0,first)
   let k=prefix.enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
   let at=if k!=none and prefix.at(k).func()==(context []).func(){k}else{first}
   nodes=prefix.slice(at)+(nodes.at(first),)+prefix.slice(0,at)+nodes.slice(first+1)
  }
  let n=0
  if count==0{flip();head([Appendix])}
  for x in nodes{
   if top(x){
    n+=1;flip()
    let a=if count==1{[Appendix]}else{[Appendix #numbering("A",n)]}
    align(center,original-heading(x,[#a: #x.body]))
   }else{ {set heading(offset:1,numbering:none);x} }
  }
 }
 if m("back_order")=="references-first"{refs();apps()}else{apps();refs()}
}
