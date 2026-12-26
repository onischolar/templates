#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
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
  let u=all.find(x=>x.name==k and yes(x.at("name_en",default:"")))
  if u==none{k}else{u.name_en}
 }
 let kw=meta.at("keywords_list",default:())
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"a4",margin:(top:65.2pt,bottom:56.7pt,left:73.7pt,right:39.7pt))
 set text(font:latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
 let p(x,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,x)
 let ttl=text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",meta.title)
 v(1pt)
 p([#set par(leading:5pt);#align(center,ttl)],below:22.9pt,sticky:true)
 if aa.len()>0{
  p(aa.map(a=>{
   let o=a.at("orcid",default:"")
   let f=own(a).map(k=>str(units.position(n=>n==k)+1)).join(",")
   [#a.name#if yes(o){[ (#link(if o.starts-with("http"){o}else{"https://orcid.org/"+o},o))]}#if f!=""{super(f)}]
  }).join([, ]),below:4pt)
  for (i,k) in units.enumerate(){
   let mail=aa.filter(a=>own(a).first(default:none)==k and yes(a.at("email",default:""))).map(a=>link("mailto:"+a.email,a.email))
   p([#super(str(i+1))#org(k)#if mail.len()>0{[ E-mail: #mail.join([; ])]}],below:4pt)
  }
  for a in aa.filter(a=>own(a).len()==0 and yes(a.at("email",default:""))){p([#a.name: #link("mailto:"+a.email,a.email)],below:18pt)}
 }
 if yes(get("abstract")){
  p([#set text(weight:"bold");#get("abstract")],above:if aa.len()>0{22pt}else{12pt},below:12pt,sticky:true)
 }
 if kw.len()>0{p([#strong[Keywords:] #kw.join(", ")],above:12pt,below:18pt)}
 set heading(numbering:(..n)=>n.pos().map(str).join("."))
 show list:set par(leading:7pt,spacing:7pt)
 let head(k)=p(text(size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold",k),above:16pt,below:6pt,sticky:true)
 show heading:it=>context{
  let s=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(4pt)]}
  head(s+it.body)
 }
 set figure(gap:6pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,[
  #strong(emph([#if it.kind==table{[Tab.]}else if it.kind==image{[Fig.]}else{it.supplement} #if it.numbering!=none{it.counter.display(it.numbering)}])) #emph(it.body)
 ]))
 show table:set par(first-line-indent:0pt)
 set math.equation(numbering:"(1)",number-align:right)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==figure and e.numbering!=none and (e.kind==table or e.kind==image){
   link(it.target,[#if e.kind==table{[Tab.]}else{[Fig.]} #numbering(e.numbering,..e.counter.at(e.location()))])
  }else if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else{it}
 }
 {set par(first-line-indent:(amount:14.2pt,all:true));slots.body}
 if named and (yes(get("acknowledgements")) or yes(get("funding"))){
  head([Acknowledgement])
  if yes(get("acknowledgements")){emph(strong(get("acknowledgements")))}
  if yes(get("funding")){emph(strong(get("funding")))}
 }
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
  head([References])
  (slots.at("bib_manual", default: none));oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.65pt,entry-spacing:7.65pt)
 }
 if yes(get("appendix")){
  if get("appendix_labels_provided")!=true{head([Appendix])}
  {set par(first-line-indent:(amount:14.2pt,all:true));get("appendix")}
 }
}
