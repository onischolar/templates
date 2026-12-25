#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 show: oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let name=names.join(", ")
 let title=m("title")
 let form=if m("kind",d:"doctoral")=="masters"{"thesis"}else{"dissertation"}
 let year=m("approval_year")
 let rights=if m("copyright_year")==""{year}else{m("copyright_year")}
 let advisor=if blind{""}else{m("advisor")}
 let faculty=if blind{()}else{m("committee").split("\n").map(str.trim).filter(x=>x!="")}
 let margin=if m("binding",d:false){90pt}else{72pt}
 let width=540pt - margin
 let flip()=pagebreak(weak:true)
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let head(c,listed:true,target:none)=align(center,labeled(heading(level:1,numbering:none,outlined:listed,c),target:target))
 let part(c,k,special:false)=if s(k)!=[]{flip();if special{v(81.9pt)};head(c,listed:not special);if special{v(13.5pt)};s(k)}
 let folio(fmt)=context align(center,move(dx:(72pt - margin) / 2,box(counter(page).display(fmt))))
 set document(title:title,author:names)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
 set page(paper:"us-letter",margin:(left:margin,right:72pt,top:72pt,bottom:72pt),header:none,footer:none)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:1.8pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show link:set text(fill:black)
 context{
  let degree=m("degree",d:if form=="dissertation"{"Doctor of Philosophy"}else{""})
  let statement=row([A #form submitted to the faculty at the University of North Carolina at Chapel Hill in partial fulfillment of the requirements for the degree of #degree#if m("academic_unit")!=""{[ in the #m("academic_unit")]}.])
  let nameblock=row(name)
  let titleblock=row(upper(title))
  let rightw=144pt
  let longest=faculty.map(a=>measure(box(a)).width).fold(rightw,calc.max)
  let w=calc.min(280pt,longest+0.3pt)
  let roster=align(right,block(width:w,above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
   block(width:100%,above:0pt,below:0pt,align(left,[Approved by:]))
   for a in faculty {v(15.6pt);block(width:100%,above:0pt,below:0pt,align(left,a))}
  }))
  let parts=measure(titleblock,width:width).height+measure(nameblock,width:width).height+measure(statement,width:width).height+25.8pt
  let estimated=81.6pt+parts+4*70.8pt+(if faculty.len()>0{measure(roster,width:width).height}else{0pt})
  let gap=calc.max(40pt,70.8pt - calc.max(0pt,estimated - 645pt)/4)
  v(81.6pt);titleblock
  v(gap);nameblock
  v(gap);statement
  v(gap);row([Chapel Hill]);v(1.8pt);row(year)
  if faculty.len()>0{v(gap);roster}
 }
 flip()
 set page(numbering:"i",footer:folio("i"),footer-descent:21.5pt)
 counter(page).update(2)
 v(537.1pt)
 row([© #rights]);v(1.8pt);row(name);v(1.8pt);row([ALL RIGHTS RESERVED]);flip()
 v(81.9pt)
 head([ABSTRACT],listed:false)
 row(if name not in (none, ""){[#name: #upper(title)]}else{upper(title)})
 if advisor!=""{v(1.8pt);row([(Under the direction of #advisor)])}
 v(29.5pt);s("abstract")
 if not blind and s("dedication")!=[]{flip();v(81.6pt);align(center,single(s("dedication")))}
 if not blind{part([ACKNOWLEDGEMENTS],"acknowledgements",special:true)}
 part([PREFACE],"preface",special:true)
 flip();v(81.9pt);head([TABLE OF CONTENTS],listed:false);v(11.7pt)
 let ol(sel,depth:none)={
  show outline.entry:e=>block(width:100%,above:0pt,below:15.6pt,breakable:false,single(e))
  outline(title:none,target:sel,depth:depth,indent:18pt)
 }
 ol(heading,depth:4)
 context{
  let t=figure.where(kind:table,outlined:true)
  let f=figure.where(kind:image,outlined:true)
  if query(t).len()>0{flip();head([LIST OF TABLES]);v(13.5pt);ol(t)}
  if query(f).len()>0{flip();head([LIST OF FIGURES]);v(13.5pt);ol(f)}
 }
 if s("abbreviations")!=[]{flip();head([LIST OF ABBREVIATIONS]);v(13.5pt);single(s("abbreviations"))}
 if s("symbols")!=[]{flip();head([LIST OF SYMBOLS]);v(13.5pt);single(s("symbols"))}
 flip()
 set page(numbering:"1",footer:folio("1"),footer-descent:21.5pt)
 counter(page).update(1)
 counter(heading).update(0)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set block(above:27.6pt,below:27.6pt)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
 show quote.where(block:true):q=>single(pad(left:36pt,q))
 set footnote.entry(separator:line(length:108pt,stroke:.5pt),gap:15.6pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
 set heading(numbering:none)
 let ch=0
 for x in seq(s("body")){
  if top(x){
   flip();v(81.9pt);ch+=1;head([CHAPTER #ch: #upper(x.body)],target:x.at("label",default:none))
  }else{x}
 }
 if s("appendix")!=[]{
  let a=seq(s("appendix"))
  let first=a.position(top)
  if first!=none and first>0{
   let intro=a.slice(0,first)
   let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
   a=anchor+(a.at(first),)+intro+a.slice(first+1)
  }
  let total=a.filter(top).len()
  let n=0
  if total==0{flip();head([APPENDIX]);v(13.5pt)}
  for x in a{
   if top(x){
    flip(); n+=1
    let tag=if total<=1{[APPENDIX]}else{[APPENDIX #n]}
    head([#tag: #upper(x.body)],target:x.at("label",default:none));v(13.5pt)
   }else{x}
  }
 }
 if s("endnotes")!=[]{flip();head([ENDNOTES]);single(s("endnotes"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();head([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
}
