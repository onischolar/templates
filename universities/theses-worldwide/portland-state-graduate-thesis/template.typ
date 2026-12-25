#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let blind=m("is_blind",d:false)
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let name=names.join(", ")
 let title=m("title")
 let form=if m("kind",d:"doctoral")=="masters"{"Thesis"}else{"Dissertation"}
 let degree=m("degree",d:if form=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"})
 let chair=if blind{""}else{m("chair")}
 let co=if blind{""}else{m("cochair")}
 let roster=if blind{()}else{
  ((if chair!=""{(chair+", Chair",)}else{()})+(if co!=""{(co+", Co-Chair",)}else{()})+m("committee").split("\n").map(str.trim).filter(x=>x not in ("",chair,co))).dedup()
 }
 let flip()=pagebreak(weak:true)
 let one(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let row(c)=block(width:100%,above:0pt,below:0pt,align(center,one(c)))
 let rows(lead,..r)={for (i,x) in r.pos().enumerate(){if i>0{v(lead)};row(x)}}
 let h1(c,listed:true,target:none)=align(center,labeled(heading(level:1,numbering:none,outlined:listed,c),target:target))
 let part(c,k)=if s(k)!=[]{h1(c);s(k);flip()}
 let folio(fmt)=context align(center,move(dy:27.4pt,box(counter(page).display(fmt))))
 set document(title:title,author:names)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set par(first-line-indent:(amount:36pt,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:1.8pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show link:set text(fill:black)
 context {
  let ttl=block(width:100%,above:0pt,below:0pt,align(center,{
   set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
   title
  }))
  let intro=rows(1.8pt,[A #lower(form) submitted in partial fulfillment of the],[requirements for the degree of])
  let deg=rows(1.8pt,degree,[in],m("major"))
  let panel=if roster.len()>0{rows(1.8pt,[#form Committee:],..roster)}else{[]}
  let h(c)=measure(c,width:468pt).height
  let fixed=h(ttl)+39.6pt+h(intro)+h(deg)+h(panel)+25.8pt
  let shrink=calc.max(0pt,(fixed+333pt - 614pt) / 4)
  ttl
  v(70.8pt - shrink);rows(15.6pt,[by],name)
  v((if form=="Thesis"{98.4pt}else{84.6pt}) - shrink);intro
  v(70.8pt - shrink);deg
  if roster.len()>0{v(70.8pt - shrink);panel}
  v(1fr)
  rows(1.8pt,[Portland State University],m("graduation_year"))
  v(15.8pt)
 }
 flip()
 if not blind and name!="" and m("copyright_year")!=""{
  v(202.5pt);row([© #m("copyright_year") #name])
  if m("copyright_note")!=""{v(15.6pt);row(m("copyright_note"))}
  flip()
 }
 set page(numbering:"i",margin:(left:1in,right:1in,top:1in,bottom:1in),footer:folio("i"),footer-descent:0pt)
 counter(page).update(1)
 part([Abstract],"abstract")
 if not blind {part([Dedication],"dedication");part([Acknowledgments],"acknowledgements")}
 let ol(sel,depth:none)={
  show outline.entry:e=>block(width:100%,above:0pt,below:9pt,breakable:false,one(e))
  outline(title:none,target:sel,depth:depth,indent:18pt)
 }
 context if query(heading.where(outlined:true)).len()>0{h1([Table of Contents],listed:false);ol(heading,depth:4);flip()}
 context{
  let t=figure.where(kind:table,outlined:true)
  let f=figure.where(kind:image,outlined:true)
  if query(t).len()>0{h1([List of Tables]);ol(t);flip()}
  if query(f).len()>0{h1([List of Figures]);ol(f);flip()}
 }
 part([List of Abbreviations and Symbols],"abbreviations")
 part([Glossary],"glossary")
 if not blind{part([Preface],"preface")}
 set page(numbering:"1",margin:(left:1in,right:1in,top:1in,bottom:1in),footer:folio("1"),footer-descent:0pt)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set block(above:27.6pt,below:27.6pt)
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,one(c)))
 show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
 show quote.where(block:true):q=>one(pad(left:36pt,q))
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
 set heading(numbering:none)
 let n=0
 for x in seq(s("body")){
  if top(x){n+=1;flip();h1([Chapter #n: #x.body],target:x.at("label",default:none))}else{x}
 }
 if s("endnotes")!=[]{flip();h1([Endnotes]);one(s("endnotes"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();h1([References]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if s("appendix")!=[]{
  show figure:set figure(outlined:false)
  let a=seq(s("appendix"))
  let total=a.filter(top).len()
  let idx=0
  if total==0{flip();h1([Appendix A])}
  let first=a.position(top)
  for (j,x) in a.enumerate(){
   if first!=none and j < first{continue}
   if top(x){
    flip();idx+=1;let prefix=if j==first{a.slice(0,j)}else{()}
    if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
    h1([Appendix #numbering("A",idx): #x.body],target:x.at("label",default:none));prefix.join()
   }else{x}
  }
 }
}
