#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:6):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block

  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:6):set text(weight:"regular",style:"italic")

  let selected-file=g("document_part",d:"manuscript")

  let mode=selected-file
  let named=not meta.is_blind and mode in ("title","review-copy","manuscript")
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:"1",number-align:top+right)
  let person-page()={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    first-title()
    if named {
      for a in authors {
        describe-a(a)
        if a.at("phone", default:"")!=""{linebreak();a.phone}
        if a.at("corresponding",default:false){linebreak();[Corresponding author]}
        parbreak()
      }
      let short=g("short_title")
      if short!=""{[Short title: #short];parbreak()}
      for (key,label) in (("contact-details","Author contact details"),("author-note","Author note"),("acknowledgements","Acknowledgments"),("funding","Funding"),("conflicts","Conflict of interest"),("author-contributions","Author contributions")){
        section(label,key)
      }
    }
  }
  let is-content=available("body") or available("abstract") or available("bibliography") or available("appendix")

  if mode=="title" {person-page()}
  else if mode=="supplement" {
    first-title([ONLINE SUPPLEMENTARY MATERIALS])
    if available("supplement"){flow(s("supplement"))}
    if available("appendix"){flow(s("appendix"),levels:(4,5))}
    if available("supplement") or available("appendix"){refs(lead:15.6pt,gap:15.6pt)}
  } else {
    if mode=="review-copy" and named{person-page();if is-content{pagebreak(weak:true)}}
    first-title()
    if named and mode!="review-copy"{for a in authors{describe-a(a);parbreak()}}
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if available("abstract") and available("body"){pagebreak(weak:true);first-title()}
    flow(s("body"),levels:(4,5))
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
    refs(lead:15.6pt,gap:15.6pt)
    if available("appendix"){pagebreak(weak:true);flow(s("appendix"),levels:(4,5))}
    if mode=="review-copy"{section("Online supplementary materials","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary materials to view or export it.")}
  }
}
