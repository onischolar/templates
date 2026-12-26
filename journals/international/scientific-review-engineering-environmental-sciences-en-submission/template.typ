#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let authors=if meta.is_blind{()}else{meta.authors}
 let u(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
 let units=authors.map(a=>a.affiliation_list.map(u)).flatten().filter(ok).dedup()
 let member(unit)=authors.enumerate().filter(k=>unit in k.last().affiliation_list.map(u)).map(k=>str(k.first()+1)).join(", ")
 let details=g("author_details").split("\n").map(l=>l.split("|").map(a=>a.replace(regex("^\\s+|\\s+$"),""))).filter(l=>l.len()==3)
 let who(a)=details.find(x=>x.first()==a.name)
 let name(a)={let q=who(a);if q!=none and ok(q.at(1)){q.at(1)}else{a.name}}
 let orcid(a)={let q=who(a);if q!=none and ok(q.at(2)){q.at(2)}else{a.at("orcid",default:"")}}
 let row(c,n:12pt,a:left,above:0pt,below:0pt,sticky:false,j:false)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(leading:1pt,spacing:1pt,first-line-indent:0pt,justify:j)
  align(a,text(size:n,c))
 })
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:25mm,footer:context row([Page #counter(page).display("1") of #counter(page).final().first()],n:10pt,a:center))
 set par(leading:1pt,spacing:1pt,first-line-indent:0pt,justify:true)
 set math.equation(numbering:"(1)")
 show heading:hd=>{
  let h=if hd.level==1{upper(hd.body)}else if hd.level==2{strong(hd.body)}else{emph(hd.body)}
  row(h,above:12pt,below:8pt,sticky:true)
 }
 show figure:f=>{show block.where(above:.35em):set block(width:100%);f}
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):it=>context {
  let gap=text.size+par.leading
  if it.placement==none {block(above:gap,below:gap,it)}
  else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:c=>context row([#c.supplement #c.counter.display(c.numbering). #c.body],above:5pt,below:5pt,sticky:c.supplement==[Table],j:true)
 set table(stroke:.5pt,align:left+top)
 show table:set par(first-line-indent:0pt,leading:1pt,justify:false)
 show table.cell:set align(left+top)
 let article=if g("article_type")=="review"{[Review paper]}else{[Original paper]}
 row(upper(article),n:10pt,a:right,below:7pt,sticky:true)
 if authors.len()>0{
  for (i,a) in authors.enumerate(){
   let o=orcid(a)
   row([#name(a)#super(str(i+1)) #if ok(o){if o.starts-with("https://"){o}else{"https://orcid.org/"+o}}],n:10pt,below:1pt,sticky:true)
  }
  for v in units{row([#super(member(v)) #v],n:9pt,above:4pt,sticky:true)}
  if ok(g("correspondence_email")){row(g("correspondence_email"),n:9pt,above:8pt,below:10pt,sticky:true)}
 }
 else if not meta.is_blind and ok(g("correspondence_email")) {
   row(g("correspondence_email"),n:9pt,above:8pt,below:10pt,sticky:true)
 }
 row(strong(meta.title),n:14pt,above:10pt,below:13pt,sticky:true)
 if meta.keywords_list.len()>0{row([#strong[Key words:] #meta.keywords_list.join(", ")],below:8pt,sticky:true)}
 if ok(s("body")){s("body")}
 if not meta.is_blind and ok(s("acknowledgements")){
  row(strong[Acknowledgements],above:12pt,below:6pt,sticky:true)
  s("acknowledgements")
 }
 if ok(s("appendix")){s("appendix")}
 if ok(s("bibliography")){
  row([REFERENCES],above:12pt,below:8pt,sticky:true)
  render-bib(s("bibliography"),size:12pt,leading:1pt,hanging-indent:.5in,entry-spacing:1pt)
 }
 if ok(s("abstract")){
  row(strong[Summary],above:14pt,below:5pt,sticky:true)
  row([#strong(meta.title). #s("abstract")],j:true)
 }
}
