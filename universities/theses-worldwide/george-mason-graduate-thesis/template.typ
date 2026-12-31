#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

 show:oni-academic-defaults
 let g(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let blind=g("is_blind",d:false)
 let names=if blind{()}else{g("authors",d:()).map(a=>a.name)}
 let person=names.join(", ")
 let title=g("title")
 let kind=if g("kind")=="masters"{"Thesis"}else{"Dissertation"}
 let degree=g("degree",d:if kind=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"})
 let dir=if blind{""}else{g("director")}
 let finish=g("graduation")
 let year=g("year",d:finish.split(" ").last(default:""))
 let lead=12.48pt
 let flip()=pagebreak(weak:true)
 let flat(c,space:lead)={set par(first-line-indent:0pt,leading:space,spacing:space,justify:false);c}
 let row(c,a:center)=block(width:100%,above:0pt,below:0pt,align(a,text(size:11pt,flat(c,space:4pt))))
 let main(t,listed:true,source:none)={
  v(72pt)
  align(center,rehead(source,t,outlined:listed,bookmarked:true))
 }
 let begin(t,listed:true,source:none)={flip();main(t,listed:listed,source:source)}
 let section(t,k,listed:false)=if s(k)!=[]{begin(t,listed:listed);s(k)}
 let folio(fmt)=context align(center,move(dy:-11.2pt,box(text(size:11pt,counter(page).display(fmt)))))
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:(left:90pt,right:72pt,top:72pt,bottom:72pt),header:none,footer:none)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(leading:lead,spacing:lead,first-line-indent:(amount:36pt,all:true),justify:false)
 set heading(numbering:none)
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:lead,below:lead,sticky:true)
 show heading.where(level:1):set text(size:16pt,weight:"bold")
 show heading.where(level:1):set block(below:41.6pt)
 show heading.where(level:2):set text(size:14pt,weight:"bold")
 show heading.where(level:2):set block(above:10.48pt,below:12.48pt)
 show heading.where(level:3):set text(size:16pt,weight:"bold",style:"italic")
 show heading.where(level:3):set block(above:8.48pt,below:12.48pt)
 show link:set text(fill:black)
 // Unsigned preview. The genuine program-specific signature sheet is signed and supplied by the author.
 v(72.8pt)
 row(upper(title));v(14pt);row([by]);v(19pt);row(person)
 row([A #kind#linebreak()Submitted to the#linebreak()Graduate Faculty#linebreak()of#linebreak()George Mason University#linebreak()in Partial Fulfillment of#linebreak()The Requirements for the Degree#linebreak()of#linebreak()#degree#if g("discipline")!=""{linebreak();g("discipline")}])
 v(30pt)
 row([Committee:],a:left)
 let cm=if blind{()}else{g("committee").split("\n").filter(x=>x!="")}
 for x in cm{
  v(if cm.len()>5{10pt}else{17pt})
  grid(columns:(170pt,1fr),column-gutter:12pt,align:left+top,pdf.artifact(line(length:100%,stroke:.5pt)),row(x,a:left))
 }
 flip()
 v(60.8pt)
 row(title)
 v(14pt)
 row([A #kind submitted in partial fulfillment of the requirements for the degree of #degree at George Mason University],a:left)
 v(40pt);row([by]);v(40pt);row(person)
 if not blind and g("previous_degrees")!=""{row(g("previous_degrees"))}
 if dir!=""{v(36pt);row([Director: #dir]);if g("director_affiliation")!=""{row(g("director_affiliation"))}}
 v(36pt);row([#finish#linebreak()George Mason University#linebreak()Fairfax, VA])
 flip()
 set page(numbering:"i",footer:folio("i"),footer-descent:18pt)
 counter(page).update(2)
 if not blind and g("copyright_year")!=""{
  v(225.4pt)
  row([Copyright #g("copyright_year") #person]);v(13.5pt)
  row([All Rights Reserved])
  flip()
 }
 if not blind{section([Dedication],"dedication");section([Acknowledgments],"acknowledgements")}
 section([Disclaimer],"disclaimer")
 section([Statement of AI Usage],"ai-disclosure")
 section([Notification of Author’s Previously Published Material],"prior-publications")
 let ol(sel,depth:none)={
  show outline.entry:e=>block(width:100%,above:0pt,below:9pt,breakable:false,flat(text(size:11pt,e),space:4pt))
  outline(title:none,target:sel,depth:depth,indent:11pt)
 }
 begin([Table of Contents],listed:false);ol(heading,depth:5)
 context{
  let t=figure.where(kind:table,outlined:true)
  let f=figure.where(kind:image,outlined:true)
  if query(t).len()>0{begin([List of Tables]);ol(t)}
  if query(f).len()>0{begin([List of Figures]);ol(f)}
 }
 section([List of Equations],"equations",listed:true)
 section([List of Abbreviations],"abbreviations",listed:true)
 section([List of Symbols],"symbols",listed:true)
 begin([Abstract])
 row(upper(title),a:left)
 if person!=""{v(22pt);row(person,a:left)}
 v(22pt);row([George Mason University#if year!=""{[, #year]}],a:left)
 if dir!=""{v(22pt);row([#kind Director: #dir],a:left)}
 v(49pt)
 s("abstract")
 flip()
 set page(numbering:"1",footer:folio("1"),footer-descent:18pt)
 counter(page).update(1)
 let spacing=49pt
 set table(align:left+top,stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set figure(gap:8pt)
 set figure.caption(separator:[: ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(above:spacing,below:spacing,breakable:true)
 show figure.where(kind:image):set block(above:spacing,below:spacing)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,flat(c,space:1.8pt)))
 show quote.where(block:true):q=>flat(pad(left:36pt,q),space:1.8pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
 set math.equation(numbering:"(1)")
 for x in seq(s("body")){if top(x){begin(x.body,source:x)}else{x}}
 if s("appendix")!=[]{
  let a=0
  let items=seq(s("appendix"))
  let k=items.position(top)
  let prefix=if k==none{()}else{items.slice(0,k)}

  if k==none{a=1;begin([Appendix])}
  for x in items.slice(if k==none{0}else{k}){
    if top(x){a+=1;begin([Appendix #numbering("A",a): #x.body],source:x);if a==1{prefix.join()}}else{x}
  }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  begin([References]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:12.48pt,hanging-indent:36pt)
 }
 if not blind{section([Biography],"biography",listed:true)}
}
