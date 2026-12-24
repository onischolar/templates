#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let named=not meta.is_blind and g("output")!="manuscript"
 let cover=named and g("output")=="title-page"
 let authors=if named{meta.authors}else{()}
 let name="Journal of Engineering and Applied Technology"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let codes(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
 let row(v,n:11pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:1.65pt)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
   align(a,text(size:n,v))
 })
 let url="https://journal.uny.ac.id/index.php/jeatech"
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(left:70.9pt,right:68.2pt,top:70.9pt,bottom:70.9pt),
   header-ascent:11pt,footer-descent:12pt,header:context{
     if here().page()==1{
       place(top+left,dy:24pt,block(width:100%,{
         row([#strong(name) #h(1fr) Online ISSN 2716-2265],n:9.5pt,below:3pt)
         row([Printed ISSN 2716-2257],a:right,n:9pt,below:5pt)
         rect(width:100%,height:6pt,stroke:none,fill:gradient.linear(rgb("#ed7d31"),white))
       }))
     }else{
       row(emph(name),n:9pt,below:3pt)
       rect(width:100%,height:6pt,stroke:none,fill:gradient.linear(white,rgb("#f4b083")))
     }
   },footer:context{
     rect(width:100%,height:6pt,stroke:none,fill:gradient.linear(white,rgb("#f4b083")))
     if here().page()==1{row([#link("mailto:jeatech@uny.ac.id","jeatech@uny.ac.id") #h(1fr) #link(url)[JEATech] #h(8pt) #counter(page).display()],n:9pt)}else{row(counter(page).display(),a:right,n:9pt)}
   })
 set par(justify:true,first-line-indent:(amount:18pt,all:true),leading:1.65pt,spacing:1.65pt)
 v(34pt)
 row(strong(meta.title),n:17pt,below:9pt,sticky:true)
 if authors.len()>0{
   row(authors.map(a=>{
     let c=(ok(g("corresponding")) and a.name==g("corresponding")) or a.at("corresponding",default:false)
     let m=codes(a)+if c{"*"}else{""}
     [#a.name#if ok(m){super(m)}]
   }).join([, ]),n:11pt,below:6pt,sticky:true)
   for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],n:9pt,below:2pt)}
   if ok(g("email")){row([*E-mail:* #link("mailto:"+g("email"),g("email"))],n:9pt,above:4pt,below:6pt)}
   if cover{
     for a in authors{
       let email=a.at("email",default:"")
       let id=a.at("orcid",default:"")
       if ok(email) or ok(id){row([#a.name #if ok(email){[| #email]} #if ok(id){[| ORCID: #id]}],n:9pt,below:3pt)}
     }
     if ok(g("contacts")){row(g("contacts"),n:9pt,below:3pt)}
   }
 }
 let decl(label,v)=if ok(v){row(strong(label),above:8pt,below:4pt,sticky:true);v}
 let statements()={
   decl("Acknowledgment",s("acknowledgements"))
   decl("Author Contributions",g("contributions"))
   decl("Funding",g("funding"))
   decl("Conflict of Interest",g("conflict"))
   decl("Ethics Approval and Informed Consent",g("ethics"))
   decl("Data Availability",g("availability"))
   decl("Declaration of Generative AI Use",g("ai"))
 }
 if cover {statements()}
 else{
   let a=s("abstract")
   let kw=meta.at("keywords_list",default:())
   if ok(a) or kw.len()>0{
     let history={
       row(strong[Article history],n:8pt,a:right,below:3pt)
       row([Received #linebreak() Revised #linebreak() Accepted],n:8pt,a:right,below:8pt)
       if kw.len()>0 {row(strong[Keywords],n:8pt,a:right,below:3pt);row(kw.join(linebreak()),n:8pt,a:right)}
     }
     block(width:100%,above:6pt,below:8pt,{
       table(columns:(7038fr,1966fr),align:left+top,inset:5pt,stroke:none,fill:(x,y)=>if x==0 and y==1{rgb("#f2f2f2")}else{none},
         table.hline(stroke:.65pt),table.header(row(strong[ABSTRACT],a:center),row(strong[ARTICLE INFO],a:center)),
         table.hline(stroke:.45pt),if ok(a){row(a,n:10pt,j:true,lead:1.5pt)}else{[]},history,table.hline(stroke:.55pt))
     })
   }
   set heading(numbering:"1.1.")
   show heading:h=>context{
     let n=if h.numbering==none{[]}else{counter(heading).display(h.numbering)}
     let label=if h.level<=2{strong(h.body)}else{emph(h.body)}
     row(if n==[]{label}else{[#n #label]},above:7pt,below:5pt,sticky:true)
   }
   set math.equation(numbering:"(1)",number-align:right)
   set figure(numbering:"1")
   show figure.where(kind:table):set figure.caption(position:top)
   show figure.where(kind:image):set figure.caption(position:bottom)
   show figure.where(kind:image):set block(above:12pt,below:12pt)
   show figure.caption:c=>context row([#c.supplement #c.counter.display(c.numbering). #c.body],n:10pt,a:center,above:4pt,below:5pt,sticky:c.kind==table)
   show table.cell:set align(left+top)
   show table.cell:set text(size:10pt)
   show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
   show table.cell.where(y:0):set align(center+top)
   show table:set table(inset:4pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
   if ok(s("body")){s("body")}
   if named{statements()}
   if slots.at("bibliography",default:none) not in (none,[],[ ]){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt)}
   if ok(s("appendix")){s("appendix")}
 }
}
