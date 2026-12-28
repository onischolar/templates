
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"us-letter",margin:(x:42.5pt,top:76pt,bottom:42.5pt),header-ascent:20pt,header:context{
  align(if here().page()==1{right}else{left},text(font:("Aptos",)+latin-sans,size:10pt,top-edge:10pt,bottom-edge:0pt,weight:"bold",[Civil and Environmental Engineering]))
 })
 set text(font:("Aptos",)+latin-sans,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en",region:"GB")
 set par(first-line-indent:(amount:36pt,all:true),leading:5.65pt,spacing:15.65pt,justify:true)
 let p(x,above:0pt,below:0pt,sticky:false,size:10pt,weight:"regular")=block(
  width:100%,above:above,below:below,sticky:sticky,[
   #set text(size:size,top-edge:size,bottom-edge:0pt,weight:weight)
   #set par(first-line-indent:0pt,justify:false)
   #x
  ]
 )
 v(12pt)
 p(meta.title,size:18pt,weight:"bold",below:19.7pt,sticky:true)
 if aa.len()>0{
  p(aa.map(a=>{
   let marks=own(a).map(k=>str(units.position(n=>n==k)+1))
   if a.at("corresponding",default:false){marks.push("*")}
   [#a.name#if marks.len()>0{super(marks.join(","))}]
  }).join([, ]),size:12pt,below:16.6pt)
  for (i,k) in units.enumerate(){p([#super(str(i+1)) #org(k)],below:8.7pt)}
  for a in aa.filter(a=>a.at("corresponding",default:false)){
   let mail=a.at("email",default:"")
   if yes(mail){p([\*corresponding author: #link("mailto:"+mail,mail)],below:8.7pt)}
  }
 }
 if yes(get("abstract")){
  p([Abstract],size:12pt,weight:"bold",above:10pt,sticky:true)
  block([#set par(first-line-indent:0pt,leading:3.7pt,spacing:3.7pt);#get("abstract")])
 }
 if kw.len()>0{p([Keywords],size:12pt,weight:"bold",above:10pt,sticky:true);p(kw.join("; "))}
 set heading(numbering:"1.1.")
 show heading:it=>context{
  let v=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(8pt)]}
  p(pad(left:if it.level==1{0pt}else{18pt},v+it.body),above:15.65pt,below:16.7pt,sticky:true,weight:"bold",size:12pt)
 }
 set figure(gap:6pt)
 show figure.where(kind:image):f=>{
  show grid:g=>block(breakable:false,sticky:true,g)
  f
 }
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,text(size:9pt,top-edge:9pt,bottom-edge:0pt,[
  #strong([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}:]) #it.body
 ])))
 show table:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt)
 slots.body
 let statement(k,x)=if yes(x){p(k,weight:"bold",size:12pt,above:10pt,sticky:true);x}
 if named{
  if yes(get("acknowledgements")) or yes(get("funding")){
   p([Acknowledgements],weight:"bold",size:12pt,above:10pt,sticky:true)
   if yes(get("acknowledgements")){get("acknowledgements")}
   if yes(get("funding")){get("funding")}
  }
  statement([Author Contributions],field("contributions"))
  statement([Competing Interests],field("conflict"))
 }
 statement([Data Availability Statement],field(if named{"data_availability"}else{"blind_data_availability"}))
 statement([Ethics statement],field(if named{"ethics"}else{"blind_ethics"}))
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  p([References],size:12pt,weight:"bold",above:10pt,sticky:true)
  ({render-bib(slots.at("bib_manual", default: none), hanging-indent:24.1pt, leading:3.6pt, entry-spacing:3.6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:24.1pt,leading:3.6pt,entry-spacing:3.6pt)}})
 }
 if yes(get("appendix")){
  if get("appendix_labels_provided")!=true{p([Appendix],size:12pt,weight:"bold",above:10pt,sticky:true)}
  get("appendix")
 }
}
