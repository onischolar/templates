#import "/__oni__/prelude.typ": *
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
 let only=named and field("output_mode",d:"preview")=="title-only"
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"a4",margin:1in)
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 let p(x,above:1.8pt,below:1.8pt,sticky:false)=block(above:above,below:below,sticky:sticky,x)
 let h(x)=p(text(size:12pt,top-edge:12pt,bottom-edge:0pt,weight:"bold",x),above:13.8pt,below:6pt,sticky:true)
 let id(k)=numbering("a",units.position(x=>x==k)+1)
 if named{
  h(meta.title)
  if aa.len()>0{
   p(aa.map(a=>{
    let marks=own(a).map(id)
    let author=if a.at("corresponding",default:false){underline(a.name)}else{a.name}
    let foot=field("present_address")
    let owner=field("present_address_author")
    [#author#if marks.len()>0{super(marks.join(","))}#if yes(foot) and owner==a.name{footnote([Present address: #foot])}]
   }).join([, ]))
   for k in units{p([#super(id(k)) #org(k)])}
   for a in aa{
    let mail=a.at("email",default:"")
    let o=a.at("orcid",default:"")
    if yes(mail) or yes(o){
     p([#a.name:#if yes(mail){[ #link("mailto:"+mail,mail)]}#if yes(o){[ ORCID: #link(if o.starts-with("http"){o}else{"https://orcid.org/"+o},o)]}])
    }
   }
   if yes(field("contributions")){h([Contribution of authors]);field("contributions")}
   if yes(get("acknowledgements")) or yes(get("funding")){
    h([Acknowledgements])
    if yes(get("acknowledgements")){get("acknowledgements")}
    if yes(get("funding")){get("funding")}
   }
  }
  if not only{pagebreak()}
 }
 if not only{
  h(meta.title)
  if yes(get("abstract")){h([Abstract]);get("abstract")}
  if kw.len()>0{p([#strong[Keywords:] #kw.join(", ")],above:6pt)}
  set heading(numbering:"1.1")
  show heading:it=>context{
   h([#if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) ]}#it.body])
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>p(block(sticky:it.kind == table,width:100%,[
   #it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}. #it.body
  ]),sticky:it.kind==table)
  set table(stroke:(x,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:it=>block(stroke:(bottom:.5pt),it)
  {set par(spacing:7.8pt);slots.body}
  let ai=field(if named{"ai_disclosure"}else{"blind_ai_disclosure"})
  if yes(ai){h([Use of AI-Assisted Technology]);ai}
  if slots.at("bibliography",default:none) not in (none,[]){
   h([References])
   {set par(first-line-indent:0pt);(slots.at("bib_manual", default: none))}
   enum(numbering:"1.",tight:false,..slots.bib_entries.map(e=>{
    let k=e.at("target",default:none)
    if k==none{e.body}else{[#par(e.body)#label(k)]}
   }))
  }
  if yes(get("appendix")){
   if get("appendix_labels_provided")!=true{h([Appendix])}
   {set par(spacing:7.8pt);get("appendix")}
  }
 }
}
