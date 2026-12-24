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
 let aa=if named {meta.authors}else{()}
 let filled(x)=x!=none and x!="" and x!=[]
 let get(k)=slots.at(k,default:none)
 let af(a)=a.at("affiliation_list",default:()).filter(u=>filled(u.at("name",default:"")))
 let own(a)=af(a).map(u=>u.name).dedup()
 let all=aa.map(af).flatten()
 let keys=aa.map(own).flatten().dedup()
 let identify(k)={
  let u=all.find(x=>x.name==k and filled(x.at("name_en",default:"")))
  if u==none{k}else{u.name_en}
 }
 let star(i)=(("*",)*i).join("")
 let title=meta.title
 set document(title:title,author:aa.map(a=>a.name))
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:"GB")
 set page(paper:"a4",margin:70.9pt)
 v(12.75pt)
 set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:17.0pt)
 let f(x,s:12pt,above:0pt,below:0pt,where:left,j:false)=block(above:above,below:below,align(where,[
  #set text(size:s,top-edge:s,bottom-edge:0pt)
  #set par(first-line-indent:0pt,justify:j,leading:.15*s,spacing:.15*s)
  #x
 ]))
 f(strong(upper(title)),s:16pt,below:12pt,where:center)
 if aa.len()>0{
  f(aa.map(a=>{
   let tags=own(a).map(k=>star(keys.position(x=>x==k)+1))
   [#a.name#if tags.len()>0{super(tags.join(","))}]
  }).join([; ],last:[ & ]),where:center)
  for (i,k) in keys.enumerate(){f([#super(star(i+1)) #identify(k)],s:11pt,below:2pt,where:center)}
  let mails=aa.map(a=>a.at("email",default:"")).filter(filled).dedup()
  if mails.len()>0 {f([E-Mail: #mails.map(m=>link("mailto:"+m,m)).join(", ")],s:11pt,where:center)}
 }
 if filled(get("abstract")){
  f(strong[Abstract],s:11pt,above:12pt,below:2pt)
  f(get("abstract"),s:11pt,j:true)
 }
 let ks=meta.at("keywords_list",default:())
 if ks.len()>0 {f([#strong[Key Words:] #ks.join(", ")],s:11pt,above:10pt)}
 set heading(numbering:"1.1",supplement:[Section])
 show heading:it=>context {
  let nums=counter(heading).at(it.location())
  let tag=if it.numbering==none or it.level>2{[]}else if it.level==1{str(nums.first())+[. ]}else{numbering("1.1",..nums)+[ ]}
  block(sticky:true,f(if it.level==1 {strong(underline(tag+upper(it.body)))}else{strong(tag+it.body)},
    s:if it.level==1{14pt}else{12pt},above:12pt,below:6pt))
 }
 set figure(gap:5pt)
 show figure.where(kind:table):set figure(numbering:"I",supplement:[Table])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>block(sticky:it.kind == table,width:100%,align(center,text(size:11pt,[
  #it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}. #it.body
 ])))
 show ref:it=>{
  let e=it.element
  if it.form=="normal" and e!=none and e.func()==math.equation and e.numbering!=none{
   link(e.location(),[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else if it.form=="normal" and e!=none and e.func()==figure and e.kind==image and e.numbering!=none{
   link(e.location(),[Fig. #numbering(e.numbering,..e.counter.at(e.location()))])
  }else{it}
 }
 set table(stroke:.45pt,inset:4pt)
 show table:set text(size:11pt,top-edge:11pt)
 show table:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 set math.equation(numbering:"(1)")
 slots.body
 if named and filled(get("acknowledgements")) {heading[Acknowledgements];get("acknowledgements")}
 if slots.bibliography not in (none,[],[ ]){
  f(strong(underline[REFERENCES]),s:14pt,above:12pt,below:6pt)
  set text(size:11pt,top-edge:11pt)
  set par(first-line-indent:0pt)
  {slots.at("bib_manual",default:none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",hanging-indent:18pt,entries:slots.bib_entries)}}
 }
 if filled(get("appendix")){
  set heading(numbering:none)
  if get("appendix_labels_provided")!=true{f(strong[Appendix],above:12pt)}
  get("appendix")
 }
}
