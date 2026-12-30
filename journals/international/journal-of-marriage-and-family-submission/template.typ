#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","biography","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:2):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:3):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:6):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"regular")
  show heading.where(level:1): it=>block(width:100%,align(center,smallcaps(it.body)))
  show heading.where(level:2): set align(center)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set align(right)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>emph([#it.body. ])
  show heading.where(level:5): it=>emph([#it.body. ])
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image): it=>{show figure.caption: smallcaps; it}
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: it=>[]
  show footnote: it=>[#h(.2em) (#it.body)]
  let abs-present=("abstract","objective","abstract-background","abstract-method","abstract-results","abstract-conclusion","implications").any(available) or meta.keywords_list.len()>0
  let abstract() = {
    if available("abstract") or ("objective","abstract-background","abstract-method","abstract-results","abstract-conclusion","implications").any(available){heading(numbering:none)[Abstract]}
    if available("abstract"){s("abstract");parbreak()}
    for (label,k) in (("Objective","objective"),("Background","abstract-background"),("Method","abstract-method"),("Results","abstract-results"),("Conclusion","abstract-conclusion"),("Implications","implications")) {
      if available(k) {block([#emph[#label.] #s(k)])}
    }
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Present address details","present-address")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let ai-key=if named and available("ai-declaration"){"ai-declaration"}else{"ai-declaration-blind"}
  let ai-methods(level:1)=if available(ai-key){heading(level:level,numbering:none)[AI use statement];s(ai-key);parbreak()}
  let body-with-ai()={
    let body=s("body")
    let chunks=if body==none{()}else if body.has("children"){body.children}else{(body,)}
    let i=chunks.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Method],[Methods],[Methodology],[Materials and Methods],[Research Methods],[Research Design and Methods]))
    if not available(ai-key){flow(body,levels:(4,5))}else if i==none{flow(body,levels:(4,5));ai-methods()}else{
      flow(chunks.slice(0,i+1).join(),levels:(4,5))
      ai-methods(level:2)
      flow(chunks.slice(i+1).join(),levels:(4,5))
    }
  }
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let appendix() = {if available("appendix"){pagebreak(weak:true);flow(s("appendix"),levels:())}}

  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {suppl();appendix();if available("supplement") or available("appendix"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}

  else {
    first-title()
    if named{ident()}
    if abs-present{pagebreak(weak:true)}
    abstract()
    if available("body") and (abs-present) {pagebreak(weak:true);first-title()}
    body-with-ai()
    s("tables")
    s("figures")

    if named{private()}else{
      for (lab,k) in (("Ethical considerations","ethics-blind"),("Consent to participate","consent-blind"),("Consent for publication","consent-publication-blind"),("Conflict of interest","conflicts-blind"),("Funding","funding-blind"),("Data availability","data-availability-blind")){section(lab,k)}
    }
    refs()
    appendix()
    if mode=="review-copy" {section("Supplementary material","supplement")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material is supplied as a separate file.", "补充材料另行提交。", "補充材料另行提交。")))
    }
    }

  }
}
