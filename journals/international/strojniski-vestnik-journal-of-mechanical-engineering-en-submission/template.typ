#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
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
  let u=all.find(x=>x.name==k and yes(x.at("name_en",default:"")))
  if u==none{k}else{u.name_en}
 }
 let kw=meta.at("keywords_list",default:())
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(width:538.65pt,height:737.1pt,margin:(x:56.7pt,top:68.05pt,bottom:62.35pt),footer-descent:27.3pt,footer:context align(left,[#h(2.9pt)#text(font:latin-serif,size:8pt,top-edge:8pt,bottom-edge:0pt,str(counter(page).get().first()))]))
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:0pt,leading:1.55pt,spacing:5.55pt,justify:true)
 let p(x,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,x)
 let hx(x,s:14pt)=text(font:latin-sans,size:s,top-edge:s,bottom-edge:0pt,weight:"bold",x)
 let head(k)=p(hx(k),above:15.1pt,below:7.4pt,sticky:true)
 v(12.95pt)
 p(align(center,hx(meta.title)),below:11.5pt,sticky:true)
 if aa.len()>0{
  p(align(left,aa.map(a=>{
   let marks=own(a).map(k=>str(units.position(n=>n==k)+1))+(if a.at("corresponding",default:false)==true{("*",)}else{()})
   [#a.name#if marks.len()>0{super(marks.join(","))}]
  }).join([, ])))
  for (i,k) in units.enumerate(){p(align(left,[#super(str(i+1)) #org(k)]))}
  for a in aa.filter(a=>a.at("corresponding",default:false)==true and yes(a.at("email",default:""))){
   p(align(left,[\* #a.name, #link("mailto:"+a.email,a.email)]),above:4pt)
  }
 }
 if yes(get("abstract")){p(hx([Abstract]),above:15.75pt,below:11.45pt,sticky:true);get("abstract")}
 if kw.len()>0{p([#strong[Keywords:] #kw.join(", ")],above:5.55pt)}
 let highlights=field("highlights").split("\n").filter(yes)
 if highlights.len()>0{
  head([Highlights])
  set list(indent:17.85pt,body-indent:12.85pt,spacing:1.55pt)
  list(..highlights.map(h=>text(h)))
 }
 set heading(numbering:(..n)=>n.pos().map(str).join("."))
 show list:set par(leading:1.55pt,spacing:1.55pt)
 show heading:it=>context{
  let s=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(4pt)]}
  p(hx(s+(if it.level==1{upper(it.body)}else{it.body}),s:if it.level>=3{12pt}else{14pt}),above:12pt,below:if it.level==1{7.4pt}else{5.4pt},sticky:true)
 }
 set figure(gap:4pt)
 show figure.where(kind:table):set figure.caption(position:bottom)
 show figure.caption:it=>block(width:100%,align(left,[
  #strong([#if it.kind==table{[Table]}else if it.kind==image{[Fig.]}else{it.supplement} #if it.numbering!=none{it.counter.display(it.numbering)}.]) #it.body
 ]))
 show table:set par(first-line-indent:0pt)
 set math.equation(numbering:"(1)",number-align:right)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==figure and e.numbering!=none and (e.kind==table or e.kind==image){
   link(it.target,[#if e.kind==table{[Table]}else{[Fig.]} #numbering(e.numbering,..e.counter.at(e.location()))])
  }else if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else{it}
 }
 let note(title,k)={let x=field(k);if yes(x){head(title);p(text(x))}}
 slots.body
 note([Nomenclature],"nomenclature")
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
  head([REFERENCES])
  slots.at("bib_manual", default: none);oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.55pt,entry-spacing:5.55pt)
 }
 if named and (yes(get("acknowledgements")) or yes(get("funding"))){
  head([Acknowledgements])
  if yes(get("acknowledgements")){get("acknowledgements")}
  if yes(get("funding")){get("funding")}
 }
 note([Data Availability],if named{"data_availability"}else{"blind_data_availability"})
 if named{note([Author Contribution],"author_contribution")}
 note([AI Assisted Writing],if named{"ai_writing"}else{"blind_ai_writing"})
 if yes(get("appendix")){
  if get("appendix_labels_provided")!=true{head([APPENDIX])}
  get("appendix")
 }
}
