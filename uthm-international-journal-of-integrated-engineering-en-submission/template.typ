#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let named=not meta.is_blind
 let aa=if named{meta.authors}else{()}
 let get(k)=slots.at(k,default:none)
 let field(k,d:"")=meta.at(k,default:d)
 let yes(x)=x!=none and x!="" and x!=[]
 let use(a)=a.at("affiliation_list",default:()).filter(u=>yes(u.at("name",default:"")))
 let all=aa.map(use).flatten()
 let own(a)=use(a).map(u=>u.name).dedup()
 let units=all.map(u=>u.name).dedup()
 let org(k)={
  let hit=all.find(u=>u.name==k and yes(u.at("name_en",default:"")))
  if hit==none{k}else{hit.name_en}
 }
 let kw=meta.at("keywords_list",default:())
 let navy=rgb("#2f5496")
 let journal=[International Journal of Integrated Engineering]
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"a4",margin:(x:57.6pt,top:75.6pt,bottom:57.6pt),header-ascent:24.8pt,header:context{
  let n=here().page()
  if n>1{
   let folio=move(dy:3.8pt,text(size:12pt,top-edge:12pt,bottom-edge:0pt,str(n)))
   let j=text(size:8pt,top-edge:8pt,bottom-edge:0pt,[Int. Journal of Integrated Engineering])
   let numbered=if calc.even(n){(align(left,j),align(right,folio))}else{(align(left,folio),align(right,j))}
   pad(x:5.4pt,grid(columns:(1fr,1fr),..numbered))
  }
 })
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",region:"GB")
 set par(first-line-indent:18pt,leading:1.7pt,spacing:1.7pt,justify:true)
 let p(x,above:0pt,below:0pt,sticky:false,size:10pt,weight:"regular",paint:black)=block(
  width:100%,above:above,below:below,sticky:sticky,[
   #set text(size:size,top-edge:size,bottom-edge:0pt,weight:weight,fill:paint)
   #set par(first-line-indent:0pt,justify:false)
   #x
  ]
 )
 place(top+right,dy:-33.3pt,text(size:18pt,top-edge:18pt,bottom-edge:0pt,weight:"bold",[IJIE]))
 place(top+left,dx:98pt,dy:-4.8pt,line(length:396.8pt,stroke:.5pt))
 place(top+left,dx:98pt,dy:82.1pt,line(length:396.8pt,stroke:.5pt))
 place(top+left,dy:3.2pt,dx:103.5pt,block([
  #set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
  #set par(first-line-indent:0pt,leading:1.9pt,spacing:1.9pt)
  #strong(upper(journal)) \
  ISSN: 2229-838X #h(9pt) e-ISSN: 2600-7916 \
  #move(dy:21.5pt,text(size:9pt,link("https://journal.uthm.edu.my/index.php/ijie",[journal.uthm.edu.my/index.php/ijie])))
 ]))
 v(107.5pt)
 p(meta.title,size:18pt,weight:"bold",paint:navy,below:15.3pt,sticky:true)
 if aa.len()>0{
  p(aa.map(a=>{
   let marks=own(a).map(k=>str(units.position(n=>n==k)+1))
   if a.at("corresponding",default:false){marks.push("*")}
   [#a.name#if marks.len()>0{super(marks.join(","))}]
  }).join([, ]),size:14pt,weight:"bold",below:12.6pt)
  for (i,k) in units.enumerate(){
   p(pad(left:7.8pt,grid(columns:(11.2pt,1fr),[#{i+1}],emph(org(k)))),below:2.7pt)
  }
  for a in aa.filter(a=>a.at("corresponding",default:false)){
   let mail=a.at("email",default:"")
   if yes(mail){p([\*Corresponding Author: #link("mailto:"+mail,mail)],above:10pt)}
  }
 }
 let abs=get("abstract")
 if yes(abs) or kw.len()>0{
  block(above:12pt,below:12pt,[
   #set par(first-line-indent:0pt,justify:false)
   #let pair(k,content)=block([
    #text(weight:"bold",fill:navy,k)
    #v(5pt)
    #content
   ])
   #grid(columns:(168.5pt,1fr),rows:auto,inset:(x:5.4pt,y:5.4pt),stroke:(top:.5pt,bottom:.5pt),align:top,
    if kw.len()>0{pair([Keywords],kw.join(", "))}else{[]},
    if yes(abs){pair([Abstract],abs)}else{[]})
  ])
 }
 set heading(numbering:"1.1.")
 show heading:it=>context{
  let num=if it.numbering==none{[]}else{
   let f=if it.level==1{"1."}else{"1.1"}
   [#numbering(f,..counter(heading).at(it.location())) #h(if it.level==1{2pt}else{6pt})]
  }
  let line=p(num+it.body,size:12pt,weight:"bold",paint:navy,above:12pt,below:6.1pt,sticky:true)
  if it.level==1{line}else{pad(left:18pt,line)}
 }
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[Fig.])
 set figure(gap:6pt)
 show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,[
  #strong([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}]) #emph(it.body)
 ]))
 show table:set par(first-line-indent:0pt)
 slots.body
 let statement(k,x)=if yes(x){p(k,above:10pt,below:4pt,sticky:true,size:12pt,weight:"bold",paint:navy);x}
 if named{
  if yes(get("acknowledgements")) or yes(get("funding")){
   p([Acknowledgement],above:10pt,below:4pt,sticky:true,size:12pt,weight:"bold",paint:navy)
   if yes(get("acknowledgements")){get("acknowledgements")}
   if yes(get("funding")){get("funding")}
  }
  statement([Conflict of Interest],field("conflict"))
  statement([Author Contribution],field("contributions"))
 }else{
  statement([Conflict of Interest],field("blind_conflict"))
  statement([Author Contribution],field("blind_contributions"))
 }
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  p([References],above:10pt,below:4pt,sticky:true,size:12pt,weight:"bold",paint:navy)
  manual-and-structured-bib(slots,mode:"grid",entries:slots.bib_entries,leading:1.7pt,entry-spacing:1.7pt)
 }
 if yes(get("appendix")){
  if get("appendix_labels_provided")!=true{p([Appendix],above:10pt,below:4pt,sticky:true,size:12pt,weight:"bold",paint:navy)}
  get("appendix")
 }
}
