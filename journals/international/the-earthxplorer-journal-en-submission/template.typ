#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let authors=if meta.is_blind{()}else{meta.authors}
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let nums(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
 let row(v,n:9pt,a:left,above:0pt,below:0pt,sticky:false,j:false)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(justify:j,first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
   align(a,text(size:n,top-edge:1em,bottom-edge:0pt,v))
 })
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",columns:2,margin:(left:25mm,right:19mm,top:20mm,bottom:25mm),header:none,footer:none)
 set columns(gutter:12.2pt)
 set text(font:latin-serif,size:9pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set par(justify:true,first-line-indent:0pt,leading:1.2pt,spacing:1.3pt)
 place(top+center,scope:"parent",float:true,clearance:5pt,block(width:100%,{
 block(width:100%,height:84pt,below:5pt,sticky:true,{
   place(top+left,dx:5pt,dy:1pt,image("exj-masthead.png",width:100pt,alt:"The EarthXplorer Journal emblem"))
   place(top+center,dy:9pt,[
     #row(strong[EarthXplorer Journal],n:16pt,a:center,below:4pt)
     #row([E-ISSN 3164-5275],n:8pt,a:center)
   ])
   place(bottom+left,line(length:100%,stroke:.75pt))
 })
 let choice=g("article_type")
 row(strong(if choice=="review"{[REVIEW ARTICLE]}else{[RESEARCH ARTICLE]}),n:12pt,a:right,below:5pt,sticky:true)
 row(strong(meta.title),n:16pt,a:center,below:12pt,sticky:true)
 if authors.len()>0{
   row(authors.map(a=>{
     let is-contact=(ok(g("corresponding")) and g("corresponding")==a.name) or a.at("corresponding",default:false)
     let mark=nums(a)+if is-contact{"*"}else{""}
     [#a.name#if ok(mark){super(mark)}]
   }).join([, ]),n:12pt,a:center,above:6pt,below:7pt,sticky:true)
   for (i,u) in units.enumerate(){row(emph([#super(str(i+1)) #u]),n:7pt,a:center,below:2pt)}
   if ok(g("email")){row([*Corresponding author:* #g("email")],n:7pt,above:6pt)}
   if ok(g("phone")){row([Tel.: #g("phone")],n:7pt)}
 }
 if ok(s("abstract")){
   show footnote: f => [(#f.body)]
   row(strong[Abstract],n:8pt,above:8pt,below:6pt,sticky:true)
   row(s("abstract"),n:8pt,j:true)
 }
 let kw=meta.at("keywords_list",default:())
 if kw.len()>0 {row([*Keywords:* #emph(kw.join(", "))],n:8pt,above:6pt,below:9pt)}
 }))
 let gutter=12.2pt
 let col-width=(210mm-25mm-19mm-gutter)/2
 {
   set heading(numbering:"1.1")
   show heading: h=>context{
     let n=if h.numbering==none{[]}else{counter(heading).display(h.numbering)}
     row(strong(if n==[]{h.body}else{[#n #h.body]}),n:if h.level==1{9pt}else{8pt},
       above:6pt,below:if h.level==1{6pt}else{0pt},sticky:true)
   }
   set math.equation(numbering:"(1)",number-align:right)
   show math.equation.where(block:true):set align(left)
   set figure(numbering:"1")
   show figure.where(kind:table):set figure.caption(position:top)
   show figure.where(kind:table,scope:"parent"):set figure(placement:top)
   show figure.where(kind:image):set figure.caption(position:bottom)
   show figure.where(kind:image):set figure(supplement:[Fig.])
   show figure.where(kind:image):set block(above:10.2pt,below:10.2pt)
   show figure.where(kind:image): f=>context{
     let gap=text.size+par.leading
     if measure(f.body).width>col-width+2pt {
       place(top+center,float:true,scope:"parent",clearance:gap,f)
     }else if f.placement==none{f}
     else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
   }
   show figure.caption:c=>context row([#c.supplement #c.counter.display(c.numbering). #c.body],
     n:if c.kind==table{8pt}else{7pt},a:if c.kind==table{left}else{center},
     above:if c.kind==table{10pt}else{2pt},below:4pt,sticky:c.kind==table)
   show table.cell:set text(size:8pt)
   show table.cell:set align(left+top)
   show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.1pt)
   show table:set table(inset:3pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
   if ok(s("body")){{set par(first-line-indent:(amount:14.2pt,all:true));s("body")};place.flush()}
   if not meta.is_blind and ok(s("acknowledgements")){heading(level:1,numbering:none)[Acknowledgments];s("acknowledgements")}
   if ok(s("appendix")){{set par(first-line-indent:(amount:14.2pt,all:true));s("appendix")};place.flush()}
   if ok(s("bibliography")){
     heading(level:1,numbering:none)[References]
     show link: it=>it.body
     render-bib(s("bibliography"),size:9pt,leading:1.2pt,entry-spacing:1.3pt,hanging-indent:10pt)
   }
 }
}
