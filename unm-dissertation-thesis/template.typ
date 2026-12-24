#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 show: oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none or x=="" {d} else {x}}
 let s(k)=slots.at(k,default:[])
 let present(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let people=if blind {()} else {m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let name=people.join(", ")
 let title=m("title")
 let degree=m("degree")
 let department=m("discipline")
 let kind=if m("kind",d:"dissertation")=="thesis" {"THESIS"}else{"DISSERTATION"}
 let previous=if blind {""}else{m("past_degrees")}
 let current=((if previous=="" {()}else{(previous,)})+(if degree==""{()}else{(degree,)})).join(", ")
 let faculty=if blind {()}else{m("committees").split("\n").map(str.trim).filter(x=>x!="")}
 let base=if m("spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
 let flip()=pagebreak(weak:true)
 let noindent(c)={set par(first-line-indent:0pt,justify:false);c}
 let single(c,lead:1.8pt)={set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false);c}
 let centered(c)=align(center,noindent(c))
 let bf(c)=text(weight:"bold",c)
 let marked(t,listed:false)=heading(t,level:1,numbering:none,outlined:listed,bookmarked:true)
 let compact(c)=block(width:100%,above:0pt,below:0pt,centered(single(c)))
 let front-title(t,listed:false)=centered(marked(t,listed:listed))
 set document(title:title,author:people)
 set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:base,spacing:base,justify:false)
 set page(paper:"us-letter",margin:1in,numbering:"i",number-align:center+bottom,footer-descent:5.5pt)
 show heading:set text(size:12pt)
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:base,below:base,sticky:true)
 show link:set text(fill:black)
 let pyramid(t,limit:374pt,lead:1.8pt)=context {
  let words=upper(t).split(" ").filter(x=>x!="")
  let tw(x)=measure(box(bf(x))).width
  let line(words)=words.join(" ")
  let cut(cs,i,k,max)=if k==1 {
    let tail=line(words.slice(i))
    if tw(tail) <= max and tail!="" {(cs+(tail,),)}else{()}
  }else{
    let z=()
    for j in range(i+1,words.len() - k + 2){
      let part=line(words.slice(i,j))
      let width=tw(part)
      if width <= max {z+=cut(cs+(part,),j,k - 1,width)}
    }
    z
  }
  let best=()
  if words.len() > 0 and words.len() < 45 {
   for k in range(1,calc.min(4,words.len())+1){
    if best.len()==0 {
      let v=cut((),0,k,limit)
      if v.len() > 0 {best=v.sorted(key:c=>{let target=tw(c.last());c.map(l=>calc.pow((tw(l)-target)/1pt,2)).sum()}).first()}
    }
   }
  }
  let render(c)=block(width:100%,above:0pt,below:0pt,centered(single(bf(c),lead:lead)))
  if best.len()==0 {align(center,block(width:limit,render(upper(t))))}
  else {render(best.map(l=>[ #l ]).join(linebreak()))}
 }
 v(76pt)
 pyramid(title)
 v(25pt)
 compact([by])
 v(14pt)
 compact(bf(upper(name)))
 if previous!="" {compact(previous)}
 v(63pt)
 compact(bf(kind))
 v(28pt)
 compact([Submitted in Partial Fulfillment of the\ Requirements for the Degree of])
 v(13pt)
 compact(bf(upper(degree)))
 v(28pt)
 compact(bf(upper(department)))
 v(28pt)
 compact([The University of New Mexico\ Albuquerque, New Mexico])
 v(28pt)
 compact(m("graduation"))
 if faculty.len()>0 {
  v(1fr)
  block(width:100%,breakable:false,above:0pt,below:0pt,single({
   [APPROVED BY THE COMMITTEE:]
   for entry in faculty {linebreak();entry}
  }))
  v(66pt)
 }
 flip()
 let front(t,c,listed:false,offset:26pt)={v(offset);front-title(t,listed:listed);c;flip()}
 if not blind and present("dedication"){front([DEDICATION],s("dedication"),offset:54pt)}
 if not blind and present("acknowledgements"){front([ACKNOWLEDGEMENTS],s("acknowledgements"))}
 let abstract-content(dense:false) = {
  v(if dense {20pt} else {60pt})
  pyramid(title,lead:4pt)
  v(if dense {13pt} else {27pt})
  compact([by])
  v(if dense {9pt} else {18pt})
  compact(name)
  if current!="" {v(if dense {9pt} else {18pt});compact(current)}
  v(if dense {24pt} else {49pt})
  front-title([ABSTRACT])
  v(16.7pt)
  s("abstract")
 }
 context {
  let h=measure(block(width:6.5in,abstract-content())).height
  abstract-content(dense:h > 648pt)
 }
 flip()
 let toc-body()={
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  outline(title:none,depth:3,indent:36pt)
 }
 front([TABLE OF CONTENTS],toc-body(),offset:42pt)
 context {
  let imgs=figure.where(kind:image)
  let tbls=figure.where(kind:table)
  let entries(sel)={set par(first-line-indent:0pt,leading:4pt,spacing:4pt);outline(title:none,target:sel)}
  if query(imgs).any(f=>f.outlined){front([LIST OF FIGURES],entries(imgs),listed:true,offset:42pt)}
  if query(tbls).any(f=>f.outlined){front([LIST OF TABLES],entries(tbls),listed:true,offset:42pt)}
 }
 if present("preface"){front([PREFACE],s("preface"),listed:true,offset:42pt)}
 set page(numbering:"1")
 counter(page).update(1)
 show list: it=>noindent(it)
 show enum: it=>noindent(it)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.caption.where(position:top): it=>block(width:100%,above:0pt,below:0pt,sticky:true,align(left,it))
 {
  set heading(numbering:none)
  show heading.where(level:1):it=>{flip();centered(it)}
  s("body")
 }
 if present("appendix"){flip();front-title([APPENDICES],listed:true);s("appendix")}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {flip();front-title([REFERENCES],listed:true);noindent(render-bib(s("bibliography"),size:12pt,leading:base,entry-spacing:base))}
}
