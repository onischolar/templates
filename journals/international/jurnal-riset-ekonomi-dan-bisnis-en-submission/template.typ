#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k, default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let authors=if meta.is_blind{()}else{meta.authors}
 let j="Jurnal Riset Ekonomi dan Bisnis"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let nums(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
 let title=if ok(meta.at("title_en",default:"")){meta.title_en}else{meta.title}
 let row(v,a:left,n:12pt,above:0pt,below:0pt,sticky:false,j:false,lead:2pt)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
   align(a,text(size:n,v))
 })
 let abstract-pane(label,abs,kws,info:false)=block(width:100%,above:4pt,below:5pt,{
   let left-pane = {
     if info {row(strong[Article Info],n:12pt,below:5pt,sticky:true);row(strong[Article History:],n:8pt,below:5pt)}
     if ok(kws){row([*Keywords:* #kws],n:8pt,below:4pt)}
   }
   let right-pane={
     row(strong(label),n:12pt,below:7pt,sticky:true)
     if ok(abs){row(abs,n:9pt,j:true,lead:1.3pt)}
   }
   table(columns:(99pt,1fr),inset:(x:4pt,y:4pt),stroke:none,align:left+top,
         table.hline(stroke:.5pt),left-pane,right-pane,table.hline(stroke:.5pt))
 })
 set document(title:title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:85.05pt,footer-descent:42pt,footer:context if here().page()>1{align(right,text(size:10pt,counter(page).display()))})
 set par(first-line-indent:0pt,justify:true,leading:1.8pt,spacing:6pt)
 block(width:100%,above:0pt,below:12pt,sticky:true,{
   block(width:100%,height:65pt,{
     place(top+left,dy:-22.5pt,line(length:100%,stroke:.6pt))
     place(top+left,dx:12pt,dy:-4pt,image("usm-mark.png",width:50.25pt,height:57pt,alt:"Universitas Semarang"))
     place(top+right,dx:8pt,dy:-14pt,image("journal-mark.jpg",width:80.5pt,height:84.5pt,alt:"Jurnal Ilmiah Universitas Semarang"))
     v(5pt)
     row(strong(j),a:center,n:16pt,below:5pt)
     row([ISSN 1979-4800 #h(4pt) E-ISSN 2580-8451],a:center,n:10pt)
   })
   line(length:100%,stroke:.6pt)
 })
 pad(right:-22pt,{
   row(strong(upper(title)),a:center,n:14pt,below:8pt,sticky:true)
   if authors.len()>0{
     row(strong(authors.map(a=>{
       let is-contact=(ok(g("corresponding")) and g("corresponding")==a.name) or a.at("corresponding",default:false)
       let mark=nums(a)+if is-contact{"*"}else{""}
       [#a.name#if ok(mark){super(mark)}]
     }).join([, ])),a:center,n:12pt,below:5pt,sticky:true)
     for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],a:center,n:10pt,below:3pt,sticky:true)}
     if ok(g("email")){row(link("mailto:"+g("email"),g("email")),a:center,n:10pt,below:6pt)}
   }
   // Both English abstract inputs are retained for existing manuscripts.
   let canonical=s("abstract")
   let legacy=s("abstract-en")
   let en-abs=if ok(canonical) and ok(legacy) and canonical!=legacy {canonical+[ ]+legacy} else if ok(canonical){canonical}else{legacy}
   let kw=meta.at("keywords_en_list",default:())
   if kw.len()==0{kw=meta.at("keywords_list",default:())}
   if ok(en-abs) or kw.len()>0 {abstract-pane([Abstract],en-abs,kw.sorted(key:lower).join("; "),info:true)}
   if ok(g("title_id")){row(strong(upper(g("title_id"))),a:center,n:14pt,above:8pt,below:4pt,sticky:true)}
   if ok(g("abstract_id")) or ok(g("keywords_id")){abstract-pane([Abstrak],text(lang:"id",g("abstract_id")),g("keywords_id").split(regex("\s*;\s*")).filter(v=>v!="").sorted(key:lower).join("; "))}
   if authors.len()>0 and ok(g("email")){row([*Correspondence email address:* #g("email")],n:8pt,above:6pt,below:11pt)}
 })
 set heading(numbering:none)
 show heading: h=>row(if h.level==1{strong(upper(h.body))}else{strong(h.body)},above:10pt,below:4pt,sticky:true)
 set figure(numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):it=>context {
   let gap=text.size+par.leading
   if it.placement==none {block(above:gap,below:gap,it)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 show figure.caption: c=>context{
   row(strong([#c.supplement #c.counter.display(c.numbering)]),a:center,sticky:true,below:2pt)
   row(strong(c.body),a:center,sticky:c.kind==table,below:4pt)
 }
 show table.cell:set align(left+top)
 show table.cell:set par(first-line-indent:0pt,leading:2pt,justify:false)
 show table.cell.where(y:0):set align(center+top)
 show table:set table(stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:4pt)
 show figure:f=>{
  show block.where(above:.35em):b=>{
   set text(size:12pt)
   block(width:100%,above:3pt,below:8pt,b.body)
  }
  f
 }
 if ok(s("body")){s("body")}
 let decl(label,value)=if ok(value){heading(level:1)[#label];value}
 decl("Conflict of Interest Statement",if meta.is_blind{g("blind_conflict")}else{g("conflict")})
 if not meta.is_blind{
   decl("Funding Information",g("funding"))
   decl("Acknowledgments",s("acknowledgements"))
 }
 decl("Generative Artificial Intelligence Use Statement",if meta.is_blind{g("blind_ai")}else{g("ai")})
 if ok(s("bibliography")){heading(level:1)[Bibliography];render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:.5in,entry-spacing:6pt)}
 if ok(s("appendix")){s("appendix")}
}
