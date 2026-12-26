#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let abs=slots.at("abstract",default:none)
  let keys=get("keywords_list",d:())
  let lead=12pt
  let band(s)=block(width:100%,above:lead,below:lead,sticky:true,strong(s))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  block(width:100%,below:lead,sticky:true,text(size:16pt,weight:"bold",meta.title))
  for (i,a) in au.enumerate(){
    block(width:100%,sticky:true,below:4pt,strong(names.at(i)))
    for u in own(a){block(width:100%,below:4pt,unit(u))}
    if a.at("corresponding",default:false) and has(a.at("email",default:"")){
      let em=a.email
      [#link("mailto:"+em,em.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))]
      parbreak()
    }
  }
  if has(abs){band("Abstract");abs;parbreak()}
  if keys.len()>0{[#strong[Keywords:] #keys.join("; ")];parbreak()}
  set heading(numbering:none)
  show heading:k=>block(width:100%,above:lead+12pt,below:lead,sticky:true,if k.level==1{strong(k.body)}else{emph(k.body)})
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set figure(placement:none,gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,align(left,[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body]))
  set table(stroke:(x:none,y:.45pt),inset:(x:5pt,y:3pt))
  set quote(block:false,quotes:true)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:9pt,spacing:9pt)
  {
    set par(first-line-indent:(amount:12pt,all:false))
    slots.body
  }
  if has(slots.at("appendix",default:none)){band("Appendix");slots.appendix;parbreak()}
  if not blind and has(slots.at("acknowledgements",default:none)){band("Acknowledgements");slots.acknowledgements;parbreak()}
  if not blind and has(get("funding_statement")){band("Funding statement");get("funding_statement");parbreak()}
  if not blind and has(get("competing_interests")){band("Competing interests");get("competing_interests");parbreak()}
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or has(slots.at("bibliography",default:none)){
    band("References")
    slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:rr,hanging-indent:24pt,leading:lead,entry-spacing:lead)
  }
}
