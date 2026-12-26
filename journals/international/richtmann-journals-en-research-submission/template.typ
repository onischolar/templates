#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let unit(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.name}
  let eml(a)=a.at("email",default:"")
  let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),p=>p.text+str(sym.zws)))
  let ft(b,p:12pt,w:"regular",i:"normal")=text(size:p,top-edge:p,bottom-edge:0pt,weight:w,style:i,b)
  let lead=1.8pt
  set document(title:meta.title,author:au.map(nm))
  set page(paper:"a4",margin:1in,header:none,footer:none)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  block(width:100%,sticky:true,below:12pt,align(center,ft(meta.title,p:14pt,w:"bold")))
  let ranks=get("academic_titles").split("\n")
  for (i,a) in au.enumerate(){
    let rank=a.at("academic_title",default:ranks.at(i,default:""))
    block(width:100%,sticky:true,above:8pt,below:lead,align(center,[
      #strong(nm(a))#if has(rank){[, #rank]}
    ]))
    for u in own(a).dedup(key:u=>u.name){
      block(width:100%,above:0pt,below:lead,align(center,unit(u)))
    }
    let e=eml(a)
    if has(e){block(width:100%,above:0pt,below:lead,align(center,mail(e)))}
  }
  let a=slots.at("abstract",default:none)
  let ks=get("keywords_list",d:())
  if has(a) or ks.len()>0{
    block(width:100%,above:12pt,below:27.6pt,breakable:true,{
      set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(leading:1.5pt,spacing:1.5pt)
      if has(a){
        block(width:100%,sticky:true,below:1.5pt,ft("Abstract",p:10pt,w:"bold"))
        emph(a);parbreak()
      }
      if ks.len()>0{block(width:100%,above:5pt,ft([Keywords: #ks.join(", ")],p:10pt,w:"bold"))}
    })
  }
  set heading(numbering:(..a)=>{
    let v=a.pos()
    v.map(str).join(".") + if v.len()==1{"."}else{""}
  })
  show heading:k=>{
    let ident=if k.numbering!=none{counter(heading).display(k.numbering)}
    block(width:100%,above:12pt,below:13.8pt,sticky:true,align(left,ft([
      #if has(ident){ident;h(.4em)}#k.body
    ],w:"bold")))
  }
  let end(b)=block(width:100%,above:12pt,below:13.8pt,sticky:true,align(left,strong(b)))
  set figure(placement:none,gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>align(center,if c.numbering==none{c.body}else{[#strong([#c.supplement #c.counter.display(c.numbering)]) #c.body]})
  set table(inset:(x:4pt,y:3pt),stroke:(x:none,y:.45pt))
  show table:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  let prose(c) = {
    set par(first-line-indent: (amount:21.2pt, all:false))
    show heading: set par(first-line-indent:0pt)
    show figure: set par(first-line-indent:0pt)
    show table.cell: set par(first-line-indent:0pt)
    show footnote.entry: set par(first-line-indent:0pt)
    c
  }
  prose(slots.body)
  let ack=slots.at("acknowledgements",default:none)
  if not blind and has(ack){end("Acknowledgements");ack;parbreak()}
  let ai=get(if blind{"anonymous_ai_disclosure"}else{"ai_disclosure"})
  if has(ai){end("AI-Use Disclosure");ai;parbreak()}
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
    end("References")
    slots.at("bib_manual", default: none);if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:.5in,leading:lead,entry-spacing:lead)}
  }
  if has(slots.at("appendix",default:none)){prose(slots.appendix)}
}
