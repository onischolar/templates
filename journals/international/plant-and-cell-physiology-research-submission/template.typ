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
  let end-tables=true
  let lead=4pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):it=>emph[#it.body. ]
  show heading.where(level:4):it=>emph[#it.body. ]
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,strong(meta.title)))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let mandated(k,h)={heading(numbering:none,h);if present(k){s(k);parbreak()}}
  let cover-page()={
    title()
    if has(g("running_head")){block([*Running head:* #g("running_head")])}
    if named{
      if has(g("cover_correspondent")){block([*Corresponding author(s):* #g("cover_correspondent")])}
      else{
        for a in authors.filter(a=>a.at("corresponding",default:false)){
          block([*Corresponding author:* #a.name])
          if has(a.at("address",default:"")){block(a.address)}
          if has(a.at("email",default:"")){block(a.email)}
        }
      }
      if has(g("contact_details")){block(g("contact_details"))}
    }
    if has(g("subject_areas")){block([*Subject areas:* #g("subject_areas")])}
    if has(g("artwork_counts")){block([*Artwork and supplementary materials:* #g("artwork_counts")])}
  }
  let title-page()={
    title()
    if has(g("running_head")){block([*Running head:* #g("running_head")])}
    if named{
      let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>u.name).filter(has).dedup()
      block(authors.map(a=>[#a.name#super(a.at("affiliation_list",default:()).map(u=>str(units.position(x=>x==u.name)+1)).join(","))#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("address",default:"")){block([#a.name: #a.address])}
        if has(a.at("present_address",default:"")){block([Present address of #a.name: #a.present_address])}
        if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[*Corresponding author:* ]}#a.name: #a.email])}
        if has(a.at("orcid",default:"")){block([#a.name ORCID: #a.orcid])}
      }
    }
  }
  let front()={
    cover-page();pagebreak(weak:true);title-page();pagebreak(weak:true)
    sect("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted(key:lower).join(", ")])}
    pagebreak(weak:true)
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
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
  let main-content()={
    let body=if present("body"){s("body")}else{[]}
    let pairs=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("methods",[Materials and methods]))
    let key(n)=if n.func()==heading and n.at("depth",default:1)==1{
      let x=lower(number-text(n.body))
      if x in ("materials and methods","material and methods","methods","methodology"){"methods"}
      else if x=="results and discussion"{"results"}
      else if x in pairs.map(p=>p.first()){x}else{none}
    }else{none}
    let nodes=body.fields().at("children",default:(body,))
    let buckets=(:);let pieces=();let current=none;let block-nodes=()
    for n in nodes{
      if n.func()==heading and n.at("depth",default:1)==1{
        if block-nodes.len()>0{
          if current!=none{buckets.insert(current,buckets.at(current,default:())+block-nodes)}
          else{pieces.push((k:none,nodes:block-nodes))}
        }
        current=key(n);block-nodes=()
        if current!=none and not pieces.any(p=>p.k==current){pieces.push((k:current,nodes:()))}
      }
      block-nodes.push(n)
    }
    if block-nodes.len()>0{
      if current!=none{buckets.insert(current,buckets.at(current,default:())+block-nodes)}
      else{pieces.push((k:none,nodes:block-nodes))}
    }
    if g("article_type",d:"regular")=="review"{
      oni-run-in-headings(body,levels:(3,4))
      for (k,h) in pairs{sect(k,h)}
    }else{
      let printed=()
      let combined=buckets.at("results",default:()).any(n=>n.func()==heading and lower(number-text(n.body))=="results and discussion") and not buckets.keys().contains("discussion")
      let known=pairs.filter(p=>(buckets.keys().contains(p.first()) or present(p.first())) and not (combined and p.first()=="discussion"))
      for p in pieces{
        if p.k==none{oni-run-in-headings(p.nodes.join(),levels:(3,4))}
        else if known.len()>0{
          let (k,h)=known.remove(0)
          let chunk=buckets.at(k,default:())
          if chunk.len()>0{oni-run-in-headings(chunk.join(),levels:(3,4));if present(k){s(k)};if combined and k=="results" and present("discussion"){s("discussion")}}
          else{sect(k,h)}
          printed.push(k)
        }
      }
      for (k,h) in known{
        let chunk=buckets.at(k,default:())
        if chunk.len()>0{oni-run-in-headings(chunk.join(),levels:(3,4));if present(k){s(k)};if combined and k=="results" and present("discussion"){s("discussion")}}
        else{sect(k,h)}
      }
    }
    s("tables");s("figures")
  }
  let capture(content,source-only:false)={
    show figure:f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      if f.kind==image or (f.kind==table and (source-only or end-tables)){
        pdf.artifact([#metadata((kind:f.kind,n:n,body:body,title:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<pcp-art>])
        if not source-only{
          if f.kind==image{
            block(width:100%,sticky:true,below:4pt,[Figure #n is submitted separately; caption is listed after the references.])
          }else{block(width:100%,align(center,emph([Table #n appears at the end of the manuscript.])))}
        }
      }else if not source-only{f}
    }
    if end-tables or source-only{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<pcp-art>#if not source-only{block(width:100%,align(center,emph([Table appears at the end of the manuscript.])))}])
      content
    }else{content}
  }
  let deferred(kind,legends:false)=context{
    for r in query(<pcp-art>).map(m=>m.value).filter(r=>r.kind==kind){
      if not legends{pagebreak(weak:true)}
      if legends{
        if r.n!=none{block(width:100%,sticky:true,[#strong[#if kind==image{[Figure]}else{[Table]} #r.n.] #r.title]);if kind==image{alt-line(r.body,r.title)};if r.translated!=none{r.translated};if r.note!=none{r.note};if r.footnotes!=none{r.footnotes}}
      }else if kind==table{
        if r.n!=none or r.title!=none{block(width:100%,sticky:true,below:6pt,[#strong[Table #r.n.] #r.title])}
        r.body
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }else{align(center,r.body);if r.n!=none{block(align(center,[Figure #r.n]))}}
    }
  }
  let declarations()={
    if named{sect("acknowledgements",[Acknowledgments]);sect("author-contributions",[Author Contributions])}
    heading(numbering:none)[Conflict of Interest]
    if present("competing-interests"){s("competing-interests")}else if named and g("no_competing_interests",d:false){[No conflicts of interest declared.]}
    if named{sect("funding",[Funding])}
    mandated("data-availability",[Data Availability])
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
    if present("graphical-abstract"){show figure:f=>f.body;show image:set image(width:127mm,height:50mm,fit:"contain");align(center+horizon,s("graphical-abstract"))}
  }
  if mode in ("figures","tables","legends"){
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      pdf.artifact(capture({s("abstract");main-content()},source-only:true))
    }
    if mode=="legends"{deferred(image,legends:true);deferred(table,legends:true);sect("figure-legends",[Figure legends])}else{deferred(if mode=="figures"{image}else{table})}
  }else if mode=="supplement"{title();support();refs()}
  else if mode=="graphical-abstract"{set page(width:127mm,height:50mm,margin:0mm,numbering:none);graphical()}
  else if mode=="cover-page"{cover-page()}
  else if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{if named{title();sect("cover-letter",[Cover letter])}}
  else{
    capture({front();main-content()})
    declarations()
    refs()
    deferred(table)
    context{if query(<pcp-art>).any(m=>m.value.kind==image) or present("figure-legends"){heading(numbering:none)[Figure legends]}}
    deferred(image,legends:true)
    s("figure-legends")
    if mode=="complete"{
      deferred(image)
      if present("appendix") or present("supplementary"){pagebreak(weak:true);support()}
      if present("graphical-abstract"){pagebreak(weak:true);graphical()}
      if named{sect("cover-letter",[Cover letter])}
    }else{
      if present("appendix") or present("supplementary"){block([Supplementary material is supplied separately.])}
      if present("graphical-abstract"){block([Graphical abstract is supplied separately.])}
      if named and present("cover-letter"){block([Cover letter is supplied separately.])}
    }
  }
}
