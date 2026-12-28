#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let valid-alt(a,t)=a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!="" and a.replace(regex("[[:space:]]+")," ")!=number-text(t).replace(regex("[[:space:]]+")," ")
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let authors=if meta.is_blind{()}else{meta.authors}
  let describe-a(a)={
    strong(a.name)
    for field in (aff(a),a.at("address",default:""),a.at("email",default:"")){if has(field){linebreak();field}}
  }
  let section(c,k)={
    if available(k){heading(numbering:none,c);s(k);parbreak()}
  }
  let refs(lead:15.6pt,gap:15.6pt)={
    if available("bibliography") or available("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)
      } else { s("bib_manual") }
    }
  }
  let first-title(..args)={
    let c=args.pos().first(default:meta.title)
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(c)))}
  }
  let flow(x,levels:())={
    if has(x){if levels.len()>0{oni-run-in-headings(x,levels:levels)}else{x}}
  }
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading:set block(width:100%,above:18pt,below:6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block

  let part=g("output_part",d:"manuscript")
  let named=not meta.is_blind
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:"1",number-align:bottom+center)
  set heading(numbering:"1.1")
  let alts(c)={
    if c.func()==image{
      let a=c.at("alt",default:"")
      if a in (none,""){()}else{(a,)}
    }else{
      let ch=c.at("children",default:())
      if c.has("body"){ch.push(c.body)}
      ch.map(alts).flatten()
    }
  }
  show: oni-figures.with(layout:p=>{
    let cap={p.words;p.captions}
    if p.above{cap;v(4pt);p.body}else{p.body;cap}
    if p.kind==image{
      let descriptions=alts(p.body).filter(a=>valid-alt(a,p.title)).dedup()
      block(above:4pt,text(size:10pt)[Alt text: #if descriptions.len()>0{descriptions.join("; ")}else{[Supply a concise description of this figure, distinct from its caption.]}])
    }
    if p.note!=none{block(above:4pt,text(size:10pt,p.note))}
    p.footnotes
  })
  first-title()
  if named{
    {
      align(center,[by #authors.map(a=>a.name).join(", ",last:" and ")])
      for a in authors{describe-a(a);parbreak()}
      if available("author-note"){s("author-note")}
      if available("acknowledgements"){s("acknowledgements")}
      if available("funding"){s("funding")}
    }
  }
  if part=="title"{return}
  if available("abstract"){
    {set par(leading:15.6pt,first-line-indent:0pt);section([Abstract],"abstract")}
    if available("body"){pagebreak(weak:true)}
  }
  flow(s("body"))
  if available("appendix"){
    heading(numbering:none)[Appendix]
    set figure(numbering:"A.1")
    set math.equation(numbering:"(A.1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    flow(s("appendix"))
  }
  refs()
  if available("internet-appendix"){
    pagebreak(weak:true)
    heading(numbering:none)[Internet Appendix]
    set figure(numbering:"IA.1")
    set math.equation(numbering:"(IA.1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    flow(s("internet-appendix"))
  }
}
