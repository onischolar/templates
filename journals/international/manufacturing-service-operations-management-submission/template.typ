#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:14.3pt,spacing:14.3pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt,leading:10pt,spacing:14.3pt,justify:false)
  show heading: set block(width:100%,above:24pt,below:14.3pt,sticky:true)
  show heading: set text(size:11pt,weight:"bold")
  show heading.where(level:2): set text(size:11pt,weight:"bold")
  show heading.where(level:3): set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:4): set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6): set text(size:11pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  show table: set text(size:11pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: note => []
  show footnote: note => [ (#note.body)]
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) {block(width:100%,below:14.3pt,sticky:true,align(center,strong(t)))}
  }
  let section(t,k) = {
    if available(k) {heading(numbering:none,t);s(k);parbreak()}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let abstract() = {
    let parts=(("Problem definition","abstract-problem"),("Methodology/results","abstract-methodology"),("Managerial implications","abstract-implications"))
    if parts.any(p=>available(p.at(1))) {
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      for (h,k) in parts {block([#strong(h): #s(k)])}
    } else {section("Abstract","abstract")}
    keywords()
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      for field in (units.join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) {block(field)}
      }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
    if has(g("short_title")) {block([Short title: #g("short_title")])}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Declaration of competing interest","conflicts")
    section("Author contributions","author-contributions")
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
    section("Author biographies","biography")
  }
  let blind-declarations() = {
    for (h,k) in (("Funding","funding-blind"),("Declaration of competing interest","conflicts-blind"),("Author contributions","author-contributions-blind"),("Ethics statement","ethics-blind"),("Data availability","data-availability-blind"),("AI use statement","ai-declaration-blind")){
      section(h,k)
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt)}
      else {s("bib_manual")}
    }
  }
  let flow(x) = {if has(x){x}}
  let appendices() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      if mode!="appendix" or i>0 {pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:14.3pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }

  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {first-title(t:[Online Appendix / E-Companion]);first-title();if named{ident()};flow(s("supplement"));if available("supplement"){refs()}}
  else if mode=="appendix" {first-title(t:[Online Appendix]);first-title();if named{ident()};appendices();if available("appendix"){refs()}}
  else {
    first-title()
    if named{ident()}
    abstract()
    flow(s("body"))
    flow(s("tables"))
    flow(s("figures"))
    if named{private()}else{blind-declarations()}
    refs()
    appendices()
    if mode=="review-copy"{section("Supplementary material","supplement")}
  }

  if mode=="manuscript" and available("supplement"){
    block(width:100%,above:6pt,text(style:"italic",[Electronic companion supplied separately.]))
  }
}
