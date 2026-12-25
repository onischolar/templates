#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let blind=m("is_blind",d:false)
 let a=if blind{()}else{m("authors",d:()).map(x=>x.name)}
 let who=if a.len()>0{a.join(", ")}else{""}
 let title=m("title")
 let form=if m("kind",d:"dissertation")=="thesis"{"thesis"}else{"dissertation"}
 let b=15.6pt
 let one(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let two(c)={set par(first-line-indent:0pt,leading:b,spacing:b,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,one(c)))
 let flip()=pagebreak(weak:true)
 let ph(t,listed:true,source:none)=align(center,keep-label(source,heading(level:1,numbering:none,outlined:listed,t)))
 let part(t,c,listed:true)={ph(t,listed:listed);c;flip()}
 let lines(x)=x.split("\n").map(str.trim).filter(z=>z!="")
 let chair=if blind{""}else{m("chair")}
 let co=if blind{""}else{m("cochair")}
 let leads=((if chair!=""{("Chair: "+chair,)}else{()})+(if co!=""{("Co-Chair: "+co,)}else{()}))
 let team=if blind {()} else {leads+lines(m("committee")).filter(x=>x not in (chair,co)).dedup()}
 let sig(x,tight:false)=align(right,block(width:170pt,above:0pt,below:0pt,breakable:false,{
  pdf.artifact(line(length:100%,stroke:.4pt));v(if tight{10pt}else{22.5pt})
  align(right,one(x))
 }))
 let compact-title()=row(text(size:17pt,title))
 set document(title:title,author:a)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:b,spacing:b,justify:false)
 show link:set text(fill:black)
 show ref: it => {
   if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) }
   else { it }
 }
 show heading:set text(size:12pt,weight:"regular")
 show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
 show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:b,below:b,sticky:true)
 v(26.5pt);compact-title()
 if who!=""{v(3pt);row([By])}
 if m("year")!=""{v(2.8pt);row([#if not blind and m("copyright",d:false){[© ]}#m("year")])}
 if who!=""{v(6.7pt);row(who)}
 if not blind and m("previous_degrees")!=""{v(6.7pt);row(lines(m("previous_degrees")).join(linebreak()))}
 v(14.7pt)
 row([Submitted to the graduate degree program#if m("program")!=""{[ in #m("program")]} and the Graduate Faculty of the University of Kansas in partial fulfillment of the requirements for the degree#if m("degree")!=""{[ of #m("degree")]}.])
 v(1fr)
 for (i,x) in team.enumerate(){if i>0{v(if team.len()>5{8pt}else{24.2pt})};sig(x,tight:team.len()>5)}
 v(if team.len()>5{32pt}else if team.len()>0{62pt}else{0pt})
 if not blind and m("defended")!=""{row([Date Defended: #m("defended")])}
 v(5.5pt)
 flip()
 let folio= context align(center,box(counter(page).display("1")))
 set page(numbering:"1",footer:folio,footer-descent:25.7pt)
 counter(page).update(2)
 v(66.2pt)
 row([The #form committee#if who!=""{[ for #who]} certifies that\ this is the approved version of the following #form:])
 v(21.2pt);compact-title()
 v(1fr)
 for (i,x) in leads.enumerate(){if i>0{v(24.2pt)};sig(x)}
 v(2fr)
 if not blind and m("accepted")!=""{row([Date Accepted: #m("accepted")])}
 v(4.3pt);flip()
 part([Abstract],two(s("abstract")),listed:false)
 if s("abstract-translation")!=[]{part([Abstract Translation],two(s("abstract-translation")),listed:false)}
 if not blind and s("acknowledgements")!=[]{part([Acknowledgments],two(s("acknowledgements")),listed:false)}
 if not blind and s("dedication")!=[]{part([Dedication],two(s("dedication")),listed:false)}
 let ol(sel,depth:none)={
  set par(leading:b,spacing:b,first-line-indent:0pt)
  show outline.entry:e=>block(width:100%,above:0pt,below:b,breakable:false,one(e))
  outline(title:none,target:sel,depth:depth,indent:18pt)
 }
 part([Table of Contents],ol(heading,depth:5),listed:false)
 let list(k,t)=context{
  let f=figure.where(kind:k)
  if query(f).any(el=>el.outlined){part(t,ol(f))}
 }
 list(image,[List of Figures]);list(table,[List of Tables])
 context{
  let eq=math.equation.where(block:true)
  if query(eq).any(x=>x.numbering!=none) {part([List of Equations],ol(eq))}
 }
 if s("abbreviations")!=[]{part([List of Abbreviations],one(s("abbreviations")))}
 if s("glossary")!=[]{part([Glossary],one(s("glossary")))}
 if s("preface")!=[]{part([Preface],s("preface"))}
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(weight:"bold",style:"italic")
 show heading.where(level:4):h=>strong([#h.body. ])
 show heading.where(level:5):h=>strong(emph([#h.body. ]))
 set table(align:left+top,stroke:(x:none,y:.5pt))
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(gap:7pt)
 set figure.caption(position:top)
 show figure.where(kind:table):set block(above:b,below:b,breakable:true)
 show figure.where(kind:image):f=>if f.placement==none{block(above:b,below:b,f)}else{f}
 show figure.caption:c=>context{
  block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,two({
   strong([#c.supplement #c.counter.display(c.numbering)])
   linebreak();emph(c.body)
  }))
 }
 show quote.where(block:true):f=>one(f)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let level(x)=x.fields().at("level",default:auto)
 let heading-level(x)=if level(x)==auto{x.fields().at("depth",default:1)}else{level(x)}
 let top(x)=x.func()==heading and heading-level(x)==1
 let app-counter=counter("ku-apa-appendix")
 let group(raw,appendix:false)={
  let app-num=n=>numbering("A1",app-counter.get().first(),n)
  set figure(numbering:app-num) if appendix
  set math.equation(numbering:n=>[(#app-num(n))]) if appendix
  let start-appendix(n)={
    app-counter.update(n)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let nodes=seq(raw)
  if appendix {
    let k=nodes.position(top)
    if k!=none and k>0{let pre=nodes.slice(0,k);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};nodes=anchor+(nodes.at(k),)+pre+nodes.slice(k+1)}
  }
  let n=0
  let i=0
  if appendix and not nodes.any(top){flip();start-appendix(1);ph(strong([Appendix]));}
  while i < nodes.len() {
   let x=nodes.at(i)
   if top(x){
    n+=1;flip()
    if appendix {start-appendix(n)}
    let p=if appendix{if nodes.filter(top).len()==1{[Appendix:]}else{[Appendix #numbering("A",n):]}}else{[Chapter #n:]}
    ph(strong([#p #x.body]),source:x)
    i+=1
   }else{
    let end=i+1
    while end < nodes.len() and not top(nodes.at(end)) {end+=1}
    oni-run-in-headings(nodes.slice(i,end).join())
    i=end
   }
  }
 }
 group(s("body"))
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();ph(strong([References]));render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:b,hanging-indent:36pt)
 }
 if s("appendix")!=[]{group(s("appendix"),appendix:true)}
}
