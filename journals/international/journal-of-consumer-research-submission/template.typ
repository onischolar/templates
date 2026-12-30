#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en,zh,tw) = {
    let lang=meta.at("lang",default:"en-US")
    let code=meta.at("lang_code",default:"en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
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
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:4),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt,justify:false,leading:6pt)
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

  let part=g("output_part",d:"new")
  let accepted=part=="accepted"
  let named=not meta.is_blind
  let web=part=="web"
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named and not web{authors.map(a=>a.name)}else{()})
  set page(numbering:if accepted{"1"}else{none},number-align:top+right)
  show heading.where(level:1):h=>block(width:100%,above:27.6pt,below:27.6pt,sticky:true,align(center,strong(upper(h.body))))
  show heading.where(level:2):set block(above:27.6pt,below:27.6pt)
  show heading.where(level:3):h=>text(weight:"regular",style:"italic")[#h.body. ]
  show heading.where(level:4):h=>emph([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  show heading.where(level:6):h=>emph([#h.body. ])
  show figure.caption:c=>context{
    let n=if c.numbering==none{[]}else{upper([#c.supplement #c.counter.display(c.numbering)])}
    block(width:100%,above:6pt,below:8pt,sticky:c.kind==table,align(center,[#n#linebreak()#upper(c.body)]))
  }
  if web{
    first-title([WEB APPENDIX])
    first-title()
    if available("supplement-summary"){s("supplement-summary")}else if available("body"){outline(title:none,depth:2)}
    if available("body"){pagebreak(weak:true)}
    flow(s("body"),levels:(3,))
  }else{
    first-title()
    if accepted and named{
      if authors.len()>0{align(center,{strong[Authors];parbreak();for a in authors{a.name;parbreak()}})}
      if authors.len()>0 or available("author-note") or available("acknowledgements") or available("funding"){
        pagebreak(weak:true)
        for a in authors{describe-a(a);parbreak()}
        if available("author-note"){s("author-note");parbreak()}
        if available("acknowledgements"){s("acknowledgements");parbreak()}
        if available("funding"){s("funding")}
      }
      if available("abstract") or available("body"){pagebreak(weak:true)}
    } else if named {
      if authors.len()>0 {
        for a in authors {describe-a(a);parbreak()}
      }
      for k in ("author-note","acknowledgements","funding"){if available(k){s(k);parbreak()}}
    }
    if part=="new" and available("consumer-contribution"){section([CONSUMER RELEVANCE AND CONTRIBUTION STATEMENT],"consumer-contribution");pagebreak(weak:true)}
    if available("abstract"){
      section([ABSTRACT],"abstract")
      if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
      if available("body"){pagebreak(weak:true)}
    }
    [#metadata(none)<jcr-main-start>]
    flow(s("body"),levels:(3,))
    [#metadata(none)<jcr-main-end>]
    if available("body") or available("data-availability") or available("data-availability-blind"){
      heading(numbering:none)[DATA AND MATERIALS AVAILABILITY STATEMENT]
      if named and available("data-availability"){s("data-availability")}else{s("data-availability-blind")}
    }
    if accepted and available("data-collection"){section([DATA COLLECTION STATEMENT],"data-collection")}
  }
  if available("appendix"){
    pagebreak(weak:true)
    let x=s("appendix")
    let ns=if x.has("children"){x.children}else{(x,)}
    let top(x)=x.func()==heading and x.depth==1
    let groups=()
    let group=(title:none,body:())
    let started=false
    for x in ns{
      if top(x){
        if started{groups.push(group)}
        group=(title:x,body:if started{()}else{group.body})
        started=true
      }else{group.body.push(x)}
    }
    if group.title!=none or group.body.len()>0{groups.push(group)}
    for (i,grp) in groups.enumerate(){
      if i>0{pagebreak(weak:true)}
      let prefix=if web{[WEB APPENDIX]}else{[APPENDIX]}
      let letter=numbering("A",i+1)
      if grp.title!=none{
        let old=grp.title
        let new=heading(numbering:none,[#prefix#if groups.len()>1{[ #letter]} #linebreak()#old.body])
        let tag=old.at("label",default:none)
        if tag==none{new}else{[#new#tag]}
      }else{heading(numbering:none,[#prefix#if groups.len()>1{[ #letter]}])}
      grp.body.join()
    }
  }
  refs()
  if accepted and available("body"){
    pagebreak(weak:true)
    heading(numbering:none)[HEADINGS LIST]
    context{
      for h in query(selector(heading).after(<jcr-main-start>).before(<jcr-main-end>)){
        block(above:6pt,inset:(left:(h.level - 1)*12pt),h.body)
      }
    }
  }
  if part in ("new","revision") and available("data-collection") {block(width:100%,oni-export-notice("The data collection statement is included in the accepted manuscript.","数据收集声明列入录用稿。","資料蒐集聲明列入錄用稿。"))}
  if part!="web" and available("supplement-summary") {block(width:100%,oni-export-notice("The Web Appendix summary is included in the separate Web Appendix.","网络附录摘要列入独立网络附录。","網路附錄摘要列入獨立網路附錄。"))}
}
