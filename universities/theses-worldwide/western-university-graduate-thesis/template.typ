#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none or v=="" {d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let author=names.join(", ")
 let title=m("title")
 let degree=m("degree",d:if m("kind",d:"doctoral")=="doctoral" {"Doctor of Philosophy"}else{"Master of Science"})
 let preview=m("cover",d:"preview")=="preview"
 let double=m("spacing",d:"one-half")=="double"
 let lead=if double {15.6pt}else{8.7pt}
 let serif=latin-serif
 let sans=latin-sans
 let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
 let flip()=pagebreak(weak:true)
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 let center-line(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let front-h(t,listed:true)=align(center,heading(t,level:1,numbering:none,outlined:listed,bookmarked:true))
 let part(t,c,listed:true)={front-h(t,listed:listed);c;flip()}
 let roman-folio()=context block(width:100%,align(center,move(dx:-18pt,box(numbering("i",counter(page).get().first())))))
 let arabic-folio()=context block(width:100%,align(right,move(dx:32pt,box(numbering("1",counter(page).get().first())))))
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:margins,header:none,footer:none)
 set text(font:serif,size:12pt,lang:"en",region:"CA",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(leading:lead,spacing:lead+12pt,first-line-indent:0pt,justify:false)
 show link:set text(fill:black)
 show heading:set text(font:sans,weight:"regular",size:16pt,top-edge:12pt,bottom-edge:0pt)
 show heading.where(level:3):set text(size:14pt)
 show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:14pt)
 show heading:set par(first-line-indent:0pt,leading:lead,justify:false)
 show heading:set block(above:lead,below:lead,sticky:true)
 if preview {
  context {
   v(-.8pt,weak:false)
   let title-lines=(
    (0pt,strong(title)),(58.5pt,[by]),(65.4pt,author),
    (65.4pt,if not blind and m("supervisor")!="" {[Supervisor: #m("supervisor")]} else {box(height:12pt)}),
    (65.4pt,if m("program")!="" {[Graduate program in #m("program")]}else{box(height:12pt)}),
    (65.4pt,[A thesis submitted in partial fulfilment of the requirements for the degree of]),
    (32.7pt,degree),(65.4pt,[The School of Graduate and Postdoctoral Studies]),
    (32.7pt,[The University of Western Ontario]),(32.7pt,[London, Ontario, Canada]),
    (32.7pt,m("date")),
    ..if not blind and m("copyright_year")!="" {((98.1pt,[© #author #m("copyright_year")]),)}else{()},
   )
   let width=6in
   let groups=title-lines.map(((pitch,body))=>(pitch,block(width:width,above:0pt,below:0pt,align(center,{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    if body=="" {box(height:12pt)}else{body}
   }))))
   let heights=groups.map(x=>measure(x.last(),width:width).height)
   let blank=groups.slice(1).map(x=>x.first()-12pt).sum()
   let ratio=calc.min(1,calc.max(0,(648pt-heights.sum())/blank))
   for (i,(pitch,entry)) in groups.enumerate() {
    if i>0 {v((pitch - 12pt)*ratio,weak:false)}
    entry
   }
  }
  flip()
 }
 set page(numbering:"i",footer:roman-folio(),footer-descent:20pt)
 counter(page).update(2)
 part([Abstract],{
  s("abstract")
  if has("keywords") {
    block(sticky:true,above:lead,below:lead,text(font:sans,size:14pt,[Keywords]))
    s("keywords")
  }
 })
 part([Summary for Lay Audience],s("lay-summary"))
 if not blind and has("co-authorship") {part([Co-Authorship Statement],s("co-authorship"))}
 if not blind and has("epigraph") {part([Epigraph],s("epigraph"))}
 if not blind and has("dedication") {part([Dedication],s("dedication"))}
 if not blind and has("acknowledgements") {part([Acknowledgments],s("acknowledgements"))}
 part([Statement on the use/non-use of Generative Artificial Intelligence],if not blind {s("ai-disclosure")})
 let ol(target:heading.where(outlined:true),depth:4)=outline(title:none,target:target,depth:depth,indent:14.4pt)
 part([Table of Contents],ol())
 context {
  let tables=figure.where(kind:table)
  let figures=figure.where(kind:image)
  if query(tables).any(it=>it.outlined) {part([List of Tables],ol(target:tables,depth:none))}
  if query(figures).any(it=>it.outlined) {part([List of Figures],ol(target:figures,depth:none))}
  let apps=heading.where(supplement:[Appendix])
  if query(apps).len()>0 {part([List of Appendices],ol(target:apps,depth:none))}
 }
 if has("abbreviations") {part([List of Abbreviations],s("abbreviations"))}
 if not blind and has("preface") {part([Preface],s("preface"))}
 set page(numbering:"1",header:arabic-folio(),header-ascent:24pt,footer:none)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set text(font:serif,size:12pt,weight:"bold")
 show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):set block(sticky:true)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)

 show footnote.entry:set text(size:10pt)
 show quote.where(block:true):it=>single(it)
 {
  set heading(numbering:"1.1")
  counter(heading).update(0)
  show heading.where(level:1):set block(above:0pt,below:lead+6.3pt,sticky:true)
  show heading.where(level:2):set block(above:lead+15.85pt,below:lead+5.9pt,sticky:true)
  show heading.where(level:1):it=>context{
   flip()
   let n=counter(heading).at(it.location()).first()
   v(15.05pt,weak:false)
   block(width:100%,above:0pt,below:20.3pt,sticky:true,align(center,text(font:sans,size:16pt,[Chapter #n])))
   it
  }
  s("body")
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
  flip()
  front-h([References])
  single(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:12pt))
 }
 if has("appendix") {
  flip()
  let raw=s("appendix")
  let nodes=if raw.has("children") {raw.children}else{(raw,)}
  let top-level(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let idx=0
  let explicit=nodes.any(top-level)
  if not explicit {
   heading([Appendix A],level:1,supplement:[Appendix],numbering:none)
  }
  for x in nodes {
   if top-level(x) {
    idx+=1
    if idx>1 {flip()}
    tagged-h(x,heading([Appendix #numbering("A",idx): #x.body],level:1,supplement:[Appendix],numbering:none))
   }else{
    x
   }
  }
 }
 if not blind and has("author-bio") {
  flip()
  front-h([Curriculum Vitae])
  s("author-bio")
 }
}
