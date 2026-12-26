#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let blind=get("is_blind")==true
  let authors=if blind{()}else{get("authors",d:())}
  let names=authors.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=authors.map(own).flatten().dedup(key:u=>u.name)
  let lead=6pt
  let band(s)=block(width:100%,above:9pt,below:5pt,sticky:true,strong(s))
  let email(s)=link("mailto:"+s,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:false,leading:lead,spacing:lead,first-line-indent:0pt)
  block(width:100%,below:9pt,sticky:true,text(weight:"bold",size:15pt,meta.title))
  if authors.len()>0{
    authors.enumerate().map(((i,a))=>{
      let refs=own(a).map(u=>units.position(x=>x.name==u.name)+1).dedup()
      [#names.at(i)#if refs.len()>0{super(refs.map(str).join(","))}]
    }).join([, ])
    parbreak()
    for (i,u) in units.enumerate(){
      [#super(str(i+1)) #if has(u.at("name_en",default:"")){u.name_en}else{u.name}]
      parbreak()
    }
    for (i,a) in authors.enumerate(){
      if a.at("corresponding",default:false){
        let s=a.at("email",default:"")
        [#strong[Correspondence:] #names.at(i)#if has(s){[, #email(s)]}]
        parbreak()
      }
    }
  }
  let abs=slots.at("abstract",default:none)
  if has(abs){band("Abstract");abs;parbreak()}
  let keys=get("keywords_list",d:())
  if keys.len()>0{block(width:100%,above:lead,below:lead,[#strong[Keywords:] #keys.join("; ")])}
  set heading(numbering:"1.1")
  show heading:k=>align(left,block(width:100%,above:15pt,below:lead,sticky:true,strong([
    #if k.numbering!=none and k.depth<=3{counter(heading).display(k.numbering);h(.5em)}#k.body
  ])))
  show ref:r=>context{let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
  set figure(placement:none,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>context{
    let sz=if c.supplement==[Table]{10pt}else{8pt}
    set text(font:latin-serif,size:sz,top-edge:sz,bottom-edge:0pt)
    set par(leading:3pt,spacing:3pt)
    block(sticky:c.kind == table,width:100%,[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body])
  }
  set table(stroke:(x:none,y:.5pt),inset:(x:5pt,y:3pt))
  set math.equation(numbering:"(1)",number-align:right)
  {
    set par(first-line-indent:(amount:.5in,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    slots.body
  }
  let ack=slots.at("acknowledgements",default:none)
  let funds=get("funding_statement")
  if not blind and (has(ack) or has(funds)){
    band("Acknowledgements")
    if has(ack){ack;parbreak()}
    if has(funds){funds;parbreak()}
  }
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or has(slots.at("bibliography",default:none)){
    band("References")
    slots.at("bib_manual", default: none)
    if bib.len()>0{oni-bib-default(mode:"hanging",entries:bib,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
  }
  if has(slots.at("appendix",default:none)){band("Appendix");slots.appendix}
}
