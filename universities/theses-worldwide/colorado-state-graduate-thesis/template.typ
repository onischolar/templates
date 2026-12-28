#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let value(k)=if has(k){s(k)}else{m(k)}
 let filled(k)=has(k) or m(k)!=""
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let dept=m("department")
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let term=m("graduation-term")
 let year=m("copyright-year",d:term.split(" ").last())
 let adviser=if blind {""}else{m("advisor")}
 let coadviser=if blind {""}else{m("co-advisor")}
 let members=if blind {()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let margins=(left:1in,right:1in,top:1in,bottom:1in)
 let root-style=state("csu-phase","i")
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
 set text(font:latin-serif,hyphenate:false,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(left)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set align(left)
 show heading.where(level:3):set text(style:"italic")
 show heading.where(level:4):set align(left)
 show heading.where(level:4):set text(weight:"bold",style:"italic")
 show heading.where(level:5):set align(left)
 show heading.where(level:5): h=>underline(h)
 let single(c)={set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))
 let head(c,listed:true,old:none)=tagged-h(old,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 let major(c,listed:true,old:none)={show heading:set block(above:0pt,below:39.6pt,sticky:true);head(c,listed:listed,old:old)}
 let pre(c,indent:40.8pt,listed:true)={show heading:set block(above:0pt,below:indent,sticky:true);head(c,listed:listed)}
 let cover-line(c)=block(width:100%,above:0pt,below:0pt,align(center,if c=="" {box(height:12pt)}else{c}))
 let cover-lines(lines)={
   for (i,c) in lines.enumerate(){
     if i>0 {v(15.6pt,weak:false)}
     cover-line(c)
   }
 }
 let roles={
   single([#(if phd {"Doctoral Committee:"}else{"Master’s Committee:"})])
   v(15.6pt,weak:false)
   block(width:100%,inset:(left:36pt),above:0pt,below:0pt,{
     let both=(("Advisor",adviser),("Co-Advisor",coadviser)).filter(it=>it.last()!="")
     if both.len()>0 {
       grid(columns:(auto,auto,1fr),gutter:0pt,row-gutter:1.8pt,align:(right+top,left+top,left+top),
         ..both.map(((label,value))=>(single(label),single([:#h(4pt)]),single(value))).flatten())
     }
     if members.len()>0 and both.len()>0 {v(13.8pt,weak:false)}
     for (i,n) in members.enumerate(){
       if i>0 {v(1.8pt,weak:false)}
       block(width:100%,above:0pt,below:0pt,single(n))
     }
   })
 }
 let blocks=(
   (0pt,cover-line(if phd {"DISSERTATION"}else{"THESIS"})),
   (54pt,cover-line(upper(title))),
   (78pt,cover-lines(("Submitted by",author,dept))),
   (89pt,cover-lines(("In partial fulfillment of the requirements",[For the Degree of #degree],"Colorado State University","Fort Collins, Colorado",term))),
   (35pt,roles),
 )
 context {
   let ink=blocks.map(x=>measure(x.last(),width:468pt).height).sum()
   let scale=calc.min(1,calc.max(0,(642pt-ink)/blocks.map(x=>x.first()).sum()))
   for (gap,b) in blocks{if gap>0pt {v(gap*scale,weak:false)};b}
 }
 flip()
 v(266pt,weak:false)
 ctl([Copyright #if not blind and author not in (none, "") {[by #author ]}#year])
 v(12.9pt,weak:false)
 ctl([All Rights Reserved])
 set page(numbering:"i",footer:auto,footer-descent:24pt)
 counter(page).update(2)
 pre([ABSTRACT],indent:27.6pt)
 cover-line(upper(title))
 v(29.4pt,weak:false)
 s("abstract")
 keyword-note
 if not blind {
  for (k,label) in (("acknowledgements",[ACKNOWLEDGEMENTS]),("preface",[PREFACE]),("autobiography",[AUTOBIOGRAPHY]),("dedication",[DEDICATION])){
    if filled(k){flip();pre(label);value(k)}
  }
 }
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=root-style.at(location)
   block(width:100%,above:0pt,below:1.8pt,breakable:false,{
     set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 pre([TABLE OF CONTENTS],indent:43.2pt,listed:false)
 context {
   for e in query(heading.where(outlined:true)){
     let loc=e.location()
     let capt=e.body
     row(capt,loc,indent:if e.level>1 {36pt*(e.level - 1)}else{0pt})
   }
 }
 context {
   for (k,h) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip()
       pre(h)
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e). ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 for (k,label) in (("plates",[LIST OF PLATES]),("symbols",[LIST OF SYMBOLS]),("keyword-list",[LIST OF KEYWORDS]),("terms",[DEFINITION OF TERMS])){
   if filled(k){flip();pre(label);value(k)}
 }
 set page(numbering:"1",footer:auto,footer-descent:24pt)
 counter(page).update(1)
 root-style.update("1")
 show link:set text(fill:rgb("#0000a0"))
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f=>context{
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:468pt).height+12pt}
   set block(breakable:measure(f.body,width:468pt).height+cap>648pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[. ])
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,single(c)))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt,first-line-indent:0pt)
 show quote.where(block:true): q=>block(inset:(x:36pt),above:15.6pt,below:15.6pt,q)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let is-top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let payload=()
   let anchor=none
   for e in nodes {
     if is-top(e){
       let last=payload.enumerate().filter(((j,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(x=>x.first()).last(default:none)
       let carry=if last!=none and payload.at(last).func()==(context []).func(){payload.at(last)}else{none}
       if carry!=none {let removed=payload.remove(last)}
       if h!=none or payload.any(q=>q.func()!=parbreak and q not in ([],[ ])){groups.push((h,payload,anchor))}
       h=e
       payload=()
       anchor=carry
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,payload,anchor))}
   groups
 }
 for (i,(h,payload,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   a
   if h!=none{major(upper(h.body),old:h)}
   payload.join()
 }
 if filled("notes"){flip();major([ENDNOTES]);single(value("notes"))}
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip()
   major(if m("references-title",d:"references")=="bibliography" {[BIBLIOGRAPHY]}else{[REFERENCES]})
   show par.where(hanging-indent:2em):e=>block(above:0pt,below:15.6pt,breakable:false,e)
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:0pt)
 }
 if has("appendix"){
   let all-parts=parts(s("appendix"))
   if all-parts.len()>1 and all-parts.first().first()==none{
     let prefix=all-parts.remove(0)
     let (h,body,a)=all-parts.first()
     all-parts.at(0)=(h,prefix.at(1)+body,a)
   }
   for (i,(h,body,a)) in all-parts.enumerate(){
     flip()
     a
     let prefix=if all-parts.len()>1 {[APPENDIX #numbering("A",i+1)]}else{[APPENDIX]}
     major(if h==none {prefix}else{[#prefix: #upper(h.body)]},old:h)
     body.join()
   }
 }
 for (k,label) in (("glossary",[GLOSSARY]),("abbreviations",[LIST OF ABBREVIATIONS])){
   if filled(k){flip();major(label);value(k)}
 }
}
