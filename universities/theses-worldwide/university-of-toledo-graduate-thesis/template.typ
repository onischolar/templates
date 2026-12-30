#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let fmt=m("format",d:"default")
 let def=fmt=="default"
 let apa=fmt=="apa"
 let doc=m("degree_level",d:"doctoral")=="doctoral"
 let noun=if doc{"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let author=names.join(", ")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let program=m("program")
 let conferral=m("conferral")
 let qualified=[#degree Degree#if program!=""{[ in #program]}]
 let formula=[Submitted to the Graduate Faculty as partial fulfillment of the requirements for the#linebreak()#qualified]
 let members=if blind{()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(n=>n!="")}
 let chair=if blind{""}else{m("chair")}
 let dean=if blind{""}else{m("dean")}
 let flip()=pagebreak(weak:true)
 let phase=state("toledo-folio-style","i")
 let context-folio(style)=context align(center,box(counter(page).display(style)))
 let units=("","One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen")
 let tens=("","","Twenty","Thirty","Forty","Fifty","Sixty","Seventy","Eighty","Ninety")
 let words(n)=if n < 20{units.at(n)}else if n < 100{tens.at(calc.floor(n/10))+if calc.rem(n,10) > 0{"-"+units.at(calc.rem(n,10))}else{""}}else{str(n)}
 let pt=12pt
 let lead=15.6pt
 let margin=(left:1.5in,right:1in,top:1in,bottom:1in)
 let strip(c)= {set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt);c}
 let cblock(c,single:false)=block(width:100%,above:0pt,below:0pt,align(center,{
   set par(first-line-indent:0pt,justify:false,leading:if single{1.8pt}else{lead})
   if c==""{box(height:12pt)}else{c}
 }))
 let major(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
 let front(t)={
   if def {v(58pt,weak:false)}
   align(if def{left}else{center},major(t))
 }
 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false,text(size:10pt,[#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the OhioLINK ETD submission form.] }])))
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:margin,header:none,footer:none,numbering:none)
 set text(font:latin-serif,size:pt,fill:black,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),justify:false,leading:lead,spacing:lead)
 set heading(numbering:none)
 show ref: it => {
   if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) }
   else { it }
 }
 show heading:set text(size:12pt,weight:"bold")
 show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,leading:lead,justify:false)
 show heading.where(level:1).or(heading.where(level:2)):set block(above:lead,below:lead,sticky:true)
 show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):hd=>if apa{[#text(weight:"bold",style:if hd.depth==4{"italic"}else{"normal"},hd.body)#if not hd.body.fields().at("text",default:"").ends-with("."){strong[.]}#h(.25em)]}else{block(above:lead,below:lead,sticky:true,{set par(first-line-indent:0pt);hd})}
 let spread(items,limit)=context {
   let ink=items.map(x=>measure(x.last(),width:432pt).height).sum()
   let air=items.map(x=>x.first()).sum()
   let factor=if air>0pt{calc.min(1,calc.max(0,(limit - ink)/air))}else{1}
   for (g,c) in items {if g>0pt {v(g*factor,weak:false)};c}
 }
 let line-for(c)=block(width:100%,above:0pt,below:0pt,breakable:false,{
   pdf.artifact(line(length:100%,stroke:.5pt))
   v(1pt,weak:false)
   strip(c)
 })
 let signers=align(right,block(width:if def{256pt}else{270pt},above:0pt,below:0pt,breakable:false,{
   let people=([#chair#if chair!=""{[, ]}Committee Chair],..members.map(n=>[#n, Committee Member]))
   for (j,n) in people.enumerate() {if j>0{v(if people.len()>5{6pt}else{14pt},weak:false)};line-for(n)}
   v(if people.len()>5{6pt}else{14pt},weak:false)
   line-for(align(center,[#dean#if dean!=""{[, ]}#m("dean_role",d:"Dean")#linebreak()College of Graduate Studies]))
 }))
 spread(((0pt,cblock([A #noun#linebreak()entitled])),(lead,cblock(title)),(lead,cblock([by#linebreak()#author])),(lead,cblock(formula)),(39pt,signers)),566pt)
 v(1fr)
 cblock([The University of Toledo#linebreak()#conferral],single:def)
 v(if def{46pt}else{18pt},weak:false)
 flip()
 if not blind and m("copyright_year")!="" and author!="" {
   v(1fr)
   cblock([© #m("copyright_year"), #author],single:true)
   v(13.8pt,weak:false)
   cblock(if m("copyright_statement")!=""{m("copyright_statement")}else{
     [This document is copyrighted material. No part may be reproduced without the author's express permission.]
   },single:true)
   v(48pt,weak:false)
   flip()
 }else{pdf.artifact(box(width:1pt,height:1pt));flip()}
 set page(numbering:"i",footer:context-folio("i"),footer-descent:6pt)
 counter(page).update(3)
 align(center,major([An Abstract of]))
 cblock(title,single:true)
 v(lead,weak:false)
 cblock([by#linebreak()#author])
 v(lead,weak:false)
 cblock(formula,single:true)
 v(lead,weak:false)
 cblock([The University of Toledo#linebreak()#conferral],single:true)
 v(lead,weak:false)
 s("abstract")
 keyword-notice()
 flip()
 if not blind and has("dedication"){
   align(center,s("dedication"))
   flip()
 }
 if not blind and has("acknowledgements"){front([Acknowledgements]);s("acknowledgements");flip()}
 let row(c,loc,indent:0pt)=context{
   show linebreak: [ ]
   let p=counter(page).at(loc).first()
   let label=numbering(phase.at(loc),p)
   block(width:100%,above:0pt,below:15.6pt,breakable:false,strip({
     grid(columns:(1fr,28pt),column-gutter:6pt,align:(left+top,right+top),
       pad(left:indent,link(loc,if def {[#c#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ]}else{c})),
       link(loc,label))
   }))
 }
 front(if def{[Contents]}else{[Table of Contents]})
 context {
   {
     for e in query(heading.where(outlined:true)).filter(e=>e.level<=3){
       row(if e.body==[An Abstract of]{[Abstract]}else{e.body},e.location(),indent:(e.level - 1)*18pt)
     }
   }
 }
 flip()
 context{
   for (k,t) in ((table,[List of Tables]),(image,[List of Figures])){
     let figs=query(figure.where(kind:k)).filter(x=>x.caption!=none and x.outlined)
     if figs.len()>0 {
       front(t)
       for f in figs{
         let n=if f.numbering==none{[]}else{numbering(f.numbering,..f.counter.at(f.location()))}
         row(if def{[#n #h(.6em) #f.caption.body]}else{[#f.supplement #n #h(.6em) #f.caption.body]},f.location())
       }
       flip()
     }
   }
 }
 for (k,t) in (("abbreviations",[List of Abbreviations]),("symbols",[List of Symbols]),("preface",[Preface])){
   if has(k){front(t);s(k);flip()}
 }
 set page(numbering:"1",footer:context-folio("1"),footer-descent:6pt)
 counter(page).update(1)
 phase.update("1")
 set par(first-line-indent:(amount:36pt,all:apa))
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:table):set figure(gap:6pt)
 show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,strip(context {
   let z=if c.numbering==none{[]}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location()))]}
   if c.numbering==none{c.body}
   else if def{[#z #h(.6em) #c.body]}
   else{[#strong(z)#linebreak()#emph(c.body)]}
 })))
 show figure.where(kind:image):f=>context{
   if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show quote.where(block:true):q=>block(inset:(left:36pt),{set par(first-line-indent:0pt,leading:lead);q.body})
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 let depth(e)=e.fields().at("depth",default:e.fields().at("level",default:1))
 let top(e)=e.func()==heading and depth(e)==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let lead=()
   let payload=()
   let blank(n)=n in ([],[ ]) or n.func()==parbreak
   let positional=(context []).func()
   for e in nodes {
     if top(e){
       let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
       let marker=if k!=none and k.last().func()==positional {payload.slice(k.first())}else{()}
       if marker.len()>0{payload=payload.slice(0,k.first())}
       if h!=none {groups.push((h,lead,payload));payload=()}
       h=e
       lead=marker
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,lead,payload))}
   groups
 }
 let top-title(prefix,t,original:none)={
   let titled(c)={let h=major(c);if original==none{h}else{labelled-heading(original,h)}}
   if def {
     v(46pt,weak:false)
     {
       show heading:set text(size:22pt,top-edge:1em)
       show heading:set par(leading:51pt)
       titled([#prefix #linebreak()#t])
     }
     v(43pt,weak:false)
   }else{
     v(if apa{13.2pt}else{17pt},weak:false)
     if apa{align(center,titled([#prefix #linebreak()#t]))}
     else {
       {show heading:set par(leading:19.6pt);align(center,titled([#prefix #linebreak()#t]))}
       v(15.3pt,weak:false)
     }
   }
 }
 let objects(label,body)={
   if def{
     counter(figure.where(kind:table)).update(0)
     counter(figure.where(kind:image)).update(0)
     counter(math.equation).update(0)
     show figure.where(kind:table):set figure(numbering:n=>[#label.#n])
     show figure.where(kind:image):set figure(numbering:n=>[#(label)-#n])
     set math.equation(numbering:n=>[(#label.#n)],supplement:[Equation])
     body
   }else{
     set math.equation(numbering:"(1)",supplement:[Equation])
     body
   }
 }
 for (i,(h,anchor,nodes)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchor.join()
   let n=i+1
   let label=if def{str(n)}else{words(n)}
   if h!=none{top-title([Chapter #label],h.body,original:h)}
   if def{
     counter(heading).update((n,))
     set heading(numbering:"1.1")
     objects(label,if apa{oni-run-in-headings(nodes.join(),levels:(3,4,5))}else{nodes.join()})
   }else{objects(label,if apa{oni-run-in-headings(nodes.join(),levels:(3,4,5))}else{nodes.join()})}
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip();front([References])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,anchor,nodes)) in parts(s("appendix")).enumerate(){
     flip()
     anchor.join()
     let label=numbering("A",i+1)
     top-title([Appendix #label],if h==none{[Supplementary Material]}else{h.body},original:h)
     if def{
       counter(heading).update((1,))
       set heading(numbering:(..v)=>{let a=v.pos().slice(1);if a.len()==0{label}else{label+"."+a.map(str).join(".")}})
       objects(label,if apa{oni-run-in-headings(nodes.join(),levels:(3,4,5))}else{nodes.join()})
     }else{objects(label,if apa{oni-run-in-headings(nodes.join(),levels:(3,4,5))}else{nodes.join()})}
   }
 }
 if has("index"){flip();front([Index]);s("index")}
}
