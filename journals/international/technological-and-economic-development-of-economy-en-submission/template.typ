#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let blind=meta.is_blind
 let filled(x)=x!=none and x!="" and x!=[]
 let get(k)=slots.at(k,default:none)
 let field(k)=meta.at(k,default:"")
 let title=meta.at("title",default:"")
 let selected-file=field("document")
  let mode=selected-file
 let cover=not blind
 let main=mode!="title-page"
 let aa=if cover {meta.authors}else{()}
 set document(title:title,author:aa.map(a=>a.name))
 set page(width:481.95pt,height:680.4pt,margin:56.7pt)
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set list(marker:[–])
 set par(justify:true,leading:1.55pt,spacing:1.55pt,first-line-indent:14.2pt)
 let tx=align(center,[#set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);#text(size:12pt,top-edge:12pt,weight:"bold",upper(title))])
 if main {v(54.4pt)}
 let head(x)=block(sticky:true,above:12pt,below:6pt,text(size:11pt,weight:"bold",x))
 let info(label,x)=if filled(x) {head(label);x}
 let abstract-and-keywords()={
  let short(label,x)=if filled(x) {
   block(above:3pt,below:0pt,width:100%,inset:(x:14.2pt),[
    #set text(size:9pt,top-edge:9pt)
    #set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    #strong(label) #x
   ])
  }
  short([Abstract.],get("abstract"))
  let keys=meta.at("keywords_list",default:())
  if keys.len()>0 {short([Keywords:],keys.join(", "))}
 }
 let declarations()={
  info([Acknowledgements],get("acknowledgements"))
  info([Funding],get("funding"))
  info([Author contributions],get("contributors"))
  info([Disclosure statement],get("declaration"))
 }
 if cover {
  let aff(a)=a.at("affiliation_list",default:()).filter(u=>filled(u.at("name",default:"")))
  let by-name(a)=aff(a).map(u=>u.name).dedup()
  let all=aa.map(aff).flatten()
  let ids=aa.map(by-name).flatten().dedup()
  let display(k)={
   let u=all.find(x=>x.name==k and filled(x.at("name_en",default:"")))
   if u==none {k}else{u.name_en}
  }
  let corr(a)=a.at("corresponding",default:false)
  block(below:12pt,tx)
  if aa.len()>0 {
   block(below:6pt,align(center,text(size:11pt,aa.map(a=>{
    let nums=by-name(a).map(k=>str(ids.position(x=>x==k)+1))
    let marks=if corr(a){nums+("*",)}else{nums}
    [#a.name#if marks.len()>0 {super(marks.join(","))}]
   }).join([, ]))))
  }
  for (i,k) in ids.enumerate() {block(below:0pt,align(center,text(size:9.5pt,style:"italic",[#super(str(i+1))#display(k)])))}
  for a in aa {
   let m=a.at("email",default:"")
   let o=a.at("orcid",default:"")
   let co=corr(a)
   let inferred=by-name(a).map(display).join("; ")
   let address=field("correspondence_address")
   if filled(m) or filled(o) or co {
    block(above:0pt,align(center,text(size:10pt,style:"italic",[
     #if co {[Corresponding author: ]}#a.name
     #if filled(m) {[, #link("mailto:"+m,m)]}
     #if filled(o) {
      let url=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
      [, #link(url,url)]
     }
     #if co and filled(address) and address!=inferred {[, #address]}
    ])))
   }
  }
  if filled(field("current_affiliation_note")) {footnote(field("current_affiliation_note"))}
  if not main {abstract-and-keywords();declarations()}
 }
 if not main and not cover {block(below:12pt,tx);abstract-and-keywords()}
 if main {
  if not cover {block(below:12pt,tx)}
  abstract-and-keywords()
  set heading(numbering:"1.1.",supplement:[Section])
  let section-count=counter("tede-numbered-headings")
  show heading:it=>context {
   let x=lower(it.body.fields().at("text",default:""))
   let plain=("introduction","conclusion","conclusions","references").contains(x) and it.level==1
   let counted=not plain and it.level==1 and it.numbering!=none
   if counted {section-count.step()}
   let count=section-count.get().first()+if counted {1}else{0}
   let no=if it.numbering==none or plain or count < 1 {[]}else{
    let v=counter(heading).at(it.location())
    numbering(it.numbering,count,..v.slice(1))+[ ]
   }
   let sz=(11pt,10.5pt,9.5pt).at(calc.min(2,it.level - 1))
   block(above:12pt,below:6pt,sticky:true,text(size:sz,weight:"bold",no+it.body))
  }
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:it=>block(sticky:it.kind == table,width:100%,align(center,text(size:9pt,[
    #strong([#it.supplement #if it.numbering!=none {it.counter.display(it.numbering)}.]) #it.body
  ])))
  set table(stroke:(x,y)=>(top:if y==0 {.5pt}else{none},bottom:if y==0 {.5pt}else{none}),inset:4pt)
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  slots.body
  if cover {declarations()}
  if slots.bibliography not in (none,[],[ ]) {
   head([References])
   set text(size:9pt,top-edge:9pt)
   set list(marker: [–])
  set par(leading:1.4pt,spacing:1.4pt,first-line-indent:0pt)
   {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",hanging-indent:14.4pt,entries:slots.bib_entries)}}
  }
  if filled(get("appendix")) {
   pagebreak(weak:true)
   set heading(numbering:none)
   if get("appendix_labels_provided")!=true {head([Appendix])}
   get("appendix")
  }
 }
}
