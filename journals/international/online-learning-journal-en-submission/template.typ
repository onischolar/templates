#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let blind=meta.at("is_blind",default:false)
 let note-id(n)=label("olj-note-"+str(n))
 let transform(c, ns)={
   if c==none {([],ns)} else if c.func()==footnote {
     let idx=ns.position(x=>repr(x)==repr(c.body))
     if idx==none{ns.push(c.body);idx=ns.len() - 1}
     (super(link(note-id(idx+1),str(idx+1))),ns)
   }else if c.func()==[].func(){
     let result=()
     for child in c.children {
       let (v, updated)=transform(child,ns)
       ns=updated
       result.push(v)
     }
     (if result.len()==0 {[]} else {result.join()},ns)
   }else if c.func() in (strong,emph,underline,strike){
     let (v,new)=transform(c.body,ns)
     (c.func()(v),new)
   }else{(c,ns)}
 }
 let notes=()
 let converted=(:)
 for k in ("abstract","body","acknowledgements","ethics","ethics-review","funding","funding-review","genai-disclosure","conflicts","conflicts-review","data-availability","data-availability-review","appendix"){
   let hidden=blind and k in ("acknowledgements","ethics","funding","conflicts","data-availability")
   let unused=not blind and k.ends-with("-review")
   if not hidden and not unused{
     let value=slots.at(k,default:[])
     if not blind and k in ("ethics","funding","conflicts","data-availability") and value in (none,[],[ ],""){
       value=slots.at(k+"-review",default:[])
     }
     let (c,updated)=transform(value,notes)
     converted.insert(k,c)
     notes=updated
   }
 }
 let s(k)={let c=converted.at(k,default:slots.at(k,default:[]));if c==none {[]}else{c}}
 let authors=if blind {()} else {meta.at("authors",default:())}
 let lead=1.8pt
 let after=lead+12pt
 let flat(c)={set par(first-line-indent:0pt,justify:false);c}
 let single(c)={set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead);c}
 let pg()=pagebreak(weak:true)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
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
 s("body")
 let dec=(("acknowledgements",[Acknowledgments]),("ethics",[Ethics Statement]),("funding",[Funding Statement]),("genai-disclosure",[AI Use Statement]),("conflicts",[Conflicts of Interest Statement]),("data-availability",[Data Availability Statement]))
 let declared=dec.map(((k,t))=>{
    let key=if not blind or k=="genai-disclosure"{k}else if k=="acknowledgements"{""}else{k+"-review"}
    (t,s(key))
 }).filter(p=>p.last()!=[])
 if declared.len()>0{
   head([Declarations])
   for (t,c) in declared {head(t,level:2);flat(c)}
 }
 if notes.len()>0{
   head([Notes])
   for (i,n) in notes.enumerate(){
     block(width:100%,above:lead,below:12pt,flat([#metadata(i+1)#note-id(i+1)#(i+1). #n]))
   }
 }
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
}
