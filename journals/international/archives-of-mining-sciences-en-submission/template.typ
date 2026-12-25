#import "/__oni__/prelude.typ": latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(key,d:"")=meta.at(key,default:d)
  let has(v)=v not in ("",none,[],())
  let blind=get("is_blind")==true
  let authors=if blind{()}else{get("authors",d:())}
  let who(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let names=authors.map(units).flatten().dedup(key:u=>u.name)
  let org(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let uid(u)=str(names.position(x=>x.name==u.name)+1)
  let lead=9.7pt
  let after=lead+5pt
  let band(s)=block(width:100%,sticky:true,above:after,below:6pt,strong(s))
  set document(title:meta.title,author:authors.map(who))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:("Arial",) + latin-sans,size:12pt,top-edge:11pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:after,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:h=>block(width:100%,sticky:true,above:after,below:lead,text(size:12pt,weight:"bold",[
    #if h.numbering!=none{counter(heading).display(h.numbering);[ ]}
    #h.body
  ]))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set figure(placement:none,gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set table(stroke:(x:.4pt,y:.4pt),inset:(x:6pt,y:4pt))
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  if authors.len()>0{
    align(center,authors.map(a=>{
      let u=units(a)
      [#who(a)] + if u.len()>0{super(u.map(uid).join(","))}else{[]}
    }).join([, ]))
    parbreak()
  }
  block(width:100%,below:after,sticky:true,align(center,strong(meta.title)))
  for (i,u) in names.enumerate(){align(center,[#super(str(i+1)) #org(u)]);parbreak()}
  for a in authors.filter(a=>a.at("corresponding",default:false)==true){
    let e=a.at("email",default:"")
    if has(e){align(center,[Corresponding author: #link("mailto:"+e,e)]);parbreak()}
  }
  let ab=slots.at("abstract",default:none)
  if has(ab){band([Abstract]);ab;parbreak()}
  let kw=get("keywords_list",d:())
  if kw.len()>0{[#strong[Keywords:] #kw.join("; ")];parbreak()}
  slots.body
  let ap=slots.at("appendix",default:none)
  if has(ap){band([Appendix]);ap;parbreak()}
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){band([Acknowledgements]);ack;parbreak()}
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or has(slots.at("bibliography",default:none)){
    pagebreak(weak:true)
    band([References])
    slots.at("bib_manual", default: none);if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:19pt,leading:lead,entry-spacing:lead)}
  }
}
