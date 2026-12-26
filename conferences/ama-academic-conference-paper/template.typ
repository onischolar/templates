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

  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:authors.map(a=>a.name))
  show heading.where(level:1):h=>block(width:100%,above:18pt,below:6pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  first-title(upper(meta.title))
  if authors.len()>0{
    set par(first-line-indent:0pt)
    for a in authors{align(center,[#a.name#if has(aff(a)){[, #aff(a)]}]);parbreak()}
    let a=authors.find(a=>a.at("corresponding",default:false))
    if a==none{a=authors.first()}
    let details=(a.name,g("lead_title"),aff(a)).filter(has).join(", ")
    if has(a.at("email",default:"")){block([For further information, please contact #details (#a.email).])}
    else{block([For further information, please contact #details.])}
  }
  if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  if has(g("description")){block([Description: #g("description")])}
  if available("abstract"){align(center,strong[ABSTRACT]);s("abstract")}
  flow(s("body"))
  if not meta.is_blind{section([Acknowledgments],"acknowledgements")}
  if available("bibliography"){
    heading(numbering:none)[REFERENCES]
    render-bib(slots.bibliography,size:12pt,leading:12pt,entry-spacing:24pt,hanging-indent:0pt)
  }
  if available("appendix"){section([APPENDIX],"appendix")}
}
