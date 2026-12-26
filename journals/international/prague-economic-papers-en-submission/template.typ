#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let language=get("english_convention",d:"en-GB")
  let jel=get("jel_classification")
  let abs=slots.at("abstract",default:none)
  let kw=get("keywords_list",d:())
  let fund=get("funding_statement")
  let lead=8.7pt
  let h1=counter("pep-main-section")
  let h2=counter("pep-sub-section")
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom,header:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:if language=="en-US"{"US"}else{"GB"})
  set par(justify:false,leading:lead,spacing:lead,first-line-indent:0pt)
  let id-link(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  let unit(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  block(width:100%,below:lead,sticky:true,strong(meta.title))
  for (i,a) in au.enumerate(){
    let e=a.at("email",default:"")
    let o=a.at("orcid",default:"")
    block(width:100%,breakable:true,{
      names.at(i)
      for u in unit(a){
        parbreak()
        if has(u.at("name_en",default:"")){u.name_en}else{u.name}
      }
      if has(e) or has(o){
        parbreak()
        if has(e){id-link("mailto:"+e,e)}
        if has(e) and has(o){[; ]}
        if has(o){
          let u=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
          [ORCID #id-link(u,o)]
        }
      }
    })
  }
  if not blind and has(fund){block(width:100%,above:lead,[#strong[Funding:] #fund])}
  if has(abs){block(width:100%,above:lead,breakable:true,[#strong[Abstract:] #abs])}
  if kw.len()>0{block(width:100%,above:lead,[#strong[Keywords:] #kw.join("; ")])}
  if has(jel){block(width:100%,above:lead,[#strong[JEL Classification:] #jel])}
  set heading(numbering:none)
  let names-of(body)=if body.has("text"){body.text}else if body.has("body"){if body.body.has("text"){body.body.text}else{""}}else{""}
  let excluded(body)={let n=lower(names-of(body));n in ("introduction","conclusion","conclusions") or n.starts-with("appendix")}
  show heading:k=>block(width:100%,above:lead*2,below:lead,sticky:true,{
    if k.level==1{
      h2.update(0)
      if not excluded(k.body){
        h1.step()
        context [#strong[#h1.display("1.")] #strong(k.body)]
      }else{strong(k.body)}
    }else if k.level==2{
      h2.step()
      context [#if h1.get().first()>0{strong[#{h1.display("1")}.#h2.display("1")];h(.4em)}#strong(k.body)]
    }else{emph(k.body)}
  })
  show ref: r=>context {
    let e=r.element
    if e!=none and e.func()==heading and e.level<=2 and not excluded(e.body){
      let loc=e.location()
      let hs=query(selector(heading).before(loc,inclusive:true))
      let main=hs.filter(k=>k.level==1 and not excluded(k.body))
      let a=main.len()
      let b=if a>0{query(selector(heading.where(level:2)).after(main.last().location()).before(loc,inclusive:true)).len()}else{0}
      link(loc,if e.level==2 and a>0{str(a)+"."+str(b)}else if a>0{str(a)}else{e.body})
    }else if e!=none and e.func()==heading{link(e.location(),e.body)}
    else{r}
  }
  set figure(placement:none,gap:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  set table(stroke:.4pt,inset:(x:4pt,y:2pt))
  show table:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set text(size:10pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  {set par(spacing:lead+6pt);slots.body}
  let a=slots.at("acknowledgements",default:none)
  if not blind and has(a){block(width:100%,above:lead*2,below:lead,sticky:true,strong("Acknowledgements"));a}
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
    block(width:100%,above:lead*2,below:lead,sticky:true,strong("References"))
    slots.at("bib_manual", default: none);if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:24pt,leading:lead,entry-spacing:lead)}
  }
  if has(slots.at("appendix",default:none)){set par(spacing:lead+6pt);slots.appendix}
}
