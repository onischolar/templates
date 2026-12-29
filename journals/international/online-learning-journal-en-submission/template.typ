#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let blind=meta.at("is_blind",default:false)
 let s(k)={let c=slots.at(k,default:[]);if c==none {[]}else{c}}
 let has(c)=c not in (none,"",[],[ ],())
 let mode=meta.at("document_part",default:"main")
 let endnote-counter=counter("olj-endnote")
 set footnote.entry(separator:none)
 show footnote.entry:e=>context{if not query(<olj-endnote>).any(m=>m.value.origin==e.note.location()){e}}
 show footnote:it=>context{
   endnote-counter.step()
   context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<olj-endnote>#link(label("olj-endnote-"+str(i)),super(str(i)))]}
 }
 let authors=if blind {()} else {meta.at("authors",default:())}
 let lead=1.8pt
 let after=lead+12pt
 let flat(c)={set par(first-line-indent:0pt,justify:false);c}
 let single(c)={set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead);c}
 let pg()=pagebreak(weak:true)
 set document(title:meta.title,author:authors.map(a=>a.name))
 let short=meta.at("short_title",default:"")
 let running=if has(short){short}else{let words=meta.title.split(" ");let combined="";for w in words{if (combined+" "+w).len()<=50{combined=if combined==""{w}else{combined+" "+w}}};combined}
 set page(paper:"us-letter",margin:1in,header:context{grid(columns:(1fr,auto),gutter:10pt,text(size:10pt,upper(running)),counter(page).display())},footer:none)
 set text(font:latin-serif,lang:"en",region:"US",fill:black,size:12pt,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:after,justify:false)
 show link:set text(fill:black)
 set heading(numbering:none)
 show heading:it=>block(width:100%,above:12pt,below:12pt,sticky:true,flat(align(if it.level==1{center}else{left},text(size:if it.level==1{16pt}else{12pt},weight:"bold",style:if it.level==3{"italic"}else{"normal"},it.body))))
 let head(t,level:1)=heading(level:level,numbering:none,t)
 let ptitle(c)=block(width:100%,above:0pt,below:12pt,sticky:true,align(center,{
   set text(size:16pt,weight:"bold")
   set par(first-line-indent:0pt,leading:20.8pt,spacing:20.8pt)
   c
 }))
 let endnotes()=context{
   let entries=query(<olj-endnote>).map(e=>e.value)
   if entries.len()>0{
     head([Notes])
     for e in entries{block(width:100%,above:lead,below:12pt,flat([#metadata(none)#label("olj-endnote-"+str(e.index))#(e.index). #e.body]))}
   }
 }
 ptitle(meta.title)
 if authors.len()>0{
   let lab(u)={let en=u.at("name_en",default:"");if en!="" and en!=none {en}else{u.at("name",default:"")}}
   let groups=()
   for a in authors {
     let units=a.at("affiliation_list",default:()).map(lab).filter(u=>u!="" and u!=none).dedup()
     if groups.len()>0 and groups.last().units==units {
       let g=groups.pop()
       g.names.push(a.name)
       groups.push(g)
     }else{groups.push((names:(a.name,),units:units))}
   }
   for g in groups {
     let names=if g.names.len()==1 {g.names.first()} else if g.names.len()==2 {g.names.first()+" and "+g.names.last()} else {g.names.slice(0,g.names.len() - 1).join(", ")+", and "+g.names.last()}
     block(width:100%,above:0pt,below:12pt,align(left,{
       set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
       names
       if g.units.len()>0 {linebreak();g.units.join(linebreak())}
     }))
   }
 }
 if mode=="title"{
   if not blind{s("contact-details");if has(s("author-contributions")){head([Author Contributions]);s("author-contributions")}}
   endnotes();return
 }
 if mode=="supplement"{head([Supplementary Materials]);s("supplement");endnotes();return}
 if s("abstract")!=[]{
   set text(size:10.5pt)
   set par(first-line-indent:0pt,leading:1.6pt,spacing:1.6pt)
   block(width:100%,above:0pt,below:1.6pt,sticky:true,strong[Abstract])
   s("abstract")
 }
 let k=meta.at("keywords_list",default:())
 if k.len()>0{block(width:100%,above:8pt,below:12pt,single(text(size:10.5pt,[_Keywords:_ #k.join("; ")]))) }
 set figure(gap:6pt)
 set figure.caption(position:top,separator:[])
 show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,{
   set text(size:12pt)
   set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
   strong([#it.supplement #context it.counter.display(it.numbering)])
   linebreak()
   emph(it.body)
 }))
 show figure: f=>{
   show block.where(above:.35em): b=>{set text(size:10pt / .85);block(width:100%,above:4.12pt,align(left,b.body))}
   f
 }
 show figure.where(kind:image): f=>context{
   if f.placement==none{set block(above:12pt, below:12pt);f}
   else{set place(clearance:calc.max(12pt,place.clearance.to-absolute()));f}
 }
 show figure.where(kind:table):set block(above:12pt,below:12pt,breakable:true)
 set table(align:left+top,inset:(x:5pt,y:3pt),stroke:(_,y)=>(top:if y==0{.8pt}else{none},bottom:if y==0{.5pt}else{none}))
 show table:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
 show table:it=>align(center,block(breakable:true,stroke:(bottom:.8pt),it))
 s("body");s("figures");s("tables")
 let dec=(("acknowledgements",[Acknowledgments]),("ethics",[Ethics Statement]),("funding",[Funding Statement]),("genai-disclosure",[AI Use Statement]),("conflicts",[Conflicts of Interest Statement]),("data-availability",[Data Availability Statement]))
 let declared=dec.map(((k,t))=>{
     let key=if not blind{k}else if k=="acknowledgements"{""}else{k+"-review"}
    let value=if not blind and not has(s(key)) and k!="acknowledgements"{s(k+"-review")}else{s(key)}
    (t,value,k)
 }).filter(p=>p.at(2)!="acknowledgements" or has(p.at(1)))
 if declared.len()>0{
   head([Declarations])
   for (t,c,k) in declared {head(t,level:2);if has(c){flat(c)}else{flat([Not provided])}}
 }
 endnotes()
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   pg();head([References]);render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:after,hanging-indent:.5in)
 }
 if s("appendix")!=[]{
   pg()
   let x=s("appendix")
   let nodes=if x.func()==[].func(){x.children}else{(x,)}
   if not nodes.any(v=>v.func()==heading and v.depth==1){head([Appendix A])}
   show heading.where(level:1): it=>{pg();it}
   x
 }
 if has(s("supplement")){
   if mode=="complete"{pg();head([Supplementary Materials]);s("supplement")}else{block(width:100%,above:12pt,[Supplementary materials are submitted separately.])}
 }
 if mode=="complete" and not blind{if has(s("contact-details")){head([Contact Details]);s("contact-details")};if has(s("author-contributions")){head([Author Contributions]);s("author-contributions")}}
}
