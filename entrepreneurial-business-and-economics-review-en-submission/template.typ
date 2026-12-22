#import "/__oni__/prelude.typ": latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: 12pt, breakable: false, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let blind=get("is_blind")==true
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let ft(b,p:11pt,w:"regular")=text(font:latin-sans,size:p,top-edge:p,bottom-edge:0pt,weight:w,b)
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  let short=get("running_title")
  let run=if has(short){short}else{meta.title}
  let rn=get("running_authors")
  let authors=if blind{""}else if has(rn){rn}else if names.len()>1{names.first()+" et al."}else{names.at(0,default:"")}
  let grey=rgb("#bfbfbf")
  let black=.5pt+black
  let lead=1.68pt
  set document(title:meta.title,author:names)
  set text(font:latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en",region:"GB")
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set page(paper:"a4",margin:70.9pt,header-ascent:0%,footer:none,
    header:context{
      let p=counter(page).get().first()
      if p>1{
        let even=calc.rem(p,2)==0
        place(top+left,dy:42.3pt,block(width:100%,grid(columns:if even{(23pt,1fr)}else{(1fr,23pt)},gutter:6pt,
          if even{align(left,ft([#p #strong[|]]))}else{block(width:100%,ft(run))},
          if even{block(width:100%,align(right,ft(authors)))}else{align(right,ft([#strong[|] #p]))})))
      }
    })
  block(width:100%,above:12pt,below:12pt,sticky:true,align(center,ft(meta.title,p:18pt,w:"bold")))
  if au.len()>0{block(width:100%,below:18pt,sticky:true,align(center,ft(names.join(", "),p:12pt,w:"bold")))}
  let a=slots.at("abstract",default:none)
  let obj=get("abstract_objective")
  let data=(("Objective",if has(obj){obj}else{a}),("Research Design & Methods",get("abstract_methods")),("Findings",get("abstract_findings")),("Implications & Recommendations",get("abstract_implications")),("Contribution & Value Added",get("abstract_contribution"))).filter(e=>has(e.at(1)))
  let kw=get("keywords_list",d:())
  let jel=get("jel_classification")
  let kind=get("article_type")
  let labels=(("Article type",kind),("Keywords",if kw.len()>0{kw.join("; ")}else{""}),("JEL codes",jel)).filter(e=>has(e.at(1)))
  let band(s)=block(width:100%,fill:grey,stroke:black,inset:(x:5.5pt,y:1.4pt),sticky:true,align(center,ft(s,p:10pt,w:"bold")))
  if data.len()>0 or labels.len()>0{
    band("A B S T R A C T")
    block(width:100%,stroke:(left:black,right:black,bottom:black),inset:(x:5.5pt,y:2pt),below:6pt,breakable:true,{
      set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(leading:2.84pt,spacing:2.84pt)
      for (s,v) in data{[#strong(s): #v];parbreak()}
      for (s,v) in labels{
        grid(columns:(87.5pt,1fr),strong(s+":"),v)
      }
    })
  }
  set par(first-line-indent:(amount:14.2pt,all:false))
  set heading(numbering:none)
  show heading:k=>block(width:100%,above:if k.level==1{18pt}else if k.level==2{9pt}else{3pt},below:if k.level==1{6pt}else{3pt},sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    let app=k.body.has("text") and lower(k.body.text).starts-with("appendix")
    let v=if k.level==1 and not app{upper(k.body)}else{k.body}
    align(if k.level <= 2{center}else{left},ft(v,w:"bold"))
  })
  show ref:r=>context {let e=r.element;if e!=none and e.func()==heading{link(e.location(),e.body)}else{r}}
  set figure(placement:none,gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>block(sticky:c.kind == table,width:100%,{
    set par(first-line-indent:0pt,justify:false)
    align(if c.kind==table{left}else{center},ft([#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body],p:if c.kind==table{10pt}else{9pt},w:"bold"))
  })
  set table(stroke:.4pt,inset:(x:5.5pt,y:2pt))
  show table:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  let rr=slots.at("bib_entries",default:())
  if rr.len()>0 or "bibliography" in slots{
    block(width:100%,above:18pt,below:6pt,sticky:true,align(center,ft("REFERENCES",w:"bold")))
    block(width:100%,breakable:true,{
      set text(size:10pt,top-edge:10pt)
      set par(first-line-indent:0pt,leading:1.55pt,spacing:4.55pt)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:14.2pt,leading:1.55pt,entry-spacing:4.55pt)}
      else{slots.bibliography}
    })
  }
  if has(slots.at("appendix",default:none)){slots.appendix}
  let panels(s,b)={
    band(s)
    block(width:100%,breakable:true,stroke:(left:black,right:black,bottom:black),inset:(x:5.5pt,y:5pt),below:6pt,{
      set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:2.2pt,spacing:2.2pt)
      b
    })
  }
  let contrib=get("author_contributions")
  let bios=get("author_biographies").split("\n")
  let mail=get("correspondence_postal_address")
  if au.len()>0{
    v(12pt)
    panels("Authors",{
      if has(contrib){contrib;parbreak()}
      for (i,a) in au.enumerate(){
        strong(names.at(i))
        let corresponding=a.at("corresponding",default:false)
        if corresponding{[ (corresponding author)]}
        parbreak()
        for u in own(a){if has(u.at("name_en",default:"")){u.name_en}else{u.name};parbreak()}
        let bio=bios.at(i,default:"")
        if has(bio){bio;parbreak()}
        let e=a.at("email",default:"")
        let o=a.at("orcid",default:"")
        if corresponding and (has(mail) or has(e)){
          [#strong[Correspondence to:] #if has(mail){mail}#if has(mail) and has(e){[; ]}#if has(e){href("mailto:"+e,e)}];parbreak()
        }else if has(e){[Email: #href("mailto:"+e,e)];parbreak()}
        if has(o){
          let u=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
          [#strong[ORCID] #href(u,o)];parbreak()
        }
        if i + 1 < au.len(){v(4pt)}
      }
    })
  }
  let ack=slots.at("acknowledgements",default:none)
  let funding=get("funding_statement")
  if not blind and (has(ack) or has(funding)){panels("Acknowledgements and Financial Disclosure",{
    if has(ack){ack;parbreak()}
    if has(funding){funding}
  })}
  let ai=get("ai_use_disclosure")
  let co=get("conflict_of_interest")
  if has(ai){panels("Use of Artificial Intelligence",ai)}
  if has(co){panels("Conflict of Interest",co)}
}
