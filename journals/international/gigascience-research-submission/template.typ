#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","competing-interests"){k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let end-tables=g("table_placement",d:"inline")=="end"
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,strong(meta.title)))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let front()={
    title()
    if named{
      for a in authors{
        block(width:100%,strong(a.name))
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
        if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
        if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[Corresponding author: ]}#a.email])}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    let parts=(("abstract-background","Background"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
    if present("abstract") or parts.any(p=>present(p.first())){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (k,h) in parts{if present(k){[#strong(h+":") #s(k)];parbreak()}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(body,title)={
    let values=graphic-alt(body).filter(a=>has(a) and a!=number-text(title))
    block(width:100%,above:3pt,below:4pt,[Alt text: #if values.len()>0{values.join("; ")}else{[Alternative text not supplied.]}])
  }
  let note-counter=counter("giga-note")
  set footnote.entry(separator:none)
  show footnote.entry:none
  show footnote:f=>context{
    note-counter.step()
    context{let n=note-counter.get().first();[#metadata((n:n,body:f.body))<giga-note>#link(label("giga-note-"+str(n)),super(numbering("a",n)))]}
  }
  let notes()=context{
    let entries=query(<giga-note>).map(m=>m.value)
    if entries.len()>0 or present("endnotes"){
      heading(numbering:none)[Endnotes]
      for e in entries{[#metadata(none)#label("giga-note-"+str(e.n))#super(numbering("a",e.n)) #e.body ]; }
      if present("endnotes"){s("endnotes")}
      parbreak()
    }
  }
  let main-content()={
    let pairs=(("background","Background"),("data-description","Data Description"),("analyses","Analyses"),("discussion","Discussion"),("potential-implications","Potential implications"),("methods","Methods"))
    let content=if present("body"){s("body")}else{[]}
    let nodes=content.fields().at("children",default:(content,))
    let normal(h)=if h.func()==heading and h.at("depth",default:1)==1{lower(h.body.at("text",default:""))}else{""}
    let keys=pairs.map(p=>lower(p.last()))
    let existing=nodes.map(normal)
    let matches=existing.map(x=>if x in ("introduction","background"){"background"}else if x in ("materials and methods","methodology","experimental procedures","methods"){"methods"}else if x in ("results","analyses"){"analyses"}else{x})
    let printed=()
    let cursor=0
    for n in nodes{
      let t=normal(n)
      let k=if t in ("introduction","background"){"background"}else if t in ("materials and methods","methodology","experimental procedures","methods"){"methods"}else if t in ("results","analyses"){"analyses"}else{t}
      if k in keys{
        let i=keys.position(x=>x==k)
        if i>=cursor{
          for (slot,label) in pairs.slice(cursor,i){if lower(label) not in matches and slot not in printed{sect(slot,label);printed.push(slot)}}
          cursor=i+1
        }
      }
      n
      if k in keys{
        let slot=pairs.at(keys.position(x=>x==k)).first()
        if present(slot) and slot not in printed{s(slot);parbreak();printed.push(slot)}
      }
    }
    for (slot,label) in pairs{if slot not in printed and lower(label) not in matches{sect(slot,label)}}
    s("tables");s("figures")
  }
  let capture(content,source-only:false)={
    show figure:f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      if f.kind==image or (f.kind==table and (source-only or end-tables)){
        pdf.artifact([#metadata((kind:f.kind,n:n,body:body,title:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<giga-art>])
        if not source-only{
          if f.kind==image{
            block(width:100%,sticky:true,below:4pt,[#strong[Figure #n.] #cap])
            alt-line(body,cap)
            if p!=none and p.translated!=none{p.translated}
            if p!=none and p.note!=none{p.note}
            if p!=none and p.footnotes!=none{p.footnotes}
          }else{block(width:100%,align(center,emph([Table #n appears at the end of the manuscript.])))}
        }
      }else if not source-only{f}
    }
    if end-tables or source-only{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<giga-art>#if not source-only{block(width:100%,align(center,emph([Table appears at the end of the manuscript.])))}])
      content
    }else{content}
  }
  let deferred(kind)=context{
    for r in query(<giga-art>).map(m=>m.value).filter(r=>r.kind==kind){
      pagebreak(weak:true)
      if kind==table{
        if r.n!=none or r.title!=none{block(width:100%,sticky:true,below:6pt,[#strong[Table #r.n.] #r.title])}
        r.body
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }else{align(center,r.body);if r.n!=none{block(align(center,[Figure #r.n]))}}
    }
  }
  let declarations()={
    sect("code-availability",[Availability of source code and requirements])
    heading(numbering:none)[Data Availability]
    if present("data-availability"){s("data-availability");parbreak()}
    sect("abbreviations",[List of abbreviations])
    heading(numbering:none)[Declarations]
    heading(level:2,numbering:none)[Ethics approval and consent to participate]
    if present("ethics-statement"){s("ethics-statement")}else if g("ethics_not_applicable",d:false){[Not applicable.]}
    heading(level:2,numbering:none)[Consent for publication]
    if present("consent"){s("consent")}else if g("consent_not_applicable",d:false){[Not applicable.]}
    heading(level:2,numbering:none)[Competing interests]
    if present("competing-interests"){s("competing-interests")}else if named and g("no_competing_interests",d:false){[The authors declare that they have no competing interests.]}
    if named{
      heading(level:2,numbering:none)[Funding]
      if present("funding"){s("funding")}
      heading(level:2,numbering:none)[Authors' contributions]
      if present("author-contributions"){s("author-contributions")}
      heading(level:2,numbering:none)[Acknowledgements]
      if present("acknowledgements"){s("acknowledgements")}else if g("no_acknowledgements",d:false){[Not applicable.]}
      sect("author-information",[Authors' information])
    }
  }
  let support()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    sect("appendix",[Appendix])
    sect("supplementary",[Supplementary material])
  }
  let graphical()={
    title();sect("graphical-text",[Graphical abstract legend])
    if present("graphical-abstract"){show figure:f=>f.body;s("graphical-abstract")}
  }
  if mode in ("figures","tables"){
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      pdf.artifact(capture({s("abstract");main-content()},source-only:true))
    }
    deferred(if mode=="figures"{image}else{table})
    notes()
  }else if mode=="supplement"{title();support();notes();refs()}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="cover-letter"{if named{title();sect("cover-letter",[Cover letter])}}
  else{
    front()
    capture(main-content())
    sect("figure-legends",[Figure legends])
    declarations()
    if end-tables{deferred(table)}
    notes()
    refs()
    if mode=="complete"{
      deferred(image)
      if present("appendix") or present("supplementary"){pagebreak(weak:true);support()}
      if present("graphical-text") or present("graphical-abstract"){pagebreak(weak:true);graphical()}
      if named{sect("cover-letter",[Cover letter])}
    }else{
      if present("appendix") or present("supplementary"){block([Supplementary material is supplied separately.])}
      if present("graphical-text") or present("graphical-abstract"){block([Graphical abstract is supplied separately.])}
      if named and present("cover-letter"){block([Cover letter is supplied separately.])}
    }
  }
}
