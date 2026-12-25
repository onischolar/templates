#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)={let v=slots.at(k,default:[]);if v==none{[]}else{v}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let name=names.join(", ")
 let title=m("title")
 let form=if m("kind",d:"doctoral")=="masters"{"Thesis"}else{"Dissertation"}
 let degree=m("degree",d:if form=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"})
 let split=not blind and m("approval")=="split"
 let lines(x)=x.split("\n").map(str.trim).filter(z=>z!="")
 let others=if split{lines(m("nonapproving_members"))}else{()}
 let chair=if blind{""}else{m("chair")}
 let co=if blind{""}else{m("cochair")}
 let people=if blind{()}else{
  ((if chair!=""{(chair + if co=="" {", Chair"}else{", Co-Chair"},)}else{()})+(if co!=""{(co+", Co-Chair",)}else{()})+lines(m("committee")).filter(x=>x not in (chair,co))).dedup()
 }
 let flip()=pagebreak(weak:true)
 let one(c)={set par(first-line-indent:0pt,leading:2.65pt,spacing:2.65pt,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,one(c)))
 let h1(c,listed:true,original:none)=align(center,{let h=heading(level:1,numbering:none,outlined:listed,c);if original==none{h}else{labelled-heading(original,h)}})
 let lineset(..rows)={for (i,x) in rows.pos().enumerate(){if i!=0{v(2.65pt)};row(x)}}
 let folio(f)=context align(center,box(counter(page).display(f)))
 let margin=(left:90pt,right:90pt,top:72pt,bottom:72pt)
 set document(title:title,author:names)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set page(paper:"us-letter",margin:margin,footer:none,header:none)
 set par(first-line-indent:(amount:36pt,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
 show heading:set text(size:12pt)
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show link:set text(fill:black)
 context {
  let main={
   v(11.7pt)
   row(strong(title));v(20.3pt);row(name)
   v(17.2pt);row([#form submitted to the faculty of the Virginia Polytechnic Institute and State University in partial fulfillment of the requirements for the degree of])
   v(17.3pt);lineset(degree,[In],m("major"))
   if people.len()>0{
    v(17.3pt)
    if split{row([APPROVED:]);v(2.65pt)}
    lineset(..people)
   }
   if others.len()>0{
    v(17.3pt);row([NOT APPROVED:]);v(2.65pt);lineset(..others)
   }
   if not blind{
    v(17.3pt)
    let k=m("keywords_list",d:())
    lineset(..(m("defense_date"),m("defense_location"),if k.len()>0{[Keywords: #k.join(", ")]}else{[]}).filter(x=>x not in ("",[])))
   }
  }
  main
  if not blind and m("copyright_notice")!=""{
   let top=measure(main,width:432pt).height
   v(calc.max(18pt,472pt - top));row(m("copyright_notice"))
  }
 }
 flip()
 let abstract-leaf(label,k)={
  row(strong(title));v(17.3pt);row(name)
  v(13.3pt);h1(label,listed:false)
  v(17.1pt)
  s(k)
  flip()
 }
 abstract-leaf([ABSTRACT],"abstract")
 abstract-leaf([GENERAL AUDIENCE ABSTRACT],"lay-summary")
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 let optional(t,k)=if not blind and s(k)!=[]{h1(t);s(k);flip()}
 optional([Dedication],"dedication")
 optional([Acknowledgements],"acknowledgements")
 let ol(k,depth:none)={
  show outline.entry:e=>block(width:100%,above:0pt,below:15.6pt,breakable:false,one(e))
  outline(title:none,target:k,depth:depth,indent:18pt)
 }
 h1([Table of Contents],listed:false);ol(heading,depth:4);flip()
 context{
  let f=figure.where(kind:image,outlined:true)
  let t=figure.where(kind:table,outlined:true)
  if query(f).len()>0{h1([List of Figures]);ol(f);flip()}
  if query(t).len()>0{h1([List of Tables]);ol(t);flip()}
 }
 if s("abbreviations")!=[]{h1([List of Abbreviations]);one(s("abbreviations"));flip()}
 set page(numbering:"1",margin:margin,footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:2.65pt,spacing:2.65pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set block(above:27.6pt,below:27.6pt)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,one(c)))
 show footnote.entry:set par(first-line-indent:0pt,leading:2.65pt,spacing:2.65pt)
 show quote.where(block:true):q=>one(pad(left:36pt,q))
 set math.equation(numbering:"(1)")
 {
  set heading(numbering:"1.1")
  counter(heading).update(0)
  show heading.where(level:1):h=>{flip();align(center,h)}
  s("body")
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();h1([References]);render-bib(s("bibliography"),size:12pt,leading:2.65pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if s("appendix")!=[]{
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let original=seq(s("appendix"))
  let k=original.position(top)
  let all=if k==none{original}else{
   let prefix=original.slice(0,k);let anchor=prefix.last(default:none)
   let anchored=anchor!=none and anchor.func()==(context {}).func()
   (if anchored{(anchor,)}else{()})+(original.at(k),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(k+1)
  }
  let total=all.filter(top).len()
  let n=0
  if total==0{flip();h1([Appendix])}
  for x in all{
   if top(x){flip();n+=1;let a=if total==1{[Appendix]}else{[Appendix #numbering("A",n)]};h1([#a: #x.body],original:x)}else{x}
  }
 }
}
