#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(key,d:"")=meta.at(key,default:d)
  let has(v)=v not in ("",none,[],())
  let blind=get("is_blind")==true
  let authors=if blind{()}else{get("authors",d:())}
  let name(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let names=authors.map(units).flatten().dedup(key:u=>u.name)
  let unit-name(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let unit-id(u)=names.position(x=>x.name==u.name)+1
  let lead=2.9pt
  let after=lead+6pt
  set document(title:meta.title,author:authors.map(name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:context align(center,counter(page).display("1")))
  set text(font:latin-serif,size:12pt,top-edge:10.9pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:after,justify:false,first-line-indent:0pt)
  let block-title(s)=block(width:100%,sticky:true,above:after+6pt,below:6pt,strong(s))
  set heading(numbering:none)
  show heading:h=>block(width:100%,sticky:true,above:after+6pt,below:6pt,text(size:12pt,weight:"bold",h.body))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set figure(placement:none,gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt)
  set table(stroke:(x,y)=>if y==0{(bottom:.5pt)}else{none},inset:(x:5pt,y:4pt))
  show table:t=>block(stroke:(top:.5pt,bottom:.5pt),breakable:true,t)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  block(width:100%,sticky:true,below:after,align(center,text(size:16pt,top-edge:15.5pt,bottom-edge:0pt,weight:"bold",meta.title)))
  if authors.len()>0{
    align(center,authors.map(a=>{
      let aff=units(a)
      let number=if aff.len()>0 {super(aff.map(x=>str(unit-id(x))).join(","))}else{[]}
      name(a)+number+if a.at("corresponding",default:false)==true{super("*")}else{[]}
    }).join([, ]))
    parbreak()
    for (i,u) in names.enumerate(){align(center,[#super(str(i+1)) #unit-name(u)]);parbreak()}
    for a in authors.filter(v=>v.at("corresponding",default:false)==true){
      let e=a.at("email",default:"")
      if has(e){align(center,[Corresponding author: #link("mailto:"+e,e)]);parbreak()}
    }
  }
  let ab=slots.at("abstract",default:none)
  if has(ab){block-title([Abstract]);ab;parbreak()}
  let keys=get("keywords_list",d:())
  if keys.len()>0{[#strong[Keywords:] #keys.join("; ")];parbreak()}
  slots.body
  let ap=slots.at("appendix",default:none)
  if has(ap){block-title([Appendix]);ap;parbreak()}
  if not blind{
    let c=get("conflict_statement")
    if has(c){block-title([Conflict of interest]);c;parbreak()}
    let ack=slots.at("acknowledgements",default:none)
    let f=get("funding_statement")
    if has(ack) or has(f){
      block-title([Acknowledgements])
      if has(ack){ack;parbreak()}
      if has(f){f;parbreak()}
    }
  }
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or has(slots.at("bibliography",default:none)){
    block-title([References])
    slots.at("bib_manual", default: none);if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:20pt,leading:lead,entry-spacing:lead)}
  }
}
