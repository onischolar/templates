#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let blind=get("is_blind")==true
  let authors=if blind{()}else{get("authors",d:())}
  let names=authors.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let kw=get("keywords_list",d:()).sorted(key:k=>lower(k))
  let lead=6pt
  let band(s)=block(width:100%,above:10pt,below:5pt,sticky:true,strong(s))
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:false,leading:lead,spacing:lead,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:k=>block(width:100%,above:15pt,below:lead,sticky:true,if k.depth==1{strong(k.body)}else{emph(k.body)})
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  block(width:100%,below:8pt,sticky:true,text(size:15pt,weight:"bold",meta.title))
  for (i,a) in authors.enumerate(){
    block(width:100%,above:3pt,below:3pt,breakable:true,{
      let correspondent=a.at("corresponding",default:false)
      strong(names.at(i))
      if correspondent{[ (Corresponding author)]}
      for u in aff(a){parbreak();if has(u.at("name_en",default:"")){u.name_en}else{u.name}}
      let e=a.at("email",default:"")
      if (i==0 or correspondent) and has(e){parbreak();href("mailto:"+e,e)}
    })
  }
  if not blind and has(get("funding_statement")){band("Funding");get("funding_statement");parbreak()}
  if has(get("manuscript_word_count")){[#strong[Word count:] #get("manuscript_word_count")];parbreak()}
  let abs=slots.at("abstract",default:none)
  let aa=("abstract_context","abstract_approach","abstract_data","abstract_results","abstract_conclusions").map(k=>get(k)).filter(has)
  if has(abs) or aa.len()>0{
    band("Abstract")
    if has(abs){abs;parbreak()}
    if aa.len()>0{enum(numbering:"1)",spacing:lead,..aa)}
  }
  if kw.len()>0{block(width:100%,above:lead,below:lead,[#strong[Keywords:] #kw.join("; ")])}
  set figure(placement:none,gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,[
    #if c.numbering!=none{[#strong[#c.supplement #c.counter.display(c.numbering)] #h(.25em)]}#c.body
  ])
  set table(stroke:(x:none,y:.5pt),inset:(x:5pt,y:3pt))
  set math.equation(numbering:"(1)",number-align:right)
  {
    set par(first-line-indent:(amount:.5in,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    slots.body
  }
  let synthesis-title(title)={
    show heading.where(level:1):set text(size:14.4pt,weight:"bold",style:"normal")
    heading(level:1,title)
  }
  if has(get("synthesis")){synthesis-title([Synthesis]);get("synthesis");parbreak()}
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){band("Acknowledgments");ack;parbreak()}
  let ap=slots.at("appendix",default:none)
  if has(ap){band("Appendix");ap;parbreak()}
  let bib=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[]){
    band("References")
    slots.at("bib_manual", default: none)
      if bib.len()>0{
      oni-bib-default(mode:"hanging",entries:bib,hanging-indent:24pt,leading:lead,entry-spacing:lead)
    }
  }
  let source=get("data_source_appendix")
  if has(source){
    band("Appendix")
    for part in source.split("\n"){if has(part){part;parbreak()}}
  }
}
