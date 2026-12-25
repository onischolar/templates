#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    if it.placement == none {
      set block(above: 12pt, below: 12pt);it
    } else {
      set place(clearance: calc.max(12pt, place.clearance.to-absolute()))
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
 set page(paper:"a4",margin:(x:15mm,y:25mm))
 set text(font:("Calibri",)+latin-sans,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:(amount:21.25pt,all:true),leading:2.3pt,spacing:2.3pt,justify:true)
 let f(x,s:10.5pt)=text(size:s,top-edge:s,bottom-edge:0pt,x)
 let p(x,a:0pt,z:0pt,k:false)=block(width:100%,above:a,below:z,sticky:k,x)
 let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 {
  set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  v(84.85pt)
  p(align(left,f(strong(meta.title),s:17pt)),z:22pt,k:true)
  if aa.len()>0{
   p(f(strong(aa.map(a=>{
    let labs=own(a).map(k=>numbering("a",units.position(n=>n==k)+1))
    let marks=labs.join(",")+(if a.at("corresponding",default:false)==true{"*"}else{""})
    let o=a.at("orcid",default:"")
    [#a.name#if marks!=""{super(marks)}#if yes(o){[ #link(if o.starts-with("http"){o}else{"https://orcid.org/"+o},f([ORCID],s:8pt))]}]
   }).join([, ])),s:11pt),a:12pt,z:14.7pt,k:true)
   for (i,k) in units.enumerate(){
    if i>0{v(2pt)}
    let em=aa.filter(a=>own(a).contains(k)).map(a=>a.at("email",default:"")).filter(yes).dedup()
    p(f([#super(numbering("a",i+1)) #org(k)#if em.len()>0{[. Email: #em.map(mail).join([; ])]}],s:9pt))
   }
   for a in aa.filter(a=>own(a).len()==0 and yes(a.at("email",default:""))){
    p(f([#a.name: #mail(a.email)],s:9pt))
   }
   if aa.any(a=>a.at("corresponding",default:false)==true){p(f([\* Corresponding author],s:8pt),a:10pt,z:8pt)}
  }
  if yes(get("abstract")) or kw.len()>0{
   pad(x:20mm,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
    if yes(get("abstract")){
     v(if aa.len()>0{11.6pt}else{0pt})
     p(f(strong[Abstract],s:10pt),a:18pt,z:2.4pt,k:true)
     p(f(get("abstract"),s:9pt))
    }
    if kw.len()>0{
     p(f(strong[Keywords],s:10pt),a:12pt,z:2.4pt,k:true)
     p(f(kw.join(", "),s:9pt),z:12pt)
    }
   })
  }
 }
 let mainhead(x)=p(text(fill:rgb("#33A94F"),f(strong(x),s:11pt)),a:18pt,z:8.6pt,k:true)
 set heading(numbering:(..n)=>n.pos().map(str).join("."))
 show heading:it=>context{
  let tag=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(3pt)]}
  if it.level==1{mainhead(tag+upper(it.body))}
  else{p(f(strong(tag+it.body)),a:10pt,z:4pt,k:true)}
 }
 set figure(gap:3pt)
 show figure.where(kind:table):set figure(supplement:[Table],gap:3pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):g=>{
  let t=if g.body.func()==table{g.body}else if g.body.func()==[].func(){g.body.children.find(x=>x.func()==table)}else{none}
  if t!=none and t.children.len()<=1+t.columns.len()*3{g}else{
   block(width:100%,breakable:true,{
    if g.caption!=none{block(sticky:true,above:0pt,below:g.gap,g.caption)}
    show block:set block(breakable:true)
    g.body
   })
  }
 }
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.caption:it=>p(align(center,f([#strong([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}.]) #it.body],s:9.5pt)),z:if it.kind==table{0pt}else{12pt},k:it.kind==table)
 set table(fill:rgb("#F2F2F2"),stroke:0.35pt,inset:2pt)
 show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set math.equation(numbering:"(1)",number-align:right)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[#numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else{it}
 }
 let decl(t,k)={let x=field(k);if yes(x){p([#strong(t) #x],a:8pt)}}
 slots.body
 if named and (yes(get("acknowledgements")) or yes(get("funding"))){
  mainhead([Acknowledgments])
  if yes(get("acknowledgements")){get("acknowledgements")}
  if yes(get("funding")){get("funding")}
 }
 if named{decl([Author’s Contributions:],"contributions")}
 decl([Data Availability:],if named{"data_availability"}else{"blind_data_availability"})
 if slots.bibliography not in (none,[],[ ]){
  mainhead([References])
  set text(size:9.5pt,top-edge:9.5pt)
  {(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:21.25pt,leading:2pt,entry-spacing:8pt)}}
 }
 if yes(get("appendix")){
  if get("appendix_labels_provided")!=true{mainhead([Appendix])}
  get("appendix")
 }
}
