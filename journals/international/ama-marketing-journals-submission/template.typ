#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
  let refs(lead:12pt,gap:12pt)={
    if available("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)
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
  set par(first-line-indent:(amount:.5in,all:true),leading:12pt,spacing:12pt,justify:false)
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

  show heading.where(level:1):h=>block(width:100%,above:24pt,below:12pt,sticky:true,align(center,strong(h.body)))
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular",style:"italic")

  set figure.caption(separator:[: ])
  show figure.caption:set align(center)
  let part=g("output_part",d:"manuscript")
  let named=part=="title" and not meta.is_blind or part=="web" and g("web_accepted",d:false) and not meta.is_blind
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  if part=="title"{
    set par(first-line-indent:0pt)
    first-title()
    if named{for a in authors{describe-a(a);parbreak()}}
    if named{
      section([Author Note],"author-note")
      section([Acknowledgments],"acknowledgements")
      section([Ethical Considerations],"ethics")
      section([Consent to Participate],"consent")
      section([Declaration of Conflicting Interest],"conflicts")
      section([Funding],"funding")
      section([Data Availability],"data-availability")
    }
    return
  }
  if part=="web"{
    let multiple=g("web_multiple",d:false)
    if multiple{set page(numbering:"1",number-align:top+right)}
    first-title(if multiple{[Web Appendices]}else{[Web Appendix]})
    first-title()
    if named{for a in authors{describe-a(a);parbreak()}}
    if multiple{outline(title:none,depth:1)}
    [These materials have been supplied by the authors to aid in the understanding of their paper. The AMA is sharing these materials at the request of the authors.]
    set figure(numbering:"W1")
    set math.equation(numbering:"(W1)")
    if multiple{
      set heading(numbering:"A")
      show heading.where(level:1):h=>context{
        pagebreak(weak:true)
        block(width:100%,sticky:true,align(center,strong([Web Appendix #counter(heading).display("A"): #h.body])))
      }
    }
    flow(s("body"))
    if available("appendix"){flow(s("appendix"))}
    refs()
    return
  }
  first-title()
  if available("abstract"){
    align(center,strong[Abstract])
    {set par(first-line-indent:0pt);s("abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    if has(g("policy_contribution")){heading(numbering:none)[Policy Contribution Statement];g("policy_contribution")}
    if available("body"){pagebreak(weak:true)}
  }else if has(g("policy_contribution")){heading(numbering:none)[Policy Contribution Statement];g("policy_contribution")}
  flow(s("body"))
  refs(lead:3pt,gap:3pt)
  if available("appendix"){
    pagebreak(weak:true)
    heading(numbering:none)[Appendix]
    set figure(numbering:n=>[A#n])
    set math.equation(numbering:n=>[(A#n)])
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    flow(s("appendix"))
  }
}
