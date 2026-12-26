#import "/__oni__/prelude.typ": latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],())
  let part=get("document_part",d:"preview")
  let blind=get("is_blind")==true or part=="main"
  let authors=if blind{()}else{get("authors",d:())}
  let names=authors.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let lead=1.5pt
  let band(label)=block(width:100%,above:9pt,below:3pt,sticky:true,strong(label))
  let tagged(label,x)=if has(x){block(width:100%,above:3pt,below:3pt,breakable:true,[#strong(label) #x])}
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set document(title:meta.title,author:names)
  set text(font:("Arial",) + latin-sans,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let title()=block(width:100%,below:9pt,sticky:true,text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",meta.title))
  if not blind and (authors.len()>0 or part=="title-page"){
    title()
    for (i,a) in authors.enumerate(){
      block(width:100%,above:4pt,below:4pt,breakable:true,{
        strong(names.at(i))
        if a.at("corresponding",default:false){[ (Corresponding author)]}
        for u in aff(a){parbreak();if has(u.at("name_en",default:"")){u.name_en}else{u.name}}
        let email=a.at("email",default:"")
        if has(email){parbreak();href("mailto:"+email,email)}
        if a.at("corresponding",default:false) and has(get("correspondence_postal_address")){
          parbreak();get("correspondence_postal_address")
        }
      })
    }
    let ack=slots.at("acknowledgements",default:none)
    let funding=get("funding_statement")
    if has(ack) or has(funding){band("Acknowledgments");if has(ack){ack;parbreak()};if has(funding){funding;parbreak()}}
    if has(get("publication_history")){band("Publication History");get("publication_history");parbreak()}
    if has(get("conflict_statement")){band("Declaration of Interest");get("conflict_statement");parbreak()}
    if part=="preview"{pagebreak(weak:true)}
  }
  if part!="title-page" or blind{
    title()
    let abs=slots.at("abstract",default:none)
    let labels=(("Background:","abstract_background"),("Methods:","abstract_methods"),("Results:","abstract_results"),("Conclusions:","abstract_conclusions"))
    if has(abs) or labels.any(((_,k))=>has(get(k))){
      band("Abstract")
      if has(abs){abs;parbreak()}
      for (s,k) in labels{tagged(s,get(k))}
    }
    let keys=get("keywords_list",d:())
    if keys.len()>0{tagged("Keywords:",keys.join(", "))}
    set heading(numbering:none)
    show heading:k=>block(width:100%,above:9pt,below:3pt,sticky:true,{
      if k.depth==1{strong(k.body)}else if k.depth==2{strong(emph(k.body))}else{emph(k.body)}
    })
    show ref:r=>context{
      let e=r.element
      if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}
    }
    set figure(placement:none,gap:5pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>block(sticky:c.kind == table,width:100%,[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body])
    set table(stroke:.35pt,inset:(x:5pt,y:3pt))
    set math.equation(numbering:"(1)",number-align:right)
    {
      set par(spacing:lead+11.5pt,justify:true)
      show figure.caption:set par(justify:false)
      show table.cell:set par(spacing:lead,justify:false)
      slots.body
    }
    let bib=slots.at("bib_entries",default:())
    if bib.len()>0 or has(slots.at("bibliography",default:none)){
      band("References")
      slots.at("bib_manual", default: none);if bib.len()>0{oni-bib-default(mode:"hanging",entries:bib,hanging-indent:.5in,leading:lead,entry-spacing:lead)}
    }
    if has(slots.at("appendix",default:none)){
      let ac=counter("pajais-appendix")
      let app=slots.appendix
      let ks=if app.has("children"){app.children}else{(app,)}
      let heads=ks.filter(k=>k.func()==heading and k.depth==1)
      if heads.len()==0{band("Appendix")}
      show heading.where(depth:1):k=>{
        ac.step()
        context band(if heads.len()>1{[Appendix #numbering("A",ac.get().first()). #k.body]}else{[Appendix. #k.body]})
      }
      set par(spacing:lead+11.5pt,justify:true)
      show figure.caption:set par(justify:false)
      show table.cell:set par(spacing:lead,justify:false)
      app
    }
  }
}
