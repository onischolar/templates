#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 show: oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)={let v=slots.at(k,default:[]);if v==none{[]}else{v}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let name=names.join(", ")
 let form=if m("kind",d:"doctoral")=="masters" {"Thesis"} else {"Dissertation"}
 let pitch=if m("spacing")=="single"{13.8pt}else if m("spacing")=="one-half"{20.7pt}else{27.6pt}
 let lead=pitch - 12pt
 let title=m("title")
 let flip()=pagebreak(weak:true)
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let flat(c)={set par(first-line-indent:0pt);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let front(t,c,listed:true)={align(center,heading(level:1,numbering:none,outlined:listed,t));c;flip()}
 let folio(fmt)=context {
  let start=if fmt=="1"{query(<psu-body-start>).first(default:none)}else{none}
  let n=if start!=none{here().page()-start.location().page()+1}else{counter(page).get().first()}
  align(right,box(numbering(fmt,n)))
 }
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:lead,spacing:lead,justify:false)
 show heading:set text(size:12pt)
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:lead,below:lead,sticky:true)
 show link:set text(fill:black)
 v(50pt);row([The Pennsylvania State University]);v(4pt);row([The J. Jeffrey and Ann Marie Fox Graduate School])
 v(66pt)
 context {
  let cover=block(width:100%,above:0pt,below:0pt,align(center,{
   set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
   heading(level:1,outlined:false,bookmarked:false,numbering:none,upper(title))
  }))
  let extra=calc.max(0pt,measure(cover,width:468pt).height - 39.6pt)
  cover
  v(calc.max(18pt,63pt - extra));row([A #form in])
  v(15.6pt);row(m("major"))
  if name not in (none, ""){v(15.6pt);row([by]);v(15.6pt);row(name)}
  v(47.4pt)
  if name not in (none, "") and m("copyright_year")!=""{row([© #m("copyright_year") #name])}else{v(12pt)}
  v(56.8pt);row([Submitted in Partial Fulfillment of the Requirements for the Degree of])
  v(33.3pt);row(m("degree"));v(29.4pt);row(m("conferral"))
 }
 flip()
 set page(numbering:"i",header:folio("i"),header-ascent:26pt,footer:none)
 counter(page).update(2)
 if not blind and name not in (none, ""){
  v(48pt)
  block(width:100%,above:0pt,below:0pt,single([The #lower(form) of #name was reviewed and approved by the following:]))
  v(19.8pt)
  let members=m("committee").split("\n").map(str.trim).filter(x=>x!="")
  for (i,r) in members.enumerate(){
   if i>0{v(if members.len()>6{19pt}else{32pt})}
   block(width:100%,above:0pt,below:0pt,breakable:false,single(r.split("|").map(str.trim).filter(x=>x!="").join(linebreak())))
  }
 } else {v(48pt);block(width:100%,above:0pt,below:0pt,[Committee])}
 flip()
 front([ABSTRACT],{v(31pt);s("abstract")},listed:false)
 let ol(k,d:none)={
  show outline.entry: e=>block(width:100%,above:0pt,below:lead,breakable:false,single({show linebreak:[ ];e}))
  outline(title:none,target:k,depth:d,indent:18pt)
 }
 front([TABLE OF CONTENTS],ol(heading,d:4),listed:false)
 let list(k,t)=context{
  let f=figure.where(kind:k,outlined:true)
  if query(f).len()>0{front(t,ol(f))}
 }
 list(image,[LIST OF FIGURES])
 list(table,[LIST OF TABLES])
 if s("abbreviations")!=[]{front([LIST OF ABBREVIATIONS],flat(s("abbreviations")))}
 if not blind and s("acknowledgements")!=[]{front([ACKNOWLEDGMENTS],s("acknowledgements"))}
 if s("preface")!=[]{front([PREFACE],s("preface"))}
 if not blind and s("epigraph")!=[]{align(center,single(s("epigraph")));flip()}
 if not blind and s("dedication")!=[]{align(center,single(s("dedication")));flip()}
 set page(numbering:"1",header:folio("1"),header-ascent:26pt)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set block(above:pitch,below:pitch)
 show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(left,single(c)))
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(c)=c.func()==heading and {let a=c.fields().at("level",default:auto);if a==auto{c.fields().at("depth",default:1)==1}else{a==1}}
 let section(c,source:none)=align(center,keep-label(source,heading(level:1,numbering:none,c)))
 let group(raw,app:false)={
  let elements=seq(raw)
  if app {
    let k=elements.position(top)
    if k!=none and k>0{let pre=elements.slice(0,k);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};elements=anchor+(elements.at(k),)+pre+elements.slice(k+1)}
  }
  let count=elements.filter(top).len()
  let ch=0
  if app and count==0{flip();section([Appendix])}
  for x in elements{
   if top(x){
    ch+=1;flip()
    let tag=if not app{[Chapter #ch]}else if count==1{[Appendix]}else{[Appendix #numbering("A",ch)]}
    if app {section([#tag: #x.body],source:x)} else {section([#upper(tag) #linebreak()#upper(x.body)],source:x)}
   }else{
    x
   }
  }
 }
 set heading(numbering:none)
 [#metadata(none)<psu-body-start>]
 group(s("body"))
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();section([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:lead,hanging-indent:36pt)
 }
 if s("appendix")!=[]{
  show figure:set figure(outlined:false)
  group(s("appendix"),app:true)
 }
 if not blind and s("biography")!=[]{
  flip();set page(numbering:none,header:none)
  align(center,heading(level:1,numbering:none,outlined:false,[VITA]))
  if name not in (none, ""){row(name)}
  s("biography")
 }
}
