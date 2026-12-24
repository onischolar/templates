#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let j="ACTA ILOCANDIA: The DMMMSU Science and Innovative Technology Journal"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let nums(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
 let row(v,n:12pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:2pt)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
   align(a,text(size:n,top-edge:1em,bottom-edge:0pt,v))
 })
 let running=g("running_title")
 let running-author=if blind{""}else{g("running_author")}
 let nameline=if ok(running-author){[#running-author #if ok(running) [– #running]]}else{running}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:1in,header-ascent:17pt,footer-descent:25pt,
   header:context {
     if here().page()==1 {
       place(top+left,dx:-38.25pt,dy:30pt,image("acta-mark.png",width:51pt,alt:"ACTA ILOCANDIA journal emblem"))
       place(top+left,dx:21.75pt,dy:33pt,block(width:435.75pt,{
         row(strong(j),n:12pt,below:3pt)
         row([P-ISSN 0119-2035 #h(1fr) E-ISSN 3028-1903],n:10pt,below:5pt)
       }))
     }else if ok(nameline){
       row(emph(nameline),n:11pt,below:2pt)
       line(length:100%,stroke:.5pt)
     }
   },
   footer:context row([#text(size:9pt,[ACTA ILOCANDIA]) #h(1fr) Page #counter(page).display()],n:10pt))
 set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:12pt)
 v(15pt)
 block(width:179pt,height:28pt,fill:if g("article_type")=="review"{rgb("#ff9900")}else{rgb("#9cc2e5")},inset:(left:5pt,top:4pt),above:0pt,below:14pt,sticky:true, text(size:14pt,weight:"bold",if g("article_type")=="review"{[Review Article]}else{[Research Article]}))
 row(strong(meta.title),n:16pt,a:center,below:10pt,sticky:true)
 if authors.len()>0{
   row(authors.map(a=>{
     let is-contact=(ok(g("corresponding")) and a.name==g("corresponding")) or a.at("corresponding",default:false)
     let mark=nums(a)+if is-contact{"*"}else{""}
     [#upper(a.name)#if ok(mark){super(mark)}]
   }).join([, ]),n:10pt,a:center,below:8pt,sticky:true)
   for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],n:9pt,a:center,below:3pt)}
 }
 let kw=meta.at("keywords_list",default:())
 if ok(s("abstract")) or kw.len()>0{
   let info={
     row(strong[Article history:],below:4pt,sticky:true)
     row([Submitted],below:3pt)
     row([Revised],below:3pt)
     row([Accepted],below:9pt)
     if authors.len()>0 and ok(g("email")){
       row(strong[Corresponding author:],below:3pt,sticky:true)
       row(link("mailto:"+g("email"),g("email")),n:10pt,below:9pt)
     }
     if kw.len()>0 {
       row(strong[Keywords],below:4pt,sticky:true)
       row(kw.join(", "),j:false)
     }
   }
   let abs={
     if ok(s("abstract")) {
       row(strong[ABSTRACT],a:center,below:6pt,sticky:true)
       row(s("abstract"),j:true)
     }
   }
   block(width:100%,above:8pt,below:8pt,{
     table(columns:(2830fr,709fr,5477fr),stroke:none,inset:5pt,align:left+top,
       table.hline(stroke:.65pt),info,[],abs,table.hline(stroke:.65pt))
   })
 }
 set heading(numbering:none)
 show heading: h=>row(strong(h.body),a:if h.level==1{center}else{left},above:11pt,below:7pt,sticky:true)
 set figure(numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):it=>context {
   let gap=text.size+par.leading
   if it.placement==none {set block(above:gap, below:gap);it}
   else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 show figure.caption: c=>context row([*#c.supplement #c.counter.display(c.numbering).* #c.body],
   below:5pt,sticky:c.kind==table)
 show table.cell:set align(left+top)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt)
 show table.cell.where(y:0):set align(center+top)
 show table:set table(inset:5pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
 if ok(s("body")){s("body")}
 if not blind and ok(s("acknowledgements")){heading(level:1)[Acknowledgment];s("acknowledgements")}
 let conflict=if blind{g("blind_conflict")}else{g("conflict")}
 if ok(conflict){heading(level:1)[Statement of Conflict of Interest];conflict}
 if ok(s("bibliography")){heading(level:1)[References];render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:.5in,entry-spacing:12pt)}
 if ok(s("appendix")){s("appendix")}
}
