#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 show: oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let title=m("title")
 let form=if m("kind")=="masters"{"Thesis"}else{"Dissertation"}
 let degree=m("degree",d:if form=="Thesis"{"Master of Arts"}else{"Doctor of Philosophy"})
 let roman=m("pagination")=="traditional"
 let lead=15.6pt
 let one(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,one(c)))
 let flip()=pagebreak(weak:true)
 let h1(c,listed:true,target:none)=align(center,labeled(heading(level:1,numbering:none,outlined:listed,c),target:target))
 let part(t,k)=if s(k)!=[]{h1(t);s(k);flip()}
 let folio= context align(center,move(dy:-0.6pt,box(counter(page).display(if roman and not query(<clemson-body>).any(x=>x.location().page()<=here().page()){"i"}else{"1"}))))
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:1.25in,numbering:if roman{"i"}else{"1"},header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:lead,spacing:lead,justify:false)
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:lead,below:lead,sticky:true)
 show heading.where(level:2):set block(above:29.4pt)
 show heading.where(level:2):it=>align(center,underline(it))
 show heading.where(level:3):it=>align(center,text(style:"italic",it))
 show link:set text(fill:black)
 let cm=if blind{()}else{((if m("chair")!=""{(m("chair")+", Committee Chair",)}else{()})+m("committee").split("\n").map(str.trim).filter(x=>x!="")).dedup()}
 context {
  let a=row(upper(title))
  let b=row([A #form#linebreak()Presented to#linebreak()the Graduate School of#linebreak()Clemson University])
  let c=row([In Partial Fulfillment#linebreak()of the Requirements for the Degree#linebreak()#degree#if m("program")!=""{linebreak();m("program")}])
  let d=row(if names.len()>0{[by#linebreak()#names.join(", ")#if m("graduation")!=""{linebreak();m("graduation")}]}else{m("graduation")})
  let e=if cm.len()>0{row((([Accepted by:],)+cm.map(x=>[#x])).join(linebreak()))}else{[]}
  let items=(a,b,c,d,e).filter(x=>x!=[])
  let heights=items.map(x=>measure(x,width:432pt).height).sum()
  let gap=calc.min(13.8pt,calc.max(4pt,(612pt - heights)/(2*(items.len() - 1))))
  v(calc.min(67.9pt,calc.max(0pt,612pt - heights - 2*gap*(items.len() - 1))))
  [#metadata(none) <clemson-title>]
  for (i,x) in items.enumerate(){
   if i>0 {v(gap);align(center,pdf.artifact(line(length:334.1pt,stroke:.5pt)));v(gap)}
   x
  }
 }
 flip()
 set page(footer:folio,footer-descent:40pt)
 part([PLAIN LANGUAGE ABSTRACT],"lay-summary")
 h1([ABSTRACT]);s("abstract");flip()
 if not blind {part([DEDICATION],"dedication");part([ACKNOWLEDGMENTS],"acknowledgements")}
 let ol(target,depth:none,toc:false)={
  show outline.entry: e=>block(width:100%,above:if toc and e.level==1{13.8pt}else{0pt},below:1.8pt,breakable:false,one(e))
  outline(title:none,target:target,depth:depth,indent:24pt)
 }
 h1([TABLE OF CONTENTS],listed:false)
 context {
  let tgt=query(<clemson-title>).first(default:none)
  block(width:100%,above:0pt,below:13.8pt,one(if tgt!=none {link(tgt.location(),[TITLE PAGE #box(width:1fr,repeat[.]) #if roman{"i"}else{"1"}])}))
 }
 ol(heading,depth:2,toc:true);flip()
 context{
  let t=figure.where(kind:table,outlined:true)
  let g=figure.where(kind:image,outlined:true)
  if query(t).len()>0{h1([LIST OF TABLES]);ol(t);flip()}
  if query(g).len()>0{h1([LIST OF FIGURES]);ol(g);flip()}
 }
 set page(numbering:"1",footer:folio,footer-descent:40pt)
 if roman {counter(page).update(1)}
 [#metadata(none) <clemson-body>]
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set figure(gap:8pt)
 set figure.caption(separator:[: ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set block(above:27.6pt,below:27.6pt)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,one(c)))
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 let tabs=figure.where(kind:table)
 let imgs=figure.where(kind:image)
 let eq=math.equation
 let reset()={counter(tabs).update(0);counter(imgs).update(0);counter(eq).update(0)}
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
 let chapter(n,c,target:none)={
  let words=("ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE","TEN","ELEVEN","TWELVE")
  block(width:100%,sticky:true,above:0pt,below:29.4pt,{
   set par(leading:lead,spacing:lead,first-line-indent:0pt)
   h1([CHAPTER #words.at(n - 1, default:str(n)) #linebreak()#upper(c)],target:target)
  })
 }
 let ch=0
 for x in seq(s("body")){
  if top(x){ch+=1;flip();reset();chapter(ch,x.body,target:x.at("label",default:none))}
  else{
   let n=calc.max(1,ch)
   set figure(numbering:k=>numbering("1.1",n,k))
   set math.equation(numbering:k=>[(#n.#k)])
   x
  }
 }
 if s("appendix")!=[]{
  flip()
  align(center+horizon,h1([APPENDICES]))
  flip()
  let app=0
  let nodes=seq(s("appendix"))
  let first=nodes.position(top)
  if first==none{app=1;h1([Appendix A])}
  else if first>0{let pre=nodes.slice(0,first);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};nodes=anchor+(nodes.at(first),)+pre+nodes.slice(first+1)}
  for x in nodes{
   if top(x){if app>0{flip()};app+=1;reset();h1([Appendix #numbering("A",app): #x.body],target:x.at("label",default:none))}
   else{
    let n=calc.max(1,app)
    set figure(numbering:k=>numbering("A.1",n,k))
    set math.equation(numbering:k=>[(#numbering("A.1",n,k))])
    x
   }
  }
 }
 if s("endnotes")!=[]{flip();h1([ENDNOTES]);one(s("endnotes"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();h1([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
}
